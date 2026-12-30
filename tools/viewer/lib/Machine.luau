--[[
	Machine: one Roblox process (the server, or one player's client). It owns a DataModel, a scheduler and the
	sandbox its scripts run in, and steps them in the engine's frame order:

	  network in, input, tweens, render steps, RenderStepped, [picture is taken here], animation, Stepped /
	  PreSimulation, physics, PostSimulation, Heartbeat, resumed threads, network out
]]

local luau = require("@lune/luau")
local roblox = require("@lune/roblox")

local ClassDb = require("./ClassDb")
local CoreClient = require("./CoreClient")
local Fx = require("./Fx")
local Gui = require("./Gui")
local InputActions = require("./InputActions")
local Humanoids = require("./Humanoids")
local Instances = require("./Instances")
local Navigation = require("./Navigation")
local Locomotion = require("./Locomotion")
local Parts = require("./Parts")
local Scheduler = require("./Scheduler")
local Signal = require("./Signal")
local Tweens = require("./Tweens")
local Types = require("./Types")
require("./Services")

local F = Instances.Fields
local PROPS, DATA, ZONE, INFO, PARENT = F.props, F.data, F.zone, F.info, F.parent
local Vector2, Enum = roblox.Vector2, roblox.Enum

local Machine = {}
Machine.__index = Machine

local STARTING_SERVICES = {
	"Workspace",
	"Players",
	"Lighting",
	"ReplicatedFirst",
	"ReplicatedStorage",
	"StarterGui",
	"StarterPack",
	"StarterPlayer",
	"SoundService",
	"Teams",
	"TextChatService",
	"Chat",
	"RunService",
	"CollectionService",
	"GuiService",
}
local MAX_LOG = 400

function Machine.new(world: any, kind: string, name: string, screen: any?): any
	local self = setmetatable({}, Machine)
	self.world = world
	self.kind = kind
	self.name = name
	self.screen = screen or { width = 1280, height = 720, topInset = 58, keyboard = true, mouse = true }
	self.nextId = 0
	self.idPrefix = if kind == "server" then "s" else name .. ":"
	-- Every machine has its own os.clock origin, so code that compares clocks across machines breaks here too.
	self.clockOffset = if kind == "server" then 5000 else 100 * (#world.clients + 1)
	self.clock = function()
		return world.time + self.clockOffset
	end
	self.logs = {}
	self.errors = 0
	self.scheduler = Scheduler.new(self.clock, function(message)
		self.errors += 1
		self:log("error", message)
	end)
	self.services = {}
	self.space = Parts.newSpace()
	self.space.groups = world.collisionGroups
	self.humanoids, self.movers = {}, {}
	self.tweens, self.tweenOwners, self.tweenOrder = {}, setmetatable({}, { __mode = "k" }), 0
	self.renderSteps, self.renderOrder = {}, 0
	self.tags = {}
	self.tracks = {}
	self.sounds = {}
	self.keys = {}
	self.held = {} -- name of a key -> its InputObject while it is down
	self.inputContexts, self.bindingKeys, self.pressedButtons = {}, {}, {}
	self.mousePosition = Vector2.new(self.screen.width / 2, self.screen.height / 2)
	self.mouseDelta = Vector2.zero
	self.lastInput = if self.screen.touch then Enum.UserInputType.Touch else Enum.UserInputType.Keyboard
	self.random = Types.Random.new(if kind == "server" then 7 else 11 + #world.clients)
	self.modules = {}
	self.closers = {} -- what the game bound with BindToClose
	self.touching = {}
	self.emitters = Fx.newState()
	self.frameCount = 0
	self.guiVersion, self.laidOutVersion, self.laidOut = 0, 0, setmetatable({}, { __mode = "k" })
	self.Instance = Instances.library(self)

	self.game = Instances.create(self, "DataModel")
	self.game[PROPS].Name = "Game"
	for _, service in STARTING_SERVICES do
		self:service(service)
	end
	local workspace = self:service("Workspace")
	local camera = Instances.create(self, "Camera")
	camera.Parent = workspace
	workspace.CurrentCamera = camera
	self.globals = self:buildGlobals()
	if kind == "client" then
		self.core = CoreClient.new(self)
	end
	return self
end

function Machine:log(level: string, text: string)
	local entry = { t = self.world.time, level = level, text = text }
	if #self.logs < MAX_LOG then
		table.insert(self.logs, entry)
	end
	if self.world.options.echo or level == "error" then
		local loud = if level == "output" then "" else level .. ": "
		print(string.format("  [%s %.2fs] %s%s", self.name, self.world.time, loud, text))
	end
end

function Machine:service(name: string, optional: boolean?): any
	local s = self.services[name]
	if s then
		return s
	end
	local info = ClassDb.get(name)
	if not info or not info.isA.Instance or not (info.service or table.find(STARTING_SERVICES, name)) then
		if optional then
			return nil
		end
		error("no such service: " .. name)
	end
	s = Instances.create(self, name)
	s[F.zone] = s
	s[F.parent] = self.game
	s[F.id] = "service:" .. name
	table.insert(self.game[F.children], s)
	self.services[name] = s
	if self.kind == "client" and self.world.server then
		self.world:mapService(self, s)
	end
	return s
end

function Machine:tagged(item: any, tag: string, on: boolean)
	local set = self.tags[tag]
	if not set then
		set = {}
		self.tags[tag] = set
	end
	set[item] = if on then true else nil
	local service = self.services.CollectionService
	if service then
		Instances.fire(service, (if on then "\1added:" else "\1removed:") .. tag, item)
	end
end

------------------------------------------------------------------------------------------------
-- Scripts
------------------------------------------------------------------------------------------------

function Machine:buildGlobals(): any
	local scheduler = self.scheduler
	local task = scheduler.library
	local random = self.random
	local function text(...: any): string
		local out = {}
		for i = 1, select("#", ...) do
			out[i] = tostring((select(i, ...)))
		end
		return table.concat(out, " ")
	end
	local ticks = 0
	local g = {
		game = self.game,
		workspace = self:service("Workspace"),
		Instance = self.Instance,
		task = task,
		typeof = Types.typeof,
		type = Types.type,
		print = function(...)
			self:log("output", text(...))
		end,
		warn = function(...)
			self:log("warn", text(...))
		end,
		wait = function(seconds)
			return task.wait(math.max(seconds or 0, 0.03)), self.clock()
		end,
		delay = function(seconds, fn)
			task.delay(seconds, fn)
		end,
		spawn = function(fn)
			task.defer(fn)
		end,
		tick = function()
			return self.world.epoch + self.world.time
		end,
		time = function()
			return self.world.time
		end,
		elapsedTime = self.clock,
		settings = function()
			return { Rendering = { QualityLevel = Enum.QualityLevel.Level21 } }
		end,
		UserSettings = function()
			return {
				GetService = function(_, name)
					return self:service(name)
				end,
			}
		end,
		shared = {},
		_G = {},
		DateTime = Types.dateTime(function()
			return self.world.epoch + self.world.time
		end),
	}
	for name, value in Types.globals do
		g[name] = value
	end
	g.os = {
		clock = function()
			-- A hair of progress per call, so loops that wait on the clock without yielding still end.
			ticks += 1
			return self.clock() + ticks * 1e-9
		end,
		time = function(t)
			return if t then os.time(t) else math.floor(self.world.epoch + self.world.time)
		end,
		date = os.date,
		difftime = os.difftime,
	}
	g.math = table.clone(math)
	g.math.random = function(a: number?, b: number?): number
		if a == nil then
			return random:NextNumber()
		elseif b == nil then
			return random:NextInteger(1, a)
		end
		return random:NextInteger(a, b)
	end
	g.math.randomseed = function() end
	g.debug = {
		traceback = debug.traceback,
		info = debug.info,
		profilebegin = function() end,
		profileend = function() end,
		setmemorycategory = function() end,
		resetmemorycategory = function() end,
	}
	g.assert, g.error, g.getmetatable, g.setmetatable = assert, error, getmetatable, setmetatable
	g.ipairs, g.pairs, g.next, g.pcall, g.xpcall = ipairs, pairs, next, pcall, xpcall
	g.rawequal, g.rawget, g.rawset, g.rawlen, g.select = rawequal, rawget, rawset, rawlen, select
	g.tonumber, g.tostring, g.unpack, g.newproxy = tonumber, tostring, table.unpack, newproxy
	g.table, g.string, g.coroutine, g.bit32, g.utf8, g.buffer = table, string, coroutine, bit32, utf8, buffer
	g.vector = vector
	g._VERSION = "Luau"
	return g
end

function Machine:run(script: any): any
	local source = script[PROPS].Source or ""
	local bytecode = self.world.bytecode[source]
	if not bytecode then
		bytecode = luau.compile(source, { optimizationLevel = 1, debugLevel = 1 })
		self.world.bytecode[source] = bytecode
	end
	local environment = table.clone(self.globals)
	environment.script = script
	environment.require = function(target: any): any
		return self:require(target, script)
	end
	return luau.load(
		bytecode,
		{ debugName = Instances.fullName(script), environment = environment, injectGlobals = false }
	)
end

-- "./Sibling", "../Uncle/Child", "@self/Child" and "@game/ReplicatedStorage/Thing".
local function resolvePath(machine: any, from: any, path: string): any
	local node = from[PARENT]
	for i, piece in string.split(path, "/") do
		if piece == "@self" then
			node = from
		elseif piece == "@game" then
			node = machine.game
		elseif piece == ".." then
			node = if i == 1 then (from[PARENT] :: any)[PARENT] else node[PARENT]
		elseif piece ~= "." and piece ~= "" then
			local child = if node == machine.game
				then machine:service(piece, true)
				else Instances.findChild(node, piece)
			if not child then
				error(`could not find module "{path}" from {Instances.fullName(from)}`, 3)
			end
			node = child
		end
	end
	return node
end

function Machine:require(target: any, from: any): any
	if type(target) == "string" then
		target = resolvePath(self, from, target)
	end
	if not Instances.isInstance(target) or target[INFO].name ~= "ModuleScript" then
		error("Attempted to call require with invalid argument(s).", 3)
	end
	local loaded = self.modules[target]
	if loaded then
		while loaded.running do
			if loaded.thread == coroutine.running() then
				error("Requested module was required recursively: " .. Instances.fullName(target), 3)
			end
			self.scheduler.library.wait()
		end
		if loaded.failed then
			error("Requested module experienced an error while loading: " .. Instances.fullName(target), 3)
		end
		return loaded.value
	end
	if target[DATA] and target[DATA].builtin then
		return target[DATA].builtin
	end
	loaded = { running = true, thread = coroutine.running() }
	self.modules[target] = loaded
	local fn = self:run(target)
	local ok, value = xpcall(fn, function(message)
		return tostring(message) .. "\n" .. debug.traceback()
	end)
	loaded.running = false
	if not ok then
		loaded.failed = true
		self.errors += 1
		self:log("error", tostring(value))
		error("Requested module experienced an error while loading: " .. Instances.fullName(target), 3)
	end
	loaded.value = value
	if self.world.onModule then
		self.world.onModule(target.Name, value)
	end
	return value
end

function Machine:start(script: any)
	if script.Disabled then
		return
	end
	self.scheduler:spawn(function()
		self:run(script)()
	end)
end

ClassDb.getter("BaseScript", "Enabled", function(self)
	return not self.Disabled
end)
ClassDb.setter("BaseScript", "Enabled", function(self, value)
	self.Disabled = not value
end)

-- Which scripts run on their own, and where.
for _, class in { "Script", "LocalScript" } do
	ClassDb.zone(class, function(self, zone, old)
		local machine = self[F.machine]
		if zone == nil or old ~= nil or not machine.scriptsEnabled then
			return
		end
		if machine:runsHere(self) then
			machine.scheduler:defer(function()
				if self[ZONE] then
					machine:start(self)
				end
			end)
		end
	end)
end

function Machine:runsHere(script: any): boolean
	local zone = script[ZONE][INFO].name
	local context = script[INFO].name == "Script" and script.RunContext.Name or "Legacy"
	if self.kind == "server" then
		return script[INFO].name == "Script"
			and context ~= "Client"
			and (zone == "ServerScriptService" or zone == "Workspace" or context == "Server")
	end
	if context == "Client" then
		return zone ~= "StarterPlayer" and zone ~= "StarterGui"
	end
	if script[INFO].name ~= "LocalScript" then
		return false
	end
	if zone == "ReplicatedFirst" then
		return true
	elseif zone == "Players" then
		return script:FindFirstAncestorOfClass("Player") == self.player
	elseif zone == "Workspace" then
		return self.player ~= nil and self.player.Character ~= nil and script:IsDescendantOf(self.player.Character)
	end
	return false
end

-- Starts every script that is already in place (after the place has loaded).
function Machine:startScripts()
	self.scriptsEnabled = true
	local ready = {}
	for _, service in table.clone(self.game[F.children]) do
		Instances.eachDescendant(service, function(d)
			local class = d[INFO].name
			if (class == "Script" or class == "LocalScript") and self:runsHere(d) then
				table.insert(ready, d)
			end
		end)
	end
	for _, script in ready do
		self:start(script)
	end
end

------------------------------------------------------------------------------------------------
-- Input
------------------------------------------------------------------------------------------------

local LAYOUT_PASSES = 3
local MOUSE = { MouseButton1 = true, MouseButton2 = true, MouseButton3 = true }

function Machine:inputObject(name: string, state: string, position: any?): any
	local isMouse = MOUSE[name]
	local isPad = string.sub(name, 1, 6) == "Button"
		or string.sub(name, 1, 4) == "DPad"
		or string.sub(name, 1, 5) == "Thumb"
	local kind = if name == "Touch"
		then Enum.UserInputType.Touch
		elseif isMouse then (Enum.UserInputType :: any)[name]
		elseif isPad then Enum.UserInputType.Gamepad1
		else Enum.UserInputType.Keyboard
	local at = position or self.mousePosition
	local fields = {
		KeyCode = if isMouse or name == "Touch" then Types.UnknownKey else (Enum.KeyCode :: any)[name],
		UserInputType = kind,
		UserInputState = (Enum.UserInputState :: any)[state],
		-- Input positions are measured from below the top bar, unlike GetMouseLocation.
		Position = roblox.Vector3.new(at.X, at.Y - self.screen.topInset, 0),
		Delta = roblox.Vector3.zero,
		ClassName = "InputObject",
	}
	fields.IsModifierKeyDown = function()
		return false
	end
	fields.IsA = function(_, class)
		return class == "InputObject"
	end
	local changed = Signal.new(self.scheduler)
	fields.Changed = changed
	fields.GetPropertyChangedSignal = function()
		return changed
	end
	return Types.record("Instance", fields), fields
end

local function bindingMatches(input: any, bound: any): boolean
	if bound.EnumType == Enum.KeyCode or tostring(bound.EnumType) == "KeyCode" then
		return input.KeyCode == bound
	end
	return input.UserInputType == bound
end

-- Clicks and taps on GuiButtons. Returns whether a button took the press.
function Machine:pointer(name: string, down: boolean, position: any, input: any): boolean
	if not (MOUSE[name] or name == "Touch") then
		return false
	end
	local pressed = self.pressedButtons[name]
	if down then
		pressed = Gui.buttonAt(self, position)
		self.pressedButtons[name] = pressed
	else
		self.pressedButtons[name] = nil
	end
	if not pressed then
		return false
	end
	local events = if name == "MouseButton2" then "MouseButton2" else "MouseButton1"
	Instances.fire(pressed, if down then "InputBegan" else "InputEnded", input)
	Instances.fire(pressed, events .. (if down then "Down" else "Up"), input.Position.X, input.Position.Y)
	InputActions.button(self, pressed, down)
	if not down and Gui.buttonAt(self, position) == pressed then
		Instances.fire(pressed, events .. "Click")
		if events == "MouseButton1" then
			Instances.fire(pressed, "Activated", input, 1)
		else
			Instances.fire(pressed, "SecondaryActivated", input)
		end
	end
	return true
end

-- Press or release a key, mouse button, gamepad button or finger. `position` is for clicks and touches.
function Machine:input(name: string, down: boolean, position: any?)
	if self.onInput then
		self.onInput(name, down)
	end
	local input, fields = self:inputObject(name, if down then "Begin" else "End", position)
	-- One finger or button is one InputObject from the moment it goes down until it comes up again.
	local held = self.held[name]
	if held and not down then
		held.fields.UserInputState, held.fields.Position = fields.UserInputState, fields.Position
		input = held.input
	end
	self.held[name] = if down then { input = input, fields = fields } else nil
	self.keys[name] = if down then true else nil
	self.lastInput = input.UserInputType
	local processed = false
	local actions = self.services.ContextActionService
	if actions then
		local list = {}
		for _, b in actions[DATA].bound do
			for _, wanted in b.inputs do
				if bindingMatches(input, wanted) then
					table.insert(list, b)
					break
				end
			end
		end
		table.sort(list, function(a, b)
			if a.priority ~= b.priority then
				return a.priority > b.priority
			end
			return a.order > b.order
		end)
		for _, b in list do
			local result
			self.scheduler:spawn(function()
				result = b.fn(b.name, input.UserInputState, input)
			end)
			if result ~= Enum.ContextActionResult.Pass then
				processed = true
				break
			end
		end
	end
	local onButton = not processed
			and self.player ~= nil
			and Navigation.input(self, name, down, input)
		or self:pointer(name, down, position or self.mousePosition, input)
	if not onButton then
		InputActions.key(self, name, down)
	end
	processed = processed or onButton
	Instances.fire(self:service("UserInputService"), if down then "InputBegan" else "InputEnded", input, processed)
end

function Machine:gamepadState(): { any }
	local stick = self.core.stick
	local input = self:inputObject("Thumbstick1", "Change", Vector2.new(stick.X, -stick.Z))
	return { input }
end

function Machine:mouse(): any
	if self.mouseObject then
		return self.mouseObject
	end
	local events: { [string]: any } = {}
	local machine = self
	local mouse = setmetatable({ [Types.TYPE] = "Instance" }, {
		__index = function(_, key)
			local at = machine.mousePosition
			if key == "X" then
				return at.X
			elseif key == "Y" then
				return at.Y - machine.screen.topInset
			elseif key == "ViewSizeX" then
				return machine.screen.width
			elseif key == "ViewSizeY" then
				return machine.screen.height
			elseif key == "Icon" then
				return ""
			end
			local camera = machine:service("Workspace").CurrentCamera
			local ray = camera:ViewportPointToRay(at.X, at.Y)
			if key == "UnitRay" or key == "Origin" then
				return if key == "Origin" then camera.CFrame else ray
			elseif key == "Hit" or key == "Target" then
				local params = Types.RaycastParams.new()
				params.FilterDescendantsInstances = { machine.player.Character }
				local hit = machine:service("Workspace"):Raycast(ray.Origin, ray.Direction * 1000, params)
				if key == "Target" then
					return hit and hit.Instance
				end
				return roblox.CFrame.new(if hit then hit.Position else ray.Origin + ray.Direction * 1000)
			end
			events[key] = events[key] or Signal.new(machine.scheduler)
			return events[key]
		end,
		__newindex = function() end,
	})
	self.mouseObject = mouse
	return mouse
end

------------------------------------------------------------------------------------------------
-- Touch events
------------------------------------------------------------------------------------------------

-- Reports that two parts are in contact this step. Touched fires once per contact, TouchEnded when it stops.
function Machine:touch(a: any, b: any)
	local key = a[F.id] .. "|" .. b[F.id]
	local entry = self.touching[key]
	if entry then
		entry.frame = self.frameCount
		return
	end
	self.touching[key] = { a = a, b = b, frame = self.frameCount }
	if a.CanTouch ~= false and b.CanTouch ~= false then
		Instances.fire(a, "Touched", b)
		Instances.fire(b, "Touched", a)
	end
end

function Machine:stepTouches()
	-- Parts that listen for touches and are not solid never appear in the collision tests, so look around them.
	for part in self.space.parts do
		local signals = part[F.signals]
		if signals.Touched and #signals.Touched.list > 0 and part.CanTouch ~= false then
			for _, other in self:service("Workspace"):GetPartBoundsInBox(part[PROPS].CFrame, part[PROPS].Size) do
				if
					other ~= part
					and (not other[PROPS].Anchored or not part[PROPS].Anchored)
					and Parts.assembly(other) ~= Parts.assembly(part)
				then
					self:touch(part, other)
				end
			end
		end
	end
	for key, entry in self.touching do
		if entry.frame < self.frameCount then
			self.touching[key] = nil
			if entry.a[ZONE] and entry.b[ZONE] then
				Instances.fire(entry.a, "TouchEnded", entry.b)
				Instances.fire(entry.b, "TouchEnded", entry.a)
			end
		end
	end
end

------------------------------------------------------------------------------------------------
-- Frame
------------------------------------------------------------------------------------------------

-- Tells listeners which sizes and positions the layout has changed. A handler may change the layout again, so this
-- settles over a few passes, as the engine does before it draws.
function Machine:announceLayout()
	for _ = 1, LAYOUT_PASSES do
		if self.laidOutVersion == self.guiVersion then
			return
		end
		self.laidOutVersion = self.guiVersion
		for object, last in table.clone(self.laidOut) do
			for name, old in table.clone(last) do
				local new = object[name]
				if new ~= old then
					last[name] = new
					Instances.fire(object, Instances.changedEvent(name))
				end
			end
		end
		self.scheduler:flush()
	end
end

-- First half of a frame, up to the moment the engine draws it.
function Machine:beginFrame(dt: number)
	self.frameCount += 1
	self.world:receive(self)
	Tweens.step(self, dt)
	if self.kind == "client" then
		if self.player then
			for _, action in self.pendingInput or {} do
				action()
			end
			self.pendingInput = {}
			local controlled, filmed = false, false
			for _, step in table.clone(self.renderSteps) do
				if not controlled and step.priority > 100 then
					controlled = true
					CoreClient.control(self.core)
				end
				if not filmed and step.priority > 200 then
					filmed = true
					CoreClient.camera(self.core)
				end
				self.scheduler:spawn(step.fn, dt)
			end
			if not controlled then
				CoreClient.control(self.core)
			end
			if not filmed then
				CoreClient.camera(self.core)
			end
		end
		local run = self:service("RunService")
		Instances.fire(run, "PreRender", dt)
		Instances.fire(run, "RenderStepped", dt)
	end
	self.scheduler:flush()
	self:announceLayout()
end

-- The rest of the frame: animation, physics, Heartbeat, resumed threads.
function Machine:endFrame(dt: number)
	local run = self:service("RunService")
	Instances.fire(run, "PreAnimation", dt)
	if self.kind == "client" then
		Locomotion.step(self, dt)
	end
	Instances.fire(run, "Stepped", self.clock(), dt)
	Instances.fire(run, "PreSimulation", dt)
	Humanoids.step(self, dt, function(root)
		return self.world:simulates(self, root)
	end)
	self.world:followRemote(self, dt)
	Parts.solve(self, dt)
	self:stepTouches()
	Instances.fire(run, "PostSimulation", dt)
	Instances.fire(run, "Heartbeat", dt)
	self.scheduler:step()
	self.scheduler:flush()
	self.world:sendPhysics(self)
	Parts.settle(self)
	if self.kind == "client" then
		Fx.step(self, dt)
	end
end

return Machine

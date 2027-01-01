--[[
	Stage: the game running, with hands on the keyboard and a camera crew. The viewer's commands and every scene
	script are written against this.

	  local stage = Stage.new({ players = { "Alice", "Bob" }, ping = 0.08 })
	  local alice = stage:player("Alice")
	  alice:stand(Vector3.new(0, 3, 10), stage:model("TrainingDummy"))
	  alice:script("0 One, 0.6 Q+D, 1.0 M1")
	  local shots = alice:strip({ 0, 0.1, 0.2 }, { view = "player" })
	  stage:advance(1.5)
	  stage:sheet("out/rook.png", shots, { columns = 3 })
	  stage:draw()
]]

local roblox = require("@lune/roblox")

local Export = require("./Export")
local Gui = require("./Gui")
local Humanoids = require("./Humanoids")
local Instances = require("./Instances")
local Meshes = require("./Meshes")
local Parts = require("./Parts")
local Renderer = require("./Renderer")
local World = require("./World")

local Vector3, CFrame, Color3 = roblox.Vector3, roblox.CFrame, roblox.Color3
local F = Instances.Fields
local PROPS, INFO = F.props, F.info

local Stage = {}
Stage.__index = Stage
local Player = {}
Player.__index = Player

local TAP_SECONDS = 0.07
local BYSTANDER_STUDS = 30 -- other fighters nearer than this decide which side the side camera stands on
local HEAD_HEIGHT = Vector3.new(0, 1, 0)
local ALIASES = {
	M1 = "MouseButton1",
	M2 = "MouseButton2",
	["1"] = "One",
	["2"] = "Two",
	["3"] = "Three",
	["4"] = "Four",
	["5"] = "Five",
	Shift = "LeftShift",
	Ctrl = "LeftControl",
	Jump = "Space",
}

------------------------------------------------------------------------------------------------
-- Stage
------------------------------------------------------------------------------------------------

--[[
	Changes numbers in the game's config modules as each machine loads them: "Characters.Gotham.Domain.StartRating=320"
	is looked up in the module called Config, "Feel:Dash.Speed=90" in one called Feel. Returns the changes nobody has
	used yet; the list empties as modules load.
]]
local function tune(world: any, list: { string }): { [string]: any }
	local changes, unused = {}, {}
	for _, text in list do
		local path, value = string.match(text, "^%s*([^=]-)%s*=%s*(.-)%s*$")
		if not path then
			error(`--set {text}: expected Path.To.Number=value`, 0)
		end
		local module, rest = string.match(path, "^([^:]+):(.+)$")
		local change = {
			text = text,
			module = module or "Config",
			keys = string.split(rest or path, "."),
			value = if value == "true" then true elseif value == "false" then false else tonumber(value) or value,
		}
		table.insert(changes, change)
		unused[change] = change
	end
	world.onModule = function(name, loaded)
		for _, change in changes do
			if change.module ~= name then
				continue
			end
			unused[change] = nil
			local at = loaded
			for i = 1, #change.keys do
				local key = tonumber(change.keys[i]) or change.keys[i]
				if type(at) ~= "table" or at[key] == nil then
					error(`--set {change.text}: there is no {table.concat(change.keys, ".", 1, i)} in {name}`, 0)
				end
				if i == #change.keys then
					at[key] = change.value
				else
					at = at[key]
				end
			end
		end
	end
	return unused
end

--[[
	options: project (repo folder), players (names, or join settings { name, ping, fps, screen }), ping (seconds, both
	ways together), jitter, loss, screen, studio (true gives the players the game's developer tools), echo (print game output),
	streaming (seconds that a new model comes after the messages sent with it), warmup (seconds to run before anything else), set (config values to change before the game reads them; see tune),
	meshes (characters whose outfit from Blender counts as uploaded), joints, signals (see World.new), dataStores (another stage's world.dataStores: the same saved data, seen by a
	second server), privateOwner (user id: this is their private server), title (true: newcomers start at the title screen, as
	in the game; otherwise they are past it, because it covers the picture and takes the first press), idle (names of systems
	that load but never start, for tests that need only a part of the game and many hours of it)
]]
function Stage.new(options: { [string]: any }?): any
	local o = options or {}
	Renderer.prepare()
	local world = World.new({
		ping = o.ping or 0.05,
		jitter = o.jitter,
		loss = o.loss,
		studio = o.studio == true,
		echo = o.echo,
		serverFps = o.serverFps,
		clientFps = o.clientFps,
		joints = o.joints,
		signals = o.signals,
		streaming = o.streaming,
		dataStores = o.dataStores,
		privateOwner = o.privateOwner,
		meshes = o.meshes,
	})
	world:loadProject(o.project or ".")
	local set = table.clone(o.set or {})
	if not o.title then
		table.insert(set, "Game.Join.TitleSeconds=0")
		table.insert(set, "Game.Introduction.IsOn=false")
	end
	for id, character in o.meshes or {} do
		Meshes.read(character)
		table.insert(set, `Meshes.{character}={id}`)
	end
	local unused = tune(world, set)
	if o.idle then
		local tuned = world.onModule
		world.onModule = function(name, loaded)
			tuned(name, loaded)
			if table.find(o.idle, name) then
				loaded.init, loaded.start = nil, nil
			end
		end
	end
	world:start()
	local self = setmetatable({
		world = world,
		server = world.server,
		players = {},
		renderer = Renderer.new(),
		assets = o.assets,
		tracks = {},
	}, Stage)
	for _, settings in o.players or { "Alice" } do
		if type(settings) == "string" then
			settings = { name = settings }
		end
		settings.screen = settings.screen or o.screen
		self:join(settings)
	end
	world.onStep = function(machine)
		if self.tracer then
			self.tracer(machine)
		end
	end
	world:advance(o.warmup or 1.2)
	for _, change in unused do
		error(`--set {change.text}: the game never loaded a module called {change.module}`, 0)
	end
	return self
end

-- Lets somebody in: join settings as in World:join. Advance the stage before using them.
function Stage:join(settings: { [string]: any }): any
	local client = self.world:join(settings)
	local player =
		setmetatable({ stage = self, client = client, name = settings.name, plans = {}, captures = {} }, Player)
	client.onFrame = function()
		player:frame()
	end
	table.insert(self.players, player)
	return player
end

-- The player's connection ends, as when somebody closes the game.
function Stage:leave(player: any)
	table.remove(self.players, table.find(self.players, player) :: number)
	self.world:leave(player.client)
end

function Stage:player(name: string?): any
	for _, p in self.players do
		if name == nil or p.name == name then
			return p
		end
	end
	error(`no player called {name}`)
end

function Stage:advance(seconds: number)
	self.world:advance(seconds)
end

function Stage:now(): number
	return self.world.time
end

-- A model in the server's Workspace, by name.
function Stage:model(name: string): any
	return self.server:service("Workspace"):FindFirstChild(name, true)
end

local function rootOf(model: any): any
	return model:FindFirstChild("HumanoidRootPart")
		or model.PrimaryPart
		or model:FindFirstChildWhichIsA("BasePart", true)
end

-- Finds a ModuleScript by name on a machine ("server" or a player) and requires the copy the game itself uses.
function Stage:module(where: any, name: string): any
	local machine = if where == "server" then self.server else where.client
	local places = if where == "server"
		then { "ServerScriptService", "ReplicatedStorage" }
		else { "Players", "ReplicatedStorage" }
	for _, place in places do
		local found
		Instances.eachDescendant(machine:service(place), function(d)
			if
				not found
				and d[INFO].name == "ModuleScript"
				and (d.Name == name or string.sub(Instances.fullName(d), -#name - 1) == "." .. name)
			then
				found = d
			end
		end)
		if found then
			local value
			machine.scheduler:spawn(function()
				value = machine:require(found, found)
			end)
			return value
		end
	end
	return nil
end

-- Names of everything directly inside a place on the server, such as "ReplicatedStorage.Shared.Characters".
function Stage:children(path: string): { string }
	local node = self.server.game
	for piece in string.gmatch(path, "[^%.]+") do
		node = node and node:FindFirstChild(piece)
	end
	local names = {}
	for _, child in if node then node:GetChildren() else {} do
		table.insert(names, child.Name)
	end
	return names
end

-- Moves something the server controls, such as a dummy.
function Stage:put(model: any, position: any, toward: any?)
	local root = rootOf(model)
	local flat = if toward
		then Vector3.new(toward.X, position.Y, toward.Z)
		else position + root[PROPS].CFrame.LookVector
	Parts.move(root, CFrame.lookAt(position, flat))
	Parts.assembly(root).velocity = Vector3.zero
end

-- Records state every step until `stage.tracer` is cleared. See Trace.luau.
function Stage:sheet(path: string, cells: { any }, options: any)
	if #cells > 0 then
		self.renderer:sheet(path, cells, options or {})
	end
end

function Stage:still(path: string, cell: any)
	self.renderer:still(path, cell.frame)
end

-- Renders everything collected and reports what the picture is missing.
function Stage:draw()
	self.renderer:draw(self.assets)
end

function Stage:report()
	local missing = {}
	for id in self.renderer.missing do
		table.insert(missing, id)
	end
	table.sort(missing)
	if #missing > 0 then
		print("pictures not on this machine (drawn as nothing): " .. table.concat(missing, ", "))
	end
	if #self.world.unmodelledList > 0 then
		print("used but not modelled: " .. table.concat(self.world.unmodelledList, "; "))
	end
	local machines = { self.server }
	for _, p in self.players do
		table.insert(machines, p.client)
	end
	for _, m in machines do
		if m.errors > 0 then
			print(`{m.name}: {m.errors} script error(s), see above`)
		end
	end
end

------------------------------------------------------------------------------------------------
-- Player
------------------------------------------------------------------------------------------------

function Player:character(): any
	return self.client.player and self.client.player.Character
end

function Player:root(): any
	local c = self:character()
	return c and c:FindFirstChild("HumanoidRootPart")
		or error(`{self.name} has no character: the game has not spawned one`, 0)
end

-- The same character on the server.
function Player:serverRoot(): any
	local c = self.client.serverPlayer.Character
	return c and c:FindFirstChild("HumanoidRootPart")
end

-- Runs something at the start of the client's next frame, when input arrives.
function Player:onNextFrame(fn: () -> ())
	self.client.pendingInput = self.client.pendingInput or {}
	table.insert(self.client.pendingInput, fn)
end

local function keyName(key: string): string
	return ALIASES[key] or key
end

function Player:hold(key: string)
	self:onNextFrame(function()
		self.client:input(keyName(key), true)
	end)
end

function Player:release(key: string)
	self:onNextFrame(function()
		self.client:input(keyName(key), false)
	end)
end

function Player:at(seconds: number, fn: () -> ())
	table.insert(self.plans, { at = self.stage.world.time + seconds, fn = fn })
end

function Player:press(key: string, seconds: number?)
	self:hold(key)
	self:at((seconds or TAP_SECONDS) + 0.001, function()
		self.client:input(keyName(key), false)
	end)
end

-- Fires one of the game's RemoteEvents from this client.
function Player:fire(remoteName: string, ...: any)
	local remote = self.client:service("ReplicatedStorage"):FindFirstChild(remoteName, true)
	if not remote then
		error(`no RemoteEvent called {remoteName}`)
	end
	remote:FireServer(...)
end

-- The visible GuiButton of that name.
function Player:button(name: string): any
	local button
	Instances.eachDescendant(self.client.player.PlayerGui, function(d)
		if d.Name == name and d:IsA("GuiButton") and d.AbsoluteSize.X > 0 then
			button = button or d
		end
	end)
	return button or error(`{self.name} sees no button called {name}`, 0)
end

-- Presses the button of that name where it is on the screen.
function Player:tap(name: string)
	local client = self.client
	local button = self:button(name)
	local center = Gui.centerOf(button)
	local taken = Gui.buttonAt(client, center)
	if taken ~= button then
		error(`the button {name} is hidden or covered{if taken then " by " .. taken.Name else ""}`, 0)
	end
	local pointer = if client.screen.touch then "Touch" else "MouseButton1"
	client:input(pointer, true, center)
	self:at(TAP_SECONDS, function()
		client:input(pointer, false, center)
	end)
end

-- Shift lock: the game's own (client/Control/ShiftLock) if it has one, otherwise Roblox's.
function Player:lock(on: boolean)
	local own = self.stage:module(self, "Control.ShiftLock")
	if type(own) == "table" and type(own.set) == "function" then
		self.client.scheduler:spawn(own.set, on)
	else
		self.client.core.shiftLock = on
	end
end

local MOVEMENT = { W = true, A = true, S = true, D = true }

--[[
	A list of timed actions, separated by commas: "<seconds> <action>".
	  One, Q, Space, M1 ...    tap a key;  Q+D  is Q with D already down (movement keys always go first)
	  F:0.5                    hold a key for so many seconds
	  !Dummy:FillEval          fire a RemoteEvent (arguments after more colons; true/false/numbers are converted)
	  tap:Leave                press an on-screen button by its name, with a finger or the mouse as the device has
	  look:90  tilt:-20  zoom:8  camera, in degrees and studs;  lock:on  shift lock
]]
function Player:script(text: string, offset: number?)
	for piece in string.gmatch(text, "[^,\n]+") do
		local when, action = string.match(piece, "^%s*([%d%.]+)%s+(.-)%s*$")
		if not when then
			if string.match(piece, "%S") then
				error(`cannot read "{piece}": expected "<seconds> <action>"`)
			end
			continue
		end
		self:at(tonumber(when) :: number + (offset or 0), function()
			self:act(action)
		end)
	end
end

function Player:act(action: string)
	local core = self.client.core
	local head, rest = string.match(action, "^([^:]+):(.+)$")
	if string.sub(action, 1, 1) == "!" then
		local parts = string.split(string.sub(action, 2), ":")
		local args = {}
		for i = 2, #parts do
			local p = parts[i]
			args[i - 1] = if p == "true" then true elseif p == "false" then false else tonumber(p) or p
		end
		self:fire(parts[1], table.unpack(args))
	elseif head == "tap" then
		self:tap(rest)
	elseif head == "look" then
		core.yaw = math.rad(tonumber(rest) :: number)
	elseif head == "tilt" then
		core.pitch = math.rad(tonumber(rest) :: number)
	elseif head == "zoom" then
		core.zoom = tonumber(rest) :: number
	elseif head == "lock" then
		self:lock(rest == "on")
	else
		local keys = string.split(head or action, "+")
		local seconds = tonumber(rest) or TAP_SECONDS
		table.sort(keys, function(a, b)
			return MOVEMENT[a] == true and not MOVEMENT[b]
		end)
		for _, key in keys do
			self.client:input(keyName(key), true)
		end
		self:at(seconds, function()
			for i = #keys, 1, -1 do
				self.client:input(keyName(keys[i]), false)
			end
		end)
	end
end

local function positionOf(target: any): any
	if typeof(target) == "Vector3" then
		return target
	end
	return rootOf(target)[PROPS].CFrame.Position
end

-- Puts the character somewhere, standing still, optionally facing a model or point, with the camera behind it.
function Player:stand(position: any, facing: any?)
	local root = self:root()
	local toward = if facing then positionOf(facing) else position + root[PROPS].CFrame.LookVector
	local cf = CFrame.lookAt(position, Vector3.new(toward.X, position.Y, toward.Z))
	Parts.move(root, cf)
	Parts.assembly(root).velocity = Vector3.zero
	-- The server is told directly, so nothing has to settle over the network.
	local copy = self:serverRoot()
	Parts.move(copy, cf)
	Parts.assembly(copy).velocity = Vector3.zero
	self.stage.server.remote[copy] = nil
	self:aim(toward)
end

-- Turns the camera towards a model or point.
function Player:aim(target: any)
	local d = positionOf(target) - self:root()[PROPS].CFrame.Position
	self.client.core.yaw = math.atan2(-d.X, -d.Z)
end

-- Keeps the camera on a target, as a player would (nil stops it).
function Player:follow(target: any?)
	self.target = target
end

-- Ways of looking at the action other than through the player's own camera.
-- hand is 1 for a camera on the character's right, -1 on the left.
local VIEWS: { [string]: (any, any, number) -> (any, number) } = {
	side = function(root, other, hand)
		local a = root.CFrame
		local gap = if other then (other - a.Position).Magnitude else 0
		local middle = if other and gap < 40 then (a.Position + other) / 2 else a.Position
		local away = math.max(9, gap * 0.75 + 6)
		return CFrame.lookAt(
			middle + a.RightVector * away * hand + Vector3.new(0, 1.5, 0),
			middle + Vector3.new(0, 0.3, 0)
		),
			50
	end,
	front = function(root)
		local a = root.CFrame
		return CFrame.lookAt(a.Position + a.LookVector * 9 + a.RightVector * 3 + Vector3.new(0, 2, 0), a.Position), 50
	end,
	back = function(root)
		local a = root.CFrame
		return CFrame.lookAt(
			a.Position - a.LookVector * 10 + a.RightVector * 4 + Vector3.new(0, 3.5, 0),
			a.Position + a.LookVector * 4
		),
			60
	end,
	top = function(root)
		local a = root.CFrame
		return CFrame.lookAt(a.Position + Vector3.new(0, 26, 0) - a.LookVector * 8, a.Position + a.LookVector * 6), 60
	end,
	close = function(root)
		local a = root.CFrame
		return CFrame.lookAt(
			a.Position + a.LookVector * 5.5 + a.RightVector * 2.5 + Vector3.new(0, 1.8, 0),
			a.Position + HEAD_HEIGHT
		),
			45
	end,
}
Stage.VIEWS = VIEWS

--[[
	Pictures of this client's screen at the given times from now. Returns a list that fills in as the game runs:
	pass it to stage:sheet after advancing past the last time. Options (all optional):
	  view     "player" (their own camera), "side", "front", "back", "top", "close"; those follow the character
	  target   a model that "side" keeps in the picture as well
	  boxes    function(add) called for every picture; add(cframe, size, color3, options) draws a wire box
	  and everything Export.frame takes (gui, core, samples, width, height)
]]
function Player:strip(times: { number }, options: any?): { any }
	local o = options or {}
	local cells, start = {}, {}
	for i, t in times do
		table.insert(
			self.captures,
			{ at = self.stage.world.time + t, t = t, options = o, cells = cells, start = start, index = i }
		)
	end
	return cells
end

-- One picture of what is on the screen at the next frame.
function Player:shot(options: any?): any
	local cells = self:strip({ 0 }, options)
	self.stage:advance(2.1 / self.client.fps)
	return cells[1]
end

-- The side with fewer bystanders in front of the lens: 1 is the character's right.
function Player:clearSide(target: any?): number
	local frame = self:root().CFrame
	local score = 0
	for _, item in self.client:service("Workspace"):GetDescendants() do
		if
			item[INFO].name == "Humanoid"
			and item.Parent ~= self:character()
			and item.Parent.Name ~= (target and target.Name)
		then
			local root = item.Parent:FindFirstChild("HumanoidRootPart")
			local offset = if root then frame:PointToObjectSpace(root.Position) else Vector3.zero
			if offset.Magnitude < BYSTANDER_STUDS and math.abs(offset.X) > 1 then
				score += math.sign(offset.X)
			end
		end
	end
	return if score > 0 then -1 else 1
end

function Player:capture(c: any)
	local o = table.clone(c.options)
	local view = o.view and VIEWS[o.view]
	if o.view and o.view ~= "player" and not view then
		error(`unknown view "{o.view}"`)
	end
	if view then
		local other
		if o.target then
			local copy = self.client.byId[rootOf(o.target)[F.id]]
			other = copy and copy[PROPS].CFrame.Position
		end
		-- The first picture fixes the direction, so that the strip does not spin with the character.
		local root = self:root()
		if not o.follow and c.start.frame then
			root =
				{ CFrame = c.start.frame.Rotation + (if o.fixed then c.start.frame.Position else root.CFrame.Position) }
		else
			c.start.frame = root.CFrame
		end
		c.start.hand = c.start.hand or self:clearSide(o.target)
		local cf, fov = view(root, other, c.start.hand)
		o.camera = { cf = cf, fov = fov }
		o.gui = if o.gui == nil then "world" else o.gui
	end
	local frame = Export.frame(self.stage.renderer, self.client, o)
	if o.boxes then
		o.boxes(function(cf, size, color, boxOptions)
			Export.wireBox(frame, cf, size, color, boxOptions)
		end)
	end
	c.cells[c.index] =
		{ frame = frame, label = (if o.label then o.label .. "  " else "") .. string.format("%.3f s", c.t), t = c.t }
end

-- Called when the client's screen is drawn.
function Player:frame()
	local now = self.stage.world.time
	if self.target and self:character() and self:character():FindFirstChild("HumanoidRootPart") then
		local copy = self.client.byId[rootOf(self.target)[F.id]]
		if copy then
			self:aim(copy[PROPS].CFrame.Position)
		end
	end
	if #self.captures > 0 then
		local rest = {}
		for _, c in self.captures do
			if c.at <= now + 1e-6 then
				self:capture(c)
			else
				table.insert(rest, c)
			end
		end
		self.captures = rest
	end
	if #self.plans > 0 then
		local due, rest = {}, {}
		for _, p in self.plans do
			table.insert(if p.at <= now + 1e-6 then due else rest, p)
		end
		self.plans = rest
		for _, p in due do
			-- Input is handled at the start of the next frame, as the engine does.
			self:onNextFrame(p.fn)
		end
	end
end

function Player:humanoid(): any
	local c = self:character()
	return c and c:FindFirstChildOfClass("Humanoid")
end

function Player:state(): string
	local h = self:humanoid()
	return if h then h[F.data].state.Name else "None"
end

Stage.HITBOX = Color3.fromRGB(255, 60, 60)
Stage.HURTBOX = Color3.fromRGB(70, 170, 255)
Stage.Humanoids = Humanoids

return Stage

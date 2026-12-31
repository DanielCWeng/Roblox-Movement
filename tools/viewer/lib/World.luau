--[[
	World: the server and its clients on one virtual clock, joined by a simulated network.

	Replication follows the engine: the server's instances, properties, attributes and tags are copied to every
	client after half the ping; clients never replicate back, except the physics of what they own (their character);
	remotes share the same ordered queue as property changes. Physics is sent 20 times a second and played back
	smoothly on the receiving clients.
]]

local fs = require("@lune/fs")
local process = require("@lune/process")
local roblox = require("@lune/roblox")

local ClassDb = require("./ClassDb")
local Fonts = require("./Fonts")
local Humanoids = require("./Humanoids")
local Instances = require("./Instances")
local Machine = require("./Machine")
local Parts = require("./Parts")
local Rig = require("./Rig")
local Types = require("./Types")

local HERE = debug.info(1, "s"):match('([^"%[%]]*)/[^/]*$') or "tools/viewer/lib"

local World = {}
World.__index = World

local F = Instances.Fields
local PROPS, CHILDREN, PARENT, MACHINE, ZONE, ID, INFO, DATA, ATTRIBUTES, TAGS =
	F.props, F.children, F.parent, F.machine, F.zone, F.id, F.info, F.data, F.attributes, F.tags
local CFrame, Vector3 = roblox.CFrame, roblox.Vector3

local REPLICATED = {
	Workspace = true,
	Players = true,
	Lighting = true,
	ReplicatedFirst = true,
	ReplicatedStorage = true,
	StarterGui = true,
	StarterPack = true,
	StarterPlayer = true,
	SoundService = true,
	Teams = true,
	TextChatService = true,
	Chat = true,
}
-- Properties that exist per machine.
local LOCAL_ONLY =
	{ Transform = true, CurrentCamera = true, LocalTransparencyModifier = true, Source = true, Archivable = true }
local PHYSICS_SECONDS = 1 / 20
local STREAM_SECONDS = 0.05 -- how much later than a message a new model gets there, see replicateParent
local EPOCH = 1700000000

-- options: ping (seconds, round trip), jitter (seconds), loss (0.05 = five packets in a hundred), serverFps, clientFps, studio, echo, project,
--   joints = "motor6d" (avatars as before the Avatar Joint Upgrade), signals = "deferred" or "immediate",
--   streaming (seconds; default STREAM_SECONDS where the place has StreamingEnabled, else 0)
function World.new(options: { [string]: any }?): any
	local self = setmetatable({}, World)
	self.options = options or {}
	self.time = 0
	self.epoch = EPOCH
	self.clients = {}
	self.streaming = {} -- new models that haven't been sent yet
	self.bytecode = {}
	self.collisionGroups = { Default = {} }
	self.dataStores = self.options.dataStores or {}
	self.keyframes, self.keyframeCount = {}, 0
	self.warned = {}
	self.unmodelledList = {}
	self.jitterRandom, self.lossRandom = Types.Random.new(99), Types.Random.new(7)
	self.server = Machine.new(self, "server", "server")
	self.schedule = {}
	return self
end

-- Notes (once) that game code used something the viewer does not model.
function World:unmodelled(what: string)
	if not self.warned[what] then
		self.warned[what] = true
		table.insert(self.unmodelledList, what)
	end
end

------------------------------------------------------------------------------------------------
-- Loading the place
------------------------------------------------------------------------------------------------

local SKIP = {
	Parent = true,
	ClassName = true,
	UniqueId = true,
	HistoryId = true,
	SourceAssetId = true,
	Capabilities = true,
	Tags = true,
	Attributes = true,
}

-- Copies an instance from a place or model file into a machine.
function World.import(machine: any, source: any, target: any?): any
	local map, pending = {}, {}
	local function copy(from: any, into: any?): any
		local class = from.ClassName
		local to = into or Instances.create(machine, if ClassDb.get(class) then class else "Folder")
		map[from] = to
		for key, member in to[INFO].members do
			if member.kind == "property" and not SKIP[key] and not (member.readOnly and not member.set) then
				local ok, value = pcall(function()
					return from[key]
				end)
				if ok and value ~= nil and value ~= to[INFO].defaults[key] then
					if typeof(value) == "Instance" then
						table.insert(pending, { to, key, value })
					elseif member.set == nil or key == "CFrame" then
						to[PROPS][key] = value
					end
				end
			end
		end
		to[PROPS].Name = from.Name
		for name, value in from:GetAttributes() do
			to[ATTRIBUTES][name] = value
		end
		for _, tag in from:GetTags() do
			Instances.setTag(to, tag, true)
		end
		for _, child in from:GetChildren() do
			local c = copy(child)
			Instances.setParent(c, to)
		end
		return to
	end
	local made = copy(source, target)
	for _, p in pending do
		p[1][PROPS][p[2]] = map[p[3]]
	end
	return made
end

-- Builds the Rojo project and loads it into the server.
function World:loadProject(root: string)
	local out = HERE .. "/../.build" -- never in `root`, which may be somebody else's checkout
	if not fs.isDir(out) then
		fs.writeDir(out)
	end
	local file = `{out}/place-{math.floor(os.clock() * 1e6) % 1000000}.rbxl`
	local result = process.exec("rojo", { "build", root .. "/default.project.json", "--output", file })
	if not result.ok then
		error("rojo build failed:\n" .. result.stderr)
	end
	local place = roblox.deserializePlace(fs.readFile(file))
	fs.removeFile(file)
	for _, service in place:GetChildren() do
		local target = self.server:service(service.ClassName, true)
		if target then
			World.import(self.server, service, target)
		end
	end
	pcall(function()
		self.placeDefers = place:GetService("Workspace").SignalBehavior.Name == "Deferred"
	end)
	self.server.scheduler.deferSignals = self:defersSignals()
	local starter = self.server:service("StarterPlayer")
	for _, name in { "StarterPlayerScripts", "StarterCharacterScripts" } do
		if not starter:FindFirstChild(name) then
			local folder = Instances.create(self.server, name)
			folder.Parent = starter
		end
	end
end

-- Default still means immediate, as in the engine.
function World:defersSignals(): boolean
	local wanted = self.options.signals
	return if wanted then wanted == "deferred" else self.placeDefers == true
end

-- Starts the server's scripts.
function World:start()
	Fonts.load()
	self.started = true
	local server = self.server
	server.inbox = {}
	server.byId = {}
	server.remote = {}
	for _, service in server.game[CHILDREN] do
		server.byId[service[ID]] = service
		Instances.eachDescendant(service, function(d)
			server.byId[d[ID]] = d
		end)
	end
	server.onProperty = function(item, key, value, _quiet)
		if not LOCAL_ONLY[key] and REPLICATED[item[ZONE][INFO].name] then
			self:broadcastChange(item, key, value)
		end
	end
	server.onAttribute = function(item, name, value)
		if REPLICATED[item[ZONE][INFO].name] then
			for _, client in self.clients do
				self:queue(client, function()
					local copy = client.byId[item[ID]]
					if copy then
						copy:SetAttribute(name, value)
					end
				end)
			end
		end
	end
	server.onTag = function(item, tag, on)
		if REPLICATED[item[ZONE][INFO].name] then
			for _, client in self.clients do
				self:queue(client, function()
					local copy = client.byId[item[ID]]
					if copy then
						Instances.setTag(copy, tag, on)
					end
				end)
			end
		end
	end
	server.onParent = function(item, parent, before)
		self:replicateParent(item, parent, before)
	end
	server:startScripts()
end

------------------------------------------------------------------------------------------------
-- Network
------------------------------------------------------------------------------------------------

local function halfPing(self: any, client: any): number
	local jitter = self.options.jitter or 0
	return client.ping / 2 + (if jitter > 0 then self.jitterRandom:NextNumber(0, jitter) else 0)
end

-- When something sent now arrives, or nil if it never does. What Roblox guarantees is sent again after a loss and holds
-- back everything behind it; "physics" and "unreliable" are simply gone. Unreliable events also overtake the queue.
local RESEND_SECONDS = 0.05 -- on top of the round trip it takes to notice

local function arrival(self: any, client: any, last: number?, kind: string?): number?
	local loss = self.options.loss or 0
	local at = self.time + halfPing(self, client)
	while loss > 0 and self.lossRandom:NextNumber() < loss do
		if kind then
			return nil
		end
		at += client.ping + RESEND_SECONDS
	end
	return if kind == "unreliable" then at else math.max(at, last or 0)
end

function World:queue(client: any, fn: () -> (), kind: string?)
	local at = arrival(self, client, client.lastIn, kind)
	if at then
		if kind ~= "unreliable" then
			client.lastIn = at
		end
		table.insert(client.inbox, { at = at, fn = fn })
	end
end

function World:queueServer(client: any, fn: () -> (), kind: string?)
	local at = arrival(self, client, client.lastOut, kind)
	if at then
		if kind ~= "unreliable" then
			client.lastOut = at
		end
		table.insert(self.server.inbox, { at = at, fn = fn })
	end
end

function World:receive(machine: any)
	local inbox = machine.inbox
	if not inbox then
		machine.inbox = {}
		return
	end
	local keep = {}
	local due = {}
	for i, m in inbox do
		m.order = i
		table.insert(if m.at <= self.time + 1e-9 then due else keep, m)
	end
	machine.inbox = keep
	-- table.sort is not stable: things sent together must still arrive in the order they were sent.
	table.sort(due, function(a, b)
		return if a.at == b.at then a.order < b.order else a.at < b.at
	end)
	for _, m in due do
		m.fn()
	end
end

-- Copies remote arguments the way the engine serialises them. Instances become lookups by id.
local function pack(value: any, world: any, depth: number): any
	local kind = Types.typeof(value)
	if kind == "Instance" then
		return { "\1ref", value[ID] }
	elseif kind == "function" or kind == "thread" then
		return nil
	elseif kind == "table" then
		if depth > 30 then
			error("tables cannot be cyclic", 0)
		end
		local array, dictionary = 0, false
		for k in value do
			if type(k) == "number" then
				array += 1
			else
				dictionary = true
			end
		end
		if array > 0 and dictionary then
			world:unmodelled(
				"a remote was sent a table with both array and named entries: the engine drops the named ones"
			)
		end
		local out = {}
		for k, v in value do
			if not (array > 0 and dictionary) or type(k) == "number" then
				-- Mixed tables lose their named keys; other keys arrive as strings.
				local key = if type(k) == "number" or type(k) == "string" then k else tostring(k)
				out[key] = pack(v, world, depth + 1)
			end
		end
		return { "\1table", out }
	end
	return value
end

local function unpackValue(value: any, machine: any): any
	if type(value) == "table" and value[1] == "\1ref" then
		return machine.byId[value[2]]
	elseif type(value) == "table" and value[1] == "\1table" then
		local out = {}
		for k, v in value[2] do
			out[k] = unpackValue(v, machine)
		end
		return out
	end
	return value
end

local function packAll(world: any, ...: any): any
	local args = table.pack(...)
	for i = 1, args.n do
		args[i] = pack(args[i], world, 0)
	end
	return args
end

local function unpackAll(args: any, machine: any): ...any
	local out = {}
	for i = 1, args.n do
		out[i] = unpackValue(args[i], machine)
	end
	return table.unpack(out, 1, args.n)
end

local function noteTraffic(self: any, direction: string, remote: any)
	self.traffic = self.traffic or {}
	local key = direction .. " " .. remote.Name
	self.traffic[key] = (self.traffic[key] or 0) + 1
end

function World:toServer(remote: any, reliable: boolean, ...: any)
	local client = remote[MACHINE]
	if client.kind ~= "client" then
		error("FireServer can only be called from the client", 3)
	end
	noteTraffic(self, "client>server", remote)
	local args = packAll(self, ...)
	self:queueServer(client, function()
		local target = self.server.byId[remote[ID]]
		if target then
			Instances.fire(target, "OnServerEvent", client.serverPlayer, unpackAll(args, self.server))
		end
	end, if reliable then nil else "unreliable")
end

function World:toClient(remote: any, player: any, reliable: boolean, ...: any)
	if remote[MACHINE].kind ~= "server" then
		error("FireClient can only be called from the server", 3)
	end
	noteTraffic(self, "server>client", remote)
	local args = packAll(self, ...)
	for _, client in self.clients do
		if client.serverPlayer == player then
			self:queue(client, function()
				local target = client.byId[remote[ID]]
				if target then
					local signal = Instances.signal(target, "OnClientEvent")
					if #signal.list == 0 then
						-- Events that arrive before anyone listens are kept, as in the engine.
						target[DATA] = target[DATA] or {}
						target[DATA].backlog = target[DATA].backlog or {}
						table.insert(target[DATA].backlog, args)
					else
						signal:fire(unpackAll(args, client))
					end
				end
			end, if reliable then nil else "unreliable")
		end
	end
end

-- Delivers events that were kept because nobody was listening yet.
function World:flushBacklog(client: any)
	for _, item in client.byId do
		local data = item[INFO].name == "RemoteEvent" and item[DATA]
		if data and data.backlog and #Instances.signal(item, "OnClientEvent").list > 0 then
			local backlog = data.backlog
			data.backlog = nil
			for _, args in backlog do
				Instances.fire(item, "OnClientEvent", unpackAll(args, client))
			end
		end
	end
end

function World:invokeServer(remote: any, ...: any): ...any
	local client = remote[MACHINE]
	local args = packAll(self, ...)
	local thread = coroutine.running()
	self:queueServer(client, function()
		local target = self.server.byId[remote[ID]]
		self.server.scheduler:spawn(function()
			local fn = target[PROPS].OnServerInvoke
			local results = packAll(self, fn(client.serverPlayer, unpackAll(args, self.server)))
			self:queue(client, function()
				client.scheduler:resume(thread, unpackAll(results, client))
			end)
		end)
	end)
	return coroutine.yield()
end

function World:invokeClient(remote: any, player: any, ...: any): ...any
	local args = packAll(self, ...)
	local thread = coroutine.running()
	for _, client in self.clients do
		if client.serverPlayer == player then
			self:queue(client, function()
				client.scheduler:spawn(function()
					local fn = client.byId[remote[ID]][PROPS].OnClientInvoke
					local results = packAll(self, fn(unpackAll(args, client)))
					self:queueServer(client, function()
						self.server.scheduler:resume(thread, unpackAll(results, self.server))
					end)
				end)
			end)
		end
	end
	return coroutine.yield()
end

function World:pingOf(player: any): number
	for _, client in self.clients do
		if client.serverPlayer == player or client.player == player then
			return client.ping
		end
	end
	return 0
end

------------------------------------------------------------------------------------------------
-- Replication of the tree
------------------------------------------------------------------------------------------------

-- Everything needed to rebuild a subtree on another machine, taken now.
local function snapshot(item: any): any
	local props = table.clone(item[PROPS])
	for key in LOCAL_ONLY do
		if key ~= "Source" then
			props[key] = nil
		end
	end
	local children = {}
	for _, c in item[CHILDREN] do
		table.insert(children, snapshot(c))
	end
	return {
		id = item[ID],
		class = item[INFO].name,
		props = props,
		attributes = table.clone(item[ATTRIBUTES]),
		tags = if item[TAGS] then table.clone(item[TAGS]) else nil,
		children = children,
		state = if item[INFO].name == "Humanoid" then item[DATA].state else nil,
	}
end

local function assign(client: any, copy: any, key: string, value: any)
	if Instances.isInstance(value) then
		local id = value[ID]
		local target = client.byId[id]
		if target then
			if copy[ZONE] then
				(copy :: any)[key] = target
			else
				copy[PROPS][key] = target
			end
		else
			-- Not here yet: fill it in when it arrives.
			client.waiting[id] = client.waiting[id] or {}
			table.insert(client.waiting[id], { copy, key })
		end
	else
		copy[PROPS][key] = value
	end
end

local function rebuildTree(client: any, snap: any, parent: any)
	local made = {}
	local function build(s: any): any
		local copy = Instances.create(client, s.class)
		copy[ID] = s.id
		client.byId[s.id] = copy
		copy[ATTRIBUTES] = s.attributes
		copy[TAGS] = s.tags
		if s.state then
			copy[DATA].state = s.state
		end
		table.insert(made, { copy, s })
		for _, c in s.children do
			local child = build(c)
			child[PARENT] = copy
			table.insert(copy[CHILDREN], child)
		end
		return copy
	end
	local root = build(snap)
	for _, m in made do
		for key, value in m[2].props do
			assign(client, m[1], key, value)
		end
	end
	Instances.setParent(root, parent)
	for _, m in made do
		local waiting = client.waiting[m[2].id]
		if waiting then
			client.waiting[m[2].id] = nil
			for _, w in waiting do
				(w[1] :: any)[w[2]] = m[1]
			end
		end
	end
	if snap.class == "Player" then
		Instances.fire(parent, "PlayerAdded", root)
	end
	return root
end

local function visibleTo(client: any, item: any): boolean
	-- PlayerGui, Backpack and PlayerScripts belong to one player only.
	local node = item
	while node do
		local class = node[INFO].name
		if class == "PlayerGui" or class == "PlayerScripts" or class == "Backpack" then
			return node[PARENT] == client.serverPlayer
		end
		node = node[PARENT]
	end
	return true
end

function World:broadcastChange(item: any, key: string, value: any)
	for _, client in self.clients do
		if visibleTo(client, item) then
			self:queue(client, function()
				local copy = client.byId[item[ID]]
				if copy then
					if key == "CFrame" and Instances.isA(copy, "BasePart") then
						Parts.move(copy, value)
						client.remote[copy] = nil
						Instances.fire(copy, "\1prop:CFrame")
						Instances.fire(copy, "\1prop:Position")
					elseif Instances.isInstance(value) then
						assign(client, copy, key, value)
					elseif value == nil then
						Instances.store(copy, key, nil)
					elseif
						copy[INFO].members[key]
						and copy[INFO].members[key].set
						and key ~= "Health"
						and key ~= "Playing"
					then
						Instances.store(copy, key, value)
					else
						(copy :: any)[key] = value
					end
				end
			end)
		end
	end
end

local function sendNew(self: any, client: any, item: any)
	local parent = item[PARENT]
	if not (item[ZONE] and parent) then
		return -- gone again before it was sent
	end
	local snap = snapshot(item)
	self:queue(client, function()
		local target = client.byId[parent[ID]]
		if target and not client.byId[item[ID]] then
			rebuildTree(client, snap, target)
		end
	end)
end

-- With StreamingEnabled a model in Workspace doesn't travel with the messages sent beside it: streaming sends it when its turn
-- comes. So a client hears about a new body before it has it.
local function streamSeconds(self: any, item: any): number
	local place = item[ZONE]
	if item[INFO].name ~= "Model" or place[INFO].name ~= "Workspace" then
		return 0
	end
	return self.options.streaming or (if place.StreamingEnabled then STREAM_SECONDS else 0)
end

function World:streamOut()
	local later = {}
	for _, one in self.streaming do
		if one.at <= self.time + 1e-9 then
			sendNew(self, one.client, one.item)
		else
			table.insert(later, one)
		end
	end
	self.streaming = later
end

function World:replicateParent(item: any, parent: any, before: any)
	Instances.eachDescendant(item, function(d)
		self.server.byId[d[ID]] = d
	end)
	self.server.byId[item[ID]] = item
	local was = before ~= nil and REPLICATED[before[INFO].name]
	local is = item[ZONE] ~= nil and REPLICATED[item[ZONE][INFO].name]
	if not was and not is then
		return
	end
	for _, client in self.clients do
		if is and not was then
			if visibleTo(client, item) then
				local wait = streamSeconds(self, item)
				if wait > 0 then
					table.insert(self.streaming, { at = self.time + wait, client = client, item = item })
				else
					sendNew(self, client, item)
				end
			end
		elseif was and not is then
			self:queue(client, function()
				local copy = client.byId[item[ID]]
				if copy then
					Instances.eachDescendant(copy, function(d)
						client.byId[d[ID]] = nil
					end)
					client.byId[item[ID]] = nil
					copy:Destroy()
				end
			end)
		else
			self:queue(client, function()
				local copy, target = client.byId[item[ID]], client.byId[parent[ID]]
				if copy and target then
					Instances.setParent(copy, target)
				end
			end)
		end
	end
end

function World:mapService(client: any, service: any)
	if client.byId then
		client.byId[service[ID]] = service
	end
end

------------------------------------------------------------------------------------------------
-- Joining and spawning
------------------------------------------------------------------------------------------------

-- Adds a player. settings: name, userId, ping (seconds), fps, screen, scripts (false: a player whose
-- machine runs none of the game's scripts and only sends what a test sends; cheap, for crowds)
function World:join(settings: { [string]: any }): any
	local client = Machine.new(self, "client", settings.name, settings.screen)
	client.scheduler.deferSignals = self:defersSignals()
	client.ping = settings.ping or self.options.ping or 0
	client.fps = settings.fps or self.options.clientFps or 60
	client.inbox, client.byId, client.waiting, client.remote = {}, {}, {}, {}
	self.server.inbox = self.server.inbox or {}

	-- The join snapshot: what the server has right now, delivered at once.
	for _, service in client.game[CHILDREN] do
		client.byId[service[ID]] = service
	end
	for _, service in self.server.game[CHILDREN] do
		local name = service[INFO].name
		if REPLICATED[name] then
			local copy = client:service(name)
			client.byId[service[ID]] = copy
			for key, value in service[PROPS] do
				if not LOCAL_ONLY[key] then
					assign(client, copy, key, value)
				end
			end
			for key, value in service[ATTRIBUTES] do
				copy[ATTRIBUTES][key] = value
			end
			for _, child in service[CHILDREN] do
				if child[INFO].name ~= "Camera" then
					rebuildTree(client, snapshot(child), copy)
				end
			end
		end
	end

	-- The Player object, then the scripts and the character.
	local player = Instances.create(self.server, "Player")
	player[PROPS].Name = settings.name
	player[PROPS].DisplayName = settings.displayName or settings.name
	self.lastUserId = (self.lastUserId or 7_000_000_000) + 1 -- as long as they are nowadays
	player[PROPS].UserId = settings.userId or self.lastUserId
	player[PROPS].AccountAge = 400
	for _, key in { "CameraMaxZoomDistance", "CameraMinZoomDistance", "CameraMode" } do
		player[PROPS][key] = (self.server:service("StarterPlayer") :: any)[key]
	end
	player[PROPS].DevEnableMouseLock = self.server:service("StarterPlayer").EnableMouseLockOption
	for _, class in { "PlayerGui", "PlayerScripts", "Backpack", "StarterGear" } do
		Instances.create(self.server, class).Parent = player
	end
	client.serverPlayer = player
	client.look = settings.look
	client.runsScripts = settings.scripts ~= false
	table.insert(self.clients, client)
	player.Parent = self.server:service("Players")
	client.schedule = { nextAt = self.time + #self.clients * 0.003, step = 1 / client.fps }
	Instances.fire(player.Parent, "PlayerAdded", player)
	return client
end

-- Disconnects a player.
function World:leave(client: any)
	table.remove(self.clients, table.find(self.clients, client) :: number)
	local player = client.serverPlayer
	Instances.fire(player.Parent, "PlayerRemoving", player)
	if player.Character then
		player.Character:Destroy()
	end
	player:Destroy()
end

-- Shuts the server down: runs what the game bound with BindToClose. Advance the world afterwards.
function World:close()
	for _, fn in self.server.closers do
		self.server.scheduler:spawn(fn)
	end
end

-- Called on the client once its Player object has arrived.
local function setUpPlayer(self: any, client: any)
	local player = client.byId[client.serverPlayer[ID]]
	client.player = player
	local scripts = player:FindFirstChildOfClass("PlayerScripts")
	local module = Instances.create(client, "ModuleScript")
	module[PROPS].Name = "PlayerModule"
	module[DATA] = { builtin = require("./CoreClient").module(client.core) }
	module.Parent = scripts
	if client.screen.touch then
		-- What PlayerModule builds for touch, as far as games reach into it. Drawn by EngineControls, so it has no size.
		local parent = player:FindFirstChildOfClass("PlayerGui")
		for _, piece in
			{ { "ScreenGui", "TouchGui" }, { "Frame", "TouchControlFrame" }, { "ImageButton", "JumpButton" } }
		do
			local made = Instances.create(client, piece[1])
			made[PROPS].Name = piece[2]
			if piece[1] == "ScreenGui" then
				made[PROPS].ResetOnSpawn = false
			end
			made.Parent = parent
			parent = made
		end
	end
	local starter = client:service("StarterPlayer"):FindFirstChildOfClass("StarterPlayerScripts")
	for _, child in if starter then starter[CHILDREN] else {} do
		local copy = child:Clone()
		copy.Parent = scripts
	end
	if client.runsScripts then
		client:startScripts()
	end
	client.joined = true
end

local function resetGui(client: any)
	local gui = client.player:FindFirstChildOfClass("PlayerGui")
	for _, child in table.clone(gui[CHILDREN]) do
		if child[DATA] and child[DATA].fromStarter and child.ResetOnSpawn then
			child:Destroy()
		end
	end
	for _, child in client:service("StarterGui")[CHILDREN] do
		if not (child.ResetOnSpawn == false and Instances.findChild(gui, child.Name)) then
			local copy = child:Clone()
			copy[DATA] = copy[DATA] or {}
			copy[DATA].fromStarter = true
			copy.Parent = gui
		end
	end
end

local function spawnPoint(server: any, index: number): any
	local points = {}
	Instances.eachDescendant(server:service("Workspace"), function(d)
		if d[INFO].name == "SpawnLocation" and d.Enabled then
			table.insert(points, d)
		end
	end)
	if #points == 0 then
		return CFrame.new(0, 100, 0)
	end
	local p = points[(index - 1) % #points + 1]
	return p[PROPS].CFrame + Vector3.new(0, p[PROPS].Size.Y / 2 + 3, 0)
end

function World:spawnCharacter(player: any)
	local client
	for _, c in self.clients do
		if c.serverPlayer == player then
			client = c
		end
	end
	if not client then
		return
	end
	local server = self.server
	local old = player.Character
	if old then
		player.Character = nil
		old:Destroy()
	end
	local character = Rig.build(server, player.Name, client.look or Rig.PlayerLook)
	local animate = Instances.create(server, "LocalScript")
	animate[PROPS].Name = "Animate"
	animate.Parent = character
	local health = Instances.create(server, "Script")
	health[PROPS].Name = "Health"
	health.Parent = character
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	humanoid[PROPS].DisplayName = player.DisplayName
	local starter = server:service("StarterPlayer")
	for from, to in
		{
			CharacterWalkSpeed = "WalkSpeed",
			CharacterJumpPower = "JumpPower",
			CharacterJumpHeight = "JumpHeight",
			CharacterUseJumpPower = "UseJumpPower",
			CharacterMaxSlopeAngle = "MaxSlopeAngle",
		}
	do
		humanoid[PROPS][to] = (starter :: any)[from]
	end
	for _, child in starter:FindFirstChildOfClass("StarterCharacterScripts")[CHILDREN] do
		child:Clone().Parent = character
	end
	character:PivotTo(spawnPoint(server, table.find(self.clients, client) :: number))
	humanoid.Died:Connect(function()
		server.scheduler:delay(server:service("Players").RespawnTime, function()
			if player.Parent and player.Character == character and server:service("Players").CharacterAutoLoads then
				self:spawnCharacter(player)
			end
		end)
	end)
	character.Parent = server:service("Workspace")
	player.Character = character
end

------------------------------------------------------------------------------------------------
-- Physics ownership
------------------------------------------------------------------------------------------------

-- Whether this machine simulates an assembly: clients own their character and what they were given.
function World:simulates(machine: any, root: any): boolean
	if machine.kind == "server" then
		return not root[DATA].owner
	end
	-- Things created on the client live only there.
	if string.sub(root[ID], 1, 1) ~= "s" then
		return true
	end
	local original = self.server.byId[root[ID]]
	return original ~= nil and original[DATA].owner == machine.serverPlayer and original[DATA].owner ~= nil
end

function World:ownership(_root: any, _player: any) end

function World:sendPhysics(machine: any)
	if self.time < (machine.nextPhysics or 0) - 1e-6 then
		return
	end
	machine.nextPhysics = self.time + PHYSICS_SECONDS
	local function send(root: any, state: any)
		local id = root[ID]
		local packet = {
			t = self.time,
			cf = root[PROPS].CFrame,
			v = Parts.assembly(root).velocity,
			move = state and state.move,
			floor = state and state.floor,
		}
		local function deliver(target: any)
			local copy = target.byId[id]
			if copy and copy[ZONE] then
				local list = target.remote[copy]
				if not list then
					list = {}
					target.remote[copy] = list
				end
				table.insert(list, packet)
				if #list > 6 then
					table.remove(list, 1)
				end
			end
		end
		if machine.kind == "client" then
			self:queueServer(machine, function()
				deliver(self.server)
				-- The server passes it on to everyone else.
				for _, other in self.clients do
					if other ~= machine then
						self:queue(other, function()
							deliver(other)
						end, "physics")
					end
				end
			end, "physics")
		else
			for _, client in self.clients do
				self:queue(client, function()
					deliver(client)
				end, "physics")
			end
		end
	end
	local sent = {}
	for humanoid in machine.humanoids do
		local root = Humanoids.rootOf(humanoid)
		if root and root[ZONE] and self:simulates(machine, root) and string.sub(root[ID], 1, 1) == "s" then
			sent[root] = true
			send(root, humanoid[DATA])
		end
	end
	if machine.kind == "server" then
		for part in machine.space.loose do
			local assembly = Parts.assembly(part)
			if
				assembly.root == part
				and not sent[part]
				and self:simulates(machine, part)
				and REPLICATED[part[ZONE][INFO].name]
			then
				if assembly.velocity.Magnitude > 0.05 or assembly.spin.Magnitude > 0.05 then
					send(part, nil)
				end
			end
		end
	end
end

-- Moves the bodies other machines simulate. Clients play packets back slightly late and blend between them; the
-- server uses the newest one.
function World:followRemote(machine: any, _dt: number)
	if not machine.remote then
		machine.remote = {}
		return
	end
	for root, list in machine.remote do
		if not root[ZONE] or self:simulates(machine, root) then
			machine.remote[root] = nil -- gone, or this machine's own again: old packets would hold it where it was let go
			continue
		end
		if root[PROPS].Anchored and machine.kind == "client" and string.sub(root[ID], 1, 1) ~= "s" then
			continue
		end
		local newest = list[#list]
		local a, b, alpha = newest, newest, 1
		if machine.kind == "client" then
			local owner = self.server.byId[root[ID]]
			local ownerPing, apart = 0, PHYSICS_SECONDS
			for _, c in self.clients do
				if owner and c.serverPlayer == owner[DATA].owner then
					ownerPing = c.ping
					-- A slow machine sends when it draws: its packets are further apart, and are played back that much later.
					apart = math.ceil(PHYSICS_SECONDS * c.fps - 1e-6) / c.fps
				end
			end
			local at = self.time - (machine.ping + ownerPing) / 2 - apart * 1.2 - (self.options.jitter or 0)
			a, b, alpha = list[1], list[1], 0
			for i = 1, #list - 1 do
				if list[i + 1].t >= at then
					a, b = list[i], list[i + 1]
					alpha = math.clamp((at - a.t) / math.max(b.t - a.t, 1e-6), 0, 1)
					break
				end
				a, b, alpha = list[i + 1], list[i + 1], 0
			end
		end
		local cf = if a == b then a.cf else a.cf:Lerp(b.cf, alpha)
		Parts.move(root, cf)
		local assembly = Parts.assembly(root)
		assembly.velocity = if a == b then a.v else a.v:Lerp(b.v, alpha)
		local humanoid = root[PARENT] and root[PARENT]:FindFirstChildOfClass("Humanoid")
		if humanoid then
			humanoid[DATA].floor = b.floor
			humanoid[DATA].move = b.move or Vector3.zero
		end
	end
end

-- Humanoid states travel with the physics of their character.
function World:humanoidState(humanoid: any, state: any)
	local machine = humanoid[MACHINE]
	local root = Humanoids.rootOf(humanoid)
	if not root or not self.started or string.sub(humanoid[ID], 1, 1) ~= "s" or not self:simulates(machine, root) then
		return
	end
	local function apply(target: any)
		local copy = target.byId[humanoid[ID]]
		if copy and copy[DATA].state ~= state then
			copy[DATA].state = state
			copy[DATA].stateSince = target.clock()
		end
	end
	if machine.kind == "client" then
		self:queueServer(machine, function()
			apply(self.server)
			for _, other in self.clients do
				if other ~= machine then
					self:queue(other, function()
						apply(other)
					end)
				end
			end
		end)
	else
		for _, client in self.clients do
			self:queue(client, function()
				apply(client)
			end)
		end
	end
end

------------------------------------------------------------------------------------------------
-- Time
------------------------------------------------------------------------------------------------

local function stepClient(self: any, client: any, dt: number)
	if not client.player then
		self:receive(client)
		if client.byId[client.serverPlayer[ID]] then
			setUpPlayer(self, client)
			resetGui(client)
			-- The engine spawns the character once the client is in.
			self:queueServer(client, function()
				if self.server:service("Players").CharacterAutoLoads then
					self:spawnCharacter(client.serverPlayer)
				end
			end)
		end
		return
	end
	client:beginFrame(dt)
	if client.onFrame then
		client.onFrame(client)
	end
	client:endFrame(dt)
	self:flushBacklog(client)
end

-- Runs the simulation up to `target` seconds.
function World:advanceTo(target: number)
	local serverStep = 1 / (self.options.serverFps or 60)
	self.serverNext = self.serverNext or self.time
	while true do
		local nextAt, who = self.serverNext, self.server
		for _, client in self.clients do
			if client.schedule.nextAt < nextAt then
				nextAt, who = client.schedule.nextAt, client
			end
		end
		if nextAt > target + 1e-9 then
			break
		end
		self.time = math.max(self.time, nextAt)
		if who == self.server then
			self.serverNext += serverStep
			self:streamOut()
			who:beginFrame(serverStep)
			who:endFrame(serverStep)
		else
			who.schedule.nextAt += who.schedule.step
			stepClient(self, who, who.schedule.step)
		end
		if self.onStep then
			self.onStep(who)
		end
	end
	self.time = math.max(self.time, target)
end

function World:advance(seconds: number)
	self:advanceTo(self.time + seconds)
end

return World

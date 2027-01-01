--[[
	A server full of people, for the live tests of server/Modes. Most of them are guests: a connection and a body, but none of
	the game's scripts, so that twenty of them don't take all day. A guest sends what a real client would send, or
	anything else, and writes down what the server tells it. `scripts = true` in the join settings gives a real player.
]]

local roblox = require("@lune/roblox")

local Arena = require("./Arena")
local Instances = require("../../tools/viewer/lib/Instances")

local Vector3 = roblox.Vector3

local GUEST_FPS = 15 -- a machine that shows nothing to anybody; much slower and its body falls through the floor
local EMPTY = { Requests = {}, Muted = {}, Training = {}, Tasks = {}, Boards = {}, Players = {} }

local Crowd = setmetatable({}, { __index = Arena })
Crowd.__index = Crowd

local Guest = {}
Guest.__index = Guest

--[[
	options: guests (how many, or a list of names or join settings), notReady (true: they don't say that they can see), and
	what Stage takes. Nobody is made of clockwork unless `lonely` is set, and there is only the table unless `map` is.
]]
function Crowd.new(options: { [string]: any }?): any
	local o = table.clone(options or {})
	local guests = o.guests or 1
	o.players = {}
	o.title = o.title ~= false
	o.set = table.clone(o.set or {})
	if not o.map then
		table.insert(o.set, "Place.Empty=true")
	end
	if not o.lonely then
		table.insert(o.set, "Game.LonelyServer.FewerThan=0")
	end
	o.warmup = 0.1
	local self = setmetatable(Arena.new(o), Crowd)
	self.guests = {}
	self.sessions = self:get("Modes.Sessions")
	self.profiles = self:get("Modes.Profiles")
	self.health = self:get("Fight.Health")
	if type(guests) == "number" then
		local count = guests
		guests = {}
		for i = 1, count do
			guests[i] = `G{i}`
		end
	end
	for _, settings in guests do
		self:join(settings, o.notReady)
	end
	self:wait(1.6)
	return self
end

function Crowd:join(settings: any, notReady: boolean?): any
	local own = if type(settings) == "string" then { name = settings } else table.clone(settings)
	own.scripts = own.scripts == true
	own.fps = own.fps or if own.scripts then 30 else GUEST_FPS
	local player = self.stage:join(own)
	local guest = setmetatable({
		crowd = self,
		seat = player,
		name = own.name,
		player = player.client.serverPlayer,
		id = player.client.serverPlayer.UserId,
		state = table.clone(EMPTY),
		toasts = {},
		silent = notReady == true or own.scripts,
	}, Guest)
	table.insert(self.guests, guest)
	return guest
end

-- Runs the server for so long; guests who have just arrived say that they are ready.
function Crowd:wait(seconds: number)
	local left = seconds
	while left > 1e-6 do
		local step = math.min(left, 0.1)
		self.stage:advance(step)
		left -= step
		for _, guest in self.guests do
			guest:arrive()
		end
	end
end

-- Everything that has been saved in this world, by store and key.
function Crowd:saved(): { [string]: { [string]: any } }
	local all = {}
	for name, store in self.stage.world.dataStores do
		all[name] = store[Instances.Fields.data].values
	end
	return all
end

-- Like run, for code that waits: `done` tells when it is through, and what came of it.
function Crowd:later(fn: () -> any): { done: boolean, value: any }
	local result = { done = false, value = nil }
	self.server.scheduler:spawn(function()
		result.value = fn()
		result.done = true
	end)
	return result
end

-- Until `holds` does, at most so long. Returns whether it came to that.
function Crowd:waitFor(seconds: number, holds: () -> boolean): boolean
	for _ = 1, math.ceil(seconds / 0.1) do
		if holds() then
			return true
		end
		self:wait(0.1)
	end
	return holds()
end

function Crowd:leave(guest: any)
	table.remove(self.guests, table.find(self.guests, guest) :: number)
	self.stage:leave(guest.seat)
end

------------------------------------------------------------------------------------------------
-- One of them
------------------------------------------------------------------------------------------------

function Guest:arrive()
	if self.isHere or not self.seat.client.joined then
		return
	end
	local remote = self.seat.client:service("ReplicatedStorage"):FindFirstChild("Mode", true)
	if not remote then
		return
	end
	self.isHere = true
	remote.OnClientEvent:Connect(function(message)
		if message.Toast then
			table.insert(self.toasts, { Kind = message.Toast, Data = message.Data })
		else
			self.state[message.Field] = if message.Value == nil then EMPTY[message.Field] else message.Value
		end
	end)
	if not self.silent then
		self:ask("Ready")
	end
end

function Guest:ask(name: string, value: any)
	local kind = type(value)
	self.seat:fire("Ask", {
		Name = name,
		Text = if kind == "string" then value else nil,
		Number = if kind == "number" then value else nil,
		Flag = if kind == "boolean" then value else nil,
	})
end

-- Past the title and the first choice, straight into the town.
function Guest:enter(character: string?)
	self:ask("Begin")
	self:ask("JustPlay", character or "Gotham")
end

function Guest:session(): any
	return self.crowd.sessions.of(self.player)
end

function Guest:data(): any
	return self.crowd.profiles.of(self.player)
end

function Guest:fighter(): any
	return self.crowd.fighters.ofPlayer(self.player)
end

-- The last toast of this kind; it is forgotten once it has been looked at.
function Guest:toast(kind: string): any
	for i = #self.toasts, 1, -1 do
		if self.toasts[i].Kind == kind then
			return table.remove(self.toasts, i).Data
		end
	end
	return nil
end

-- Stands there at once, on the server too, looking at another point if one is given.
function Guest:stand(x: number, z: number, toward: any?)
	local fighter = self:fighter()
	local at = Vector3.new(x, fighter.Root.Position.Y, z)
	local to = toward or at - Vector3.zAxis
	local crowd = self.crowd
	crowd:run(function()
		crowd:get("Body.MoveBudget").forgive(fighter, 1) -- else the server puts them back where they came from
	end)
	self.seat:stand(at, Vector3.new(to.X, at.Y, to.Z))
end

-- Presses a button as a client would, looking at somebody or along -z.
function Guest:press(button: string, at: any?)
	local fighter = self:fighter()
	if not fighter then
		return
	end
	local from = fighter.Root.Position
	local look = -Vector3.zAxis
	if at then
		local to = at.Root.Position - from
		local flat = Vector3.new(to.X, 0, to.Z)
		look = if flat.Magnitude > 0.01 then flat.Unit else look
	end
	self.seq = (self.seq or 0) + 1
	self.seat:fire("Input", {
		Seq = self.seq,
		Button = button,
		Down = true,
		At = self.crowd.server:service("Workspace"):GetServerTimeNow() % 1e6,
		Look = look,
		Point = from + look * 30,
		Move = Vector3.zero,
		Target = if at then at.Id else nil,
	})
end

-- Takes so much health from somebody, as one blow of ours would.
function Guest:hurt(other: any, amount: number)
	local crowd = self.crowd
	return crowd:run(function()
		local victim, by = other:fighter(), self:fighter()
		crowd.fighters.endProtection(victim)
		crowd:get("Fight.Hits").hurt(victim, amount, "M1_1", true, by)
	end)
end

function Guest:knockOut(other: any)
	self:hurt(other, 1000)
end

return Crowd

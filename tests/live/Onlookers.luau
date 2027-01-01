--[[
	A fight as three people see it at the same time: Ann, who does it, Bob, to whom it is done, and Cid, who stands beside them.
	Every frame says how much of each picture the effects cover and how much of each fighter they hide (viewer/lib/Cover),
	and what the whole screen does: flash, tint, shake, field of view. For cover.live and for the table of tests/stress/cover.
]]

local roblox = require("@lune/roblox")

local Cover = require("../../tools/viewer/lib/Cover")
local Instances = require("../../tools/viewer/lib/Instances")
local Keyboard = require("./Keyboard")

local CFrame, Vector3 = roblox.CFrame, roblox.Vector3
local INFO, PROPS = Instances.Fields.info, Instances.Fields.props

local FPS = 30
local ASIDE = 15 -- studs from the middle of the fight to Cid
local LINES_FROM = 0.9 -- a speed line thinner than this can't be seen
local LINGERS = 0.6 -- seconds after a move in which its effects still hang about
-- What has nothing to do with a fight, and costs half the time.
local IDLE = {
	"AmbienceSystem",
	"BackdropSystem",
	"BoardPiecesSystem",
	"ClockworkSystem",
	"CrowdSystem",
	"ExpressSystem",
	"FarDetailSystem",
	"MusicSystem",
	"PropsSystem",
	"ScreensSystem",
	"SubwaySystem",
}

local Onlookers = setmetatable({}, { __index = Keyboard })
Onlookers.__index = Onlookers

export type Moment = {
	T: number,
	Scene: boolean, -- a cutscene has this camera: what it shows is its own business
	Air: number,
	Floor: number,
	Self: number?, -- hidden share of one's own fighter; Cid: of Ann
	Other: number?, -- and of the opponent; Cid: of Bob
	Behind: number?, -- share of the opponent (Cid: of Bob) that is behind the other body
	By: { [string]: { [string]: number } },
	Flash: number,
	Lines: number,
	Tint: number,
	Shake: number, -- studs
	Fov: number, -- degrees away from the player's own
}

-- Three real players. options: what Keyboard takes; aim: "lock" (default) or "free".
function Onlookers.new(options: { [string]: any }?): any
	local o = table.clone(options or {})
	o.fps = o.fps or FPS
	o.title = false
	o.idle = o.idle or IDLE
	o.players = { { name = "Bob", fps = o.fps }, { name = "Cid", fps = o.fps } }
	local self = setmetatable(Keyboard.new(o), Onlookers)
	self.seats = { Ann = self.me, Bob = self.stage:player("Bob"), Cid = self.stage:player("Cid") }
	self.locked = o.aim ~= "free"
	self.moments = nil
	self.views = {}
	for name, seat in self.seats do
		self.views[name] = {
			Camera = self:client("View.Camera", seat),
			Settings = self:client("Modes.Settings", seat),
			Bodies = self:client("Client.Bodies", seat),
		}
		local drawn = seat.client.onFrame
		seat.client.onFrame = function()
			drawn()
			if self.moments then
				self:note(name)
			end
		end
	end
	return self
end

function Onlookers:model(viewer: string, fighter: any): any
	local body = self.views[viewer].Bodies.get(fighter.Id)
	return body and body.Model
end

-- New bodies for all three: Ann as this character, Bob `studs` in front of her, Cid beside them.
function Onlookers:become(character: string, foe: string?, studs: number?)
	local apart = studs or 6
	self.cast:become(self.me, character, CFrame.identity)
	self.foe =
		self.cast:become(self.seats.Bob, foe or "Gotham", CFrame.new(0, 0, -apart) * CFrame.Angles(0, math.pi, 0))
	self.guest = self.cast:become(self.seats.Cid, "Magnus", CFrame.new(ASIDE, 0, -apart / 2))
	local three = { [self:fighter()] = true, [self.foe] = true, [self.guest] = true }
	for _, other in table.clone(self.cast.fighters.all()) do
		if not three[other] then
			self:run(self.cast.fighters.remove, other) -- dummies of the training bays
		end
	end
	self:wait(0.6 + self.lag)
	self:face(apart)
	self:learn()
end

-- What they wear now is theirs; whatever comes to it later is an effect.
function Onlookers:learn()
	self.known = {}
	for name in self.seats do
		self.known[name] = Cover.own({ self:model(name, self:fighter()), self:model(name, self.foe) })
	end
end

function Onlookers:face(apart: number)
	local ann, bob, cid = self.seats.Ann, self.seats.Bob, self.seats.Cid
	for _, seat in self.seats do
		seat:lock(self.locked)
	end
	ann:aim(Vector3.new(0, 0, -100))
	bob:aim(Vector3.new(0, 0, 100))
	cid:aim(Vector3.new(0, 0, -apart / 2))
	self:wait(0.15)
end

function Onlookers:again(studs: number, high: number?)
	Keyboard.again(self, studs, high)
	self:run(function()
		local guest = self.guest
		guest.State.hp = guest.State.maxHp
		self:server("Shared.Core.FighterState").clearStun(guest.State)
		self.cast.fighters.place(guest, CFrame.lookAt(Vector3.new(ASIDE, 0, -studs / 2), Vector3.new(0, 0, -studs / 2)))
	end)
	self:wait(self.lag + 0.1)
	self:face(studs)
end

local function screen(seat: any): (number, number)
	local flash, lines = 0, 0
	for _, gui in seat.client.player.PlayerGui:GetChildren() do
		if gui.Name == "Flash" then
			for _, frame in gui:GetChildren() do
				flash = math.max(flash, 1 - frame.BackgroundTransparency)
			end
		elseif gui.Name == "SpeedLines" then
			for _, line in gui:GetChildren() do
				if line.Visible and line.BackgroundTransparency < LINES_FROM then
					lines += (1 - line.BackgroundTransparency) / 34
				end
			end
		end
	end
	return flash, lines
end

local function tint(seat: any): number
	local most = 0
	for _, item in seat.client:service("Lighting"):GetChildren() do
		if item[INFO].name == "ColorCorrectionEffect" and item.Name == "FxTint" then
			local c = item.TintColor
			most = math.max(
				most,
				math.abs(item.Brightness)
					+ math.abs(item.Contrast)
					+ math.abs(item.Saturation) / 2
					+ (3 - c.R - c.G - c.B) / 3
			)
		end
	end
	return most
end

function Onlookers:note(name: string)
	local seat, view = self.seats[name], self.views[name]
	local camera = seat.client:service("Workspace").CurrentCamera
	local scene = view.Camera.isTaken()
	if name == "Ann" then
		if self.filmed and not scene then
			self:learn() -- an awakening dresses them: a cape is clothes, not an effect
		end
		self.filmed = scene
	end
	local moment: Moment = {
		T = self.stage:now() - self.began,
		Scene = scene,
		Air = 0,
		Floor = 0,
		By = {},
		Flash = 0,
		Lines = 0,
		Tint = tint(seat),
		Shake = 0,
		Fov = 0,
	}
	moment.Flash, moment.Lines = screen(seat)
	if not scene then
		local ann, bob = self:model(name, self:fighter()), self:model(name, self.foe)
		local look = Cover.look(seat.client, { Ann = ann, Bob = bob }, self.known[name], self.floor or 0)
		local own = if name == "Bob" then "Bob" else "Ann"
		moment.Air, moment.Floor = look.Air, look.Floor
		moment.Self, moment.Other = look.Hidden[own], look.Hidden[if own == "Ann" then "Bob" else "Ann"]
		moment.Behind = look.Behind[if own == "Ann" then "Bob" else "Ann"]
		moment.By = { Self = look.By[own], Other = look.By[if own == "Ann" then "Bob" else "Ann"] }
		moment.Shake = (camera[PROPS].CFrame.Position - view.Camera.own().Position).Magnitude
		moment.Fov = camera.FieldOfView - view.Settings.get("FieldOfView")
	end
	table.insert(self.moments[name], moment)
end

-- Does it and writes down what each of the three sees: until Ann is through with it and it has faded, at most so long.
function Onlookers:watch(most: number, deed: () -> ()): { [string]: { Moment } }
	self.moments = { Ann = {}, Bob = {}, Cid = {} }
	self.began = self.stage:now()
	self.deed.Started, self.deed.Refused = {}, {}
	deed()
	local scenes = self:server("Fight.Scenes")
	local busy = self.began + 0.4
	while self:stillOn(most, busy) do
		self:wait(0.1)
		if self:fighter().Cast or scenes.isLocked(self:fighter()) then
			busy = self.stage:now()
		end
	end
	local moments = self.moments
	self.moments = nil
	return moments
end

function Onlookers:stillOn(most: number, busy: number): boolean
	local now = self.stage:now()
	return now - self.began < most and now - busy < LINGERS
end

------------------------------------------------------------------------------------------------
-- Counting
------------------------------------------------------------------------------------------------

export type Sum = {
	Peak: number,
	Longest: number, -- seconds in a row over the limit
	Over: number, -- seconds over it altogether
	Mean: number,
	At: number, -- when it was worst
}

-- of: the name of a number in a Moment. Moments of a scene, and those in which nobody was to be seen, don't count.
function Onlookers.sum(moments: { Moment }, of: string, limit: number): Sum
	local sum: Sum = { Peak = 0, Longest = 0, Over = 0, Mean = 0, At = 0 }
	local run, count, last = 0, 0, 0
	for _, moment in moments do
		local value = if moment.Scene then nil else (moment :: any)[of]
		local passed = moment.T - last
		last = moment.T
		if value and value > limit then
			run += passed
			sum.Over += passed
		else
			run = 0
		end
		sum.Longest = math.max(sum.Longest, run)
		if value then
			count += 1
			sum.Mean += value
			if value > sum.Peak then
				sum.Peak, sum.At = value, moment.T
			end
		end
	end
	sum.Mean /= math.max(count, 1)
	return sum
end

return Onlookers

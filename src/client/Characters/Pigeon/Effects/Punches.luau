--!strict
-- Its punches: a wing leaves a fan of feathers, the beak one orange point. With the flock there is a friend in every blow.

local Bodies = require("../../../Bodies")
local ClientTypes = require("../../../ClientTypes")
local Flock = require("../Flock")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Look = require("../Look")

type Cue = ClientTypes.Cue
-- Up: studs over the middle of the body. Roll: degrees the plane is turned round the way it looks. The rest: Look.fan
type Fan = { Up: number, Roll: number, From: number, To: number, Radius: number, Long: number, Seconds: number }

local LEAD = 2 -- frames before the contact at which something can be seen
local FRIEND = { Frames = 16, Size = 0.9 }

-- One of the flock comes past from behind, through the place where the blow lands.
local function friend(cue: Cue, side: number)
	if cue.Body.Model:GetAttribute("Awake") ~= true or cue.Detail < 0.4 then
		return
	end
	local flock = Flock.new(1, FRIEND.Size)
	local at = cue.Body.Root.CFrame
	cue.Maid:Add(Hands.draw(cue.Body, FRIEND.Frames, function(frame, t)
		local place = at * CFrame.new(side * (3.4 - 5.4 * t), 1.6 + 5 * (t - 0.4) ^ 2, 5 - 15 * t)
		flock.Put(1, place * CFrame.Angles(0, side * 0.34, side * 0.5), Flock.flap(frame / 60, side, 40))
		flock.Show()
	end, flock.Give))
end

local function wing(side: number, ...: Fan): ClientTypes.Effect
	local fans = { ... }
	return function(cue)
		cue:Wait(math.max(0, (if cue.Move then cue.Move.Startup else 10) - LEAD))
		local root = cue.Body.Root.CFrame
		local color = if cue.Body.Model:GetAttribute("Awake") == true then Look.Orange else nil
		for _, f in fans do
			local at = root * CFrame.new(0, f.Up, 0.4) * CFrame.Angles(0, 0, math.rad(f.Roll))
			Look.fan(at, f.Radius, f.From, f.To, f.Long, f.Seconds, color)
		end
		friend(cue, side)
	end
end

local function beak(cue: Cue)
	cue:Wait(math.max(0, (if cue.Move then cue.Move.Startup else 10) - 1))
	local at = cue.Body.Root.CFrame * CFrame.new(0, 1.3, -2.2)
	Look.beak(at, 4.6, 0.2)
	Fx.streaks(at, 3, 4, Look.Orange)
	friend(cue, 1)
end

-- Both feet: two times three toes, printed in the air.
local function kick(cue: Cue)
	cue:Wait(math.max(0, (if cue.Move then cue.Move.Startup else 16) - 1))
	local at = cue.Body.Root.CFrame * CFrame.new(0, 0.1, -2.6)
	for side = -1, 1, 2 do
		for toe = -1, 1 do
			local way = at * CFrame.new(side * 0.8, 0, 0) * CFrame.Angles(0, -toe * 0.5, 0)
			Look.beak(way, if toe == 0 then 4.6 else 3.6, 0.24)
		end
	end
	Fx.ring(at * CFrame.new(0, 0, -2), 7, 0.2, Look.Pale)
	Look.feathers(at, 5, 15)
	Fx.dust(Hands.feet(cue.Body), 3)
	friend(cue, -1)
end

local function downslamLands(cue: Cue)
	if not cue.Victim then
		return
	end
	local floor = Hands.feet(cue.Victim)
	Fx.crack(floor, 5)
	Fx.dust(floor, 5)
	Fx.ring(Fx.down(floor + Vector3.new(0, 0.3, 0)), 11, 0.22, Look.Pale)
	Look.feathers(CFrame.lookAlong(floor + Vector3.new(0, 1, 0), Vector3.yAxis), 8, 14)
end

-- The beak again, where it hit, a little longer than one would like.
local function pecked(cue: Cue)
	Look.beak(CFrame.lookAlong(cue.At.Position - cue.At.LookVector * 2.4, cue.At.LookVector), 3, 0.16)
	Fx.star(cue.At.Position, 1.8, Look.Orange)
	if Bodies.mine() == cue.Victim or cue.Mine then
		Look.feathers(cue.At, 2, 10)
	end
end

local Effects: { [string]: ClientTypes.Effect } = {
	M1_1 = wing(-1, { Up = 0.7, Roll = -16, From = 96, To = -56, Radius = 5.2, Long = 2.6, Seconds = 0.24 }),
	M1_2 = wing(1, { Up = 0.7, Roll = 16, From = -96, To = 56, Radius = 5.2, Long = 2.6, Seconds = 0.24 }),
	M1_3 = beak,
	M1_3Hit = pecked,
	M1_4 = kick,
	M1_Uppercut = wing(1, { Up = 0.3, Roll = 84, From = -96, To = 74, Radius = 5.6, Long = 3, Seconds = 0.28 }),
	M1_Downslam = wing(
		-1,
		{ Up = 0.6, Roll = 78, From = 118, To = -62, Radius = 5.6, Long = 3, Seconds = 0.28 },
		{ Up = 0.6, Roll = 102, From = 118, To = -62, Radius = 5.6, Long = 3, Seconds = 0.28 }
	),
	M1_DownslamHit = downslamLands,
	DashStrike = beak,
}

return Effects

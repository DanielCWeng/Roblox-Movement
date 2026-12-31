--!strict
-- His punches: the hem of the cape goes the way of the hand. The first one is only a card.

local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Look = require("../Look")
local Pool = require("../../../Fx/Pool")

type Cue = ClientTypes.Cue
type Swing = {
	Up: number, -- studs over the middle of the body
	Roll: number, -- degrees the plane is turned round the way he looks
	From: number,
	To: number,
	Radius: number?,
	High: number?,
	Seconds: number?,
}

local LEAD = 2 -- frames before the contact at which one sees it
local RADIUS, HIGH, SECONDS = 4.6, 1.2, 0.2
local CARD_FRAMES, CARD_STUDS = 7, 6

local function hem(cue: Cue, s: Swing)
	local at = cue.Body.Root.CFrame * CFrame.new(0, s.Up, 0.4) * CFrame.Angles(0, 0, math.rad(s.Roll))
	Look.hem(at, s.Radius or RADIUS, s.From, s.To, s.High or HIGH, s.Seconds or SECONDS, Look.isAwake(cue.Body))
end

-- How far the cape stands out while he turns. Always back to 0, also when he is hit.
local function flares(cue: Cue, most: number, frames: number)
	cue.Maid:Add(Hands.draw(cue.Body, frames, function(_, t)
		Look.opens(cue.Body, most * math.sin(t * math.pi))
	end, function()
		Look.opens(cue.Body, 0)
	end))
end

local function startupOf(cue: Cue): number
	return if cue.Move then cue.Move.Startup else 11
end

local function swing(s: Swing, flare: number): ClientTypes.Effect
	return function(cue)
		local startup = startupOf(cue)
		cue:Wait(math.max(0, startup - LEAD - 4))
		flares(cue, flare, 18)
		cue:Wait(4)
		hem(cue, s)
	end
end

-- Out of the sleeve, and gone again after a few studs.
local function flicks(cue: Cue)
	cue:Wait(math.max(0, startupOf(cue) - LEAD))
	local root = cue.Body.Root.CFrame
	local from = CFrame.lookAlong(Hands.at(cue.Body, "Right"), root.LookVector)
	local look = { Color = Look.Paper, Material = Enum.Material.Neon }
	local card = Pool.take("Block", Vector3.new(0.75, 1.05, 0.06), Pool.Away, look)
	local pip = Pool.take("Block", Vector3.new(0.34, 0.34, 0.09), Pool.Away, { Color = Look.Ember })
	Hands.draw(cue.Body, CARD_FRAMES, function(frame, t)
		local at = from
			* CFrame.new(0, 0.2, -CARD_STUDS * (1 - (1 - t) ^ 2))
			* CFrame.Angles(math.rad(-80), 0, frame * 1.1)
		card.CFrame, pip.CFrame = at, at * CFrame.Angles(0, 0, math.pi / 4)
	end, function()
		Pool.give(card)
		Pool.give(pip)
	end)
	hem(cue, { Up = 0.7, Roll = -14, From = 34, To = -60, High = 0.7, Seconds = 0.16 })
end

-- The cloth comes down over the table, and the table feels it.
local function covers(cue: Cue)
	if cue.Victim then
		local floor = Hands.feet(cue.Victim)
		Look.puff(floor + Vector3.new(0, 1, 0), 6)
		Look.lands(floor, 5)
		Fx.crack(floor, 5)
	end
end

return {
	M1_1 = flicks,
	M1_2 = swing({ Up = 0.6, Roll = 12, From = -70, To = 80 }, 0.3),
	M1_3 = swing({ Up = 0.4, Roll = 0, From = 95, To = -95, Radius = 4.2, High = 1.5 }, 0.8),
	M1_4 = swing({ Up = 0.4, Roll = -8, From = 200, To = -170, Radius = 5.2, High = 1.9, Seconds = 0.3 }, 1.1),
	M1_Uppercut = swing({ Up = 0.5, Roll = 90, From = 80, To = -110, High = 1.5, Seconds = 0.24 }, 0.5),
	M1_Downslam = swing({ Up = 0.2, Roll = 90, From = -140, To = 70, High = 2, Seconds = 0.24 }, 0.9),
	M1_DownslamHit = covers,
	DashStrike = swing({ Up = 0.5, Roll = 4, From = 100, To = -70, Radius = 5, High = 1.7 }, 0.8),
}

--!strict
-- His punches, the block with one hand while the other one plays on, and Time Edge: the step he has already taken.

local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Look = require("../Look")
local Shades = require("../Shades")
local Swings = require("../../../Moves/Swings")

type Cue = ClientTypes.Cue

local LEAD = 4 -- frames before the contact at which the ribbon begins
local REACH = 6 -- studs of the line a punch draws

-- Thin, and gone before one is sure of it.
local ARC: Swings.Style =
	{ Color = Look.Mint, Core = Look.Paper, Awake = Look.Amber, Radius = 5, Width = 0.8, Seconds = 0.13 }

-- A ribbon on the limb, and at the contact one level line through it. Awakened there are two, and he is seen twice.
local function strike(limbs: { string }, wide: number, ...: Swings.Cut): ClientTypes.Effect
	local arc = Swings.strike(ARC, ...)
	return function(cue)
		local body, move = cue.Body, cue.Move
		task.spawn(arc, cue)
		local startup = if move then move.Startup else 9
		cue:Wait(math.max(0, startup - LEAD))
		Look.ribbon(cue, limbs, wide, Look.Mint)
		cue:Wait(LEAD)
		local way = Look.flat(body.Root.CFrame.LookVector)
		local fist = Hands.limb(body, limbs[1]).Position
		Look.line(fist - way * 1.5, fist + way * (REACH - 1.5), 0.2 * wide, 0.1, Look.Mint)
		if body.Model:GetAttribute("Awake") then
			local up = Vector3.new(0, 0.7, 0)
			Look.line(fist - up, fist - up + way * REACH, 0.12, 0.13, Look.Amber, 0.02)
			Fx.afterimage(body, Look.Mint, 0.14)
		end
	end
end

local function dropKickLands(cue: Cue)
	if not cue.Victim then
		return
	end
	local floor = Hands.feet(cue.Victim)
	Fx.crack(floor, 5)
	Fx.dust(floor, 5)
	Fx.ring(Fx.down(floor + Vector3.new(0, 0.3, 0)), 11, 0.22, Look.Mint)
	for side = -1, 1, 2 do -- one line per heel
		local at = cue.Body.Root.CFrame.RightVector * side * 0.6
		Look.line(floor + at + Vector3.new(0, 7, 0), floor + at, 0.22, 0.14, Look.Mint)
	end
end

-- A small square of light in front of his palm, and the other hand clicks on.
local CLICK_EVERY = 22 -- frames
local function block(cue: Cue)
	local dial = Look.dial(Look.Mint, cue.Maid, 8)
	local turn = 0
	local stop = Hands.draw(cue.Body, 60 * 60, function(frame)
		local root = cue.Body.Root.CFrame
		local open = math.min(1, frame / 5)
		turn = math.floor(frame / 15) * math.pi / 4
		dial(root * CFrame.new(-0.1, 0.9, -2) * CFrame.Angles(math.pi / 2, 0, 0), 1.7 * open, turn, open)
	end)
	cue.Maid:Add(stop)
	while true do
		cue:Wait(CLICK_EVERY)
		Look.sound("Click", cue.Body.Root, { Volume = 0.3 })
	end
end

local function timeEdge(cue: Cue)
	local at: CFrame, way: Vector3 = cue.Data.At, cue.Data.Way
	Shades.leave(cue.Body, at, Look.Paper, 0.3)
	Fx.badge(cue.Body, "Great")
	for i = 0, 2 do
		local up = Vector3.new(0, 1.4 - i * 1.4, 0)
		Look.line(at.Position + up, at.Position + up + way * 4.5, 0.14, 0.2, Look.Mint, i * 0.015)
	end
	Look.sound("TimeEdge", at.Position, { Volume = if cue.Mine then 1 else 0.6 })
end

return {
	M1_1 = strike({ "LeftHand" }, 0.8, { Up = 0.8, Roll = 26, From = -30, To = 100 }),
	M1_2 = strike({ "RightHand" }, 0.8, { Up = 0.8, Roll = -26, From = 30, To = -100 }),
	M1_3 = strike({ "LeftLowerArm" }, 1, { Up = 1, Roll = -10, From = 120, To = -60 }),
	M1_4 = strike(
		{ "RightFoot" },
		1.3,
		{ Up = 0.8, Roll = 12, From = 170, To = -120, Radius = 5.6, Width = 1.3, Seconds = 0.18 }
	),
	M1_Uppercut = strike(
		{ "RightLowerLeg" },
		1.2,
		{ Up = 0.4, Roll = 108, From = 85, To = -110, Radius = 5.4, Width = 1.3, Seconds = 0.17 }
	),
	M1_Downslam = strike(
		{ "RightFoot", "LeftFoot" },
		1.1,
		{ Up = 0.2, Roll = 78, From = -150, To = 80, Radius = 5.4, Width = 1.3, Seconds = 0.17 }
	),
	M1_DownslamHit = dropKickLands,
	DashStrike = strike(
		{ "RightHand" },
		1.2,
		{ Up = 0.7, Roll = 8, From = -110, To = 45, Radius = 5.4, Width = 1.2, Seconds = 0.16 }
	),
	Block = block,
	TimeEdge = timeEdge,
}

--!strict
--[[
	Perfect Turns, when all eight lamps are lit: one sends them up, the other is already there, and the last one is for both.
	Nobody looks where she is going, because the other one will be there.
]]

local Air = require("../../../Scenes/Air")
local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Impacts = require("./Impacts")
local Look = require("../Look")
local Marks = require("../../../Scenes/Marks")
local Props = require("./Props")

type Stage = ClientTypes.Stage

local PAPER = Look.Paper
local HERS = Props.HERS
local CHEST = { Of = 2, Part = "UpperTorso" }

local UP = 0.45 -- seconds into the shot: her fist

local function mine(stage: Stage)
	Props.join(stage)
	local color = Props.colorOf(stage, 1)
	stage:Strike(1, "Launches", UP, { Fade = 0.05 })
	stage:Pose(2, "HitLeft", { Fade = 0 })
	stage:Pose(2, "Struck", { At = UP, Fade = 0, Speed = 0.5 })
	stage:Twos(0, UP - 0.08)
	stage:Smear(1, "RightHand", UP - 0.08, 0.24, color)
	stage:Sound("Turn", UP)
	stage:Draw(UP, 0.12, Marks.burst({ PAPER, color }, 0.34, { Count = 11 }), CHEST)
	stage:Shake(UP, Vector3.new(0, 0.35, 0), 0.25, 4)
	stage:Rim(1, color, { Side = 1 })
	stage:Rim(2, PAPER, { Side = -1 })
	stage:Grade(Props.Evening)
	Air.dust(stage, UP, Vector3.new(0, 0, -4), 6, { Count = 16 })
	Props.ring(stage, UP, Vector3.new(0, 0.1, -4.4), 1, 6, 3, 0.35, color)
	Props.wind(stage, function(t)
		return Vector3.new(0, if t > UP then -20 else 0, 5)
	end)
	stage:Each(function(t)
		local u = Look.out((t - UP) / 0.75)
		stage:Place(1, CFrame.new(0, 0, -1.4 * Look.smooth(t / UP)))
		stage:Place(2, CFrame.new(0, 12.6 * u, -4.6 - 0.6 * u) * Props.FACING)
	end)
end

local ACROSS = 0.45
local THERE = 0.16 -- when she is simply there

local function yours(stage: Stage)
	Props.join(stage)
	local color = Props.colorOf(stage, HERS)
	stage:Strike(HERS, "AirKick", ACROSS, { Fade = 0 })
	stage:Pose(2, "Struck", { Fade = 0, Speed = 0.35 })
	stage:Pose(2, "HitRight", { At = ACROSS, Fade = 0, Speed = 0.5 })
	stage:Sound("SmallClap", THERE)
	stage:Sound("Turn", ACROSS)
	stage:Smear(HERS, "LeftFoot", ACROSS - 0.08, 0.24, color)
	stage:Draw(ACROSS, 0.12, Marks.burst({ PAPER, color }, 0.34, { Count = 11 }), CHEST)
	stage:Shake(ACROSS, Vector3.new(0.35, 0.1, 0), 0.25, -4)
	stage:Whip(ACROSS + 0.02, 0.3, 0)
	stage:Rim(HERS, color, { Side = 1 })
	stage:Rim(2, PAPER, { Side = -1 })
	stage:Grade(Props.Evening)
	Props.column(stage, THERE, Vector3.new(0, 10.6, -7.6), color)
	Props.wind(stage, Vector3.new(0, 12, 4))
	stage:Each(function(t)
		local u = Look.out((t - ACROSS) / 0.6)
		stage:Place(1, Props.AWAY)
		if stage.Close then
			stage:Place(HERS, if t < THERE then Props.AWAY else CFrame.new(0, 10.4, -7.8 + 0.8 * u) * Props.FACING)
		end
		stage:Place(2, CFrame.new(0, 10.2 + 0.6 * math.sin(t * 3), -5 + 8 * u) * Props.FACING)
	end)
end

local DOWN = 1 -- both feet, and with it the floor

local function ours(stage: Stage)
	Props.join(stage)
	local short = stage.Seconds < 1.15
	stage:Impact(DOWN, Impacts.both(CHEST, -70))
	stage:Pose(1, "StompsDown", { Fade = 0, Speed = 1.1 })
	stage:Pose(HERS, "StompsDown", { Fade = 0, Speed = 1.1, Mirror = true, From = 0.04 })
	stage:Pose(2, "Struck", { Fade = 0, Speed = 0.3 })
	stage:Sound("QueenBack", 0.5)
	stage:Sound("LastTurn", DOWN)
	stage:Shake(DOWN, Vector3.new(0.1, 0.8, 0), 0.4, 5)
	Props.rims(stage)
	stage:Grade(Props.Evening)
	for _, index in { 1, HERS } do
		stage:Smear(index, "LeftFoot", 0.62, 0.36, Props.colorOf(stage, index))
	end
	Air.dust(stage, DOWN, Vector3.new(0, 0, -4), 10, { Count = 26, Size = 1.2 })
	Air.shock(stage, DOWN, Vector3.new(0, 0.3, -4), 24, PAPER, 0.35)
	Air.shatter(stage, DOWN, Vector3.new(0, 0, -4), 4.6, { Hang = 0.3 })
	Props.ring(stage, DOWN, Vector3.new(0, 0, -4), 2, 15, 5, 0.45)
	Props.wind(stage, function(t)
		return Vector3.new(0, if t > 0.6 and t < DOWN then 70 else 6, 3)
	end)
	stage:Once(DOWN, function()
		Fx.crack(stage.Origin * Vector3.new(0, 0, -4), 8)
	end)
	stage:Each(function(t)
		-- They hang for a moment, then nothing hangs any more.
		local u = math.clamp((t - 0.6) / (DOWN - 0.6), 0, 1) ^ 2.2
		local y = 13.6 * (1 - u)
		stage:Place(
			2,
			CFrame.new(0, y * 0.98, -3.4 - 0.6 * u)
				* Props.FACING
				* CFrame.Angles(math.rad(-70 * math.min(1, t * 3)), 0, 0)
		)
		stage:Place(1, CFrame.new(-1.1, y + 2.6, -4.4 + 0.4 * u))
		if stage.Close then
			stage:Place(HERS, CFrame.new(1.1, y + 2.6, -4.4 + 0.4 * u))
		end
	end)
	if short then
		stage:Whip(0.5, 0.3, 90)
	end
end

-- Frames of the pose TurnedAway: hand to hand at 22, and neither of them looks.
local MEET = 22 / 60

local function perfect(stage: Stage)
	Props.join(stage)
	Props.sideBySide(stage, CFrame.new(-1.3, 0, 1))
	Props.bothPose(stage, "TurnedAway", { Fade = 0 })
	stage:Sound("HighFive", MEET)
	stage:Sound("Cheer", MEET + 0.1)
	stage:Shake(MEET, Vector3.new(0, 0.12, 0), 0.16, 2)
	Props.rims(stage)
	stage:Focus(7, 5, 0.5)
	stage:Grade(Props.Evening)
	Props.wind(stage, Vector3.new(1, 0, 7))
	Air.dust(stage, -0.3, Vector3.new(0, 0, 9), 8, { Count = 14 })
	Air.shock(stage, MEET, Vector3.new(0, 5.4, 0.6), 5, PAPER, 0.2, CFrame.Angles(0, 0, math.pi / 2))
	Props.sparks(stage, Vector3.new(0, 4, 1), Vector3.new(0, 1.6, 0), Look.Brass, MEET)
	Props.eachVictim(stage, function(index)
		stage:Pose(index, "Struck", { Fade = 0, From = 0.5, Speed = 0.1 })
	end)
	stage:Each(function()
		stage:Place(2, Props.AWAY)
	end)
end

return { Mine = mine, Yours = yours, Ours = ours, Perfect = perfect }

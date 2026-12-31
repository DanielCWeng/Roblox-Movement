--!strict
-- Oh No. Our Queen, shot by shot: too high, whose fault was that, and there she is. docs/v3/scenes/botez.md

local Air = require("../../../Scenes/Air")
local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Impacts = require("./Impacts")
local Look = require("../Look")
local Props = require("./Props")
local Things = require("../Props")

type Stage = ClientTypes.Stage

local PINK, TEAL, PAPER = Look.Pink, Look.Teal, Look.Paper
local HERS = Props.HERS
local THEM = CFrame.new(0, 0, -14)
local HALF = Things.QueenHeight / 2
local MIDDLE = Props.BESIDE / 2

-- Lying across their hands, her crown to the right.
local ACROSS = CFrame.Angles(0, 0, math.rad(-90)) * CFrame.new(0, -HALF, 0)

-- Frames of the pose TooHigh: down until 16, thrown at 34.
local LIFTED, THROWN = 16 / 60, 34 / 60
local LOW, HIGH = 2.7, 6.9 -- studs: her middle in their hands

local function tooHigh(stage: Stage)
	Props.join(stage)
	Props.sideBySide(stage)
	Props.bothPose(stage, "TooHigh", { Fade = 0.08 })
	stage:Sound("Rises")
	stage:Sound("QueenAway", THROWN)
	stage:Shake(THROWN, Vector3.new(0, 0.3, 0), 0.25, 3)
	stage:Grade(Props.Evening)
	Props.rims(stage)
	Props.wind(stage, function(t)
		return Vector3.new(0, if t > THROWN then 22 * math.exp(-(t - THROWN) * 3) else -4, 5)
	end)
	Air.dust(stage, THROWN, Vector3.new(MIDDLE, 0, 0), 7, { Count = 16 })
	Props.sparks(stage, Vector3.new(MIDDLE, 7, 0), Vector3.new(0, 6, 0), PINK, THROWN)
	Props.eachVictim(stage, function(index)
		stage:Place(index, Props.AWAY)
	end)
	if not stage.Close then
		return
	end
	local queen = Props.put(stage, Things.queen())
	stage:Each(function(t)
		Props.eachVictim(stage, function(index)
			stage:Place(index, Props.AWAY)
		end)
		local y = LOW + (4.9 - LOW) * Look.smooth(t / LIFTED)
		y += (HIGH - 4.9) * Look.smooth((t - LIFTED) / (THROWN - LIFTED))
		local since = math.max(0, t - THROWN)
		-- Up and up: for them it is a throw, for the lens a goodbye.
		queen(
			CFrame.new(MIDDLE, y + 62 * since - 12 * since * since, -0.9 - since * 3)
				* CFrame.Angles(since * 9, 0, since * 3)
				* ACROSS
		)
	end)
end

local LOOK_UP = 1.12

local function whoseFault(stage: Stage)
	Props.join(stage)
	Props.sideBySide(stage)
	Props.bothPose(stage, "ItWasHer", { Fade = 0 })
	stage:Pose(HERS, "ItWasHer", { Fade = 0.05, At = 0.06, Mirror = true })
	Props.bothPose(stage, "LookUp", { At = LOOK_UP, Fade = 0.12, From = 0.2 })
	stage:Face(1, "Shock", LOOK_UP + 0.1)
	stage:Face(HERS, "Shock", LOOK_UP + 0.16)
	stage:Sound("Bicker", 0.12)
	stage:Sound("Cricket", 0.62)
	stage:Sound("QueenBack", LOOK_UP + 0.02)
	stage:Grade(Props.Evening)
	Props.rims(stage)
	Props.wind(stage, Vector3.new(2, 0, 4))
	stage:Focus(5.4, 4, 0.5)
	Props.eachVictim(stage, function(index)
		stage:Place(index, Props.AWAY)
	end)
	if not stage.Close then
		return
	end
	-- Her shadow crosses both of them on its way to somebody else.
	local queen = Props.put(stage, Things.queen())
	stage:Each(function(t)
		Props.eachVictim(stage, function(index)
			stage:Place(index, Props.AWAY)
		end)
		local u = (t - LOOK_UP) / (stage.Seconds - LOOK_UP)
		queen(
			if u < 0
				then Props.AWAY
				else CFrame.new(MIDDLE, 26 - 8 * u, 16 - 34 * u) * CFrame.Angles(u * 5, 0, 0) * CFrame.new(
					0,
					-HALF,
					0
				)
		)
	end)
end

local HITS = 0.3 -- seconds into the shot; with the first two that is the mark Hit

local function thereSheIs(stage: Stage)
	Props.join(stage)
	Props.sideBySide(stage)
	stage:Impact(HITS, Impacts.queenDown({ Of = 2, Part = "Head" }))
	Props.bothPose(stage, "Peeps", { At = HITS + 0.04, Fade = 0.06 })
	stage:Pose(2, "LookUp", { From = 0.4, Fade = 0 })
	stage:Pose(2, "Struck", { At = HITS, Fade = 0, Speed = 0.7 })
	stage:Sound("QueenLandsOn", HITS)
	stage:Shake(HITS, Vector3.new(0.1, 0.8, 0), 0.5, 5)
	stage:Grade(Props.Evening)
	stage:Rim(1, PINK, { Side = -1, Width = 0.08 })
	stage:Rim(HERS, TEAL, { Side = 1, Width = 0.08 })
	stage:Rim(2, PAPER, { Side = 1 })
	Props.wind(stage, function(t)
		return Vector3.new(0, 0, if t < HITS then 3 else 34 * math.exp(-(t - HITS) * 3))
	end)
	Air.dust(stage, HITS, THEM.Position, 11, { Count = 30, Size = 1.3 })
	Air.shock(stage, HITS, THEM.Position + Vector3.new(0, 0.3, 0), 26, PAPER, 0.4)
	Air.shatter(stage, HITS, THEM.Position, 5, { Hang = 0.35 })
	Props.ring(stage, HITS, THEM.Position, 3, 16, 5, 0.5)
	stage:Once(HITS, function()
		Fx.crack(stage.Origin * THEM.Position, 9)
	end)
	stage:Each(function(t)
		local after = Look.out((t - HITS) / 0.6)
		-- Out from under her, flat over the floor, towards the lens.
		stage:Place(2, CFrame.new(-3.6 * after, 0, -14 - 3.4 * after) * Props.FACING)
	end)
	if not stage.Close then
		return
	end
	local queen = Props.put(stage, Things.queen())
	stage:Each(function(t)
		if t < HITS then
			local u = t / HITS
			queen(THEM * CFrame.new(0, 60 * (1 - u) ^ 1.3 + 3, 0) * CFrame.Angles(math.pi * (1 - u) * 1.5, 0, 0))
		else
			-- She stands there as if nothing had happened, a little crooked.
			local since = t - HITS
			queen(
				THEM
					* CFrame.new(0, -0.5, 0)
					* CFrame.Angles(0.02, 0, 0.09 * math.exp(-since * 5) * math.cos(since * 24) + 0.05)
			)
		end
	end)
end

return { ["Too high"] = tooHigh, ["Whose fault"] = whoseFault, ["There she is"] = thereSheIs }

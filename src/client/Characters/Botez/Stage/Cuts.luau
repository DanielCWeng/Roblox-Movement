--!strict
-- Their signature cuts, a second or two each. When they play: server/Fight/Cuts. docs/v3/scenes/botez.md

local Air = require("../../../Scenes/Air")
local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Impacts = require("./Impacts")
local Look = require("../Look")
local Marks = require("../../../Scenes/Marks")
local Props = require("./Props")
local Things = require("../Props")

type Stage = ClientTypes.Stage

local PINK, TEAL, PAPER = Look.Pink, Look.Teal, Look.Paper
local HERS = Props.HERS
local CHEST = { Of = 2, Part = "UpperTorso" }

local function light(stage: Stage)
	Props.rims(stage)
	stage:Rim(2, PAPER, { Side = 1 })
	stage:Grade(Props.Evening)
end

-- A small burst where a blow lands that isn't the last one.
local function tap(stage: Stage, at: number, index: number, name: string)
	local color = Props.colorOf(stage, index)
	stage:Draw(at, 0.1, Marks.burst({ PAPER, color }, 0.3, { Count = 9 }), CHEST)
	stage:Sound(name, at)
	stage:Shake(at, Vector3.new(if index == 1 then 0.16 else -0.16, 0.05, 0), 0.16, if index == 1 then 2 else -2)
end

------------------------------------------------------------------------------------------------
-- Strike: one from the left, one from the right, and one from both
------------------------------------------------------------------------------------------------

local LEFT, RIGHT, LAST = 0.24, 0.44, 0.76

local function leftAndRight(stage: Stage)
	Props.join(stage)
	stage:Strike(1, "M1_1", LEFT, { Fade = 0 })
	stage:Strike(HERS, "M1_2", RIGHT, { Fade = 0 })
	stage:Strike(1, "M1_4", LAST, { Fade = 0.05 })
	stage:Strike(HERS, "M1_4", LAST, { Fade = 0.05, Mirror = true })
	stage:Pose(2, "HitLeft", { At = LEFT, Fade = 0 })
	stage:Pose(2, "HitRight", { At = RIGHT, Fade = 0 })
	stage:Pose(2, "Struck", { At = LAST, Fade = 0, Speed = 0.5 })
	tap(stage, LEFT, 1, "Turn")
	tap(stage, RIGHT, HERS, "Turn")
	stage:Impact(LAST, Impacts.both(CHEST, 82))
	stage:Sound("LastTurn", LAST)
	stage:Shake(LAST, Vector3.new(0.1, 0.5, 0), 0.35, 4)
	light(stage)
	Air.dust(stage, LAST, Vector3.new(0, 0, -4.6), 7, { Count = 18 })
	Props.ring(stage, LAST, Vector3.new(0, 0, -4.6), 1.6, 8, 4, 0.4)
	Props.column(stage, RIGHT - 0.16, Vector3.new(0, 0, -9.2), Props.colorOf(stage, HERS))
	Props.sparks(stage, Vector3.new(0, 4, -4.6), Vector3.new(0, 2, 0), PAPER, LAST)
	Props.wind(stage, Vector3.new(4, 0, 6))
	stage:Each(function(t)
		local after = Look.out((t - LAST) / 0.55)
		stage:Place(1, CFrame.new(0, 0, -0.9))
		if stage.Close then
			stage:Place(HERS, if t < RIGHT - 0.16 then Props.AWAY else CFrame.new(0, 0, -8.4) * Props.FACING)
		end
		stage:Place(2, CFrame.new(-1.4 * after, 4.4 * after, -4.6) * Props.FACING)
	end)
end

------------------------------------------------------------------------------------------------
-- Answer: they hit where she was
------------------------------------------------------------------------------------------------

local SWINGS, BEHIND = 0.4, 0.78

local function notThere(stage: Stage)
	Props.join(stage)
	local own, hers = Props.colorOf(stage, 1), Props.colorOf(stage, HERS)
	stage:Strike(2, "M1_2", SWINGS, { Fade = 0, Speed = 0.8 })
	stage:Pose(2, "LookAround", { At = SWINGS + 0.2, Fade = 0.12 })
	stage:Pose(2, "Struck", { At = BEHIND, Fade = 0, Speed = 0.55 })
	stage:Face(2, "Fierce")
	stage:Face(2, "Shock", SWINGS + 0.08)
	stage:Pose(1, "Clap", { Fade = 0, From = 0, Speed = 0.35 })
	stage:Strike(HERS, "M1_4", BEHIND, { Fade = 0 })
	stage:Sound("SmallClap", SWINGS - 0.08)
	stage:Impact(BEHIND, Impacts.blow({ Of = 2, Part = "UpperTorso" }, hers, 8))
	stage:Sound("LastTurn", BEHIND)
	stage:Twos(0, SWINGS - 0.12)
	stage:Shake(BEHIND, Vector3.new(0.4, 0.15, 0), 0.3, -4)
	light(stage)
	Props.column(stage, SWINGS - 0.06, Vector3.zero, own)
	Props.column(stage, SWINGS - 0.02, Vector3.new(0, 0, -8.4), hers)
	Air.dust(stage, BEHIND, Vector3.new(0, 0, -5), 6, { Count = 16, Way = Vector3.new(0, 0.1, 1) })
	Props.sparks(stage, Vector3.new(0, 4, -5), Vector3.new(0, 1, 3), PAPER, BEHIND)
	Props.wind(stage, Vector3.new(3, 0, 8))
	stage:Each(function(t)
		local after = Look.out((t - BEHIND) / 0.55)
		stage:Place(1, if t < SWINGS - 0.06 then CFrame.identity else Props.AWAY)
		if stage.Close then
			stage:Place(HERS, if t < SWINGS - 0.02 then Props.AWAY else CFrame.new(0, 0, -8.4) * Props.FACING)
		end
		stage:Place(2, CFrame.new(0, 1.2 * after * (1.4 - after), -4.6 + 5.4 * after) * Props.FACING)
	end)
end

------------------------------------------------------------------------------------------------
-- LastHit: one each
------------------------------------------------------------------------------------------------

local ONE, TWO = 0.22, 0.5

local function oneEach(stage: Stage)
	Props.join(stage)
	stage:Strike(1, "M1_2", ONE, { Fade = 0, Speed = 1.2 })
	stage:Pose(1, "TurnedAway", { At = 0.72, Fade = 0.12, Speed = 1.2 })
	stage:Strike(HERS, "M1_4", TWO, { Fade = 0, Mirror = true })
	stage:Pose(HERS, "TurnedAway", { At = 0.72, Fade = 0.12, Speed = 1.2, Mirror = true })
	stage:Pose(2, "HitLeft", { At = ONE, Fade = 0 })
	stage:Pose(2, "Struck", { At = TWO, Fade = 0, Speed = 0.55 })
	tap(stage, ONE, 1, "Turn")
	stage:Impact(TWO, Impacts.blow(CHEST, Props.colorOf(stage, HERS), -14))
	stage:Sound("LastTurn", TWO)
	stage:Sound("HighFive", 0.72 + 22 / 60 / 1.2)
	stage:Shake(TWO, Vector3.new(0.4, 0.2, 0), 0.3, 4)
	light(stage)
	Air.dust(stage, TWO, Vector3.new(0, 0, -5), 6, { Count = 16, Way = Vector3.new(0, 0.1, -1) })
	Props.column(stage, ONE + 0.04, Vector3.new(2.6, 0, -0.6), Props.colorOf(stage, HERS))
	Props.sparks(stage, Vector3.new(1, 4, -3), Vector3.new(0, 1, -3), PAPER, TWO)
	Props.wind(stage, Vector3.new(5, 0, 12))
	stage:Each(function(t)
		local after = Look.out((t - TWO) / 0.6)
		local back = Look.smooth((t - 0.66) / 0.2)
		stage:Place(1, CFrame.new(0, 0, -0.8 + 0.8 * back))
		if stage.Close then
			local steps = CFrame.new(2.6 - 0.8 * (1 - back), 0, -0.6 + 0.6 * back)
				* CFrame.Angles(0, math.rad(22) * (1 - back), 0)
			stage:Place(HERS, if t < ONE + 0.04 then Props.AWAY else steps)
		end
		stage:Place(2, CFrame.new(-2.4 * after, 1.4 * after * (1.3 - after), -4.8 - 6.4 * after) * Props.FACING)
	end)
end

------------------------------------------------------------------------------------------------
-- Entrance and Victory
------------------------------------------------------------------------------------------------

local MIDDLE = Props.BESIDE / 2
local THROUGH = 34 / 60 -- in the pose Entrance: the door gives them up

-- A door frame with nothing round it, just wide enough for one and a half.
local function door(stage: Stage)
	local frame = {}
	local function add(size: Vector3, at: CFrame, color: Color3, glows: boolean?)
		table.insert(
			frame,
			Build.part(
				"Block",
				size,
				at,
				color,
				{ Material = if glows then Enum.Material.Neon else nil, Shadow = false }
			)
		)
	end
	for side = -1, 1, 2 do
		add(Vector3.new(0.5, 7.4, 0.9), CFrame.new(side * 1.95, 3.7, 0), Look.Ink)
		add(Vector3.new(0.14, 7.2, 0.2), CFrame.new(side * 1.72, 3.6, -0.42), if side < 0 then PINK else TEAL, true)
	end
	add(Vector3.new(4.4, 0.6, 0.9), CFrame.new(0, 7.6, 0), Look.Ink)
	add(Vector3.new(3.4, 0.14, 0.2), CFrame.new(0, 7.28, -0.42), PAPER, true)
	return Props.put(stage, Build.model("Door", frame))
end

local function throughOneDoor(stage: Stage)
	Props.join(stage)
	Props.bothPose(stage, "Entrance", { Fade = 0 })
	stage:Sound("Bicker", 0.02)
	stage:Sound("Shove", THROUGH)
	stage:Sound("HighFive", 66 / 60)
	stage:Shake(THROUGH, Vector3.new(0, 0.2, 0), 0.25, 3)
	light(stage)
	Air.dust(stage, THROUGH, Vector3.new(MIDDLE, 0, -0.6), 5, { Count = 12 })
	Props.sparks(stage, Vector3.new(MIDDLE, 4, 0), Vector3.new(0, 1.2, 0), PINK, THROUGH)
	Props.wind(stage, function(t)
		return Vector3.new(1, 0, if t < THROUGH then 2 else 4 + 26 * math.exp(-(t - THROUGH) * 5))
	end)
	if not stage.Close then
		return
	end
	local frame = door(stage)
	stage:Each(function(t)
		local out = Look.out((t - THROUGH) / 0.35)
		local shakes = if t < THROUGH then math.sin(t * 38) * 0.05 else 0
		frame(CFrame.new(MIDDLE, 0, 1.6) * CFrame.Angles(0, 0, shakes * 0.4 + 0.1 * out * math.exp(-out * 2)))
		local half = 0.72 + (MIDDLE - 0.72) * out
		stage:Place(1, CFrame.new(MIDDLE - half + shakes, 0, 1.4 - 1.4 * out))
		stage:Place(HERS, CFrame.new(MIDDLE + half + shakes, 0, 1.4 - 1.4 * out))
	end)
end

local function iDidThat(stage: Stage)
	Props.join(stage)
	Props.sideBySide(stage)
	Props.bothPose(stage, "Win", { Fade = 0, Speed = 1.5 })
	stage:Sound("Win", 0.1)
	stage:Sound("Bicker", 0.6)
	light(stage)
	Props.wind(stage, Vector3.new(2, 0, 5))
	Props.sparks(stage, Vector3.new(MIDDLE, 4, 0), Vector3.new(0.4, 1, 0), Look.Brass)
	Props.ring(stage, 0.16, Vector3.new(MIDDLE, 0, 0), 2, 9, 2.4, 0.5)
	-- What it was all about stands behind them and says nothing.
	if stage.Close then
		local queen = Props.put(stage, Things.queen())
		stage:Each(function()
			queen(CFrame.new(MIDDLE, 0, 4.6))
		end)
	end
end

-- Two of them on the floor, side by side, and between them the only thing they agree on. Then the queen falls over.
local POINTS, TIPS = 1.2, 2.2

local function herIdea(stage: Stage)
	Props.join(stage)
	Props.sideBySide(stage)
	Props.bothPose(stage, "Defeat", { Fade = 0 })
	stage:Sound("SisterFalls", 0.16)
	stage:Sound("Sad", 0.5)
	stage:Sound("Cricket", TIPS - 0.5)
	stage:Sound("Bicker", POINTS)
	stage:Sound("QueenLands", TIPS + 0.42)
	stage:Shake(TIPS + 0.42, Vector3.new(0, 0.3, 0), 0.3, 2)
	light(stage)
	stage:Grade({ Saturation = -0.3, Contrast = 0.16, Brightness = -0.03 })
	Air.dust(stage, 0.16, Vector3.new(MIDDLE, 0, 0), 5, { Count = 10 })
	Air.dust(stage, TIPS + 0.42, Vector3.new(MIDDLE + 4, 0, 4.6), 7, { Count = 14 })
	if stage.Close then
		local queen = Props.put(stage, Things.queen())
		stage:Each(function(t)
			local u = math.clamp((t - TIPS) / 0.42, 0, 1)
			local leans = math.sin(math.clamp(t - 1.5, 0, 0.7) * 9) * 0.03
			queen(CFrame.new(MIDDLE, 0, 4.6) * CFrame.Angles(0, 0, leans - u * u * math.rad(82)))
		end)
	end
end

return {
	Strike = { ["Left and right"] = leftAndRight },
	Answer = { ["Not there"] = notThere },
	LastHit = { ["One each"] = oneEach },
	Entrance = { ["Through one door"] = throughOneDoor },
	Victory = { ["I did that"] = iDidThat },
	Defeat = { ["Her idea"] = herIdea },
}

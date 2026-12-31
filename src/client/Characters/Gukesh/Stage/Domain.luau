--!strict
-- The First Board, shot by shot: a hand laid on the air, and the street is the bottom of a well. docs/v3/scenes/gukesh.md

local Air = require("../../../Scenes/Air")
local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Court = require("../World/Court")
local Fx = require("../../../Fx/Fx")
local Look = require("../Look")
local Props = require("./Props")

type Stage = ClientTypes.Stage
type Body = ClientTypes.Body

local GOLD, PAPER = Look.Gold, Look.Paper

------------------------------------------------------------------------------------------------
-- Eyes closed. Frames of the pose Domain: the hand comes down on 48
------------------------------------------------------------------------------------------------

local LAID = 48 / 60
local TILES, TILE = 4, 2.6 -- so many squares to each side of him, and how wide one is
local SPREADS = 0.035 -- seconds from one ring of squares to the next

-- The street turns into the court, square by square, from his feet outward.
local function tiles(stage: Stage)
	for x = -TILES, TILES do
		for z = -TILES, TILES do
			local away = math.max(math.abs(x), math.abs(z))
			local part = Build.part(
				"Block",
				Vector3.one * 0.05,
				stage.Origin * Props.AWAY,
				if (x + z) % 2 == 0 then Court.Sandstone else Court.Marble,
				{ Anchored = true, Shadow = false }
			)
			part.Parent = stage.Folder
			stage.Maid:Add(part)
			stage:Each(function(t)
				local up = math.clamp((t - LAID - away * SPREADS) / 0.16, 0, 1)
				if up <= 0 then
					part.CFrame = stage.Origin * Props.AWAY
					return
				end
				-- Each comes up a little too far and settles.
				local over = math.sin(up * math.pi) * 0.5
				part.Size = Vector3.new(TILE - 0.12, 0.3, TILE - 0.12) * Vector3.new(up, 1, up)
				part.CFrame = stage.Origin * CFrame.new(x * TILE, over - 0.08, z * TILE)
			end)
		end
	end
end

local function eyesClosed(stage: Stage)
	stage:Pose(1, "Domain", { Fade = 0.06 })
	stage:Sound("Inhale", 0.05)
	stage:Sound("HandLaid", LAID)
	Props.eachVictim(stage, function(index)
		stage:Pose(index, "LookAround", { At = 0.4 })
	end)
	stage:Rim(1, GOLD, { Side = 1 })
	stage:Grade(Props.Dusk)
	stage:Shake(LAID, Vector3.new(0, 0.2, 0), 0.25, 2)
	Air.shock(stage, LAID, Vector3.new(0, 0.4, 0), 15, PAPER, 0.4)
	Props.sparks(stage, Vector3.new(0, 4, 0), Vector3.new(0, 1.2, 0), GOLD)
	tiles(stage)
end

------------------------------------------------------------------------------------------------
-- The court. In these shots the room is the one they are in from now on
------------------------------------------------------------------------------------------------

local function downTheSteps(stage: Stage)
	stage:Sound("StepsPass")
	stage:Grade({ Contrast = 0.12 })
	if stage.Close then
		stage:World("Well") -- while the others are being taken along, there is nothing to see but this
		stage:Whip(stage.Seconds - 0.16, 0.16, 90)
	end
end

local ROW_FROM, ROW_TO = 0.35, 1.35 -- seconds: the first and the last of the foot soldiers stamp
local function theCourt(stage: Stage)
	stage:Pose(1, "OnBoard", { Fade = 0 })
	stage:Sound("CourtOpens")
	stage:Rim(1, GOLD, { Side = 1, Width = 0.12 })
	stage:Grade({ Contrast = 0.12 })
	Air.motes(
		stage,
		Vector3.new(0, 14, -10),
		Vector3.new(60, 26, 60),
		{ Count = 46, Size = 0.16, Color = Court.Lamp, Glow = true, Wind = Vector3.new(0.6, 0.7, 0) }
	)
	-- 20 studs of "lift" are shared out along the row: each is down 2 later than the one before it.
	Props.arm(stage, "Foot", function(t)
		return 20 * (1 - math.clamp((t - ROW_FROM) / (ROW_TO - ROW_FROM), 0, 1))
	end)
	for i = 0, 7 do
		stage:Sound("FootStrikes", ROW_FROM + 0.1 + (ROW_TO - ROW_FROM) * i / 8)
	end
	Props.eachVictim(stage, function(index)
		stage:Pose(index, "LookAround")
	end)
end

local ELEPHANT, HORSE, CHARIOT = 0.42, 0.98, 1.24
-- On the board for this one picture, side by side and turned a little to the one who looks.
local function stands(x: number, degrees: number): CFrame
	return CFrame.new(x, 0, -37.5) * CFrame.Angles(0, math.rad(180 + degrees), 0)
end
local function dropsAt(at: number): (t: number) -> number
	return function(t)
		return if t >= at then 0 else 34 * (1 - math.clamp((t - at + 0.34) / 0.34, 0, 1) ^ 2)
	end
end

local function theFourArms(stage: Stage)
	stage:Grade({ Contrast = 0.12 })
	Props.arm(stage, "Elephant", dropsAt(ELEPHANT), stands(-22.5, -24))
	Props.arm(stage, "Horse", dropsAt(HORSE), stands(7.5, 18))
	Props.arm(stage, "Chariot", dropsAt(CHARIOT), stands(37.5, 34))
	stage:Sound("ArmsStand", ELEPHANT)
	stage:Sound("HorseStrikes", HORSE)
	stage:Sound("FootStrikes", CHARIOT)
	stage:Shake(ELEPHANT, Vector3.new(0.1, 0.5, 0), 0.4, 3)
	stage:Shake(HORSE, Vector3.new(0, 0.2, 0), 0.25, -2)
end

-- Whoever is watching stands on a square, and it is the square that is meant.
local ALONE = CFrame.new(0, 0, -16) * Props.FACING
local CLOSES = { 0.25, 0.6, 0.95 }
local function yourSquare(stage: Stage)
	local shown = 2
	for index, body in stage.Cast :: { [number]: Body } do
		if index > 2 and body.IsLocal then
			shown = index
		end
	end
	stage:Pose(shown, "LookAround", { Fade = 0 })
	stage:Pose(shown, "LookUp", { At = 0.95, Fade = 0.14 })
	stage:Face(shown, "Shock", 0.95)
	stage:Rim(shown, GOLD, { Side = 1 })
	stage:Each(function()
		Props.eachVictim(stage, function(index)
			if index ~= shown then
				stage:Place(index, Props.AWAY)
			end
		end)
		stage:Place(shown, ALONE)
	end)
	-- One, two, three squares round them, each closer than the one before.
	for i, at in CLOSES do
		local half = 9.5 - i * 2.4
		stage:Sound("PieceBack", at)
		for side = 0, 3 do
			local turned = CFrame.Angles(0, math.rad(90 * side), 0)
			local from, to = turned * Vector3.new(-half, 0.12, -half), turned * Vector3.new(half, 0.12, -half)
			local middle = Vector3.new(0, 0, -16)
			Props.line(stage, middle + from, middle + to, 0.5, at, 0.14, nil, if i == 3 then PAPER else GOLD)
		end
	end
	-- And something very large comes between them and the light.
	local shadow = Build.part(
		"Block",
		Vector3.one * 0.05,
		stage.Origin * Props.AWAY,
		Look.Ink,
		{ Anchored = true, Shadow = false }
	)
	shadow.Parent = stage.Folder
	stage.Maid:Add(shadow)
	stage:Each(function(t)
		local grown = Props.smooth((t - 0.9) / (stage.Seconds - 0.9))
		local side = math.max(0.05, 30 * grown)
		shadow.Size = Vector3.new(side, 0.06, side)
		shadow.CFrame = stage.Origin * CFrame.new(0, 0.06, -16)
		shadow.Transparency = 1 - 0.55 * grown
	end)
	stage:Sound("ElephantComes", 0.85)
end

local function handBack(stage: Stage)
	stage:Once(0.05, function()
		Look.box(stage.Origin.Position, 5, 5, 0.4)
		Fx.dust(stage.Origin.Position, 4)
	end)
end

return {
	["Eyes closed"] = eyesClosed,
	["Down the steps"] = downTheSteps,
	["The court"] = theCourt,
	["The four arms"] = theFourArms,
	["Your square"] = yourSquare,
	["Hand back"] = handBack,
}

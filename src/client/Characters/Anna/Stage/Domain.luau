--!strict
-- The Meadow, shot by shot: she calls, the grass is mown, and there is a sun that has no intention of going down. docs/v3/scenes/anna.md

local Air = require("../../../Scenes/Air")
local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Evening = require("../World/Evening")
local Fx = require("../../../Fx/Fx")
local Light = require("../../../Scenes/Light")
local Look = require("../Look")
local Marks = require("../../../Scenes/Marks")
local Moves = require("../Cow/Moves")
local Props = require("./Props")

type Stage = ClientTypes.Stage

local PAPER = Look.Milk
local TALL = Color3.fromRGB(96, 146, 64)
local CELL, LANES = 10, 8
local P: any = Moves.Poses

-- She calls them in the way it is done up there: a hand at her mouth, very high and very far. Frames of the pose Domain.
local CALLS = 40 / 60

local function sheCalls(stage: Stage)
	Props.ride(stage, "Domain", { Fade = 0.1 })
	stage:Sound("Rises", 0.1)
	stage:Sound("SceneBell", CALLS)
	Props.eachVictim(stage, function(index)
		stage:Pose(index, "LookAround", { At = 0.5 })
	end)
	stage:Rim(1, Look.Moon, { Side = 1 })
	stage:Grade(Props.Evening)
	Props.wind(stage, function(t)
		return Vector3.new(3, 0, if t < CALLS then 5 else 24)
	end)
	for i = 0, 2 do
		Props.moo(stage, CALLS + i * 0.17, Vector3.zero, 3, 26, 1.6, 0.5)
	end
	stage:Shake(CALLS, Vector3.new(0, 0.12, 0), 0.4, 2)
	Props.sparks(stage, Vector3.new(0, 5, 0), Vector3.new(1, 1.4, 0), Look.Moon)
	stage:Draw(CALLS, 0.14, Marks.lines(PAPER, { Inner = 0.8, Wide = 0.05, Count = 34 }))
end

-- Nobody is there. One lane after the other falls, from here to the lake, and what was a field is a board.
local LIGHT = "Mown"
local FIRST, EACH, TAKES = 0.1, 0.085, 0.42

local function mown(stage: Stage)
	Props.alone(stage)
	stage:Sound("Meadow", 0)
	stage:Sound("Swings", FIRST)
	stage:Sound("Swings", FIRST + 0.3)
	stage:Sound("SceneBellBig", 0.85)
	if not stage.Close then
		return
	end
	-- We see the meadow half a second before we are in it: until then the server may still say that nobody came along.
	Light.push(LIGHT, Evening)
	stage.Maid:Add(function()
		Light.pop(LIGHT)
	end)
	local reach = LANES * CELL / 2
	local strips: { { Part: BasePart, X: number, At: number } } = {}
	for lane = 1, LANES do
		local part = Build.part("Block", Vector3.one, stage.Origin, TALL, {
			Material = Enum.Material.Grass,
			Anchored = true,
			Shadow = false,
		})
		part.Parent = stage.Folder
		stage.Maid:Add(part)
		strips[lane] = { Part = part, X = (lane - 0.5 - LANES / 2) * CELL, At = FIRST + (LANES - lane) * EACH }
	end
	stage:Each(function(t)
		for _, strip in strips do
			local u = math.clamp((t - strip.At) / TAKES, 0, 1)
			local long = reach * 2 * (1 - u)
			strip.Part.Size = Vector3.new(CELL, 2.4, math.max(0.05, long))
			strip.Part.CFrame = stage.Origin * CFrame.new(strip.X, if u >= 1 then -30 else 1, -reach + long / 2)
		end
	end)
	Air.motes(stage, Vector3.new(4, 4, 10), Vector3.new(40, 8, 50), {
		Count = 60,
		Size = 0.22,
		Color = Color3.fromRGB(176, 214, 112),
		Wind = Vector3.new(2, 3, -26),
	})
	stage:Shake(0.85, Vector3.new(0, 0.12, 0), 0.25, 1)
end

-- Very small, on a very big board. Three others cross it because they feel like it.
local function midnight(stage: Stage)
	Props.ride(stage, "Idle", { Fade = 0 }, function()
		return CFrame.new(0, 0, 8)
	end)
	stage:Sound("SceneHooves", 0.3)
	stage:Sound("SceneShortMoo", 1.3)
	stage:Rim(1, Look.Moon, { Side = 1 })
	stage:Grade({ Contrast = 0.06, Saturation = 0.08 })
	Props.wind(stage, Vector3.new(4, 0, 2))
	Props.alone(stage)
	for i = 1, 3 do
		local side = CFrame.Angles(0, math.rad(-90), 0)
		Props.cow(stage, { Simple = true, Coat = i }, function(t)
			return { At = CFrame.new(-46 + t * 34 - i * 8, 0, -22 - i * 3.4) * side, Speed = 34 }
		end)
	end
	Air.motes(stage, Vector3.new(0, 10, -8), Vector3.new(80, 20, 70), {
		Count = 70,
		Size = 0.16,
		Color = Look.Moon,
		Glow = true,
		Wind = Vector3.new(1.4, 0.4, 0),
	})
end

-- The two of them look into the camera. One is delighted.
local function weAreUp(stage: Stage)
	local at = CFrame.new(0, 0, 8)
	stage:Pose(1, "Hello:Riding", { Fade = 0, From = 0.1, Speed = 0.26 })
	stage:Face(1, "Grin")
	Props.cow(stage, Props.hers(), function(t)
		stage:Place(1, at)
		local look = Look.smooth((t - 0.5) / 0.3)
		return { At = at, Pose = Moves.blend(P.Rest, P.Looks, look * 0.7), Lids = 0.55 + 0.25 * look }
	end)
	stage:Sound("SceneShortMoo", 0.8)
	stage:Rim(1, Look.Moon, { Side = 1, Width = 0.1 })
	stage:Focus(9, 6, 0.5)
	stage:Grade({ Contrast = 0.06, Saturation = 0.08 })
	Props.wind(stage, Vector3.new(5, 0, 3))
	Props.alone(stage)
	Props.sparks(stage, Vector3.new(0, 5, 8), Vector3.new(1, 0.6, 0), Look.Moon)
end

-- Somebody stands on a square and feels it tremble. What is coming is still quite small.
local TREMBLES, RUNS = 0.15, 0.5
local THEM = CFrame.new(0, 0, -10)

local function yourLane(stage: Stage)
	local shown = 2
	for index, body in stage.Cast :: { [number]: any } do
		if index > 2 and index ~= Props.MOTHER and body.IsLocal then
			shown = index
		end
	end
	stage:Pose(shown, "LookAround", { Fade = 0, From = 0.1 })
	stage:Face(shown, "Shock", RUNS)
	stage:Sound("SceneBell", TREMBLES)
	stage:Sound("SceneHooves", RUNS)
	stage:Rim(shown, Look.Moon, { Side = 1, Width = 0.1 })
	stage:Shake(RUNS, Vector3.new(0, 0.1, 0), 0.7, 1)
	stage:Grade({ Contrast = 0.06, Saturation = 0.08 })
	stage:Each(function()
		Props.eachVictim(stage, function(index)
			if index ~= shown then
				stage:Place(index, Props.AWAY)
			end
		end)
		stage:Place(shown, THEM * Props.FACING)
	end)
	Props.cow(stage, { Coat = 2, Bell = true }, function(t)
		local since = math.max(0, t - RUNS)
		return {
			At = CFrame.new(0, 0, -44 + 26 * since) * Props.FACING,
			Speed = if since > 0 then 30 else 0,
			Pose = if since > 0 then nil else Moves.blend(P.Rest, P.Rears, Look.smooth(t / 0.3)),
		}
	end)
	if not stage.Close then
		return
	end
	local squares: { BasePart } = {}
	for i = 1, 5 do
		local part = Build.part(
			"Block",
			Vector3.new(CELL, 0.4, CELL),
			stage.Origin,
			Color3.fromRGB(255, 226, 120),
			{ Material = Enum.Material.Grass, Anchored = true, Shadow = false }
		)
		part.Parent = stage.Folder
		stage.Maid:Add(part)
		squares[i] = part
	end
	stage:Each(function(t)
		for i, part in squares do
			local on = t - TREMBLES - (5 - i) * 0.05
			local jump = if on > 0 then 0.1 + 0.3 * math.abs(math.sin(on * 22 + i * 2)) else -1
			part.CFrame = stage.Origin * CFrame.new(0, jump - 0.15, 5 - i * CELL)
		end
	end)
end

local function handBack(stage: Stage)
	stage:Once(0.05, function()
		Fx.dust(stage.Origin.Position, 5)
	end)
end

return {
	["She calls"] = sheCalls,
	["Mown"] = mown,
	["Midnight"] = midnight,
	["We are up"] = weAreUp,
	["Your lane"] = yourLane,
	["Hand back"] = handBack,
}

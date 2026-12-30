--!strict
-- His signature cuts. Slow, dark, and then one thing. When they play: server/Fight/Cuts. docs/v3/scenes/magnus.md

local Air = require("../../../Scenes/Air")
local ClientTypes = require("../../../ClientTypes")
local Impacts = require("./Impacts")
local Marble = require("../Marble")
local Props = require("./Props")

type Stage = ClientTypes.Stage

local IVORY, GOLD = Color3.fromRGB(238, 230, 212), Color3.fromRGB(214, 178, 92)
local SLAB = Color3.fromRGB(158, 150, 138) -- marble in the shade

-- How all of them look: colours almost gone, dust that hardly moves.
local function dim(stage: Stage, middle: Vector3)
	stage:Grade({ Saturation = -0.6, Contrast = 0.22, Brightness = -0.06 })
	Air.motes(
		stage,
		middle,
		Vector3.new(12, 8, 12),
		{ Wind = Vector3.new(0.3, 0.2, 0.1), Count = 34, Color = IVORY, Size = 0.09 }
	)
end

------------------------------------------------------------------------------------------------
-- Strike: Every Table
------------------------------------------------------------------------------------------------

local DOWN_AT = 0.45

local function bothFists(stage: Stage)
	stage:Slow(DOWN_AT - 0.08, 0.16, 0.12) -- up there, for one breath
	stage:Impact(DOWN_AT, Impacts.slam({ Of = 1, Part = "RightHand" }))
	stage:Strike(1, "TableQuake", DOWN_AT, { Fade = 0 })
	stage:Pose(2, "Stare", { Fade = 0 })
	stage:Pose(2, "Struck", { At = DOWN_AT, Speed = 0.4, Fade = 0.05 })
	stage:Face(2, "Shock")
	stage:Rim(1, IVORY, { Side = 1 })
	stage:Shake(DOWN_AT, Vector3.new(0, 0.7, 0), 0.3, 2)
	stage:Rim(2, GOLD, { Side = -1 })
	stage:Swell(0, DOWN_AT - 0.08)
	stage:Blow("SceneSlam", DOWN_AT)
	dim(stage, Vector3.new(0, 4, -4))
	Air.shatter(stage, DOWN_AT, Vector3.new(-1.6, 0, -6), 5, { Lift = 6, Hang = 0.5, Color = SLAB })
	Air.dust(stage, DOWN_AT, Vector3.new(0, 0, -2), 6, { Color = SLAB, Count = 10, Size = 1.2, Up = 0.5 })
	stage:Once(DOWN_AT, function()
		for side = -1, 1 do
			local from = stage.Origin * Vector3.new(side * 0.6, 0.06, -2)
			Marble.line(from, stage.Origin * Vector3.new(side * 3.4, 0.06, -15), 0.2, 1, IVORY)
		end
	end)
	stage:Each(function(t)
		-- The floor they stand on is no longer a floor.
		local u = Props.out((t - DOWN_AT) / 0.6)
		stage:Place(
			2,
			CFrame.new(-1.6, 3.6 * u, -6 - 1.6 * u) * CFrame.Angles(math.rad(12 * u), math.pi, math.rad(16 * u))
		)
	end)
end

------------------------------------------------------------------------------------------------
-- Answer: he wasn't even looking
------------------------------------------------------------------------------------------------

local STOPS_AT = 0.24

local function notToday(stage: Stage)
	stage:Impact(STOPS_AT, Impacts.answer(1, "RightHand"))
	stage:Pose(1, "Block", { Fade = 0 })
	stage:Pose(1, "Parry", { At = STOPS_AT - 0.05, Fade = 0, Speed = 0.3 })
	stage:Strike(2, "M1_2", STOPS_AT, { Fade = 0, Speed = 0.8 })
	stage:Pose(2, "GuardBreak", { At = STOPS_AT + 0.02, Speed = 0.4, Fade = 0.04 })
	stage:Twos(0, STOPS_AT - 0.06)
	stage:Face(1, "Smug")
	stage:Rim(1, IVORY, { Side = -1 })
	stage:Rim(2, GOLD, { Side = 1 })
	stage:Shake(STOPS_AT, Vector3.new(-0.18, 0, 0), 0.25, 2)
	stage:Sound("SceneTok", STOPS_AT)
	dim(stage, Vector3.new(0, 4, -2))
	stage:Each(function(t)
		stage:Place(2, CFrame.new(0, 0, -4.8 - 1.2 * Props.out((t - STOPS_AT) / 0.7)) * CFrame.Angles(0, math.pi, 0))
	end)
end

------------------------------------------------------------------------------------------------
-- LastHit: resigns
------------------------------------------------------------------------------------------------

local LAST_AT = 0.45

local function theLastMove(stage: Stage)
	stage:Slow(LAST_AT - 0.08, 0.16, 0.12)
	stage:Impact(LAST_AT, Impacts.lastBlow(1, "RightHand", Vector3.new(0, 4.8, -7.4)))
	stage:Strike(1, "M1_4", LAST_AT, { Fade = 0, Speed = 0.7 })
	stage:Pose(2, "GuardBreak", { Fade = 0, Speed = 0.2 })
	stage:Pose(2, "Struck", { At = LAST_AT, Fade = 0, Speed = 0.7 })
	stage:Rim(1, IVORY, { Side = -1 })
	stage:Rim(2, GOLD, { Side = 1 })
	stage:Shake(LAST_AT, Vector3.new(0.5, 0, 0), 0.25, 3)
	stage:Swell(0, LAST_AT - 0.08)
	stage:Blow("SceneSlam", LAST_AT)
	stage:Each(function(t)
		stage:Place(2, CFrame.new(0, 0, -5.6 - 2 * Props.out((t - LAST_AT) / 0.3)) * CFrame.Angles(0, math.pi, 0))
	end)
	dim(stage, Vector3.new(0, 4, -2))
end

------------------------------------------------------------------------------------------------
-- Entrance and Victory
------------------------------------------------------------------------------------------------

local function stillSitting(stage: Stage)
	stage:Pose(1, "Hangs", { From = 0.3 })
	stage:Pose(1, "SitsUp", { At = 0.55, Speed = 1, Fade = 0.1 })
	stage:Sound("SceneFingers", 0.05)
	stage:Sound("SceneString", 0.5)
	stage:Rim(1, IVORY, { Side = 1 })
	stage:Focus(6, 3, 0.4)
	dim(stage, Vector3.new(0, 3, 0))
	Props.chair(stage, Props.feet(stage, CFrame.new(0, 0, 0.4)))
end

-- Somebody's king lies there. He is already leaving, and comes back for it: things have to stand properly.
local KING_TALL = 1.9
local KING_AT = Vector3.new(0.2, 0, -2.15)

local function lyingKing(stage: Stage): (stands: number) -> ()
	local king = Props.put(stage, Marble.piece("King", KING_TALL, Marble.Ivory))
	local edge = KING_TALL * 0.2
	return function(stands)
		king:PivotTo(
			stage.Origin
				* CFrame.new(KING_AT)
				* CFrame.Angles(0, math.rad(-70), 0)
				* CFrame.new(0, 0.12 * (1 - stands), -edge)
				* CFrame.Angles(-math.rad(90 * (1 - stands)), 0, 0)
				* CFrame.new(0, 0, edge)
		)
	end
end

local SET_AT = 0.6

local function standsAgain(stage: Stage)
	stage:Pose(1, "Win", { From = 1.45, Fade = 0 })
	stage:Rim(1, GOLD, { Side = -1 })
	stage:Focus(6, 4, 0.4)
	stage:Sound("SceneTok", SET_AT)
	dim(stage, Vector3.new(0, 3, -1))
	local king = lyingKing(stage)
	stage:Each(function(t)
		king(Props.smooth((t - 0.18) / (SET_AT - 0.18)))
	end)
end

return {
	Strike = { ["Both fists"] = bothFists },
	Answer = { ["Not today"] = notToday },
	LastHit = { ["The last move"] = theLastMove },
	Entrance = { ["Still sitting"] = stillSitting },
	Victory = { ["Stands again"] = standsAgain },
}

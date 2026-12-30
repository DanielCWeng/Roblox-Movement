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

local DOWN_AT = 0.42

local function bothFists(stage: Stage)
	stage:Hold(DOWN_AT - 0.04, 0.12) -- up there, for one breath
	stage:Impact(DOWN_AT, Impacts.slam({ Of = 1, Part = "RightHand" }))
	stage:Strike(1, "TableQuake", DOWN_AT, { Fade = 0 })
	stage:Pose(2, "Stare", { Fade = 0 })
	stage:Face(2, "Shock")
	stage:Twos(0, DOWN_AT - 0.06)
	stage:Rim(1, IVORY, { Side = 1 })
	stage:Shake(DOWN_AT, Vector3.new(0, 0.7, 0), 0.3, 2)
	stage:Sound("SceneSlam", DOWN_AT)
	dim(stage, Vector3.new(0, 4, -2))
	Air.dust(stage, DOWN_AT, Vector3.new(0, 0, -2), 6, { Color = SLAB, Count = 10, Size = 1.2, Up = 0.5 })
end

-- It runs to them in a straight line, and the floor they stand on is no longer a floor.
local function theFloor(stage: Stage)
	stage:Pose(1, "TableQuake", { From = 0.42, Speed = 0.3, Fade = 0 })
	stage:Pose(2, "Struck", { From = 0.1, Speed = 0.35, Fade = 0 })
	stage:Rim(2, GOLD, { Side = -1 })
	stage:Shake(0, Vector3.new(0, 0.35, 0), 0.4, 2)
	dim(stage, Vector3.new(0, 4, -6))
	Air.shatter(stage, 0.02, Vector3.new(0, 0, -6), 5.5, { Lift = 6, Hang = 0.5, Color = SLAB })
	Air.dust(
		stage,
		0,
		Vector3.new(0, 0, -3),
		6,
		{ Way = Vector3.new(0, 0, -1), Color = SLAB, Count = 9, Seconds = 0.7 }
	)
	stage:Once(0, function()
		for side = -1, 1 do
			local from = stage.Origin * Vector3.new(side * 0.6, 0.06, -2)
			Marble.line(from, stage.Origin * Vector3.new(side * 3.4, 0.06, -15), 0.2, 1, IVORY)
		end
	end)
	stage:Each(function(t)
		local u = Props.out(t / 0.45)
		stage:Place(
			2,
			CFrame.new(0.3, 4.4 * u, -6 - 1.6 * u) * CFrame.Angles(math.rad(12 * u), math.pi, math.rad(16 * u))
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
	local pictures = Impacts.blow(1, "RightHand")
	table.insert(pictures, Impacts.resigns(Vector3.new(1.5, 1, -8)))
	stage:Hold(LAST_AT - 0.04, 0.16)
	stage:Impact(LAST_AT, pictures)
	stage:Strike(1, "M1_4", LAST_AT, { Fade = 0, Speed = 0.7 })
	stage:Pose(2, "GuardBreak", { Fade = 0, Speed = 0.2 })
	stage:Pose(2, "Struck", { At = LAST_AT, Fade = 0, Speed = 0.7 })
	stage:Twos(0, LAST_AT - 0.06)
	stage:Rim(1, IVORY, { Side = -1 })
	stage:Rim(2, GOLD, { Side = 1 })
	stage:Shake(LAST_AT, Vector3.new(0.5, 0, 0), 0.25, 3)
	stage:Sound("SceneSlam", LAST_AT)
	stage:Each(function(t)
		stage:Place(2, CFrame.new(0, 0, -5.6 - 2 * Props.out((t - LAST_AT) / 0.3)) * CFrame.Angles(0, math.pi, 0))
	end)
	dim(stage, Vector3.new(0, 4, -2))
end

-- He has already turned round. Behind him, out of focus, somebody comes down.
local function turnedRound(stage: Stage)
	stage:Pose(1, "Idle", { Fade = 0 })
	stage:Face(1, "Smug")
	stage:Pose(2, "Struck", { From = 0.18, Speed = 0.3, Fade = 0 })
	stage:Focus(5, 4, 0.55)
	stage:Rim(1, IVORY, { Side = 1 })
	stage:Sound("SceneThump", 0.62)
	dim(stage, Vector3.new(0, 4, 0))
	Air.dust(stage, 0.62, Vector3.new(5.6, 0, -13), 5, { Color = SLAB, Count = 10 })
	stage:Each(function(t)
		local u = math.clamp(t / 0.62, 0, 1)
		stage:Place(
			2,
			CFrame.new(5.6, 0.9 + 5 * (1 - u * u), -9 - 4 * u)
				* CFrame.Angles(0, math.pi, 0)
				* CFrame.Angles(math.rad(25 + 60 * u), 0, 0)
		)
	end)
end

------------------------------------------------------------------------------------------------
-- Entrance and Victory
------------------------------------------------------------------------------------------------

local function stillSitting(stage: Stage)
	stage:Pose(1, "Hangs", { From = 0.3 })
	stage:Pose(1, "SitsUp", { At = 0.5, Speed = 1.2, Fade = 0.1 })
	stage:Sound("SceneFingers", 0.05)
	stage:Sound("SceneString", 0.5)
	stage:Rim(1, IVORY, { Side = 1 })
	stage:Focus(6, 3, 0.4)
	dim(stage, Vector3.new(0, 3, 0))
	Props.chair(stage, Props.feet(stage, CFrame.new(0, 0, 0.4)))
end

local function theOtherOne(stage: Stage)
	stage:Pose(1, "Fine", { From = 0.1 })
	stage:Pose(2, "Stand")
	stage:Rim(1, IVORY, { Side = -1 })
	stage:Rim(2, GOLD, { Side = -1 })
	stage:Sound("SceneTok", 0.05)
	Props.noChair(stage)
	dim(stage, Vector3.new(0, 4, -8))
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

local function theKing(stage: Stage)
	stage:Pose(1, "Win", { From = 0.62, Speed = 1.15, Fade = 0 })
	stage:Rim(1, IVORY, { Side = 1 })
	stage:Sound("SceneWind")
	dim(stage, Vector3.new(0, 3, -1))
	local king = lyingKing(stage)
	stage:Each(function()
		king(0)
	end)
end

local SET_AT = 0.42

local function andUp(stage: Stage)
	stage:Impact(SET_AT, { Impacts.stands(KING_AT) })
	stage:Pose(1, "Win", { From = 1.68, Fade = 0 })
	stage:Rim(1, GOLD, { Side = -1 })
	stage:Focus(6, 4, 0.4)
	stage:Sound("SceneTok", SET_AT)
	dim(stage, Vector3.new(0, 3, -1))
	local king = lyingKing(stage)
	stage:Each(function(t)
		king(Props.smooth((t - 0.1) / (SET_AT - 0.1)))
	end)
end

return {
	Strike = { ["Both fists"] = bothFists, ["The floor"] = theFloor },
	Answer = { ["Not today"] = notToday },
	LastHit = { ["The last move"] = theLastMove, ["Turned round"] = turnedRound },
	Entrance = { ["Still sitting"] = stillSitting, ["The other one"] = theOtherOne },
	Victory = { ["The king"] = theKing, ["Stands again"] = andUp },
}

--!strict
-- After a duel: he puts up a king that fell over, or, when it was his, he hits the table and is sorry about it.
-- docs/v3/scenes/magnus.md

local ClientTypes = require("../../../ClientTypes")
local Marble = require("../Marble")
local Props = require("./Props")
local Slam = require("../Slam")

type Stage = ClientTypes.Stage

local GOLD = Color3.fromRGB(214, 178, 92)
local FPS = 60

------------------------------------------------------------------------------------------------
-- Victory: somebody's king lies there. He is already leaving, and comes back for it
------------------------------------------------------------------------------------------------

local KING_TALL = 1.9
local KING_AT = Vector3.new(0.2, 0, -2.15)
local SET_AT = 0.6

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

local function standsAgain(stage: Stage)
	stage:Pose(1, "Win", { From = 1.45, Fade = 0 })
	stage:Rim(1, GOLD, { Side = -1 })
	stage:Focus(6, 4, 0.4)
	stage:Sound("SceneTok", SET_AT)
	Props.dim(stage, Vector3.new(0, 3, -1))
	local king = lyingKing(stage)
	stage:Each(function(t)
		king(Props.smooth((t - 0.18) / (SET_AT - 0.18)))
	end)
end

------------------------------------------------------------------------------------------------
-- Defeat: the slam
------------------------------------------------------------------------------------------------

local SLAM_FROM = 14 -- the frame of the pose with which it begins
local BLOW = (Slam.Blow - SLAM_FROM) / FPS

local function sorry(stage: Stage)
	stage:Pose(1, "Slam", { From = SLAM_FROM / FPS, Fade = 0 })
	stage:Rim(1, GOLD, { Side = 1 })
	stage:Grade({ Saturation = -0.35, Contrast = 0.18, Brightness = -0.03 })
	stage:Shake(BLOW, Vector3.new(0, 0.6, 0), 0.35, 2)
	stage:Blow("SceneSlam", BLOW)
	local feet = Props.feet(stage)
	local slam = Slam.new(stage.Maid, stage.Folder)
	for _, frame in slam.Knocks do
		stage:Sound("SceneKnock", (frame - SLAM_FROM) / FPS)
	end
	stage:Once(BLOW, function()
		Slam.blow(feet)
	end)
	stage:Each(function(t)
		slam.Draw(feet, SLAM_FROM + t * FPS)
	end)
end

return {
	Victory = { ["Stands again"] = standsAgain },
	Defeat = { ["Sorry"] = sorry },
}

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
	Props.dim(stage, Vector3.new(0, 4, -4))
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
	Props.dim(stage, Vector3.new(0, 4, -2))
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
	Props.dim(stage, Vector3.new(0, 4, -2))
end

return {
	Strike = { ["Both fists"] = bothFists },
	Answer = { ["Not today"] = notToday },
	LastHit = { ["The last move"] = theLastMove },
}

--!strict
-- His signature cuts, a second or two each. When they play: server/Fight/Cuts. docs/v3/scenes/gotham.md

local Air = require("../../../Scenes/Air")
local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Impacts = require("./Impacts")
local Pointer = require("../Pointer")
local Pool = require("../../../Fx/Pool")
local Props = require("./Props")

type Stage = ClientTypes.Stage

local BRASS, VIOLET = Color3.fromRGB(255, 205, 104), Color3.fromRGB(150, 104, 255)
local IVORY = Color3.fromRGB(243, 234, 214)

------------------------------------------------------------------------------------------------
-- Strike: The Pin
------------------------------------------------------------------------------------------------

local PINS_AT = 0.42
local PINNED = CFrame.new(0.5, 2.7, -3.3) * CFrame.Angles(math.rad(-64), math.rad(-10), 0)

local function pointer(stage: Stage): Model
	local pin = Pointer()
	pin.Parent = stage.Folder
	stage.Maid:Add(pin)
	return pin
end

local function theThrow(stage: Stage)
	stage:Impact(PINS_AT, Impacts.pin(Vector3.new(0.6, 0.3, -4.7)))
	stage:Strike(1, "ThePin", PINS_AT, { Fade = 0 })
	stage:Pose(2, "GuardBreak", { Fade = 0, Speed = 0.5 })
	stage:Pose(2, "Struck", { At = PINS_AT, Fade = 0, Speed = 0.4 })
	stage:Twos(0, PINS_AT - 0.1)
	stage:Rim(1, BRASS, { Side = 1 })
	stage:Smear(1, "RightHand", PINS_AT - 0.08, 0.14, BRASS)
	stage:Shake(PINS_AT, Vector3.new(0.1, 0.6, 0), 0.3, -4)
	stage:Grade({ Contrast = 0.18, Saturation = -0.1 })
	stage:Sound("PinRings", PINS_AT)
	Air.motes(
		stage,
		Vector3.new(0, 4, -2),
		Vector3.new(12, 8, 12),
		{ Color = BRASS, Glow = true, Count = 26, Size = 0.08 }
	)
	Air.dust(stage, PINS_AT, Vector3.new(0.6, 0, -4.8), 3, { Count = 12 })
	stage:Each(function(t)
		stage:Place(2, CFrame.new(0, 0, -6 - 2.6 * Props.out((t - PINS_AT) / 0.25)) * CFrame.Angles(0, math.pi, 0))
	end)
	if not stage.Close then
		return
	end
	local pin = pointer(stage)
	stage:After(function(t)
		local own = stage.Cast[1]
		local hand = own and own.Model:FindFirstChild("RightHand", true) :: BasePart?
		if t >= PINS_AT then
			pin:PivotTo(stage.Origin * PINNED)
		elseif hand then
			local way =
				stage.Origin:VectorToWorldSpace(Vector3.new(0.05, 0.12 - 1.1 * Props.smooth((t - 0.32) / 0.1), -1))
			pin:PivotTo(CFrame.lookAlong(hand.Position, way) * CFrame.new(0, 0, 0.6))
		end
	end)
end

-- It still quivers. Nobody is hurt: it went through the shadow.
local function pinned(stage: Stage)
	stage:Pose(2, "Trapped")
	stage:Rim(2, VIOLET, { Side = -1 })
	stage:Focus(5, 3, 0.5)
	Air.motes(stage, Vector3.new(0, 3, -5), Vector3.new(8, 7, 8), { Count = 30 })
	stage:Once(0, function()
		Fx.crack((stage.Origin * CFrame.new(0.6, 0, -4.8)).Position, 5)
	end)
	if not stage.Close then
		return
	end
	local pin = pointer(stage)
	local shadow = Pool.take("Block", Vector3.new(1.7, 0.04, 6), stage.Origin * CFrame.new(0.2, 0.06, -3.2), {
		Color = Color3.fromRGB(26, 17, 48),
	})
	stage.Maid:Add(function()
		Pool.give(shadow)
	end)
	stage:Each(function(t)
		local quiver = math.sin(t * 95) * 0.07 * math.exp(-t * 7)
		pin:PivotTo(stage.Origin * PINNED * CFrame.Angles(quiver, quiver * 0.6, 0))
	end)
end

------------------------------------------------------------------------------------------------
-- Answer: a parry with a rolled-up sheet of notes
------------------------------------------------------------------------------------------------

local SNAPS_AT = 0.26

local function theSnap(stage: Stage)
	stage:Impact(SNAPS_AT, Impacts.answer(1, "RightHand"))
	stage:Pose(1, "Block", { Fade = 0 })
	stage:Pose(1, "Parry", { At = SNAPS_AT - 0.05, Fade = 0, Speed = 0.35 })
	stage:Strike(2, "M1_2", SNAPS_AT, { Fade = 0, Speed = 0.8 })
	stage:Pose(1, "Stand", { At = SNAPS_AT + 0.24, Fade = 0.14 })
	stage:Pose(2, "GuardBreak", { At = SNAPS_AT + 0.02, Speed = 0.45, Fade = 0.04 })
	stage:Twos(0, SNAPS_AT - 0.06)
	stage:Rim(1, BRASS, { Side = -1 })
	stage:Rim(2, VIOLET, { Side = 1 })
	stage:Shake(SNAPS_AT, Vector3.new(-0.4, 0.1, 0), 0.25, -5)
	stage:Grade({ Saturation = -0.35, Contrast = 0.2 })
	stage:Face(1, "Grin")
	stage:Sound("SceneStop", SNAPS_AT)
	Air.motes(stage, Vector3.new(0, 4.2, -2), Vector3.new(6, 5, 6), {
		Color = BRASS,
		Glow = true,
		At = SNAPS_AT,
		Count = 34,
		Size = 0.09,
		Wind = Vector3.new(-1, 1.5, -3),
	})
	Air.shock(stage, SNAPS_AT, Vector3.new(0, 4.1, -2), 6, IVORY, 0.3, CFrame.Angles(math.pi / 2, 0, 0))
	stage:Each(function(t)
		stage:Place(2, CFrame.new(0, 0, -4.8 - 1.5 * Props.smooth((t - SNAPS_AT) / 0.6)) * CFrame.Angles(0, math.pi, 0))
	end)
end

------------------------------------------------------------------------------------------------
-- LastHit: the end of a duel
------------------------------------------------------------------------------------------------

local LAST_AT = 0.4

local function theLastMove(stage: Stage)
	local pictures = Impacts.hit(1, "RightHand")
	pictures[3] = Impacts.oneNil()
	stage:Hold(LAST_AT - 0.03, 0.1)
	stage:Impact(LAST_AT, pictures)
	stage:Strike(1, "M1_4", LAST_AT, { Fade = 0, Speed = 0.8 })
	stage:Pose(2, "GuardBreak", { Fade = 0, Speed = 0.25 })
	stage:Pose(2, "Struck", { At = LAST_AT, Fade = 0 })
	stage:Twos(0, LAST_AT - 0.06)
	stage:Smear(1, "RightHand", LAST_AT - 0.07, 0.14, IVORY)
	stage:Rim(1, BRASS, { Side = -1 })
	stage:Rim(2, VIOLET, { Side = 1 })
	stage:Shake(LAST_AT, Vector3.new(-0.5, 0.2, 0), 0.3, 6)
	stage:Grade({ Saturation = -0.4, Contrast = 0.25, Brightness = -0.05 })
	stage:Sound("SceneStop", LAST_AT)
	stage:Each(function(t)
		stage:Place(2, CFrame.new(0, 0, -5.6 - 2.4 * Props.out((t - LAST_AT) / 0.3)) * CFrame.Angles(0, math.pi, 0))
	end)
	Air.motes(stage, Vector3.new(0, 4, -2), Vector3.new(10, 7, 10), { Count = 34 })
end

-- Over the lens and down behind it, all of it slow; he is already looking at the camera.
local function overAndOut(stage: Stage)
	stage:Pose(1, "Win", { From = 0.62, Speed = 1.1 })
	stage:Pose(2, "Struck", { From = 0.15, Speed = 0.3, Fade = 0 })
	stage:Rim(1, BRASS, { Side = 1 })
	stage:Grade({ Saturation = -0.2, Contrast = 0.2 })
	stage:Sound("SceneCheer", 0.15)
	Air.dust(stage, 0, Vector3.new(0, 0, -1), 4, { Seconds = 1, Count = 8, Size = 1, Up = 0.3 })
	Air.motes(stage, Vector3.new(0, 4, -4), Vector3.new(12, 8, 14), { Wind = Vector3.new(0.5, 0.4, -5), Count = 30 })
	stage:Each(function(t)
		local u = math.clamp(t / stage.Seconds, 0, 1)
		stage:Place(
			2,
			CFrame.new(1.6 * u, 1 + 6 * u * (1.25 - u), -6 - 8 * u)
				* CFrame.Angles(0, math.pi, 0)
				* CFrame.Angles(math.rad(20 + 65 * u), 0, math.rad(-14 * u))
		)
	end)
end

------------------------------------------------------------------------------------------------
-- Entrance and Victory: before and after a duel
------------------------------------------------------------------------------------------------

local function ladiesAndGentlemen(stage: Stage)
	stage:Pose(1, "Host")
	stage:Sound("SceneHum", 0.1)
	stage:Rim(1, BRASS, { Side = -1, At = 0.34 })
	stage:Grade({ Contrast = 0.15, Brightness = -0.04 })
	Air.motes(stage, Vector3.new(0, 4, 1), Vector3.new(12, 8, 12), { Count = 40 })
	if not stage.Close then
		return
	end
	local halo = Props.halo(stage.Folder, stage.Maid)
	stage:Each(function(t)
		local power = if t < 0.16
			then 0
			elseif t < 0.2 then 0.7
			elseif t < 0.24 then 0.1
			else Props.over((t - 0.24) / 0.2)
		halo(stage.Origin * CFrame.new(0, 5.6, 1.8), 3.4 + 0.15 * t, math.clamp(power, 0, 1))
	end)
end

local function versus(stage: Stage)
	stage:Pose(1, "PointsUp", { From = 0.15 })
	stage:Pose(2, "Stand")
	stage:Rim(1, BRASS, { Side = 1 })
	stage:Rim(2, VIOLET, { Side = 1 })
	stage:Whip(0, 0.18, 0)
	stage:Sound("SceneCrowd")
	Air.motes(stage, Vector3.new(0, 4, -8), Vector3.new(18, 9, 22), { Count = 44, Wind = Vector3.new(2, 0.4, 0) })
end

local POINTS_AT = 0.5

local function theScore(stage: Stage)
	stage:Pose(1, "Win", { From = 0.32 })
	stage:Impact(POINTS_AT, { Impacts.oneNil() })
	stage:Rim(1, BRASS, { Side = -1 })
	stage:Shake(POINTS_AT, Vector3.new(0, 0.12, 0), 0.25, 2)
	stage:Focus(6, 3, 0.5)
	stage:Sound("SceneCheer", 0.1)
	stage:Sound("SceneNumber", POINTS_AT)
	Air.motes(stage, Vector3.new(0, 5, 1), Vector3.new(12, 9, 10), {
		Color = BRASS,
		Glow = true,
		Wind = Vector3.new(0.6, -3, 0),
		Count = 60,
		Size = 0.2,
	})
end

local function andThenHeSeesIt(stage: Stage)
	stage:Pose(1, "Win", { From = 1.5 })
	stage:Rim(1, VIOLET, { Side = 1 })
	stage:Sound("SceneTrombone", 0.15)
	Air.motes(stage, Vector3.new(0, 5, 1), Vector3.new(12, 9, 10), { Color = BRASS, Wind = Vector3.new(0.4, -2, 0) })
end

return {
	Strike = { ["The throw"] = theThrow, Pinned = pinned },
	Answer = { ["The snap"] = theSnap },
	LastHit = { ["The last move"] = theLastMove, ["Over and out"] = overAndOut },
	Entrance = { ["Ladies and gentlemen"] = ladiesAndGentlemen, Versus = versus },
	Victory = { ["The score"] = theScore, ["And then he sees it"] = andThenHeSeesIt },
}

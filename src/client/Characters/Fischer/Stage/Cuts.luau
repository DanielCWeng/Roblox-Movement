--!strict
-- His signature cuts: grey, still, and over before anybody has understood it. When they play: server/Fight/Cuts.
-- docs/v3/scenes/fischer.md

local Air = require("../../../Scenes/Air")
local Case = require("../Case")
local Chair = require("../Chair")
local ClientTypes = require("../../../ClientTypes")
local Door = require("../Door")
local Impacts = require("./Impacts")
local Look = require("../Look")
local Props = require("./Props")
local Spot = require("./Spot")

type Stage = ClientTypes.Stage

local TURNED = CFrame.Angles(0, math.pi, 0)

-- How all of them look: an old photograph, and paper dust in the light.
local function photograph(stage: Stage, middle: Vector3)
	stage:Grade({ Saturation = -0.85, Contrast = 0.2, Brightness = -0.03, TintColor = Color3.fromRGB(240, 246, 255) })
	Air.motes(
		stage,
		middle,
		Vector3.new(12, 8, 12),
		{ Wind = Vector3.new(0.2, -0.3, 0.1), Count = 34, Color = Look.White, Size = 0.08 }
	)
end

------------------------------------------------------------------------------------------------
-- Strike: Fortress Breaker, and the way out
------------------------------------------------------------------------------------------------

local BREAKS_AT = 0.42

local function throughTheWall(stage: Stage)
	stage:Hold(BREAKS_AT - 0.03, 0.08)
	stage:Impact(BREAKS_AT, Impacts.hit(1, "RightHand", 12))
	stage:Strike(1, "FortressBreaker", BREAKS_AT, { Fade = 0 })
	stage:Pose(2, "Block", { Fade = 0 })
	stage:Pose(2, "Struck", { At = BREAKS_AT, Fade = 0, Speed = 0.7 })
	stage:Twos(0, BREAKS_AT - 0.08)
	stage:Rim(1, Look.White, { Side = 1 })
	stage:Rim(2, Look.Grey, { Side = -1 })
	stage:Smear(1, "RightHand", BREAKS_AT - 0.07, 0.14, Look.White, 1.2)
	stage:Shake(BREAKS_AT, Vector3.new(-0.6, 0.15, 0), 0.3, -5)
	stage:Sound("SceneOneCrack", BREAKS_AT)
	photograph(stage, Vector3.new(0, 4, -2))
	Air.dust(stage, BREAKS_AT, Vector3.new(0, 0, -3), 4, { Color = Look.Grey })
end

local DOOR_AT = CFrame.new(0, 0, -15)

-- A door stands behind them. It wasn't there before. It opens by itself.
local function theDoor(stage: Stage)
	stage:Pose(1, "FortressBreaker", { From = 0.55, Speed = 0.4, Fade = 0 })
	stage:Pose(2, "Struck", { From = 0.12, Speed = 0.3, Fade = 0 })
	stage:Rim(2, Look.White, { Side = -1 })
	stage:Sound("SceneLatch", 0.04)
	photograph(stage, Vector3.new(0, 4, -8))
	Air.dust(
		stage,
		0,
		Vector3.new(0, 0, -6),
		4,
		{ Way = Vector3.new(0, 0, -1), Color = Look.Grey, Count = 8, Size = 0.9 }
	)
	if stage.Close then
		local door = Door.new(stage.Folder, stage.Maid, 14)
		stage:Each(function(t)
			door.Place(stage.Origin * DOOR_AT * TURNED, Look.smooth(t / 0.3))
		end)
	end
	stage:Each(function(t)
		local u = math.clamp(t / 0.5, 0, 1)
		stage:Place(
			2,
			CFrame.new(0, 0.7 + 2.4 * u * (1.2 - u), -6 - 7 * u) * TURNED * CFrame.Angles(math.rad(18 + 30 * u), 0, 0)
		)
	end)
end

------------------------------------------------------------------------------------------------
-- Answer: he has looked it up already
------------------------------------------------------------------------------------------------

local KNEW_AT = 0.28

local function alreadyKnown(stage: Stage)
	local pictures = Impacts.hit(1, "RightHand", 74)
	stage:Impact(KNEW_AT, { Impacts.eyes(1), pictures[1], pictures[2] })
	stage:Pose(1, "Block", { Fade = 0 })
	stage:Pose(1, "Parry", { At = KNEW_AT - 0.05, Fade = 0, Speed = 0.3 })
	stage:Strike(2, "M1_2", KNEW_AT, { Fade = 0, Speed = 0.8 })
	stage:Pose(2, "GuardBreak", { At = KNEW_AT + 0.02, Speed = 0.4, Fade = 0.04 })
	stage:Twos(0, KNEW_AT - 0.06)
	stage:Face(1, "Calm")
	stage:Rim(1, Look.White, { Side = 1 })
	stage:Rim(2, Look.Grey, { Side = -1 })
	stage:Shake(KNEW_AT, Vector3.new(0.3, 0.08, 0), 0.2, 3)
	stage:Sound("SceneFlag", KNEW_AT)
	photograph(stage, Vector3.new(0, 4, -2))
	stage:Each(function(t)
		stage:Place(2, CFrame.new(0, 0, -4.8 - 1.4 * Look.smooth((t - KNEW_AT) / 0.6)) * TURNED)
	end)
end

------------------------------------------------------------------------------------------------
-- LastHit: the last move, and he has sat down again
------------------------------------------------------------------------------------------------

local LAST_AT = 0.42

local function theLastMove(stage: Stage)
	stage:Hold(LAST_AT - 0.03, 0.12)
	stage:Impact(LAST_AT, Impacts.line({ Of = 1, Part = "RightHand" }))
	stage:Strike(1, "M1_4", LAST_AT, { Fade = 0, Speed = 0.75 })
	stage:Pose(2, "GuardBreak", { Fade = 0, Speed = 0.2 })
	stage:Pose(2, "Struck", { At = LAST_AT, Fade = 0, Speed = 0.7 })
	stage:Twos(0, LAST_AT - 0.06)
	stage:Rim(1, Look.White, { Side = -1 })
	stage:Rim(2, Look.Grey, { Side = 1 })
	stage:Shake(LAST_AT, Vector3.new(-0.5, 0, 0), 0.25, 4)
	stage:Sound("SceneOneCrack", LAST_AT)
	stage:Each(function(t)
		stage:Place(2, CFrame.new(0, 0, -5.6 - 2.2 * Look.smooth((t - LAST_AT) / 0.2)) * TURNED)
	end)
	photograph(stage, Vector3.new(0, 4, -2))
end

local FALLS, LANDS = 0.06, 0.5

local function emptyHands(stage: Stage)
	local own = stage.Cast[1]
	Props.dress(stage, 1, own ~= nil and not own.Model:GetAttribute("Awake"))
end

local function hasSatDown(stage: Stage)
	emptyHands(stage)
	stage:World("Black")
	stage:Pose(1, "Seated", { From = 0.05, Speed = 1.1 })
	stage:Pose(2, "Stagger", { From = 0.1, Speed = 0.35 })
	stage:Rim(1, Look.White, { Side = 1 })
	stage:Rim(2, Look.White, { Side = -1 })
	stage:Shake(LANDS, Vector3.new(0, 0.08, 0), 0.2, 0.5)
	stage:Sound("SceneCreak", 0.02)
	stage:Sound("SceneFalls", LANDS - 0.05)
	photograph(stage, Vector3.new(1, 4, -4))
	if stage.Close then
		Spot.new(stage.Folder, stage.Maid, { Height = 13, Radius = 4.4 })(stage.Origin, 1)
		Spot.fill(stage, Vector3.new(-3, 6, -7), 0.9)
		Spot.new(stage.Folder, stage.Maid, { Height = 13, Radius = 3.4 })(stage.Origin * CFrame.new(-6.4, 0, 7), 1)
		Spot.fill(stage, Vector3.new(-4, 6, 2), 1)
		Chair.new(stage.Folder, stage.Maid).Place(stage.Origin, 0)
	end
	stage:Each(function(t)
		local down = Look.share(t, FALLS, LANDS) ^ 2.2
		stage:Place(
			2,
			CFrame.new(-6.4, 0.5 * down, 6)
				* CFrame.Angles(0, math.rad(-20), 0)
				* CFrame.Angles(math.rad(84) * down, 0, 0)
		)
	end)
end

------------------------------------------------------------------------------------------------
-- Entrance: the empty chair. Victory: next.
------------------------------------------------------------------------------------------------

local APPEARS = 0.5

local function theEmptyChair(stage: Stage)
	emptyHands(stage)
	stage:World("Black")
	stage:Impact(APPEARS, { Impacts.eyes(1, 0.1) })
	stage:Pose(1, "Seated", { From = 0.1, Speed = 1.1 })
	stage:Sound("SceneCreak", 0.05)
	stage:Sound("SceneTick", 0.2)
	stage:Sound("SceneFlag", APPEARS)
	photograph(stage, Vector3.new(0, 4, 0))
	if not stage.Close then
		return
	end
	stage:Rim(1, Look.White, { Side = 1, At = APPEARS })
	Spot.new(stage.Folder, stage.Maid, { Height = 13, Radius = 4.4 })(stage.Origin, 1)
	Spot.fill(stage, Vector3.new(-3, 6, -7), 0.9)
	Props.clock(stage.Folder, stage.Maid, stage.Origin * CFrame.new(3, 0, 0.4) * CFrame.Angles(0, -0.35, 0))
	local chair = Chair.new(stage.Folder, stage.Maid)
	stage:Each(function(t)
		local left = math.max(0, 1 - t / APPEARS)
		chair.Place(stage.Origin, math.rad(230) * left ^ 1.6)
		stage:Place(1, if t < APPEARS then CFrame.new(0, -60, 0) else CFrame.identity)
	end)
end

local function theOtherSide(stage: Stage)
	emptyHands(stage)
	stage:Pose(1, "Waits")
	stage:Pose(2, "Stand")
	stage:Rim(1, Look.White, { Side = -1 })
	stage:Rim(2, Look.Grey, { Side = -1 })
	stage:Sound("SceneClap", 0.05)
	photograph(stage, Vector3.new(0, 4, -8))
end

local function timesUp(stage: Stage)
	emptyHands(stage)
	stage:Pose(1, "LooksAtWatch", { From = 0.1, Speed = 0.8 })
	stage:Rim(1, Look.White, { Side = 1 })
	stage:Focus(5, 3, 0.5)
	stage:Sound("SceneTickNear", 0.1)
	stage:Sound("SceneTickNear", 0.55)
	photograph(stage, Vector3.new(0, 4, 0))
end

-- A door again, and this time it is for him.
local LEAVES_BY = CFrame.new(0, 0, 9)

local function next(stage: Stage)
	local own = stage.Cast[1]
	if own and own.Character.Id == "Fischer" then
		Case.empty(own, stage.Maid, true) -- he takes the briefcase with him, nothing else
	end
	stage:Pose(1, "Walk", { Fade = 0 })
	stage:Rim(1, Look.White, { Side = -1 })
	stage:Sound("SceneStep", 0.12)
	stage:Sound("SceneStep", 0.5)
	stage:Sound("SceneShut", 0.98)
	photograph(stage, Vector3.new(0, 4, 6))
	stage:Impact(0.94, { Impacts.gap(Vector3.new(0, 3.5, 9)) })
	if not stage.Close then
		return
	end
	local door = Door.new(stage.Folder, stage.Maid, 16)
	stage:Each(function(t)
		door.Place(stage.Origin * LEAVES_BY, 1 - Look.smooth((t - 0.7) / 0.24))
		stage:Place(1, if t < 0.86 then CFrame.new(0, 0, 3.5 + 7 * t) * TURNED else CFrame.new(0, -60, 0))
	end)
end

return {
	Strike = { ["Through the wall"] = throughTheWall, ["The door"] = theDoor },
	Answer = { ["Already known"] = alreadyKnown },
	LastHit = { ["The last move"] = theLastMove, ["Has sat down"] = hasSatDown },
	Entrance = { ["The empty chair"] = theEmptyChair, ["The other side"] = theOtherSide },
	Victory = { ["Time's up"] = timesUp, Next = next },
}

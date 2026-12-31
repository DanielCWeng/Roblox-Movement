--!strict
-- His signature cuts: grey, still, and over before anybody has understood it. When they play: server/Fight/Cuts.
-- docs/v3/scenes/fischer.md

local Air = require("../../../Scenes/Air")
local Blackboard = require("../Blackboard")
local Case = require("../Case")
local Chair = require("../Chair")
local ClientTypes = require("../../../ClientTypes")
local Door = require("../Door")
local Impacts = require("./Impacts")
local Look = require("../Look")
local Pool = require("../../../Fx/Pool")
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

local BREAKS_AT = 0.44
local DOOR_AT = CFrame.new(0, 0, -15)

-- Through their guard, and a door that wasn't there stands open behind them.
local function throughTheWall(stage: Stage)
	stage:Slow(BREAKS_AT - 0.08, 0.16, 0.12)
	stage:Impact(BREAKS_AT, Impacts.hit(1, "RightHand", 12))
	stage:Strike(1, "FortressBreaker", BREAKS_AT, { Fade = 0 })
	stage:Pose(2, "Block", { Fade = 0 })
	stage:Pose(2, "Struck", { At = BREAKS_AT, Fade = 0, Speed = 0.6 })
	stage:Rim(1, Look.White, { Side = 1 })
	stage:Rim(2, Look.White, { Side = -1 })
	stage:Smear(1, "RightHand", BREAKS_AT - 0.07, 0.14, Look.White, 1.2)
	stage:Shake(BREAKS_AT, Vector3.new(-0.6, 0.15, 0), 0.3, -5)
	stage:Swell(0, BREAKS_AT - 0.08)
	stage:Blow("SceneOneCrack", BREAKS_AT)
	stage:Sound("SceneLatch", BREAKS_AT + 0.12)
	photograph(stage, Vector3.new(0, 4, -6))
	Air.dust(stage, BREAKS_AT, Vector3.new(0, 0, -3), 4, { Color = Look.Grey })
	if stage.Close then
		local door = Door.new(stage.Folder, stage.Maid, 14)
		stage:Each(function(t)
			local since = t - BREAKS_AT
			door.Place(if since < 0 then Pool.Away else stage.Origin * DOOR_AT * TURNED, Look.smooth(since / 0.25))
		end)
	end
	stage:Each(function(t)
		local u = math.clamp((t - BREAKS_AT) / 0.5, 0, 1)
		stage:Place(
			2,
			CFrame.new(0, 3.4 * u * (1.2 - u), -5 - 7.6 * u) * TURNED * CFrame.Angles(math.rad(42 * u), 0, 0)
		)
	end)
end

------------------------------------------------------------------------------------------------
-- Answer: he has looked it up already
------------------------------------------------------------------------------------------------

local KNEW_AT = 0.28

local function alreadyKnown(stage: Stage)
	stage:Impact(KNEW_AT, { Impacts.hit(1, "RightHand", 74)[1], Impacts.eyes(1) })
	stage:Pose(1, "Block", { Fade = 0 })
	stage:Pose(1, "Parry", { At = KNEW_AT - 0.05, Fade = 0, Speed = 0.3 })
	stage:Strike(2, "M1_2", KNEW_AT, { Fade = 0, Speed = 0.8 })
	stage:Pose(2, "GuardBreak", { At = KNEW_AT + 0.02, Speed = 0.4, Fade = 0.04 })
	stage:Twos(0, KNEW_AT - 0.06)
	stage:Face(1, "Calm")
	stage:Rim(1, Look.White, { Side = 1 })
	stage:Rim(2, Look.Grey, { Side = -1 })
	stage:Shake(KNEW_AT, Vector3.new(0.3, 0.08, 0), 0.2, 3)
	stage:Blow("SceneFlag", KNEW_AT)
	photograph(stage, Vector3.new(0, 4, -2))
	stage:Each(function(t)
		stage:Place(2, CFrame.new(0, 0, -4.8 - 1.4 * Look.smooth((t - KNEW_AT) / 0.6)) * TURNED)
	end)
end

------------------------------------------------------------------------------------------------
-- LastHit: one line, and they stand on both sides of it
------------------------------------------------------------------------------------------------

local LAST_AT = 0.46

local function theLastMove(stage: Stage)
	stage:Slow(LAST_AT - 0.08, 0.16, 0.12)
	stage:Impact(LAST_AT, Impacts.line({ Of = 1, Part = "RightHand" }))
	stage:Strike(1, "M1_4", LAST_AT, { Fade = 0, Speed = 0.75 })
	stage:Pose(2, "GuardBreak", { Fade = 0, Speed = 0.2 })
	stage:Pose(2, "Struck", { At = LAST_AT, Fade = 0, Speed = 0.7 })
	stage:Rim(1, Look.White, { Side = 1 })
	stage:Rim(2, Look.Grey, { Side = -1 })
	stage:Shake(LAST_AT, Vector3.new(0.5, 0, 0), 0.25, 4)
	stage:Swell(0, LAST_AT - 0.08)
	stage:Blow("SceneOneCrack", LAST_AT)
	stage:Each(function(t)
		stage:Place(2, CFrame.new(0, 0, -5.6 - 2.2 * Look.smooth((t - LAST_AT) / 0.2)) * TURNED)
	end)
	photograph(stage, Vector3.new(0, 4, -2))
end

local function emptyHands(stage: Stage)
	local own = stage.Cast[1]
	Props.dress(stage, 1, own ~= nil and not own.Model:GetAttribute("Awake"))
end

------------------------------------------------------------------------------------------------
-- Entrance: the empty chair. Victory: next.
------------------------------------------------------------------------------------------------

local APPEARS = 0.72

local function theEmptyChair(stage: Stage)
	emptyHands(stage)
	stage:World("Black")
	stage:Pose(1, "Seated", { From = 0.1, Speed = 1.1 })
	stage:Sound("SceneCreak", 0.05)
	stage:Sound("SceneTick", 0.12)
	stage:Sound("SceneTick", 0.42)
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

-- A door again, and this time it is for him.
local LEAVES_BY = CFrame.new(0, 0, 9)
local SHUTS = 1.05

local function next(stage: Stage)
	local own = stage.Cast[1]
	if own and own.Character.Id == "Fischer" then
		Case.empty(own, stage.Maid, true) -- he takes the briefcase with him, nothing else
	end
	stage:Pose(1, "Walk", { Fade = 0 })
	stage:Rim(1, Look.White, { Side = -1 })
	stage:Sound("SceneStep", 0.12)
	stage:Sound("SceneStep", 0.5)
	stage:Sound("SceneShut", SHUTS)
	photograph(stage, Vector3.new(0, 4, 6))
	if not stage.Close then
		return
	end
	local door = Door.new(stage.Folder, stage.Maid, 16)
	stage:Each(function(t)
		door.Place(stage.Origin * LEAVES_BY, 1 - Look.smooth((t - SHUTS + 0.3) / 0.3))
		stage:Place(1, if t < SHUTS - 0.1 then CFrame.new(0, 0, 3 + 7 * t) * TURNED else CFrame.new(0, -60, 0))
	end)
end

-- He has won. It doesn't show.
local ROOM_WIDE = 36 -- studs: it goes on beyond the picture

local function underTheBlackboard(stage: Stage)
	local own = stage.Cast[1]
	Props.dress(stage, 1, false)
	stage:World("Black")
	stage:Pose(1, "UnderTheBoard", { From = 5.2, Fade = 0 })
	stage:Sound("SceneTick", 0.1)
	stage:Sound("SceneTick", 0.6)
	stage:Sound("SceneTick", 1.1)
	stage:Grade({ Saturation = -1, Contrast = 0.16, Brightness = 0.01 })
	if not stage.Close then
		return
	end
	Spot.fill(stage, Vector3.new(-3, 7, -9), 1.4)
	local room = Blackboard.new(stage.Folder, ROOM_WIDE)
	stage.Maid:Add(room.Remove)
	local hand = own and own.Model:FindFirstChild("RightHand") :: BasePart?
	stage:Each(function()
		room.Place(stage.Origin, 1)
		if hand then
			room.Cup(Blackboard.held(hand.CFrame, stage.Origin, 0), 1)
		end
	end)
end

return {
	Strike = { ["Through the wall"] = throughTheWall },
	Answer = { ["Already known"] = alreadyKnown },
	LastHit = { ["The last move"] = theLastMove },
	Entrance = { ["The empty chair"] = theEmptyChair },
	Victory = { Next = next },
	VictoryOther = { ["Under the blackboard"] = underTheBlackboard },
}

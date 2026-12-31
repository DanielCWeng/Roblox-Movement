--!strict
-- His signature cuts, one shot and one blow each. When they play: server/Fight/Cuts. docs/v3/scenes/hikaru.md

local Air = require("../../../Scenes/Air")
local ClientTypes = require("../../../ClientTypes")
local Impacts = require("./Impacts")
local Kings = require("./Kings")
local Look = require("../Look")
local Marks = require("../../../Scenes/Marks")
local Props = require("./Props")

type Stage = ClientTypes.Stage

local MINT, AMBER, PAPER = Look.Mint, Look.Amber, Look.Paper
local FACING = CFrame.Angles(0, math.pi, 0)
local AWAY = CFrame.new(0, -60, 0)

local function embers(stage: Stage, middle: Vector3, color: Color3, wind: Vector3)
	Air.motes(
		stage,
		middle,
		Vector3.new(12, 8, 12),
		{ Color = color, Glow = true, Count = 28, Size = 0.09, Wind = wind }
	)
end

------------------------------------------------------------------------------------------------
-- Strike: King, Launched
------------------------------------------------------------------------------------------------

local LANDS_AT, TALL = 0.45, 11
local SPOT = Vector3.new(0, 0, -11)

-- They look up, and there is less and less sky.
local function itLands(stage: Stage)
	stage:Impact(LANDS_AT, Impacts.landing(SPOT, 1.35))
	stage:Pose(2, "LookUp", { From = 0.3, Fade = 0 })
	stage:Pose(2, "GuardBreak", { At = LANDS_AT, Fade = 0, Speed = 0.35 })
	stage:Shake(LANDS_AT, Vector3.new(0, 0.9, 0), 0.5, 5)
	stage:Rim(2, MINT, { Side = 1 })
	stage:Grade(Props.Dusk)
	stage:Swell(0, LANDS_AT - 0.06)
	stage:Blow("SceneCatch", LANDS_AT)
	stage:Sound("SceneSlap", LANDS_AT)
	Air.dust(stage, LANDS_AT, SPOT, 12, { Count = 26, Size = 1.3, Up = 0.6 })
	Air.shatter(stage, LANDS_AT, SPOT, 7, { Hang = 0.35 })
	Air.shock(stage, LANDS_AT, SPOT + Vector3.new(0, 0.2, 0), 13, MINT, 0.28)
	embers(stage, Vector3.new(0, 4, -8), AMBER, Vector3.new(0, 3, 5))
	stage:Each(function(t)
		-- Off his feet and towards us; the pressure does it, the king only stands there.
		local u = Props.smooth((t - LANDS_AT) / 0.5)
		stage:Place(
			2,
			CFrame.new(-2.2 - 0.8 * u, 3.4 * u * (1.6 - u), -6.5 + 3 * u)
				* FACING
				* CFrame.Angles(math.rad(-38 * u), 0, math.rad(14 * u))
		)
	end)
	local king = Kings.of(stage, TALL)
	stage.Maid:Add(king)
	stage:Each(function(t)
		local up = 70 * (1 - math.min(1, t / LANDS_AT)) ^ 0.9
		local rocks = if t > LANDS_AT then 0.12 * math.exp(-5 * (t - LANDS_AT)) * math.cos((t - LANDS_AT) * 20) else 0.2
		king:PivotTo(stage.Origin * CFrame.new(SPOT) * CFrame.new(0, up, 0) * CFrame.Angles(rocks, 0, rocks * 0.5))
	end)
end

------------------------------------------------------------------------------------------------
-- Answer: he wasn't even looking
------------------------------------------------------------------------------------------------

local CAUGHT_AT = 0.3

local function notLooking(stage: Stage)
	stage:Impact(CAUGHT_AT, Impacts.caught(1, "RightHand"))
	stage:Strike(1, "CatchesFist", CAUGHT_AT, { Fade = 0 })
	stage:Strike(2, "M1_2", CAUGHT_AT, { Fade = 0, Speed = 0.8 })
	stage:Pose(2, "Frozen", { At = CAUGHT_AT + 0.3, Fade = 0.1 })
	stage:Face(2, "Fierce")
	stage:Face(2, "Shock", CAUGHT_AT + 0.12)
	stage:Smear(2, "RightHand", CAUGHT_AT - 0.08, 0.1, PAPER)
	stage:Twos(0, CAUGHT_AT - 0.06)
	stage:Rim(1, MINT, { Side = -1 })
	stage:Rim(2, AMBER, { Side = 1 })
	stage:Shake(CAUGHT_AT, Vector3.new(0.3, 0.05, 0), 0.22, 3)
	stage:Grade(Props.Dusk)
	stage:Focus(6, 4, 0.5)
	stage:Sound("SceneSip")
	stage:Blow("SceneSlap", CAUGHT_AT)
	stage:Sound("SceneTick", CAUGHT_AT + 0.3)
	Air.shock(stage, CAUGHT_AT, Vector3.new(0.2, 4.1, -2), 4, PAPER, 0.18, CFrame.Angles(0, 0, math.pi / 2))
	-- The wind of the punch goes past him.
	Air.dust(stage, CAUGHT_AT, Vector3.new(0, 0.2, -1), 6, { Way = Vector3.new(0, 0.1, 1), Count = 16 })
	embers(stage, Vector3.new(0, 4, -2), MINT, Vector3.new(0, 0.6, 5))
	Props.plainAll(stage)
	local own = stage.Cast[1]
	if stage.Close and own then
		Props.can(own, "Left", stage.Maid)
	end
end

------------------------------------------------------------------------------------------------
-- LastHit: the end of a duel
------------------------------------------------------------------------------------------------

local KICKS_AT = 0.46

local function theLastSecond(stage: Stage)
	Props.plainAll(stage)
	stage:Slow(KICKS_AT - 0.08, 0.16, 0.12)
	stage:Impact(KICKS_AT, Impacts.kick(1, "RightFoot", 8))
	stage:Strike(1, "M1_4", KICKS_AT, { Fade = 0, Speed = 0.8 })
	stage:Pose(2, "GuardBreak", { Fade = 0, Speed = 0.3 })
	stage:Pose(2, "Struck", { At = KICKS_AT, Fade = 0, Speed = 0.7 })
	stage:Smear(1, "RightFoot", KICKS_AT - 0.07, 0.16, MINT)
	stage:Rim(1, MINT, { Side = -1 })
	stage:Rim(2, AMBER, { Side = 1 })
	stage:Shake(KICKS_AT, Vector3.new(0.5, 0.15, 0), 0.3, 6)
	stage:Grade(Props.Dusk)
	stage:Swell(0, KICKS_AT - 0.08)
	stage:Blow("SceneSlap", KICKS_AT)
	Air.dust(stage, KICKS_AT, Vector3.new(0, 0, -5), 5, { Way = Vector3.new(0, 0.05, -1), Count = 18 })
	embers(stage, Vector3.new(0, 4, -3), MINT, Vector3.new(0, 1, -6))
	stage:Each(function(t)
		local u = Props.smooth((t - KICKS_AT) / 0.5)
		stage:Place(2, CFrame.new(0, 2.6 * u, -5 - 4.4 * u) * FACING * CFrame.Angles(math.rad(40 * u), 0, 0))
	end)
end

------------------------------------------------------------------------------------------------
-- Entrance and Victory: before and after a duel
------------------------------------------------------------------------------------------------

local ARRIVES_AT = 0.48

-- An arrow goes to the empty mark, and then he has always been there.
local function alreadyHere(stage: Stage)
	stage:Pose(1, "HereHeComes", { From = 0.05, Speed = 0.45, Fade = 0 })
	stage:Rim(1, MINT, { Side = -1, At = ARRIVES_AT })
	stage:Shake(ARRIVES_AT, Vector3.new(-0.25, 0.1, 0), 0.25, 4)
	stage:Grade(Props.Dusk)
	stage:Sound("SceneRoom")
	stage:Sound("SceneTurns", ARRIVES_AT - 0.12)
	stage:Sound("SceneSip", ARRIVES_AT + 0.2)
	Air.dust(stage, ARRIVES_AT, Vector3.new(0, 0, 0), 4.5, { Count = 18 })
	embers(stage, Vector3.new(0, 4, 0), MINT, Vector3.new(-3, 0.6, -1))
	if not stage.Close then
		return
	end
	local own = stage.Cast[1]
	if own then
		Props.plain(own)
		Props.can(own, "Right", stage.Maid)
	end
	local arrow = Look.arrow(MINT)
	stage.Maid:Add(arrow.Give)
	stage:Draw(ARRIVES_AT - 0.05, 0.14, Marks.streaks(PAPER, 184, { Count = 24, Wide = 0.05 }))
	stage:Each(function(t)
		if t < ARRIVES_AT then
			stage:Place(1, AWAY)
		end
		local grown = Props.over((t - 0.08) / 0.2)
		local thin = math.clamp((0.75 - t) / 0.3, 0, 1)
		local from, to = stage.Origin * Vector3.new(13, 0.15, 5), stage.Origin * Vector3.new(0.7, 0.15, 0.2)
		arrow.Place(from, from:Lerp(to, math.max(0, grown)), 0.5 * thin)
	end)
end

local FALLS_AT = 0.6 -- the king is in his hand

local function noLook(stage: Stage)
	stage:Pose(1, "KingFlip", { From = 66 / 60 - FALLS_AT, Fade = 0 })
	stage:Face(1, "Calm")
	stage:Rim(1, MINT, { Side = 1 })
	stage:Shake(FALLS_AT, Vector3.new(0, 0.12, 0), 0.2, 2)
	stage:Grade(Props.Dusk)
	stage:Focus(6, 3, 0.45)
	stage:Sound("SceneTakesKing", FALLS_AT)
	embers(stage, Vector3.new(0, 5, 1), AMBER, Vector3.new(0.4, -2.2, 0))
	local own = stage.Cast[1]
	if not (stage.Close and own) then
		return
	end
	Props.plain(own)
	local king = Kings.of(stage, 1.5)
	stage.Maid:Add(king)
	stage:After(function(t)
		local hand = own.Model:FindFirstChild("RightHand", true) :: BasePart?
		if not hand then
			return
		end
		local left = math.max(0, FALLS_AT - t)
		local spot = hand.Position + Vector3.new(0, 0.3 + 28 * left * (0.35 + left), 0) + stage.Origin.LookVector * 0.25
		king:PivotTo(CFrame.new(spot) * stage.Origin.Rotation * CFrame.Angles(left * 22, 0.6, 0))
	end)
end

------------------------------------------------------------------------------------------------
-- Defeat: he doesn't care. Look how he doesn't care.
------------------------------------------------------------------------------------------------

local TAPS_FROM, TAPS_TO, TAP = 84 / 60, 156 / 60, 10 / 60 -- the foot, as in the pose
local PEEKS_AT = 114 / 60

local function dontCare(stage: Stage)
	stage:Pose(1, "Shrug", { Fade = 0 })
	stage:Rim(1, AMBER, { Side = -1 })
	stage:Grade(Props.Dusk)
	stage:Focus(6, 3, 0.45)
	stage:Sound("SceneRoom")
	for at = TAPS_FROM, TAPS_TO, TAP do
		stage:Sound("SceneStep", at)
	end
	stage:Sound("SceneTurns", PEEKS_AT)
	Props.plainAll(stage)
end

return {
	Defeat = { ["I don't even care"] = dontCare },
	Strike = { ["It lands"] = itLands },
	Answer = { ["Not looking"] = notLooking },
	LastHit = { ["The last second"] = theLastSecond },
	Entrance = { ["Already here"] = alreadyHere },
	Victory = { ["No look"] = noLook },
}

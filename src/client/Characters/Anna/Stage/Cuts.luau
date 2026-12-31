--!strict
-- Her signature cuts, a second or two each. When they play: server/Fight/Cuts. docs/v3/scenes/anna.md

local Air = require("../../../Scenes/Air")
local ClientTypes = require("../../../ClientTypes")
local Impacts = require("./Impacts")
local Look = require("../Look")
local Marks = require("../../../Scenes/Marks")
local Moves = require("../Cow/Moves")
local Props = require("./Props")

type Stage = ClientTypes.Stage

local P: any = Moves.Poses
local CHEST = { Of = 2, Part = "UpperTorso" }
local THEM = -4.6

local function light(stage: Stage)
	stage:Rim(1, Look.Moon, { Side = 1 })
	stage:Rim(2, Look.Milk, { Side = -1 })
	stage:Grade(Props.Evening)
end

------------------------------------------------------------------------------------------------
-- Strike: she whistles, steps aside, and points out where the cow is going
------------------------------------------------------------------------------------------------

local COMES = 0.64
local PACE = 62

local function excuseUs(stage: Stage)
	stage:Strike(1, "TheCow", COMES - 0.1, { Fade = 0 })
	stage:Pose(2, "LookAround", { Fade = 0, From = 0.2 })
	stage:Pose(2, "Struck", { At = COMES, Fade = 0, Speed = 0.4 })
	stage:Face(2, "Shock", COMES - 0.2)
	stage:Impact(COMES, Impacts.butt(CHEST, 4))
	stage:Sound("SceneHooves", COMES - 0.45)
	stage:Sound("SceneBellBig", COMES)
	stage:Shake(COMES, Vector3.new(0.3, 0.3, 0), 0.4, 4)
	light(stage)
	Air.dust(stage, COMES, Vector3.new(0, 0, THEM), 8, { Count = 20, Way = Vector3.new(0, 0.1, 1) })
	Props.wind(stage, function(t)
		return Vector3.new(0, 0, if t < COMES - 0.15 then 3 else -30 * math.exp(-(t - COMES + 0.15) * 3))
	end)
	Props.sparks(stage, Vector3.new(0, 3, THEM), Vector3.new(0, 1, -6), Look.Moon, COMES)
	local function nose(t: number): number
		return THEM + 0.9 - PACE * (t - COMES)
	end
	stage:Each(function(t)
		stage:Place(1, CFrame.new(-1.6, 0, 0.6))
		stage:Place(
			2,
			if t < COMES
				then CFrame.new(0, 0, THEM) * Props.FACING
				else CFrame.new(0, 1.5 + 0.8 * Look.out((t - COMES) * 3), nose(t) - 1.2) * Props.FACING
		)
	end)
	Props.cow(stage, Props.hers(), function(t)
		return {
			At = CFrame.new(0.6 * Look.smooth((COMES - t) * 3), 0, nose(t) + 4.7),
			Speed = PACE,
			Pose = if t > COMES - 0.08 and t < COMES + 0.3 then P.Butts else nil,
		}
	end)
end

------------------------------------------------------------------------------------------------
-- Answer: they hit the cow. She wasn't even angry before
------------------------------------------------------------------------------------------------

local MEETS, BUTTS = 0.36, 0.84
local ACROSS = CFrame.new(3.7, 0, -2.3) * CFrame.Angles(0, math.rad(90), 0)

local function wrongHead(stage: Stage)
	stage:Strike(2, "M1_2", MEETS, { Fade = 0, Speed = 0.8 })
	stage:Pose(2, "LookUp", { At = MEETS + 0.24, Fade = 0.1, From = 0.1 })
	stage:Pose(2, "Struck", { At = BUTTS, Fade = 0, Speed = 0.55 })
	stage:Face(2, "Fierce")
	stage:Face(2, "Shock", MEETS + 0.12)
	stage:Pose(1, "NotMe", { Fade = 0 })
	stage:Sound("SceneBell", MEETS)
	stage:Sound("SceneShortMoo", MEETS + 0.2)
	stage:Draw(MEETS, 0.1, Marks.burst({ Look.Milk, Look.Sky }, 0.3, { Count = 9 }), CHEST)
	stage:Shake(MEETS, Vector3.new(0.08, 0.05, 0), 0.14, 2)
	stage:Impact(BUTTS, Impacts.butt(CHEST, -6))
	stage:Sound("SceneBellBig", BUTTS)
	stage:Shake(BUTTS, Vector3.new(0.4, 0.2, 0), 0.32, -4)
	light(stage)
	Air.dust(stage, BUTTS, Vector3.new(0, 0, THEM), 7, { Count = 18, Way = Vector3.new(0, 0.1, -1) })
	Props.wind(stage, Vector3.new(3, 0, 4))
	stage:Each(function(t)
		local after = Look.out((t - BUTTS) / 0.5)
		stage:Place(1, CFrame.new(-0.4, 0, 1.2))
		stage:Place(2, CFrame.new(0, 1.5 * after * (1.5 - after), THEM - 8 * after) * Props.FACING)
	end)
	Props.cow(stage, Props.hers(), function(t)
		local comes = 1 - Look.out(t / 0.3)
		local pose = Moves.blend(P.Rest, P.Low, 0.3)
		local lids = 0.35
		if t > MEETS then
			-- The blow goes through her like through a cushion. Then she looks at them.
			local shaken = math.exp(-(t - MEETS) * 12) * math.sin((t - MEETS) * 40)
			local look = Look.smooth((t - MEETS - 0.14) / 0.16)
			pose = Moves.plus(pose, { Head = { 0, -30 * look, 14 * shaken }, Neck = { 0, -22 * look, 0 } })
			lids = 0.35 + 0.5 * look
		end
		if t > BUTTS - 0.12 then
			local u = Look.smooth((t - BUTTS + 0.12) / 0.12)
			pose = Moves.blend(pose, Moves.plus(P.Butts, { Neck = { 0, -44, 0 }, Head = { 0, -30, 0 } }), u)
		end
		return { At = ACROSS * CFrame.new(0, 0, 9 * comes), Pose = pose, Lids = lids }
	end)
end

------------------------------------------------------------------------------------------------
-- LastHit: from the floor to the sky with a kilo of brass, and both look after it
------------------------------------------------------------------------------------------------

local RINGS = 0.46

local function ringing(stage: Stage)
	stage:Strike(1, "M1_4", RINGS, { Fade = 0 })
	stage:Pose(1, "LooksAfter", { At = RINGS + 0.34, Fade = 0.16 })
	stage:Pose(2, "HitGut", { Fade = 0, From = 0.1, Speed = 0.6 })
	stage:Pose(2, "Struck", { At = RINGS, Fade = 0, Speed = 0.5 })
	stage:Impact(RINGS, Impacts.butt({ Of = 2, Part = "Head" }, 62))
	stage:Sound("Swings", RINGS - 0.2)
	stage:Sound("SceneBellBig", RINGS)
	stage:Shake(RINGS, Vector3.new(0.1, 0.5, 0), 0.4, 4)
	light(stage)
	Air.dust(stage, RINGS, Vector3.new(0, 0, THEM + 1), 6, { Count = 16 })
	Props.moo(stage, RINGS, Vector3.new(0, 0, THEM + 1), 1.4, 10, 1.6, 0.4)
	Props.sparks(stage, Vector3.new(0, 5, THEM), Vector3.new(0, 8, -2), Look.Brass, RINGS)
	Props.wind(stage, function(t)
		return Vector3.new(2, if t < RINGS then 0 else 20 * math.exp(-(t - RINGS) * 3), 6)
	end)
	stage:Each(function(t)
		local after = math.max(0, t - RINGS)
		stage:Place(1, CFrame.new(0, 0, -1.4))
		stage:Place(
			2,
			CFrame.new(0, 46 * after - 9 * after * after, THEM - 16 * after)
				* Props.FACING
				* CFrame.Angles(after * 5, 0, 0)
		)
	end)
	Props.cow(stage, Props.hers(), function(t)
		local up = Look.smooth((t - RINGS - 0.2) / 0.3)
		return {
			At = CFrame.new(-3.3, 0, 2.6) * CFrame.Angles(0, math.rad(-16), 0),
			Pose = Moves.blend(P.Rest, { Neck = { 26, 0, 0 }, Head = { 30, 0, 0 } }, up),
			Lids = 0.6 - 0.6 * up,
		}
	end)
end

------------------------------------------------------------------------------------------------
-- Entrance and Victory
------------------------------------------------------------------------------------------------

-- She says hi. Then somebody else does, and there is no room in the picture for both.
local PUSHES = 0.55

local function hi(stage: Stage)
	stage:Pose(1, "Hello", { Fade = 0, From = 0.05 })
	stage:Sound("SceneBell", PUSHES - 0.1)
	stage:Sound("SceneShortMoo", PUSHES + 0.35)
	stage:Rim(1, Look.Moon, { Side = -1 })
	stage:Grade(Props.Evening)
	Props.alone(stage)
	Props.wind(stage, Vector3.new(4, 0, 3))
	Props.sparks(stage, Vector3.new(0, 4, 0), Vector3.new(0.6, 0.8, 0), Look.Moon)
	Props.cow(stage, Props.hers(), function(t)
		local u = Look.out((t - PUSHES + 0.35) / 0.6)
		local sniffs = math.max(0, math.sin((t - PUSHES - 0.2) * 9)) * u
		return {
			At = CFrame.new(3.4 - 1.0 * u, 0, 9 - 9.6 * u) * CFrame.Angles(0, math.rad(8), 0),
			Speed = if u < 0.95 then 8 else 0,
			Pose = if u < 0.95 then nil else { Neck = { -8 - 5 * sniffs, 6, 0 }, Head = { 6 + 6 * sniffs, 4, 6 } },
			Lids = 0.4,
		}
	end)
end

-- One arm over her neck, one bell in the air. The cow says what there is to say.
local MOOS = 0.62

local function goodGame(stage: Stage)
	stage:Pose(1, "Win", { Fade = 0, From = 0.3, Speed = 1.1 })
	stage:Sound("Win", 0.05)
	stage:Sound("SceneShortMoo", MOOS)
	stage:Rim(1, Look.Moon, { Side = 1 })
	stage:Grade(Props.Evening)
	Props.alone(stage)
	Props.wind(stage, Vector3.new(3, 2, 4))
	Props.sparks(stage, Vector3.new(-1, 5, 0), Vector3.new(0.4, 1, 0), Look.Brass)
	Props.moo(stage, 0.24, Vector3.new(-1, 0, 0), 2, 10, 1.4, 0.5)
	Props.cow(stage, Props.hers(), function(t)
		local moos = Look.smooth((t - MOOS) / 0.1) * (1 - Look.smooth((t - MOOS - 0.5) / 0.14))
		return {
			At = CFrame.new(-2.5, 0, 2.7) * CFrame.Angles(0, math.rad(-5), 0),
			Pose = Moves.blend(P.Rest, P.Moos, moos),
			Lids = 0.8 - 0.4 * moos,
		}
	end)
end

return {
	Strike = { ["Excuse us"] = excuseUs },
	Answer = { ["Wrong head"] = wrongHead },
	LastHit = { ["Ringing"] = ringing },
	Entrance = { ["Hi"] = hi },
	Victory = { ["Good game"] = goodGame },
}

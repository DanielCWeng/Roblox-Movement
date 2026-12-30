--!strict
-- His signature cuts, one shot and one blow each. When they play: server/Fight/Cuts. docs/v3/scenes/witty.md

local Air = require("../../../Scenes/Air")
local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Giant = require("../Giant")
local Glow = require("../Glow")
local Impacts = require("./Impacts")
local Paint = require("../Paint")
local Props = require("./Props")

type Stage = ClientTypes.Stage

local FACING = CFrame.Angles(0, math.pi, 0)

local function fireflies(stage: Stage, middle: Vector3, wind: Vector3?)
	Air.motes(stage, middle, Vector3.new(12, 8, 12), {
		Color = Paint.Green,
		Glow = true,
		Count = 30,
		Size = 0.09,
		Wind = wind or Vector3.new(0.3, 1.4, 0),
	})
end

------------------------------------------------------------------------------------------------
-- Strike: Stomp!
------------------------------------------------------------------------------------------------

local STOMPS_AT, TALL = 0.48, 15
local BASE = Vector3.new(0, 0, -11)

-- They look up, and the base of something very large comes down beside them.
local function theBase(stage: Stage)
	stage:Impact(STOMPS_AT, Impacts.stomp(BASE))
	stage:Pose(2, "LookUp", { From = 0.3, Fade = 0 })
	stage:Pose(2, "ThrowsArms", { At = STOMPS_AT, From = 0.4, Speed = 0.2, Fade = 0 })
	stage:Face(2, "Shock")
	stage:Rim(2, Paint.Green, { Side = 1 })
	stage:Shake(STOMPS_AT, Vector3.new(0, 1.1, 0), 0.55, 4)
	stage:Grade(Props.Dusk)
	stage:Swell(0, STOMPS_AT - 0.06)
	stage:Blow("SceneLands", STOMPS_AT)
	Air.dust(stage, STOMPS_AT, BASE, 15, { Count = 28, Size = 1.5, Up = 0.6 })
	Air.shatter(stage, STOMPS_AT, BASE, 9, { Hang = 0.3 })
	Air.shock(stage, STOMPS_AT, BASE + Vector3.new(0, 0.2, 0), 15, Paint.Green, 0.3)
	stage:Each(function(t)
		local u = Paint.smooth((t - STOMPS_AT) / 0.5)
		stage:Place(
			2,
			CFrame.new(-3 - 0.8 * u, 3.6 * u * (1.7 - u), -6 + 3 * u)
				* FACING
				* CFrame.Angles(math.rad(-34 * u), 0, math.rad(16 * u))
		)
	end)
	if not stage.Close then
		return
	end
	local king = Giant.new(TALL, stage.Folder)
	stage.Maid:Add(king.Model)
	local shade = Glow.circle(24, Paint.Night)
	stage.Maid:Add(shade.Release)
	stage:Each(function(t)
		local u = math.min(1, t / STOMPS_AT)
		local since = math.max(0, t - STOMPS_AT)
		king:Pose(stage.Origin * CFrame.new(BASE), {
			Turn = 200,
			Lift = 60 * (1 - u) ^ 0.8,
			Squash = 1 - 0.25 * math.exp(-9 * since) * math.cos(since * 26) * (if since > 0 then 1 else 0),
			Eyes = if since > 0.12 and since < 0.2 then 0.1 else 1,
			Look = { 0, -1 },
			LeftHand = Giant.Rest.Left * CFrame.new(-0.12, 0.2, 0),
			RightHand = Giant.Rest.Right * CFrame.new(0.12, 0.2, 0),
		})
		shade.Place(stage.Origin * CFrame.new(BASE), 1.5 + 2.6 * u, 2.6, 0.35)
	end)
end

------------------------------------------------------------------------------------------------
-- Answer: it bit him
------------------------------------------------------------------------------------------------

local BITES_AT = 0.3

local function itBites(stage: Stage)
	stage:Impact(BITES_AT, Impacts.bite(2, "RightHand"))
	stage:Pose(1, "Block", { Fade = 0 })
	stage:Pose(1, "Parry", { At = BITES_AT - 0.05, Fade = 0, Speed = 0.35 })
	stage:Strike(2, "M1_2", BITES_AT, { Fade = 0, Speed = 0.8 })
	stage:Pose(2, "GuardBreak", { At = BITES_AT + 0.02, Speed = 0.5, Fade = 0.05 })
	-- Nobody is more surprised than he is.
	stage:Face(1, "Shock", BITES_AT)
	stage:Face(1, "Grin", BITES_AT + 0.3)
	stage:Face(2, "Shock", BITES_AT)
	stage:Twos(0, BITES_AT - 0.06)
	stage:Smear(2, "RightHand", BITES_AT - 0.08, 0.1, Paint.Bone)
	stage:Rim(1, Paint.Green, { Side = -1 })
	stage:Rim(2, Paint.Bone, { Side = 1 })
	stage:Shake(BITES_AT, Vector3.new(-0.35, 0.1, 0), 0.25, -5)
	stage:Grade(Props.Dusk)
	stage:Blow("SceneHoof", BITES_AT)
	stage:Sound("SceneGiggle", BITES_AT + 0.3)
	fireflies(stage, Vector3.new(0, 4, -2), Vector3.new(0, 1, -5))
	Air.dust(stage, BITES_AT, Vector3.new(0, 0.1, -3), 4, { Way = Vector3.new(0, 0.05, -1), Count = 14, Size = 0.8 })
	stage:Each(function(t)
		stage:Place(
			2,
			CFrame.new(-1.6 * Paint.smooth((t - BITES_AT) / 0.4), 0, -4.7 - 1.2 * Paint.smooth((t - BITES_AT) / 0.4))
				* FACING
		)
	end)
end

------------------------------------------------------------------------------------------------
-- LastHit: the end of a duel
------------------------------------------------------------------------------------------------

local LAST_AT = 0.46

local function gambitAccepted(stage: Stage)
	stage:Slow(LAST_AT - 0.08, 0.16, 0.12)
	stage:Impact(LAST_AT, Impacts.bite(2, "UpperTorso"))
	stage:Strike(1, "M1_4", LAST_AT, { Fade = 0, Speed = 0.8 })
	stage:Pose(2, "GuardBreak", { Fade = 0, Speed = 0.25 })
	stage:Pose(2, "Struck", { At = LAST_AT, Fade = 0 })
	stage:Smear(1, "LeftHand", LAST_AT - 0.07, 0.14, Paint.Green)
	stage:Rim(1, Paint.Green, { Side = -1 })
	stage:Rim(2, Paint.Bone, { Side = 1 })
	stage:Shake(LAST_AT, Vector3.new(-0.5, 0.2, 0), 0.3, 6)
	stage:Grade(Props.Dusk)
	stage:Swell(0, LAST_AT - 0.08)
	stage:Blow("SceneHoof", LAST_AT)
	Air.dust(stage, LAST_AT, Vector3.new(0, 0, -5), 5, { Way = Vector3.new(0, 0.05, -1), Count = 18, Size = 0.9 })
	fireflies(stage, Vector3.new(0, 4, -3), Vector3.new(0, 1, -6))
	stage:Each(function(t)
		local u = Paint.smooth((t - LAST_AT) / 0.5)
		stage:Place(2, CFrame.new(0, 2.8 * u, -5.4 - 4 * u) * FACING * CFrame.Angles(math.rad(44 * u), 0, 0))
	end)
end

------------------------------------------------------------------------------------------------
-- Entrance and Victory: before and after a duel
------------------------------------------------------------------------------------------------

local POPS_AT = 0.64

-- Two antennae come up out of a pool of light, look around, and then the rest of him.
local function bonjour(stage: Stage)
	stage:Pose(1, "Admires", { From = 0.1, Speed = 0.4, Fade = 0 })
	stage:Pose(1, "OpensArms", { At = POPS_AT, From = 0.05, Fade = 0 })
	stage:Face(1, "Calm")
	stage:Face(1, "Shout", POPS_AT)
	stage:Face(1, "Grin", POPS_AT + 0.3)
	stage:Rim(1, Paint.Green, { Side = -1 })
	stage:Shake(POPS_AT, Vector3.new(0, 0.3, 0), 0.3, 4)
	stage:Grade(Props.Dusk)
	stage:Sound("SceneRises")
	stage:Sound("SceneGiggle", POPS_AT + 0.1)
	stage:Sound("SceneGift", POPS_AT)
	fireflies(stage, Vector3.new(0, 3, 0), Vector3.new(0, 3, 0))
	Air.shock(stage, POPS_AT, Vector3.new(0, 0.1, 0), 10, Paint.Window, 0.4)
	Air.dust(stage, POPS_AT, Vector3.zero, 5, { Count = 16, Size = 0.9 })
	local pools = { Glow.circle(20, Paint.Window), Glow.circle(16, Paint.Green) }
	for _, pool in pools do
		stage.Maid:Add(pool.Release)
	end
	stage:Each(function(t)
		local open = Paint.over(t / 0.2)
		pools[1].Place(stage.Origin, 2.6 * open, 0.3, 0.05)
		pools[2].Place(stage.Origin, 1.4 * open, 2.6 * open, 0.35)
		-- As far as the eyes first; left, right. In the open the floor hides the rest of him.
		local peeks = 1.05 * Paint.smooth((t - 0.1) / 0.16)
		local jumps = Paint.over((t - POPS_AT) / 0.2)
		local up = if t < POPS_AT then -5.3 + peeks else -4.25 + 4.25 * jumps
		stage:Place(
			1,
			CFrame.new(0, up, 0)
				* CFrame.Angles(0, 0.7 * math.sin((t - 0.26) * 13) * (if t > 0.26 and t < POPS_AT then 1 else 0), 0)
		)
	end)
end

local BEAM_AT = 0.26

-- They have come to collect him. He has been waiting for this all evening.
local function lift(stage: Stage)
	stage:Pose(1, "Admires", { From = 0.1, Fade = 0 })
	stage:Pose(1, "OpensArms", { At = BEAM_AT, Fade = 0.1 })
	stage:Face(1, "Grin")
	stage:Rim(1, Paint.Window, { Side = -1 })
	stage:Grade(Props.Dusk)
	stage:Blow("SceneBeam", BEAM_AT)
	stage:Sound("SceneLift", BEAM_AT + 0.3)
	Props.floats(stage, Vector3.zero, 3.5, 26, 9, BEAM_AT)
	Air.shock(stage, BEAM_AT, Vector3.new(0, 0.1, 0), 9, Paint.Window, 0.4)
	local beam, circle = Glow.beam(1), Glow.circle(20, Paint.Window)
	stage.Maid:Add(beam.Release)
	stage.Maid:Add(circle.Release)
	stage:Each(function(t)
		local open = Paint.over((t - BEAM_AT) / 0.12)
		if t < BEAM_AT then
			open = 0.01
		end
		beam.Place(stage.Origin.Position, 3.4 * open, 0.87)
		circle.Place(stage.Origin, 3.4 * open + 0.4, 0.4, 0.05)
		local up = 8.5 * math.max(0, t - BEAM_AT - 0.08) ^ 1.8
		stage:Place(1, CFrame.new(0, up, 0) * CFrame.Angles(0, 0.4 * math.sin(t * 3), 0.05 * math.sin(t * 7)))
	end)
	stage:Once(BEAM_AT + 0.02, function()
		Fx.squares(CFrame.lookAlong(stage.Origin.Position, Vector3.yAxis), 18, 22, Paint.Green)
	end)
end

return {
	Strike = { ["The base"] = theBase },
	Answer = { ["It bites"] = itBites },
	LastHit = { ["Gambit accepted"] = gambitAccepted },
	Entrance = { Bonjour = bonjour },
	Victory = { Lift = lift },
}

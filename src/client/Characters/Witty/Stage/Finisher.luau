--!strict
-- My Gambit, shot by shot. docs/v3/scenes/witty.md. Beam and drop are in the world for everybody.

local Bystanders = require("../../../Scenes/Bystanders")
local Air = require("../../../Scenes/Air")
local Carried = require("../Carried")
local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Glow = require("../Glow")
local Impacts = require("./Impacts")
local Marks = require("../../../Scenes/Marks")
local Paint = require("../Paint")
local Props = require("./Props")
local Steed = require("../Steed")

type Stage = ClientTypes.Stage

local SPOT = Vector3.new(0, 0, -6) -- where the victim stands
local TAKEN = 0.55 -- share of the first shot: the present changes hands
local BEAM_AT = 0.1
local HIGH, FALL_SECONDS = 14, 0.16
local LANDED = 0.06 -- a breath of nothing before the pictures
local PRESENT = 1.9

local function handOf(stage: Stage, index: number, name: string): Vector3?
	local body = stage.Cast[index]
	local hand = body and body.Model:FindFirstChild(name) :: BasePart?
	return hand and hand.Position
end

local function hidesKnight(stage: Stage)
	local body = stage.Cast[1]
	if body then
		stage.Maid:Add(Carried.hide(body))
	end
end

-- The present in somebody's arms, or on its way there.
local function carries(stage: Stage, taken: (t: number) -> number)
	if not stage.Close then
		return
	end
	hidesKnight(stage)
	local knight = Props.knight(stage, PRESENT)
	stage:Each(function(t)
		local giver, taker = handOf(stage, 1, "LeftHand"), handOf(stage, 2, "RightHand")
		local from, to = giver or taker, taker or giver
		if from and to then
			local u = taken(t)
			local at = from:Lerp(to, u) + Vector3.new(0, 0.2 + 0.8 * math.sin(u * math.pi), 0)
			knight:PivotTo(
				CFrame.new(at) * stage.Origin.Rotation * CFrame.Angles(0, math.pi * u + 0.4, 0.1 * math.sin(t * 9))
			)
		end
	end)
end

local function aPresent(stage: Stage)
	Bystanders.clear(stage)
	stage:Pose(1, "Offers", { From = 0.05 })
	stage:Pose(2, "Stare")
	stage:Pose(2, "Trapped", { At = stage.Seconds * 0.4, Fade = 0.1 })
	stage:Face(1, "Grin")
	stage:Rim(1, Paint.Green, { Side = 1 })
	stage:Rim(2, Paint.Bone, { Side = -1 })
	stage:Focus(7.6, 3, 0.45)
	stage:Grade(Props.Dusk)
	stage:Sound("SceneChime", 0.04)
	Air.motes(stage, SPOT / 2 + Vector3.new(0, 4, 0), Vector3.new(12, 6, 10), {
		Color = Paint.Green,
		Glow = true,
		Count = 22,
		Size = 0.07,
	})
	carries(stage, function(t)
		return Paint.smooth((t / stage.Seconds - TAKEN) / 0.25)
	end)
end

local function up(stage: Stage)
	Bystanders.clear(stage)
	stage:Pose(1, "Admires", { From = 0.2 })
	stage:Pose(2, "Stare", { Fade = 0 })
	stage:Pose(2, "Held", { At = BEAM_AT, Fade = 0.06 })
	stage:Face(2, "Shock", BEAM_AT)
	stage:Impact(BEAM_AT, Impacts.taken(2))
	stage:Rim(1, Paint.Window, { Side = 1, At = BEAM_AT })
	stage:Rim(2, Paint.Window, { Side = -1, Width = 0.09, At = BEAM_AT })
	stage:Shake(BEAM_AT, Vector3.new(0, 0.6, 0), 0.35, 4)
	stage:Grade({ Brightness = -0.14, Contrast = 0.16, Saturation = -0.1, TintColor = Color3.fromRGB(186, 208, 240) })
	stage:Sound("SceneBeam", BEAM_AT)
	stage:Sound("SceneRises", BEAM_AT + 0.1)
	Air.shock(stage, BEAM_AT, SPOT + Vector3.new(0, 0.2, 0), 13, Paint.Window, 0.4)
	Air.dust(stage, BEAM_AT, SPOT, 6, { Count = 18 })
	local beam, circle = Glow.beam(1), Glow.circle(20, Paint.Window)
	stage.Maid:Add(beam.Release)
	stage.Maid:Add(circle.Release)
	local floor = (stage.Origin * CFrame.new(SPOT)).Position
	stage:Each(function(t)
		local open = if t < BEAM_AT then 0.01 else Paint.over((t - BEAM_AT) / 0.12)
		beam.Place(floor, 4.6 * open, if stage.Close then 0.87 else 0.3)
		local u = math.max(0, t - BEAM_AT) / (stage.Seconds - BEAM_AT)
		stage:Place(
			2,
			CFrame.new(SPOT + Vector3.new(0, HIGH * u ^ 1.7, 0)) * CFrame.Angles(0, math.pi + u * 1.4, 0.2 * u)
		)
		circle.Place(CFrame.new(floor), 4.6 * open + 0.5, 0.45, 0.05)
	end)
	if stage.Close then
		Props.floats(stage, SPOT, 4.5, 34, 16, BEAM_AT)
		carries(stage, function()
			return 1
		end)
	end
end

-- And who is up here already?
local function upThere(stage: Stage)
	stage:World("High")
	stage:Pose(1, "WavesFromSaddle")
	stage:Pose(2, "Held", { From = 0.4 })
	stage:Pose(2, "Stare", { At = stage.Seconds * 0.45, Fade = 0.2 })
	stage:Rim(1, Paint.Green, { Side = 1 })
	stage:Rim(2, Paint.Window, { Side = -1 })
	stage:Sound("SceneLift")
	if not stage.Close then
		return
	end
	hidesKnight(stage)
	local steed = Steed.new(6, stage.Folder)
	stage.Maid:Add(steed.Model)
	local beam = Glow.beam(1)
	stage.Maid:Add(beam.Release)
	local present = Props.knight(stage, PRESENT)
	stage:Each(function(t)
		local rise = 27 + 8 * t / stage.Seconds
		local bob = 0.25 * math.sin(t * 6)
		local feet = CFrame.new(3.6, rise - 2.6 + bob, -6) * CFrame.Angles(0, math.pi, 0)
		steed:Pose(stage.Origin * feet, { Gallop = t * 6, Reach = 22, Pitch = 4 * math.sin(t * 6) })
		stage:Place(1, feet * CFrame.new(0, 2.4, 0.75))
		beam.Place((stage.Origin * CFrame.new(0, -4, -6)).Position, 4.4, 0.91)
		local hand = handOf(stage, 2, "RightHand")
		if hand then
			present:PivotTo(
				CFrame.new(hand + Vector3.new(0, 0.2, 0)) * stage.Origin.Rotation * CFrame.Angles(0, math.pi + 0.4, 0)
			)
		end
	end)
end

-- The light goes out. The rest is gravity.
local function drop(stage: Stage)
	Bystanders.clear(stage)
	stage:Pose(1, "OpensArms", { From = 0.12 })
	stage:Pose(2, "ThrowsArms", { From = 0.4, Speed = 0.1, Fade = 0 })
	stage:Hold(FALL_SECONDS, LANDED)
	stage:Impact(FALL_SECONDS + 0.01, Impacts.splat(SPOT))
	stage:Face(2, "Shock")
	stage:Rim(1, Paint.Green, { Side = 1 })
	stage:Rim(2, Paint.Bone, { Side = 1 })
	stage:Shake(FALL_SECONDS, Vector3.new(0, 1.1, 0), 0.5, 6)
	stage:Draw(0, FALL_SECONDS, Marks.streaks(Paint.Bone, 90, { Count = 34, Wide = 0.05, Free = 0.3 }))
	stage:Grade(Props.Dusk)
	stage:Sound("SceneSlidesDown")
	stage:Sound("SceneLands", FALL_SECONDS)
	Air.dust(stage, FALL_SECONDS, SPOT, 14, { Count = 28, Size = 1.4, Up = 0.6 })
	Air.shatter(stage, FALL_SECONDS, SPOT, 7, { Hang = 0.35 })
	Air.shock(stage, FALL_SECONDS, SPOT + Vector3.new(0, 0.2, 0), 17, Paint.Green, 0.35)
	local spot = stage.Origin * CFrame.new(SPOT)
	local landed = false
	stage:Each(function(t)
		local u = math.clamp(t / FALL_SECONDS, 0, 1)
		local bounce = math.max(0, math.sin(math.clamp((t - FALL_SECONDS) / 0.3, 0, 1) * math.pi)) * 1.1
		-- Flat on the back, feet towards the one who gave the present.
		local lies = CFrame.new(0, HIGH * (1 - u * u) + bounce + 0.7, -2.4) * CFrame.Angles(math.pi / 2, 0, 0)
		stage:Place(2, CFrame.new(SPOT) * lies)
		if u >= 1 and not landed then
			landed = true
			local at = spot.Position
			Fx.crack(at, 11, 3)
			Glow.cropCircle(at, 7, 1.4)
			local sky = CFrame.lookAlong(at + Vector3.new(0, 2, 0), Vector3.yAxis)
			Fx.squares(sky, 26, 30, Paint.Green)
			Fx.squares(sky, 14, 24, Paint.Bone)
		end
	end)
end

local function handBack(stage: Stage)
	stage:Pose(1, "PatsKnight", { Fade = 0 })
end

return {
	["A present"] = aPresent,
	Up = up,
	["Up there"] = upThere,
	Drop = drop,
	["Hand back"] = handBack,
}

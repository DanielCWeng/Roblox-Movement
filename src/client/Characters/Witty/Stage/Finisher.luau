--!strict
-- My Gambit, shot by shot. docs/v3/scenes/witty.md. Beam and drop are in the world for everybody.

local Carried = require("../Carried")
local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Glow = require("../Glow")
local Paint = require("../Paint")
local Props = require("./Props")
local Steed = require("../Steed")

type Stage = ClientTypes.Stage

local SPOT = Vector3.new(0, 0, -6) -- where the victim stands
local TAKEN = 0.55 -- share of the first shot: the present changes hands
local HIGH, FALL_SECONDS = 14, 0.09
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
	Props.remember(stage)
	stage:Pose(1, "Offers", { From = 0.05 })
	stage:Pose(2, "Stare")
	stage:Pose(2, "Trapped", { At = stage.Seconds * 0.4, Fade = 0.1 })
	stage:Sound("SceneChime", 0.04)
	carries(stage, function(t)
		return Paint.smooth((t / stage.Seconds - TAKEN) / 0.25)
	end)
end

local function up(stage: Stage)
	stage:Pose(1, "Admires", { From = 0.2 })
	stage:Pose(2, "Held")
	stage:Sound("SceneBeam")
	stage:Sound("SceneRises", 0.1)
	local beam, circle = Glow.beam(1), Glow.circle(20, Paint.Window)
	stage.Maid:Add(beam.Release)
	stage.Maid:Add(circle.Release)
	local floor = (stage.Origin * CFrame.new(SPOT)).Position
	stage:Each(function(t)
		local open = Paint.over(t / 0.14)
		beam.Place(floor, 4.6 * open, if stage.Close then 0.6 else 0.3)
		circle.Place(CFrame.new(floor), 4.6 * open + 0.5, 0.45, 0.05)
	end)
	if stage.Close then
		Fx.tint("Scene", { Brightness = -0.2, Contrast = 0.12, Saturation = -0.1 }, 0.25)
		stage.Maid:Add(function()
			Fx.tint("Scene", nil, 0.05)
		end)
		Props.floats(stage, SPOT, 4.5, 34, 16)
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
		beam.Place((stage.Origin * CFrame.new(0, -4, -6)).Position, 4.4, 0.8)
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
	stage:Pose(1, "OpensArms", { From = 0.12 })
	stage:Pose(2, "ThrowsArms", { From = 0.4, Speed = 0.1, Fade = 0 })
	stage:Sound("SceneSlidesDown")
	stage:Sound("SceneLands", FALL_SECONDS)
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
			Fx.debris(at, 22, 30)
			Fx.dust(at, 10)
			Glow.whump(at, 6.5)
			Glow.cropCircle(at, 7, 1.4)
			local sky = CFrame.lookAlong(at + Vector3.new(0, 2, 0), Vector3.yAxis)
			Fx.squares(sky, 26, 30, Paint.Green)
			Fx.squares(sky, 14, 24, Paint.Bone)
		end
	end)
end

local function handBack(stage: Stage)
	Props.looksBack(stage)
	stage:Pose(1, "PatsKnight")
end

return {
	["A present"] = aPresent,
	Up = up,
	["Up there"] = upThere,
	Drop = drop,
	["Hand back"] = handBack,
}

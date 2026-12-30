--!strict
-- Off with the crown, shot by shot: a thread round the ankles, a shadow, and a paper crown on the point of a blade.

local Air = require("../../../Scenes/Air")
local ClientTypes = require("../../../ClientTypes")
local Crown = require("../Crown")
local Fx = require("../../../Fx/Fx")
local Impacts = require("./Impacts")
local Look = require("../Look")
local Marks = require("../../../Scenes/Marks")
local Props = require("./Props")

type Stage = ClientTypes.Stage

local RED, BRASS, PAPER = Look.Red, Look.Brass, Look.Paper
local THEM = Vector3.new(0, 0, -14)
local THEY = CFrame.new(THEM) * Props.FACING
local TIED = 0.42

-- Three turns of thread round somebody's feet, from wide to tight.
local LOOPS, BITS = 3, 10
local function loops(stage: Stage, at: number)
	local cords = {}
	for i = 1, LOOPS * BITS do
		cords[i] = Props.cord(stage, 0.1)
	end
	stage:Each(function(t)
		local since = t - at + 0.3
		if since < 0 then
			for _, cord in cords do
				cord.Hide()
			end
			return
		end
		local wide = 0.95 + 5 * (1 - Props.out(since / 0.3))
		for i, cord in cords do
			local function spot(n: number): Vector3
				local turn = n / BITS * math.pi * 2
				return THEM + Vector3.new(math.cos(turn) * wide, 0.5 + n / BITS * 0.55, math.sin(turn) * wide * 0.8)
			end
			cord.Place(stage.Origin * spot(i - 1), stage.Origin * spot(i), 0)
		end
	end)
end

local function aThread(stage: Stage)
	stage:Pose(2, "LookAround", { Fade = 0 })
	stage:Pose(2, "Trapped", { At = TIED, Fade = 0.06 })
	stage:Face(2, "Shock", TIED)
	stage:Sound("ReelWinds", 0.05)
	stage:Sound("CordHolds", TIED)
	stage:Shake(TIED, Vector3.new(0, 0.12, 0), 0.2, 2)
	stage:Rim(2, RED, { Side = 1 })
	stage:Grade(Props.Dusk)
	stage:Focus(6.5, 4, 0.5)
	Air.dust(stage, TIED, THEM, 3, { Count = 10 })
	Props.sparks(stage, Vector3.new(0, 4, -13), Vector3.new(1, 0.6, 2), BRASS)
	loops(stage, TIED)
	local cord = Props.cord(stage, 0.12)
	stage:Each(function(t)
		stage:Place(1, Props.AWAY)
		stage:Place(2, THEY)
		-- The end of it goes straight up, out of the picture.
		local out = Props.out((t - 0.05) / 0.2)
		local top = THEM + Vector3.new(-1.2, 40, 2)
		cord.Place(
			stage.Origin * top,
			stage.Origin * top:Lerp(THEM + Vector3.new(0.7, 1.4, 0.4), out),
			if t > TIED then 0 else 1.2,
			t * 18
		)
	end)
	-- Her shadow is there before her.
	local shadow = nil
	stage:Once(TIED + 0.2, function()
		shadow = Fx.square(
			Fx.down(stage.Origin * (THEM + Vector3.new(0, 0.1, 0))),
			6,
			stage.Seconds - TIED - 0.2,
			Look.Night,
			{}
		)
	end)
	stage.Maid:Add(function()
		if shadow then
			shadow()
		end
	end)
end

local function fromAbove(stage: Stage)
	stage:Pose(1, "CrownFall", { From = 0.13, Fade = 0, Speed = 1.3 })
	stage:Pose(2, "LookUp", { From = 0.4, Fade = 0 })
	stage:Sound("ScarfFlies")
	stage:Smear(1, "RightHand", 0, stage.Seconds, RED)
	stage:Smear(1, "LeftHand", 0, stage.Seconds, PAPER)
	stage:Rim(1, BRASS, { Side = 1, Width = 0.12 })
	stage:Rim(2, RED, { Side = 1 })
	stage:Grade({ Contrast = 0.28, Brightness = -0.1, TintColor = Color3.fromRGB(250, 206, 190) })
	stage:Draw(
		0.1,
		stage.Seconds,
		Marks.lines(PAPER, { Inner = 0.95, Wide = 0.03, Count = 36 }),
		{ Of = 1, Part = "UpperTorso" }
	)
	Props.wind(stage, 1, Vector3.new(0, 60, 0))
	loops(stage, -1)
	local cord = Props.cord(stage, 0.14)
	stage:Each(function(t)
		local u = t / stage.Seconds
		stage:Place(2, THEY)
		stage:Place(1, CFrame.new(0.4, 35 - 27.5 * u ^ 1.5, -14 + 1.4 * u) * Props.FACING)
	end)
	stage:After(function()
		local hand = Props.hand(stage.Cast[1], "Left")
		if hand then
			cord.Place(hand, stage.Origin * Vector3.new(-1.2, 90, -12), 0)
		end
	end)
end

local HITS = 0.15 -- seconds into the shot; with the first two that is the mark Hit
local LANDS = 58 / 60 -- in the pose CatchesCrown: the crown is on the blade
local HERE = CFrame.new(0.9, 0, -11.6)

local function theCrown(stage: Stage)
	local speed = if stage.Short then 1.4 else 1
	local catches = HITS + LANDS / speed
	stage:Impact(HITS, Impacts.crownOff({ Of = 2, Part = "Head" }))
	stage:Pose(1, "CrownFall", { From = 0.13, Fade = 0, Speed = 1.3 })
	stage:Pose(1, "CatchesCrown", { At = HITS, Fade = 0, Speed = speed })
	stage:Pose(2, "Trapped", { From = 0.5, Fade = 0 })
	stage:Pose(2, "Struck", { At = HITS, Fade = 0, Speed = 0.7 })
	stage:Sound("LineCut", HITS)
	stage:Sound("BootsLand", HITS + 0.03)
	stage:Sound("CrownLands", catches)
	stage:Shake(HITS, Vector3.new(0.2, 0.5, 0), 0.4, 4)
	stage:Rim(1, BRASS, { Side = -1, Width = 0.09 })
	stage:Rim(2, RED, { Side = 1 })
	stage:Grade(Props.Dusk)
	Air.dust(stage, HITS, Vector3.new(0.6, 0, -12.6), 8, { Count = 22 })
	Air.shock(stage, HITS, Vector3.new(0.6, 0.3, -12.6), 18, PAPER, 0.35)
	Air.shatter(stage, HITS, Vector3.new(0.6, 0, -12.8), 3.6, { Hang = 0.3 })
	Props.sparks(stage, Vector3.new(1, 4, -12), Vector3.new(0, 2, 2), BRASS, HITS)
	Props.wind(stage, 1, function(t)
		return if t < HITS then Vector3.new(0, 60, 0) else Vector3.new(6, 40 * math.exp(-(t - HITS) * 5), 7)
	end)
	stage:Once(HITS, function()
		Fx.crack(stage.Origin * Vector3.new(0.6, 0, -12.6), 6)
	end)
	local crown = Crown.model(1.5)
	crown.Parent = stage.Folder
	stage.Maid:Add(crown)
	local from = THEM + Vector3.new(0, 6.2, 0)
	stage:Each(function(t)
		local since = math.max(0, t - HITS)
		if t < HITS then
			stage:Place(1, CFrame.new(0.6, 8 * (1 - t / HITS), -12.6) * Props.FACING)
			stage:Place(2, THEY)
		else
			stage:Place(1, HERE)
			local u = Props.out(since / 0.7)
			stage:Place(2, CFrame.new(0, 0, -14 - 5.5 * u) * Props.FACING)
		end
	end)
	stage:After(function(t)
		local own = stage.Cast[1]
		local blade = own and own.Model:FindFirstChild("BladeRight", true) :: BasePart?
		local tip = if blade
			then (blade.CFrame * CFrame.new(0, 0.3, -blade.Size.Z * 0.42)).Position
			else stage.Origin * Vector3.new(1, 6, -12)
		local start = stage.Origin * from
		local u = math.clamp((t - HITS) / (catches - HITS), 0, 1)
		if t < HITS then
			crown:PivotTo(CFrame.new(start))
		elseif u < 1 then
			local at = start:Lerp(tip, u) + Vector3.new(0, 17 * u * (1 - u), 0)
			crown:PivotTo(CFrame.new(at) * CFrame.Angles((1 - u) * 13, u * 5, (1 - u) * 4))
		else
			-- Round the point of the blade, slower and slower.
			local since = t - catches
			local turn = 7 * (1 - math.exp(-since * 2.4))
			crown:PivotTo(
				CFrame.new(tip) * CFrame.Angles(0.14 * math.exp(-since * 5) * math.sin(since * 22), turn, 0.1)
			)
		end
	end)
end

return { ["A thread"] = aThread, ["From above"] = fromAbove, ["The crown"] = theCrown }

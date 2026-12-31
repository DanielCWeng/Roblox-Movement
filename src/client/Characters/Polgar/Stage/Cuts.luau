--!strict
-- Her signature cuts, a second or two each. When they play: server/Fight/Cuts. docs/v3/scenes/polgar.md

local Air = require("../../../Scenes/Air")
local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Impacts = require("./Impacts")
local Look = require("../Look")
local Marks = require("../../../Scenes/Marks")
local Props = require("./Props")

type Stage = ClientTypes.Stage

local RED, BRASS, PAPER = Look.Red, Look.Brass, Look.Paper
local GREY, GREYER = Color3.fromRGB(178, 176, 172), Color3.fromRGB(148, 146, 144)

------------------------------------------------------------------------------------------------
-- Strike: everybody said that wall would hold
------------------------------------------------------------------------------------------------

local THROUGH, HITS = 0.46, 0.8
local WALL = -7
local BRICK = Vector3.new(2.7, 1.3, 1.1)
local ROWS, WIDE = 7, 5

local function wallComesDown(stage: Stage)
	stage:Strike(1, "WallBreaker", THROUGH, { Fade = 0, Speed = 1.2 })
	stage:Pose(2, "Shield", { Fade = 0 })
	stage:Pose(2, "GuardBreak", { At = THROUGH, Fade = 0.04, Speed = 0.6 })
	stage:Pose(2, "Struck", { At = HITS, Fade = 0, Speed = 0.6 })
	stage:Impact(HITS, Impacts.cut({ Of = 2, Part = "UpperTorso" }, -8))
	stage:Twos(0, THROUGH - 0.08)
	stage:Smear(1, "RightHand", THROUGH - 0.04, 0.3, RED)
	stage:Smear(1, "LeftHand", THROUGH - 0.04, 0.3, PAPER)
	stage:Rim(1, RED, { Side = 1 })
	stage:Rim(2, BRASS, { Side = -1 })
	stage:Shake(THROUGH, Vector3.new(0.3, 0.5, 0), 0.4, 5)
	stage:Shake(HITS, Vector3.new(0.5, 0.15, 0), 0.3, -4)
	stage:Grade(Props.Dusk)
	stage:Sound("ReelWinds")
	stage:Sound("PulledUp", THROUGH - 0.05)
	stage:Sound("LineCut", HITS)
	Air.dust(
		stage,
		THROUGH,
		Vector3.new(0, 0, WALL),
		9,
		{ Count = 26, Size = 1.4, Way = Vector3.new(0, 0.12, -1), Color = GREY }
	)
	Air.dust(stage, HITS, Vector3.new(0, 0, -12), 6, { Count = 14 })
	Props.sparks(stage, Vector3.new(0, 4, -10), Vector3.new(0, 1, -5), PAPER, THROUGH)
	Props.wind(stage, 1, function(t)
		return Vector3.new(0, 0, if t > THROUGH - 0.06 then 60 else 4)
	end)
	stage:Each(function(t)
		local u = math.clamp((t - THROUGH + 0.06) / (HITS - THROUGH + 0.06), 0, 1)
		stage:Place(1, CFrame.new(0, 0, -1.5 - 8.4 * u))
		local after = Props.out((t - HITS) / 0.5)
		stage:Place(2, CFrame.new(0, 0, -12.6 - 5 * after) * Props.FACING)
	end)
	if not stage.Close then
		return
	end
	local random = Random.new(2002)
	for row = 0, ROWS - 1 do
		for i = 0, WIDE - 1 do
			local x = (i - (WIDE - 1) / 2 + (if row % 2 == 0 then 0.25 else -0.25)) * BRICK.X
			local at = Vector3.new(x, (row + 0.5) * BRICK.Y, WALL)
			local part = Build.part(
				"Block",
				BRICK - Vector3.one * 0.06,
				stage.Origin * CFrame.new(at),
				if (row + i) % 3 == 0 then GREYER else GREY,
				{ Anchored = true, Material = Enum.Material.Concrete }
			)
			part.Parent = stage.Folder
			stage.Maid:Add(part)
			-- The nearer to her, the harder it flies.
			local off = Vector3.new(at.X, at.Y - 3.6, 0)
			local power = math.clamp(1.5 - off.Magnitude / 6, 0.15, 1.3)
			-- Fewer towards the side the lens is on, or they would hide the blow.
			local aside = if off.X > 0 then 0.6 else 2.6
			local way = Vector3.new(off.X * aside, off.Y * 2 + 5, -random:NextNumber(8, 15)) * power
			local spin = Vector3.new(random:NextNumber(-6, 6), random:NextNumber(-6, 6), random:NextNumber(-6, 6))
				* power
			stage:Each(function(t)
				local since = math.max(0, t - THROUGH)
				local y = math.max(BRICK.Y / 2, at.Y + way.Y * since - 22 * since * since)
				part.CFrame = stage.Origin
					* CFrame.new(at.X + way.X * since, y, at.Z + way.Z * since)
					* CFrame.Angles(spin.X * since, spin.Y * since, spin.Z * since)
			end)
		end
	end
end

------------------------------------------------------------------------------------------------
-- Answer: a fist meets a thread
------------------------------------------------------------------------------------------------

local MEETS, KNOTS = 0.34, 0.74

local function tied(stage: Stage)
	stage:Strike(1, "Ties", MEETS, { Fade = 0 })
	stage:Strike(2, "M1_2", MEETS, { Fade = 0, Speed = 0.8 })
	stage:Pose(2, "Frozen", { At = MEETS + 0.24, Fade = 0.1 })
	stage:Face(2, "Fierce")
	stage:Face(2, "Shock", KNOTS)
	stage:Impact(MEETS, Impacts.cut({ Of = 2, Part = "RightHand" }, 2))
	stage:Twos(0, MEETS - 0.06)
	stage:Rim(1, BRASS, { Side = -1 })
	stage:Rim(2, RED, { Side = 1 })
	stage:Shake(MEETS, Vector3.new(0.25, 0.05, 0), 0.22, 3)
	stage:Shake(KNOTS, Vector3.new(0.05, 0.1, 0), 0.16, -2)
	stage:Grade(Props.Dusk)
	stage:Focus(6, 4, 0.5)
	stage:Sound("CordHolds", MEETS)
	stage:Sound("ReelWinds", KNOTS - 0.12)
	Air.shock(stage, MEETS, Vector3.new(0.2, 4.1, -2.4), 4, PAPER, 0.18, CFrame.Angles(0, 0, math.pi / 2))
	Air.dust(stage, MEETS, Vector3.new(0, 0.2, -1), 6, { Way = Vector3.new(0, 0.1, 1), Count = 16 })
	Props.sparks(stage, Vector3.new(0, 4, -2), Vector3.new(0, 0.6, 5), BRASS)
	Props.wind(stage, 1, function(t)
		return Vector3.new(2, 0, if t < MEETS then 3 else 5 + 26 * math.exp(-(t - MEETS) * 5))
	end)
	local taut = Props.cord(stage, 0.1)
	local turns = {}
	for i = 1, 12 do
		turns[i] = Props.cord(stage, 0.08)
	end
	stage:After(function(t)
		local left, right = Props.hand(stage.Cast[1], "Left"), Props.hand(stage.Cast[1], "Right")
		local them = stage.Cast[2]
		local fist = Props.hand(them, "Right")
		local arm = them and them.Model:FindFirstChild("RightLowerArm", true) :: BasePart?
		if not (left and right and fist and arm) then
			return
		end
		if t < KNOTS - 0.1 then
			taut.Place(left, right, 0)
			for _, turn in turns do
				turn.Hide()
			end
			return
		end
		taut.Place(right, fist, 0)
		-- Round and round the arm.
		local out = math.clamp((t - KNOTS + 0.1) / 0.14, 0, 1) * #turns
		local function spot(n: number): Vector3
			local a = n * 1.7
			return arm.CFrame * Vector3.new(math.cos(a) * 0.62, 0.5 - n * 0.11, math.sin(a) * 0.62)
		end
		for i, turn in turns do
			if i <= out then
				turn.Place(spot(i - 1), spot(i), 0)
			else
				turn.Hide()
			end
		end
	end)
end

------------------------------------------------------------------------------------------------
-- LastHit: the string goes to its end
------------------------------------------------------------------------------------------------

local ONE, TWO, THREE = 0.14, 0.3, 0.52

local function lastOfTheString(stage: Stage)
	stage:Strike(1, "M1_1", ONE, { Fade = 0, Speed = 1.5 })
	stage:Strike(1, "M1_2", TWO, { Fade = 0.03, Speed = 1.5 })
	stage:Strike(1, "M1_4", THREE, { Fade = 0.04, Speed = 1.3 })
	stage:Pose(2, "HitLeft", { At = ONE, Fade = 0 })
	stage:Pose(2, "HitRight", { At = TWO, Fade = 0 })
	stage:Pose(2, "Struck", { At = THREE, Fade = 0, Speed = 0.55 })
	stage:Impact(THREE, Impacts.cut({ Of = 2, Part = "UpperTorso" }, 6))
	stage:Smear(1, "LeftHand", ONE - 0.06, 0.14, PAPER)
	stage:Smear(1, "RightHand", TWO - 0.06, 0.14, RED)
	stage:Smear(1, "RightHand", THREE - 0.1, 0.24, RED)
	stage:Rim(1, RED, { Side = -1 })
	stage:Rim(2, BRASS, { Side = 1 })
	for i, at in { ONE, TWO, THREE } do
		stage:Shake(
			at,
			Vector3.new(if i % 2 == 0 then -0.16 else 0.16, 0.05, 0) * (if i == 3 then 3 else 1),
			0.18,
			i * 1.5
		)
		stage:Sound("ScarfFlies", at - 0.05)
	end
	stage:Sound("LineCut", THREE)
	stage:Draw(ONE, 0.1, Marks.slash(PAPER, 22, 0.05), { Of = 2, Part = "UpperTorso" })
	stage:Draw(TWO, 0.1, Marks.slash(PAPER, -20, 0.05), { Of = 2, Part = "UpperTorso" })
	stage:Grade(Props.Dusk)
	Air.dust(stage, THREE, Vector3.new(0, 0, -5), 6, { Count = 16, Way = Vector3.new(0, 0.1, -1) })
	Props.sparks(stage, Vector3.new(0, 4, -4), Vector3.new(0, 1, -4), RED)
	Props.wind(stage, 1, Vector3.new(6, 0, 18))
	stage:Each(function(t)
		local after = Props.out((t - THREE) / 0.6)
		stage:Place(1, CFrame.new(0, 0, -0.4 * Props.smooth(t / THREE)))
		stage:Place(2, CFrame.new(0, 1.4 * after * (1.3 - after), -4.8 - 6 * after) * Props.FACING)
	end)
end

------------------------------------------------------------------------------------------------
-- Entrance and Victory
------------------------------------------------------------------------------------------------

local LANDS = 0.4

local function outOfTheSky(stage: Stage)
	stage:Pose(1, "Entrance", { Fade = 0 })
	stage:Sound("ScarfFlies")
	stage:Sound("BootsLand", LANDS)
	stage:Shake(LANDS, Vector3.new(0, 0.4, 0), 0.3, 3)
	stage:Rim(1, BRASS, { Side = 1 })
	stage:Grade(Props.Dusk)
	Air.dust(stage, LANDS, Vector3.zero, 7, { Count = 18, Way = Vector3.new(0, 0.1, 1) }) -- away from the lens
	Air.shock(stage, LANDS, Vector3.new(0, 0.3, 0), 15, PAPER, 0.3)
	Props.sparks(stage, Vector3.new(0, 4, 0), Vector3.new(1, 1, 0), BRASS, LANDS)
	Props.wind(stage, 1, function(t)
		return if t < LANDS then Vector3.new(0, 62, 4) else Vector3.new(6, 50 * math.exp(-(t - LANDS) * 6), 6)
	end)
	stage:Once(LANDS, function()
		Fx.crack(stage.Origin.Position, 5)
	end)
	local cord = Props.cord(stage, 0.12)
	local own = stage.Cast[1]
	stage:Each(function(t)
		if stage.Close then
			stage:Place(1, CFrame.new(0, 34 * (1 - math.min(1, t / LANDS)) ^ 1.1, 0))
		end
	end)
	stage:After(function(t)
		local right = Props.hand(own, "Right")
		if not right or not stage.Close then
			return
		end
		if t < LANDS - 0.06 then
			cord.Place(right, stage.Origin * Vector3.new(0, 80, 1), 0)
		elseif t < LANDS + 0.24 then
			-- She has let go, and it comes down after her.
			local u = (t - LANDS + 0.06) / 0.3
			cord.Place(right, right + Vector3.new(0, 40 * (1 - u), 0), 1.5 * u, t * 20)
		else
			cord.Hide()
		end
	end)
end

local THROWS = 26 / 60 -- in the pose Victory

local function theScarf(stage: Stage)
	stage:Pose(1, "Victory", { Fade = 0 })
	stage:Sound("ScarfFlies", THROWS - 0.08)
	stage:Sound("Gold", 0.95)
	stage:Rim(1, BRASS, { Side = -1 })
	stage:Grade(Props.Dusk)
	Props.sparks(stage, Vector3.new(0, 4, 0), Vector3.new(1, 0.8, 0), BRASS)
	local own = stage.Cast[1]
	if stage.Close and own then
		for _, name in { "BladeLeft", "BladeLeftGrip", "BladeLeftGuard", "BladeLeftTip", "BladeLeftSlit" } do
			local part = own.Model:FindFirstChild(name, true) :: BasePart?
			if part then
				part.LocalTransparencyModifier = 1 -- this hand has the scarf
			end
		end
	end
	Props.wind(stage, 1, function(t)
		-- One end hangs over her chest until she throws it.
		return if t < THROWS
			then Vector3.new(-2, 0, 2)
			else Vector3.new(-10 * math.exp(-(t - THROWS) * 2) + 7, 26 * math.exp(-(t - THROWS) * 3.4), 12)
	end)
end

return {
	Strike = { ["The wall comes down"] = wallComesDown },
	Answer = { Tied = tied },
	LastHit = { ["Last of the string"] = lastOfTheString },
	Entrance = { ["Out of the sky"] = outOfTheSky },
	Victory = { ["The scarf"] = theScarf },
}

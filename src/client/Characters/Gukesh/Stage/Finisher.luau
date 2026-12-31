--!strict
-- One quiet move, shot by shot: everything they could do, one small piece, and he is already putting it back.

local Air = require("../../../Scenes/Air")
local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Impacts = require("./Impacts")
local Ink = require("../../../Fx/Ink")
local Look = require("../Look")
local Props = require("./Props")

type Stage = ClientTypes.Stage

local GOLD, PAPER, GHOST = Look.Gold, Look.Paper, Look.Ghost
local THEM = Vector3.new(0, 0, -14)
local THEY = CFrame.new(THEM) * Props.FACING

-- Where they could still go. The last one is the one he answers.
local WAYS = {
	Vector3.new(-6.5, 0, -10),
	Vector3.new(6, 0, -9.5),
	Vector3.new(-7, 0, -18),
	Vector3.new(6.5, 0, -19),
	Vector3.new(0, 0, -8.5),
}
local FIRST, EACH = 0.25, 0.17 -- seconds: the first of them, and from one to the next

local function everyLine(stage: Stage)
	local closed = stage.Seconds - 0.35 -- all of them but one go out
	stage:Pose(1, "SeesIt", { Fade = 0, Speed = 1.7 / stage.Seconds })
	stage:Pose(2, "NoseToNose", { Fade = 0 })
	stage:Sound("LinesAll", FIRST)
	stage:Sound("Quiet", closed)
	stage:Rim(1, GOLD, { Side = 1 })
	stage:Rim(2, GHOST, { Side = -1 })
	stage:Grade({ Brightness = -0.08, Contrast = 0.2, Saturation = -0.35, TintColor = Color3.fromRGB(214, 220, 250) })
	Props.sparks(stage, Vector3.new(0, 4, -8), Vector3.new(0, 0.5, 0), GHOST)
	stage:Each(function()
		stage:Place(2, THEY)
	end)
	local up = Vector3.new(0, 0.1, 0)
	for i, spot in WAYS do
		local isLast = i == #WAYS
		local at = math.min(FIRST + (i - 1) * EACH, closed - 0.2)
		Props.line(
			stage,
			THEM + up,
			spot + up,
			0.45,
			at,
			0.16,
			if isLast then nil else closed,
			if isLast then GOLD else GHOST
		)
		Props.ghost(stage, 2, if isLast then GOLD else GHOST, function(t)
			local u = math.clamp((t - at) / 0.3, 0, 1)
			if t < at or (t >= closed and not isLast) then
				return nil
			end
			local feet = THEM:Lerp(spot, Props.out(u))
			return CFrame.lookAt(feet, Vector3.new(0, 0, 0.01)), 0.35 + 0.3 * u
		end)
	end
end

local SETS = 46 / 60 -- in the pose OneMove
local SQUARE = CFrame.new(0.2, 2.42, -2.05)

-- A square of light at the height of a table, for one small piece. up(t): how large it is.
local function square(stage: Stage, at: CFrame, up: (t: number) -> number)
	local frame = Ink.frame({ Color = GOLD, Material = Enum.Material.Neon })
	local inner = Ink.frame({ Color = GHOST, Material = Enum.Material.Neon })
	stage.Maid:Add(function()
		Ink.release(frame)
		Ink.release(inner)
	end)
	stage:Each(function(t)
		local size = math.max(0.02, up(t))
		local flat = stage.Origin * at * CFrame.Angles(math.pi / 2, 0, 0)
		frame.Place(flat, size, 0.07 * math.min(1, size))
		inner.Place(flat, size * 0.72, 0.03 * math.min(1, size))
	end)
end

local function oneQuietMove(stage: Stage)
	local speed = 1.3 / stage.Seconds
	local sets = SETS / speed
	stage:Pose(1, "OneMove", { Fade = 0, Speed = speed })
	stage:Sound("OnePiece", sets)
	stage:Rim(1, GOLD, { Side = -1, Width = 0.08 })
	stage:Grade({ Brightness = -0.04, Contrast = 0.16, Saturation = -0.2, TintColor = Color3.fromRGB(236, 230, 240) })
	stage:Focus(5, 3, 0.6)
	Props.sparks(stage, Vector3.new(0, 4, -1), Vector3.new(0, 0.3, 0), PAPER)
	local pawn = Props.piece(stage, "Pawn", 0.62)
	square(stage, SQUARE, function(t)
		-- When it stands, the square takes a small breath.
		return 1 + 0.25 * math.exp(-math.max(0, t - sets) * 9) * (if t >= sets then 1 else 0)
	end)
	stage:After(function(t)
		local hand = Props.hand(stage.Cast[1], "Right")
		if t >= sets or not hand then
			pawn:PivotTo(stage.Origin * SQUARE)
		else
			local at = hand - Vector3.new(0, 0.72, 0)
			local goal = (stage.Origin * SQUARE).Position
			pawn:PivotTo(CFrame.new(at:Lerp(goal, math.clamp(1 - (sets - t) / 0.12, 0, 1))))
		end
	end)
end

local HITS = 0.2 -- seconds into the shot; with the first two that is the mark Hit
local LIFTS, STANDS = 34 / 60, 60 / 60 -- in the pose PutsBack

local function backOnItsSquare(stage: Stage)
	stage:Impact(HITS, Impacts.quiet({ Of = 2, Part = "UpperTorso" }))
	stage:Pose(1, "PutsBack", { Fade = 0 })
	stage:Pose(2, "Frozen", { Fade = 0 })
	stage:Pose(2, "Struck", { At = HITS, Fade = 0, Speed = 0.6 })
	stage:Face(2, "Shock")
	stage:Sound("QuietBlow", HITS)
	stage:Sound("PieceBack", STANDS)
	stage:Shake(HITS, Vector3.new(0.2, 0.5, 0), 0.4, 4)
	stage:Rim(1, GOLD, { Side = -1, Width = 0.09 })
	stage:Rim(2, GOLD, { Side = 1 })
	stage:Grade(Props.Dusk)
	Air.dust(stage, HITS, THEM, 8, { Count = 22 })
	Air.shock(stage, HITS, THEM + Vector3.new(0, 0.3, 0), 18, PAPER, 0.35)
	Air.shatter(stage, HITS, THEM, 3.6, { Hang = 0.3 })
	Props.sparks(stage, Vector3.new(0, 5, -12), Vector3.new(0, 3, 0), GOLD, HITS)
	stage:Once(HITS, function()
		local spot = (stage.Origin * CFrame.new(THEM)).Position
		Look.box(spot, 7, 15, 0.8)
		Look.box(spot, 4.4, 20, 0.7, PAPER)
		Fx.crack(spot, 7)
	end)
	stage:Each(function(t)
		local since = math.max(0, t - HITS)
		if since == 0 then
			stage:Place(2, THEY)
		else
			local u = Props.out(since / 0.9)
			stage:Place(2, CFrame.new(0, 7 * u * (1.35 - u), -14 - 7 * u) * Props.FACING)
		end
	end)
	-- He doesn't look. The piece goes back to where it was.
	local pawn = Props.piece(stage, "Pawn", 0.62)
	local home = CFrame.new(-0.5, 2.42, -1.95)
	square(stage, SQUARE, function(t)
		return 1 - Props.smooth((t - LIFTS) / 0.25)
	end)
	square(stage, home, function(t)
		return Props.out((t - LIFTS) / 0.2)
	end)
	stage:After(function(t)
		local hand = Props.hand(stage.Cast[1], "Right")
		if t < LIFTS or not hand then
			pawn:PivotTo(stage.Origin * SQUARE)
		elseif t < STANDS then
			local at = hand - Vector3.new(0, 0.72, 0)
			pawn:PivotTo(CFrame.new(at:Lerp((stage.Origin * home).Position, math.clamp(1 - (STANDS - t) / 0.12, 0, 1))))
		else
			pawn:PivotTo(stage.Origin * home)
		end
	end)
end

return { ["Every line"] = everyLine, ["One quiet move"] = oneQuietMove, ["And back on its square"] = backOnItsSquare }

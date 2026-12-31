--!strict
--[[
	The Only Move It Knows, shot by shot. The position is a real one: white Kg1, Re1 and pawns f2, g2, h2; black Kg8, Qb2, Nc3
	and pawns a7, f7, g7, h7. Black is winning. Then somebody drops a crumb next to the rook, and it is mate on e8.
]]

local Air = require("../../../Scenes/Air")
local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Impacts = require("./Impacts")
local Look = require("../Look")
local Pieces = require("../../../Model/Pieces")
local Props = require("./Props")

type Stage = ClientTypes.Stage
type Set = { Rook: Model, King: Model, Crumb: BasePart }

local LIGHT, DARK = Color3.fromRGB(232, 220, 196), Color3.fromRGB(112, 128, 112)
local WHITE, BLACK = Color3.fromRGB(240, 232, 214), Color3.fromRGB(58, 50, 60)
local CELL, TOP = 1.3, 0.6
local MIDDLE = Vector3.new(0, 0, -9)
local HERE, THEM = CFrame.new(0.5, 0, -1.4), CFrame.new(0, 0, -16.4)

local HEIGHTS = { King = 2.5, Queen = 2.2, Knight = 1.7, Rook = 1.6, Pawn = 1.2 }
local MEN = {
	{ "King", 7, 1, true },
	{ "Pawn", 6, 2, true },
	{ "Pawn", 7, 2, true },
	{ "Pawn", 8, 2, true },
	{ "Queen", 2, 2, false },
	{ "Knight", 3, 3, false },
	{ "Pawn", 1, 7, false },
	{ "Pawn", 6, 7, false },
	{ "Pawn", 7, 7, false },
	{ "Pawn", 8, 7, false },
} :: { { any } }

-- White sits on the pigeon's side. file and rank from 1 to 8.
local function square(file: number, rank: number): Vector3
	return MIDDLE + Vector3.new((file - 4.5) * CELL, TOP, (4.5 - rank) * CELL)
end
local FROM, TO, MATED = square(5, 1), square(5, 8), square(7, 8)
local CRUMB = FROM + Vector3.new(0.1, 0.14, 0.95)

-- The board stands there for the whole scene; only the first shot that needs it builds it.
local function set(stage: Stage): Set
	local known = stage.Memory.Set :: Set?
	if known then
		return known
	end
	local function keep(thing: Instance)
		thing.Parent = stage.Folder
		stage.SceneMaid:Add(thing)
	end
	local function block(size: Vector3, at: Vector3, color: Color3): BasePart
		local part = Build.part("Block", size, stage.Origin * CFrame.new(at), color, { Anchored = true })
		keep(part)
		return part
	end
	local function man(kind: string, at: Vector3, light: boolean): Model
		local model = Pieces.piece(kind, HEIGHTS[kind], { Color = if light then WHITE else BLACK, Detail = 0.6 })
		keep(model)
		local yaw = if light then 0 else math.pi
		model:PivotTo(stage.Origin * CFrame.new(at) * CFrame.Angles(0, yaw, 0))
		return model
	end
	local wide = CELL * 8
	block(Vector3.new(wide + 0.9, TOP - 0.1, wide + 0.9), MIDDLE + Vector3.new(0, (TOP - 0.1) / 2, 0), Look.Ink)
	for i = 0, 63 do
		local file, rank = i % 8 + 1, i // 8 + 1
		local at = square(file, rank) - Vector3.new(0, 0.06, 0)
		block(Vector3.new(CELL, 0.12, CELL), at, if (file + rank) % 2 == 1 then LIGHT else DARK)
	end
	for _, one in MEN do
		man(one[1], square(one[2], one[3]), one[4])
	end
	local made = {
		Rook = man("Rook", FROM, true),
		King = man("King", MATED, false),
		Crumb = block(Vector3.new(0.34, 0.26, 0.3), CRUMB, Look.Crumb),
	}
	stage.Memory.Set = made
	return made
end

local function stand(model: Model, stage: Stage, at: Vector3, turn: CFrame?)
	model:PivotTo(stage.Origin * CFrame.new(at) * (turn or CFrame.identity))
end

local LANDS = 0.16

local function aCrumb(stage: Stage)
	local men = set(stage)
	stage:Pose(1, "Stares", { Fade = 0 })
	stage:Pose(1, "PecksCrumb", { At = 0.36, Fade = 0.1, Speed = 0.1 }) -- its head goes over to it, and nothing else does
	stage:Pose(2, "LookAround", { Fade = 0 })
	stage:Face(1, "Calm")
	stage:Sound("CrumbDrops", LANDS)
	stage:Sound("HeadTurns", 0.36)
	stage:Rim(1, Look.Orange, { Side = 1 })
	stage:Grade(Props.Morning)
	Props.tail(stage, function()
		return 0.3, -26
	end)
	stage:Once(LANDS + 0.04, function()
		Fx.star(stage.Origin * (CRUMB + Vector3.new(0, 0.4, 0)), 1.5, Look.Orange)
	end)
	stage:Each(function(t)
		stage:Place(1, HERE)
		stage:Place(2, THEM * Props.FACING)
		local up = 7 * (1 - math.min(1, t / LANDS))
			+ 0.5 * math.exp(-(t - LANDS) * 9) * math.abs(math.sin((t - LANDS) * 18))
		men.Crumb.CFrame = stage.Origin
			* CFrame.new(CRUMB + Vector3.new(0, math.max(0, up), 0))
			* CFrame.Angles(up, up * 2, 0)
	end)
end

local PECKS = 21 / 60 -- in the pose
local SLIDES = 0.38 -- seconds

local function theMove(stage: Stage)
	local men = set(stage)
	local speed = if stage.Short then 1.6 else 1
	local pecks = PECKS / speed
	local mate = pecks + SLIDES
	stage:Pose(1, "PecksCrumb", { Fade = 0, Speed = speed })
	stage:Sound("PeckBoard", pecks)
	stage:Sound("RookSlides", pecks + 0.02)
	stage:Sound("Mate", mate)
	stage:Shake(pecks, Vector3.new(0, 0.1, 0), 0.14, 1)
	stage:Shake(mate, Vector3.new(0.05, 0.12, 0), 0.2, -2)
	stage:Grade(Props.Morning)
	stage:Rim(1, Look.Orange, { Side = 1 })
	Props.tail(stage, function(t)
		return 0.3, if t < pecks + 0.3 then 10 else -26
	end)
	Air.dust(stage, mate, TO, 1.6, { Count = 8, Size = 0.3 })
	stage:Once(mate, function()
		local king = stage.Origin * CFrame.new(MATED + Vector3.new(0, 0.08, 0))
		Fx.ring(king, 2.6, 0.5, Look.Orange)
		Fx.star(stage.Origin * (TO + Vector3.new(0, 1.2, 0)), 2, Look.Paper)
	end)
	stage:Each(function(t)
		stage:Place(1, HERE)
		Props.eachVictim(stage, function(index)
			stage:Place(index, Props.AWAY)
		end)
		if t >= pecks then
			men.Crumb.CFrame = CFrame.new(0, -400, 0) -- eaten
		end
		local u = Props.out((t - pecks) / SLIDES)
		local wobble = math.exp(-math.max(0, t - mate) * 8) * math.sin(math.max(0, t - mate) * 40) * 0.12
		stand(men.Rook, stage, FROM:Lerp(TO, u), CFrame.Angles(if t > pecks and t < mate then 0.14 else wobble, 0, 0))
	end)
end

local TIPS, FALLS = 0.42, 0.8 -- seconds: the small king gives up; with the shots before it the second one is the mark Hit
local TURNS = 0.24 -- after that
local WALKS = 5.4 -- studs per second

local function atYou(stage: Stage)
	local men = set(stage)
	stand(men.Rook, stage, TO)
	men.Crumb.CFrame = CFrame.new(0, -400, 0)
	stage:Pose(1, "Stares", { Fade = 0 })
	stage:Pose(1, "Parade", { At = FALLS + TURNS - 0.08, Fade = 0.12 })
	stage:Face(1, "Calm")
	stage:Face(1, "Shut", 0.38)
	stage:Face(1, "Calm", 0.45)
	stage:Face(1, "Smug", FALLS + TURNS)
	stage:Pose(2, "LookUp", { Fade = 0 })
	stage:Pose(2, "Frozen", { At = FALLS, Fade = 0 })
	stage:Face(2, "Shock")
	stage:Impact(FALLS, Impacts.mate({ Of = 2, Part = "Head" }))
	stage:Sound("Blink", 0.38)
	stage:Sound("OneCoo", 0.5)
	stage:Sound("KingTips", FALLS)
	stage:Sound("WalksOff", FALLS + TURNS)
	stage:Rim(1, Look.Orange, { Side = 1 })
	stage:Grade(Props.Morning)
	Props.tail(stage, function(t)
		return if t > FALLS then 0.8 else 0.3, if t > FALLS then 16 else -26
	end)
	local flat = FALLS + 0.42
	stage:Shake(FALLS, Vector3.new(0.1, 0.25, 0), 0.25, 3)
	stage:Shake(flat, Vector3.new(0, 0.35, 0), 0.25, -2)
	Air.dust(stage, flat, Vector3.new(0, 0, -19), 6, { Count = 18 })
	stage:Each(function(t)
		-- The king falls, and whoever played black falls the same way.
		local tipped = Props.out((t - TIPS) / 0.1) * 0.12 + math.clamp((t - TIPS) / (FALLS - TIPS), 0, 1) ^ 3 * 1.36
		stand(
			men.King,
			stage,
			MATED + Vector3.new(0, 0.42 * math.sin(math.min(tipped, 1.5)), 0),
			CFrame.Angles(-math.min(tipped, 1.5), 0, 0) * CFrame.Angles(0, math.pi, 0)
		)
		local down = math.clamp((t - FALLS) / 0.42, 0, 1) ^ 2
		local bounce = if t > flat then 0.1 * math.exp(-(t - flat) * 9) * math.abs(math.sin((t - flat) * 16)) else 0
		stage:Place(
			2,
			THEM * CFrame.Angles(-(down - bounce) * math.pi / 2, 0, 0) * CFrame.new(0, 0.5 * down, 0) * Props.FACING
		)
		-- It has seen enough.
		local since = math.max(0, t - FALLS)
		local yaw = math.pi * Props.smooth(since / TURNS)
		local far = WALKS * math.max(0, since - TURNS)
		stage:Place(1, HERE * CFrame.new(0, 0, far) * CFrame.Angles(0, yaw, 0))
	end)
end

return { ["There is a crumb"] = aCrumb, ["The only move it knows"] = theMove, ["It looks at you"] = atYou }

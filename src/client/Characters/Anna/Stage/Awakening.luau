--!strict
-- Full Herd, shot by shot: a hand that knows better, one move, and the hill behind her is full of cows. docs/v3/scenes/anna.md

local Air = require("../../../Scenes/Air")
local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Costume = require("../Costume")
local Fx = require("../../../Fx/Fx")
local HeroHand = require("../../../Model/HeroHand")
local Look = require("../Look")
local Marks = require("../../../Scenes/Marks")
local Moves = require("../Cow/Moves")
local Props = require("./Props")
local TablePieces = require("../../../Model/TablePieces")

type Stage = ClientTypes.Stage

local PAPER = Look.Milk
local P: any = Moves.Poses
local TOP = 3 -- studs: the table
local SQUARE = 0.44
local BOARD = CFrame.new(0, TOP + 0.12, -2.75)
local LIGHT, DARK = Color3.fromRGB(240, 226, 200), Color3.fromRGB(150, 104, 74)
local IVORY, PLUM = Color3.fromRGB(250, 242, 226), Color3.fromRGB(86, 60, 74)

-- Her opening with one knight still at home. Who plays White sits at +z.
local PIECES: { { any } } = {
	{ "King", 5, 1, true },
	{ "Queen", 4, 1, true },
	{ "Rook", 1, 1, true },
	{ "Rook", 8, 1, true },
	{ "Bishop", 3, 1, true },
	{ "Bishop", 6, 1, true },
	{ "Knight", 2, 3, true },
	{ "Pawn", 1, 2, true },
	{ "Pawn", 2, 2, true },
	{ "Pawn", 3, 2, true },
	{ "Pawn", 4, 3, true },
	{ "Pawn", 5, 3, true },
	{ "Pawn", 6, 2, true },
	{ "Pawn", 7, 2, true },
	{ "Pawn", 8, 2, true },
	{ "King", 5, 8, false },
	{ "Queen", 4, 8, false },
	{ "Rook", 1, 8, false },
	{ "Rook", 8, 8, false },
	{ "Knight", 3, 6, false },
	{ "Knight", 6, 6, false },
	{ "Bishop", 4, 6, false },
	{ "Pawn", 4, 5, false },
	{ "Pawn", 5, 5, false },
	{ "Pawn", 1, 7, false },
	{ "Pawn", 2, 7, false },
	{ "Pawn", 6, 7, false },
	{ "Pawn", 7, 7, false },
	{ "Pawn", 8, 7, false },
}
local HIGH = { King = 0.86, Queen = 0.78, Bishop = 0.66, Knight = 0.62, Rook = 0.54, Pawn = 0.46 }

local function square(file: number, rank: number): CFrame
	return BOARD * CFrame.new((file - 4.5) * SQUARE, 0.06, (4.5 - rank) * SQUARE)
end

-- The table, the board and all that stands on it, but for the knight that somebody is about to move.
local function tableFor(stage: Stage)
	local function add(size: Vector3, at: CFrame, color: Color3, material: Enum.Material?)
		local part = Build.part("Block", size, stage.Origin * at, color, { Material = material, Anchored = true })
		part.Parent = stage.Folder
		stage.Maid:Add(part)
	end
	add(Vector3.new(6.4, 0.24, 4.2), CFrame.new(0, TOP - 0.12, -2.9), Color3.fromRGB(250, 246, 238), Enum.Material.Wood)
	for x = -1, 1, 2 do
		for z = -1, 1, 2 do
			add(Vector3.new(0.34, TOP, 0.34), CFrame.new(2.8 * x, TOP / 2 - 0.1, -2.9 + 1.7 * z), Look.Sky)
		end
	end
	add(Vector3.new(1.7, 0.3, 1.5), CFrame.new(0, 1.2, 0.35), Look.Sky)
	add(Vector3.new(1.2, 1.2, 1.1), CFrame.new(0, 0.55, 0.35), Color3.fromRGB(172, 144, 116), Enum.Material.Wood)
	add(Vector3.new(SQUARE * 8.7, 0.1, SQUARE * 8.7), BOARD * CFrame.new(0, -0.06, 0), Color3.fromRGB(110, 74, 54))
	for file = 1, 8 do
		for rank = 1, 8 do
			add(
				Vector3.new(SQUARE, 0.06, SQUARE),
				square(file, rank) * CFrame.new(0, -0.05, 0),
				if (file + rank) % 2 == 0 then DARK else LIGHT
			)
		end
	end
	for _, piece in PIECES do
		local kind, white = piece[1], piece[4] == true
		local model = TablePieces.new(
			kind,
			(HIGH :: any)[kind] * 1.1,
			if white then IVORY else PLUM,
			if white then Look.Sky else Look.Brass
		)
		Props.put(stage, model)(square(piece[2], piece[3]) * CFrame.Angles(0, if white then 0 else math.pi, 0))
	end
end

local function knight(stage: Stage): (at: CFrame) -> ()
	return Props.put(stage, TablePieces.new("Knight", HIGH.Knight * 1.1, IVORY, Look.Sky))
end

-- A game on a summer evening. She has been looking at it for a while. Somebody comes and only looks once.
local function herMove(stage: Stage)
	stage:World("Garden")
	Props.alone(stage)
	Props.mother(stage)
	local own = stage.Cast[1]
	if stage.Close and own then
		Costume.bell(own, false)
	end
	stage:Pose(1, "Thinks", { Fade = 0, From = 0.2 })
	stage:Pose(Props.MOTHER, "LooksOver", { Fade = 0, From = 0.1 })
	stage:Sound("Meadow", 0)
	stage:Rim(1, Look.Moon, { Side = 1, Width = 0.08 })
	stage:Rim(Props.MOTHER, Look.Moon, { Side = 1, Width = 0.08 })
	stage:Focus(8, 6, 0.5)
	Props.wind(stage, Vector3.new(2, 0, 1))
	if not stage.Close then
		return
	end
	tableFor(stage)
	knight(stage)(square(5, 2))
	stage:Each(function(t)
		stage:Place(1, CFrame.identity)
		local near = Look.smooth(t / 0.55)
		stage:Place(Props.MOTHER, CFrame.new(1.5 - 0.35 * near, 0, 3.4 - 1.7 * near))
	end)
end

-- Out of the corner of the picture comes a black sleeve, and the knight goes where it has always belonged.
local LIFTS, DOWN = 0.22, 0.62

local function aBetterMove(stage: Stage)
	stage:World("Garden")
	Props.alone(stage)
	stage:Sound("PieceDown", DOWN)
	stage:Sound("SceneBell", DOWN + 0.06)
	stage:Shake(DOWN, Vector3.new(0, 0.05, 0), 0.2, 1)
	if not stage.Close then
		return
	end
	tableFor(stage)
	local move = knight(stage)
	local hand = HeroHand.new(Color3.fromRGB(246, 210, 184), Color3.fromRGB(52, 46, 58))
	hand.Model:ScaleTo(0.62)
	hand.Model.Parent = stage.Folder
	stage.Maid:Add(hand.Model)
	local from, to = square(5, 2).Position, square(7, 3).Position
	stage:Each(function(t)
		Props.eachVictim(stage, function(index)
			stage:Place(index, Props.AWAY)
		end)
		stage:Place(1, Props.AWAY)
		stage:Place(Props.MOTHER, Props.AWAY)
		local u = Look.smooth((t - LIFTS) / (DOWN - LIFTS))
		local at = from:Lerp(to, u) + Vector3.new(0, 0.75 * math.sin(u * math.pi), 0)
		move(CFrame.new(at))
		-- Down to it, along with it, and away again.
		local comes = 1 - Look.out(t / LIFTS)
		local goes = Look.smooth((t - DOWN - 0.12) / 0.4)
		local wrist = at + Vector3.new(0.34, 1.06, 0.5) + Vector3.new(1.4, 1.6, 1.6) * (comes + goes * 0.8)
		hand:Pose("Pinch", if goes > 0 then 1 - goes else 1)
		hand.Model:PivotTo(
			stage.Origin * CFrame.lookAt(wrist, at + Vector3.new(0, 0.5, 0)) * CFrame.Angles(0, 0, math.rad(20))
		)
	end)
	-- The two squares of the Cow light up: b3 and g3.
	for i, file in { 2, 7 } do
		local glow =
			Build.part("Block", Vector3.new(SQUARE, 0.05, SQUARE), stage.Origin * square(file, 3), Look.Brass, {
				Material = Enum.Material.Neon,
				Anchored = true,
				Shadow = false,
			})
		glow.Parent = stage.Folder
		stage.Maid:Add(glow)
		stage:Each(function(t)
			local on = Look.pop((t - DOWN - (2 - i) * 0.08) / 0.2)
			glow.Transparency = if t < DOWN then 1 else 0
			glow.Size = Vector3.new(SQUARE * on, 0.05, SQUARE * on)
		end)
	end
	Air.motes(stage, BOARD.Position + Vector3.new(0, 0.8, 0), Vector3.new(4, 1.6, 4), {
		Count = 24,
		Size = 0.04,
		Color = Look.Moon,
		Glow = true,
		Wind = Vector3.new(0.1, 0.5, 0),
		At = DOWN,
	})
end

-- Up on her hind legs, a bell over her head, and one after the other they come over the edge of the picture.
local REARS, MOO = 0.1, 0.72
local HERD = {
	{ -5.4, 3.4, 0.0 },
	{ 5.2, 3.0, 0.06 },
	{ -9.8, 5.4, 0.12 },
	{ 9.6, 5.8, 0.16 },
	{ -3.4, 8.6, 0.2 },
	{ 4.2, 9.2, 0.24 },
}

local function fullHerd(stage: Stage)
	local own = stage.Cast[1]
	if stage.Close and own then
		Costume.bell(own, true)
	end
	Props.alone(stage)
	Props.ride(stage, "Awaken", { At = REARS, Fade = 0 })
	stage:Face(1, "Shout", MOO)
	stage:Sound("SceneHooves", 0)
	stage:Sound("Rises", 0)
	stage:Sound("SceneMoo", MOO)
	stage:Shake(MOO, Vector3.new(0, 0.35, 0), 0.6, 4)
	stage:Rim(1, Look.Moon, { Side = 1, Width = 0.1 })
	stage:Grade(Props.Evening)
	for i, one in HERD do
		Props.cow(stage, { Simple = true, Coat = i % 3 + 1 }, function(t)
			local u = Look.out((t - one[3]) / 0.5)
			local moos = Look.smooth((t - MOO + 0.06) / 0.08) * (1 - Look.smooth((t - 1.6) / 0.2))
			return {
				At = CFrame.new(one[1], 0, one[2] + 26 * (1 - u)) * CFrame.Angles(0, math.rad(one[1] * 1.4), 0),
				Speed = 30 * (1 - u),
				Pose = if moos > 0 then Moves.blend(P.Rest, P.Moos, moos) else nil,
			}
		end)
	end
	-- As far as the lens and no further: from inside one sees nothing but the ring.
	Props.moo(stage, MOO, Vector3.zero, 4, 9, 1.1, 0.5)
	Props.moo(stage, MOO + 0.12, Vector3.zero, 3, 7, 0.8, 0.5)
	Air.shock(stage, MOO, Vector3.new(0, 0.3, 0), 26, PAPER, 0.4)
	Air.dust(stage, 0.3, Vector3.new(0, 0, 4), 12, { Count = 24, Size = 1.2 })
	stage:Draw(MOO, 0.16, Marks.lines(PAPER, { Inner = 0.95, Wide = 0.07, Count = 40 }))
	Props.wind(stage, function(t)
		return if t < MOO then Vector3.new(0, 0, 6) else Vector3.new(4, 26 * math.exp(-(t - MOO) * 3), 12)
	end)
	Props.sparks(stage, Vector3.new(0, 5, 0), Vector3.new(0, 6, 0), Look.Moon, MOO)
	stage:Once(MOO, function()
		Fx.squares(CFrame.lookAlong(stage.Origin.Position + Vector3.new(0, 3, 0), Vector3.yAxis), 18, 20, Look.Sky)
	end)
end

return { ["Her move"] = herMove, ["A better move"] = aBetterMove, ["Full herd"] = fullHerd }

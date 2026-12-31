--!strict
--[[
	Slam: the table he hits, and what it does to the pieces: all of them jump, some leave the board, one king rolls
	on when everything else lies still, and that one he puts up again. Everything follows the frame of the pose "Slam", so the
	emote and the scene after a lost duel show the same thing.
]]

local ClientTypes = require("../../ClientTypes")
local Events = require("../../Events")
local Fx = require("../../Fx/Fx")
local Marble = require("./Marble")
local PieceFall = require("@game/ReplicatedStorage/Shared/Core/PieceFall")
local Pieces = require("../../Model/Pieces")

type Piece = { Model: Model, Tall: number, Home: Vector3, Fall: PieceFall.Fall }

local Slam = {}

-- Frames of the pose.
Slam.Blow = 44
Slam.Frames = 248
Slam.Sorry = 222 -- and that is when he says it
local TAKES, STANDS = 203, 214

local AHEAD, HEIGHT = 3.6, 2.45 -- studs; Poses/Fist hits exactly there
local SHAKES = 90 -- studs: a whole district hears about it
local FPS = 60

local KING_TALL = 1.3
-- From the middle of the table, x to his right, z towards him.
local KING: PieceFall.Fall = {
	Tall = KING_TALL,
	Rise = 0.9,
	Out = { 0, 0 },
	Drop = 0,
	Heading = -7.2,
	Turns = 0,
	Rolls = 1.3,
	Arc = 5,
}
local KING_FROM = Vector3.new(0.5, 0, 1.8)

-- Kind, dark, x, z.
local OTHERS: { { any } } = {
	{ "King", true, 0.35, -1.75 },
	{ "Queen", false, -0.35, 0.35 },
	{ "Queen", true, 1.05, -1.05 },
	{ "Rook", false, 1.75, 1.05 },
	{ "Rook", true, -1.75, -1.75 },
	{ "Bishop", false, -1.05, 1.05 },
	{ "Knight", true, 0.35, -0.35 },
	{ "Pawn", false, -1.75, 1.05 },
	{ "Pawn", false, 1.05, 0.35 },
	{ "Pawn", true, -1.05, -0.35 },
	{ "Pawn", true, 1.75, -0.35 },
}
local TALL: { [string]: number } = { King = KING_TALL, Queen = 1.2, Bishop = 1.05, Knight = 1, Rook = 0.9, Pawn = 0.75 }
local LEAVES = 2.9 -- studs from the middle at which a piece is over the edge

local CLOCK_AT = CFrame.new(-2.05, 0, 0.1) * CFrame.Angles(0, math.rad(90), 0)

local function falls(random: Random, kind: string, home: Vector3): PieceFall.Fall
	-- Away from the fist, and further the nearer they were to it.
	local out = Vector3.new(home.X * random:NextNumber(0.1, 0.5), 0, home.Z * 0.2 - random:NextNumber(0.1, 0.9))
	local ends = home + out
	local over = math.abs(ends.X) > 2.1 or ends.Z < -2.1
	if over then
		out = Vector3.new(ends.X, 0, ends.Z).Unit * random:NextNumber(LEAVES, LEAVES + 1.4) - home
	end
	return {
		Tall = TALL[kind],
		Rise = random:NextNumber(1, 2.6),
		Out = { out.X, out.Z },
		Drop = if over then HEIGHT else 0,
		Heading = random:NextNumber(0, math.pi * 2),
		Turns = random:NextInteger(0, 1),
		Rolls = random:NextNumber(0.1, 0.35),
		Arc = random:NextNumber(-0.7, 0.7),
	}
end

local function put(piece: Piece, top: CFrame, state: PieceFall.State)
	piece.Model:PivotTo(
		top
			* CFrame.new(piece.Home + Vector3.new(state.X, state.Y, state.Z))
			* CFrame.Angles(0, state.Heading, 0)
			* CFrame.Angles(state.Tilt, 0, 0)
			* CFrame.Angles(0, state.Spin, 0)
			* CFrame.new(0, -PieceFall.Middle * piece.Tall, 0)
	)
end

-- The king rights himself over his foot, with a hand on his head, and isn't quite straight. Then he is.
local function righted(king: Piece, top: CFrame, frame: number)
	local u = math.clamp((frame - TAKES) / (STANDS - TAKES), 0, 1)
	local lies = PieceFall.at(KING, PieceFall.still(KING))
	local way = Vector3.new(math.sin(lies.Heading), 0, math.cos(lies.Heading))
	local foot = king.Home + Vector3.new(lies.X, 0, lies.Z) - way * PieceFall.Middle * KING_TALL
	local tilt = math.pi / 2 * (1 - u * u * (3 - 2 * u))
	local middle = PieceFall.Middle * KING_TALL
	local straight = math.clamp((frame - STANDS) / 5, 0, 1)
	put(king, top, {
		X = foot.X - king.Home.X + way.X * math.sin(tilt) * middle,
		Y = math.cos(tilt) * middle + math.sin(tilt) * lies.Y,
		Z = foot.Z - king.Home.Z + way.Z * math.sin(tilt) * middle,
		Heading = lies.Heading,
		Tilt = tilt,
		Spin = lies.Spin + 0.5 * straight,
		Down = true,
	})
end

export type Slam = { Draw: (feet: CFrame, frame: number) -> (), Knocks: { number } }

--[[
	maid: takes it all away again. feet: the floor under him. Knocks: the frames on which something is heard falling or
	rolling, in order.
]]
function Slam.new(maid: ClientTypes.Maid, parent: Instance): Slam
	local table_ = Marble.table(HEIGHT, maid)
	local clock = Pieces.prop("Clock", 1.7, { Color = Marble.Lacquer, Trim = Marble.Gold })
	clock.Parent = parent
	maid:Add(clock)
	local random = Random.new(6) -- the pieces fall the same way every time: it has been looked at, and it is funny
	local king: Piece =
		{ Model = Marble.piece("King", KING_TALL, Marble.Ivory), Tall = KING_TALL, Home = KING_FROM, Fall = KING }
	local pieces = { king }
	for _, one in OTHERS do
		local kind, home = one[1], Vector3.new(one[3], 0, one[4])
		table.insert(pieces, {
			Model = Marble.piece(kind, TALL[kind], if one[2] then Marble.Lacquer else Marble.Ivory, 0.4),
			Tall = TALL[kind],
			Home = home,
			Fall = falls(random, kind, home),
		})
	end
	local knocks = {}
	for i, piece in pieces do
		piece.Model.Parent = parent
		maid:Add(piece.Model)
		if i % 2 == 0 then
			table.insert(knocks, Slam.Blow + math.round(PieceFall.air(piece.Fall) * FPS))
		end
	end
	-- Every half turn of the king is a knock, and they come slower and slower.
	local half = math.pi
	for frame = Slam.Blow, Slam.Frames do
		if PieceFall.at(KING, (frame - Slam.Blow) / FPS).Spin >= half then
			half += math.pi
			table.insert(knocks, frame)
		end
	end
	table.insert(knocks, STANDS)
	table.sort(knocks)

	return {
		Knocks = knocks,
		Draw = function(feet, frame)
			local after = (frame - Slam.Blow) / FPS
			-- The table jumps, too, and comes down where it was.
			local jolt = if after > 0 then math.exp(-after * 9) * math.sin(after * 40) else 0
			local at = feet * CFrame.new(0, 0.1 * math.abs(jolt), -AHEAD) * CFrame.Angles(math.rad(1.6) * jolt, 0, 0)
			table_.Place(at)
			local top = at * CFrame.new(0, HEIGHT + 0.08, 0)
			local hop = math.max(0, 0.28 - (after - 0.13) ^ 2 * 18)
			local askew = math.clamp(after / 0.26, 0, 1)
			clock:PivotTo(top * CFrame.new(-0.12 * askew, hop, 0) * CLOCK_AT * CFrame.Angles(0, 0.55 * askew, 0))
			for _, piece in pieces do
				if piece == king and frame >= TAKES then
					righted(king, top, frame)
				elseif after <= 0 then
					piece.Model:PivotTo(top * CFrame.new(piece.Home))
				else
					put(piece, top, PieceFall.at(piece.Fall, after))
				end
			end
		end,
	}
end

-- What the blow does around him, once: paper dust, and everybody's boards.
function Slam.blow(feet: CFrame)
	local at = (feet * CFrame.new(0.3, HEIGHT, -AHEAD + 0.6)).Position
	Fx.star(at + Vector3.new(0, 0.3, 0), 5, Marble.Ivory)
	Fx.dust(feet * Vector3.new(0, 0, -AHEAD), 5)
	Marble.dust(at + Vector3.new(0, 1.5, 0), 8, 2)
	Events.TableShook:Fire(at, SHAKES)
end

return Slam

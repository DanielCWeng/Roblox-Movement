--!strict
--[[
	BoardPieces: the game that stands on one board of the map: who is where, how it falls over when a table is hit
	somewhere, and how it is put up again. How a piece falls: shared/Core/PieceFall.
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")
local MapVoice = require("./MapVoice")
local Paint = require("@game/ReplicatedStorage/Shared/MapKit/Paint")
local PieceFall = require("@game/ReplicatedStorage/Shared/Core/PieceFall")
local TablePieces = require("../Model/TablePieces")

type Fallen = { Path: PieceFall.Fall, From: number, Landed: boolean, BackAt: number }
type Piece = { Kind: string, White: boolean, Tall: number, Home: CFrame, Model: Model?, Fallen: Fallen? } -- Model: only while shown

local RULES = Config.Place.Shaken
local KINDS: { [string]: string } = { K = "King", Q = "Queen", R = "Rook", B = "Bishop", N = "Knight", P = "Pawn" }
-- In squares of the board. Together they look right next to each other; that is all they have to do.
local TALL: { [string]: number } = { King = 2.2, Queen = 2, Bishop = 1.8, Knight = 1.7, Rook = 1.5, Pawn = 1.25 }

-- White | Black. Quiet positions somebody has thought about for forty minutes.
local POSITIONS: { [string]: string } = {
	Worry = "Kd4 Rf4 Pd2 | Kg6", -- the large table of the Park: White to move and worry
	Italian = "Kg1 Rf1 Bc4 Nf3 Pf2 Pg2 | Kg8 Qe7 Nf6 Pg7",
	Attack = "Kg1 Qh5 Bd3 Rf3 Pg2 | Kg8 Rf8 Nd7 Pg7 Ph7",
	Rooks = "Kf2 Re1 Pf3 Pg4 | Kf7 Rd8 Pe6 Pf6",
	Queens = "Kh2 Qe5 Pg3 Ph4 | Kg8 Qb2 Pf7 Pg6 Ph5",
	Knights = "Ke3 Nd4 Ne4 Pc3 | Kd7 Bb7 Bd6 Pc5",
}
local USUAL = { "Italian", "Attack", "Rooks", "Queens", "Knights" }

local FLOOR_SPREAD = 3 -- studs around a broken table

local BoardPieces = {}
BoardPieces.__index = BoardPieces

export type BoardPieces = typeof(setmetatable(
	{} :: {
		Middle: CFrame,
		Folder: Instance,
		Pieces: { Piece },
		Moving: boolean,
		Shown: boolean,
		Off: boolean, -- the table is gone
		Height: number,
	},
	BoardPieces
))

local random = Random.new()

local function stand(piece: Piece)
	piece.Fallen = nil
	if piece.Model then
		piece.Model:PivotTo(piece.Home)
	end
end

-- board: its top is where the pieces stand. A board without a position gets one by where it is, always the same.
function BoardPieces.new(board: BasePart, folder: Instance): BoardPieces
	local top = board.CFrame * CFrame.new(0, board.Size.Y / 2, 0)
	local square = board.Size.X / 8
	local name = board:GetAttribute("Position")
	local plan = if type(name) == "string"
		then POSITIONS[name]
		else POSITIONS[USUAL[math.floor(math.abs(top.X * 7 + top.Z * 3)) % #USUAL + 1]]
	local pieces: { Piece } = {}
	for side, half in string.split(plan, "|") do
		for letter, file, rank in string.gmatch(half, "(%u)(%l)(%d)") do
			local kind = KINDS[letter :: string]
			local x = string.byte(file :: string) - string.byte("a") - 3.5
			local z = 4.5 - (tonumber(rank) :: number)
			local home = top
				* CFrame.new(x * square, 0, z * square)
				* CFrame.Angles(0, if side == 1 then 0 else math.pi, 0)
			table.insert(pieces, { Kind = kind, White = side == 1, Tall = TALL[kind] * square, Home = home })
		end
	end
	return setmetatable({
		Middle = top,
		Folder = folder,
		Pieces = pieces,
		Moving = false,
		Shown = false,
		Off = false,
		Height = top.Y,
	}, BoardPieces) :: any
end

local function clear(self: BoardPieces)
	for _, piece in self.Pieces do
		if piece.Model then
			piece.Model:Destroy()
			piece.Model = nil
		end
	end
end

local function set(self: BoardPieces)
	clear(self)
	for _, piece in self.Pieces do
		local color = Paint.color(if piece.White then "Ivory" else "Ebony")
		local model = TablePieces.new(piece.Kind, piece.Tall, color, Paint.color("Brass"))
		piece.Model = model
		stand(piece)
		model.Parent = self.Folder
	end
end

-- Are they there for the eye at all? Boards far away have no parts.
function BoardPieces.Show(self: BoardPieces, on: boolean)
	if on ~= self.Shown then
		self.Shown = on
		self.Moving = false
		if on and not self.Off then
			set(self)
		else
			clear(self)
		end
	end
end

-- The piece an arbiter would look at.
function BoardPieces.King(self: BoardPieces): Piece?
	for _, piece in self.Pieces do
		if piece.Kind == "King" and not piece.Fallen then
			return piece
		end
	end
	return nil
end

-- strength 0 to 1, delay in seconds; the king rolls on when the others lie still.
function BoardPieces.Shake(self: BoardPieces, now: number, strength: number, delay: number, king: Piece?)
	if not self.Shown or self.Off then
		return
	end
	self.Moving = true
	for i, piece in self.Pieces do
		if piece.Fallen then
			continue
		end
		local slide = RULES.Slide
		local rolls = if piece == king then RULES.KingRolls else random:NextNumber(0.15, 0.5)
		piece.Fallen = {
			Path = {
				Tall = piece.Tall,
				Rise = (RULES.Rise[1] + (RULES.Rise[2] - RULES.Rise[1]) * strength) * random:NextNumber(0.8, 1.2),
				Out = { random:NextNumber(-slide, slide), random:NextNumber(-slide, slide) },
				Drop = 0,
				Heading = random:NextNumber(0, math.pi * 2),
				Turns = if random:NextNumber() < strength * 0.6 then 1 else 0,
				Rolls = rolls,
				Arc = if piece == king then math.pi * 1.5 else random:NextNumber(-0.6, 0.6),
			},
			From = now + delay,
			Landed = false,
			BackAt = now + delay + RULES.LiesSeconds + (i - 1) * RULES.NextSeconds,
		}
	end
end

-- The table is gone. What stood on it lies on the floor until it is back.
function BoardPieces.Lose(self: BoardPieces, now: number)
	if self.Off then
		return
	end
	self.Off = true
	self.Moving = self.Shown
	for _, piece in self.Pieces do
		local way = random:NextUnitVector() * FLOOR_SPREAD
		piece.Fallen = {
			Path = {
				Tall = piece.Tall,
				Rise = random:NextNumber(1.5, 3.5),
				Out = { way.X, way.Z },
				Drop = self.Height,
				Heading = random:NextNumber(0, math.pi * 2),
				Turns = random:NextInteger(1, 2),
				Rolls = random:NextNumber(0.3, 0.8),
				Arc = random:NextNumber(-1, 1),
			},
			From = now,
			Landed = false,
			BackAt = math.huge,
		}
	end
end

function BoardPieces.Return(self: BoardPieces)
	if self.Off then
		self.Off = false
		self.Moving = false
		if self.Shown then
			set(self)
		end
	end
end

function BoardPieces.Step(self: BoardPieces, now: number)
	if not (self.Moving and self.Shown) then
		return
	end
	local moving = false
	for i, piece in self.Pieces do
		local fallen = piece.Fallen
		if not fallen then
			continue
		end
		moving = true
		local state: PieceFall.State
		if now >= fallen.BackAt then
			state = PieceFall.putBack(fallen.Path, (now - fallen.BackAt) / PieceFall.PutBackSeconds)
			if state.Down then
				stand(piece)
				MapVoice.once("PiecePut", piece.Home.Position)
				continue
			end
		else
			state = PieceFall.at(fallen.Path, now - fallen.From)
			if state.Down and not fallen.Landed then
				fallen.Landed = true
				if i % 3 == 1 then -- a third of them is heard; all of them would be one long noise
					MapVoice.once("PieceFalls", piece.Home.Position)
				end
			end
		end
		if not piece.Model then
			continue
		end
		piece.Model:PivotTo(
			CFrame.new(piece.Home.Position)
				* CFrame.new(state.X, state.Y, state.Z)
				* CFrame.Angles(0, state.Heading, 0)
				* CFrame.Angles(state.Tilt, 0, 0)
				* CFrame.Angles(0, state.Spin, 0)
				* CFrame.new(0, -PieceFall.Middle * piece.Tall, 0)
		)
	end
	self.Moving = moving
end

function BoardPieces.Destroy(self: BoardPieces)
	clear(self)
end

return BoardPieces

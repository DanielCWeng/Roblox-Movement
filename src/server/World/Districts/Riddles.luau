--!strict
--[[
	Riddles: three small scenes from chess in quiet corners of the table. Each is a secret; what happens when
	somebody puts a hand on it: SecretSystem. Pieces that move are models with the tag "Riddle", the attribute Riddle (which
	one) and Goal (how they move, in the world). The positions are real ones: whoever knows chess can check them.
]]

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Carpentry = require("@game/ReplicatedStorage/Shared/MapKit/Carpentry")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Signs = require("@game/ReplicatedStorage/Shared/MapKit/Signs")
local Standing = require("../Standing")

type Bench = Bench.Bench
-- file 1 to 8, rank 1 to 8 (White sits in the south), what, how high, paint
type Piece = { any }

local PLAN = Config.Place.Riddles
local SQUARE = 1.5
local TOP = 3
local FLAT = { Detail = 0.3, Solid = false }

local ROOK_FROM, ROOK_TO, KING = { 5, 1 }, { 5, 8 }, { 7, 8 }
-- Re8 is mate: the king's own pawns hold him in.
local MATE: { Piece } = {
	{ 7, 1, "King", 2.6, "Ivory" },
	{ 6, 7, "Pawn", 1.5, "Ebony" },
	{ 7, 7, "Pawn", 1.5, "Ebony" },
	{ 8, 7, "Pawn", 1.5, "Ebony" },
}
-- Black to move: a7, b7 and b8 are the queen's, and nobody gives check.
local STALEMATE: { Piece } = {
	{ 1, 8, "King", 2.6, "Ebony" },
	{ 2, 6, "Queen", 2.4, "Ivory" },
	{ 4, 4, "King", 2.6, "Ivory" },
}

local function square(at: { number }): Vector3
	return Vector3.new((at[1] - 4.5) * SQUARE, TOP, (4.5 - at[2]) * SQUARE)
end

local function mark(part: BasePart, kind: string)
	part.Name = kind
	part:AddTag("Interest")
	part:SetAttribute("Kind", kind)
end

-- goal: what its place is multiplied with, in the world.
local function moving(bench: Bench, riddle: string, goal: CFrame)
	bench.Folder:AddTag("Riddle")
	bench.Folder:SetAttribute("Riddle", riddle)
	bench.Folder:SetAttribute("Goal", goal)
end

-- Tips over where it stands. foot: in the world.
local function fall(foot: Vector3, turn: CFrame): CFrame
	return CFrame.new(foot) * turn * CFrame.new(-foot)
end

local function board(bench: Bench, kind: string, pieces: { Piece }, words: string)
	bench:stand(13, TOP - 0.65, 13, 0, 0, 0, "Walnut-")
	bench:stand(13, 0.6, 13, 0, TOP - 0.65, 0, "Walnut")
	-- A quarter turn: a1 is dark.
	local top = bench:at(0, 0, 0, 90):stand(8 * SQUARE, 0.1, 8 * SQUARE, 0, TOP - 0.1, 0, "Ivory", { Shadow = false })
	Carpentry.checks(top, 8)
	mark(top, kind)
	for _, piece in pieces do
		Standing.piece(bench, piece[3], piece[4], CFrame.new(square({ piece[1], piece[2] })), piece[5], FLAT)
	end
	local sign = bench:at(0, 0, -8.4)
	for side = -1, 1, 2 do
		sign:stand(0.5, 5, 0.5, side * 4.6, 0, 0, "Walnut-", { Drawn = true, Shadow = false })
	end
	Signs.board(sign, 11, 3.4, CFrame.new(0, 6.6, 0), words, { Both = true, Text = { Lines = 2 } })
end

local function mateInOne(bench: Bench)
	board(bench, "MateInOne", MATE, "White to move.\nMate in one.")
	local rook = bench:model("Rook")
	Standing.piece(rook, "Rook", 2, CFrame.new(square(ROOK_FROM)), "Ivory", FLAT)
	moving(rook, "MateInOne", CFrame.new(square(ROOK_TO) - square(ROOK_FROM)))
	local king = bench:model("King")
	Standing.piece(king, "King", 2.6, CFrame.new(square(KING)), "Ebony", FLAT)
	local foot = bench:world(CFrame.new(square(KING))).Position + Vector3.new(0, 0.45, 0)
	moving(king, "MateInOne", fall(foot, CFrame.Angles(0, 0, math.rad(-84))))
end

local function resigned(bench: Bench)
	local king = bench:model("King")
	Standing.piece(
		king,
		"King",
		9,
		CFrame.new(-4, 1.4, 0) * CFrame.Angles(0, 0, math.rad(-86)),
		"Ivory",
		{ Solid = false }
	)
	local foot = bench:world(CFrame.new(-4, 1.4, 0)).Position
	moving(king, "Resigned", CFrame.new(0, -1.4, 0) * fall(foot, CFrame.Angles(0, 0, math.rad(86))))
	mark(bench:stand(9, 3, 3, 0, 0, 0, "Ivory", { Hidden = true }), "Resigned")
	Signs.board(bench, 10, 3.2, CFrame.new(0, 3.2, 6), "0-1?\nIt was equal!", { Both = true, Text = { Lines = 2 } })
end

return function(folder: Instance, at: CFrame)
	local bench = Bench.new(folder, at, Config.Place.Seed)
	mateInOne(bench:at(PLAN.MateInOne[1], 0, PLAN.MateInOne[2]))
	board(bench:at(PLAN.Stalemate[1], 0, PLAN.Stalemate[2]), "Stalemate", STALEMATE, "Black to move.\nWhere to?")
	resigned(bench:at(PLAN.Resigned[1], 0, PLAN.Resigned[2]))
end

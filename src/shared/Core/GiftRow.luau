--!strict
--[[
	GiftRow: the small row of pieces the Night Magician gives away. A piece is at home, on its way, on the floor, or somebody has
	taken it; everyone that isn't at home makes him stronger. Places are plain numbers. Pure module.
]]

export type Piece = {
	Index: number,
	Kind: string,
	State: "Flying" | "Lying" | "Taken",
	X: number,
	Y: number,
	Z: number,
	Since: number, -- when it got where it is
	Until: number, -- then it is at home again
}
export type Row = { Kinds: { string }, Out: { [number]: Piece } }

local GiftRow = {}

local FOREVER = math.huge

function GiftRow.new(kinds: { string }): Row
	return { Kinds = kinds, Out = {} }
end

local function nextHome(row: Row): number?
	for index = 1, #row.Kinds do
		if not row.Out[index] then
			return index
		end
	end
	return nil
end

-- With an empty row the one that has been away for longest is given a second time.
local function longestAway(row: Row): number
	local best, since = 1, FOREVER
	for index = 1, #row.Kinds do
		local piece = row.Out[index]
		if piece and piece.Since < since then
			best, since = index, piece.Since
		end
	end
	return best
end

-- Takes one out of the row. again: the row was empty, and this one was somewhere else until now.
function GiftRow.give(row: Row, now: number): (Piece, boolean)
	local index = nextHome(row)
	local again = index == nil
	local taken = index or longestAway(row)
	local piece: Piece = {
		Index = taken,
		Kind = row.Kinds[taken],
		State = "Flying",
		X = 0,
		Y = 0,
		Z = 0,
		Since = now,
		Until = FOREVER,
	}
	row.Out[taken] = piece
	return piece, again
end

-- Is this still what is out under its number, or has it been given a second time since?
function GiftRow.has(row: Row, piece: Piece): boolean
	return row.Out[piece.Index] == piece
end

function GiftRow.lie(piece: Piece, x: number, y: number, z: number, now: number, seconds: number)
	piece.State, piece.X, piece.Y, piece.Z = "Lying", x, y, z
	piece.Since, piece.Until = now, now + seconds
end

function GiftRow.take(piece: Piece, now: number, seconds: number)
	piece.State, piece.Since, piece.Until = "Taken", now, now + seconds
end

function GiftRow.home(row: Row, piece: Piece)
	if GiftRow.has(row, piece) then
		row.Out[piece.Index] = nil
	end
end

function GiftRow.lying(row: Row): { Piece }
	local found = {}
	for index = 1, #row.Kinds do
		local piece = row.Out[index]
		if piece and piece.State == "Lying" then
			table.insert(found, piece)
		end
	end
	return found
end

function GiftRow.given(row: Row): number
	local count = 0
	for _ in row.Out do
		count += 1
	end
	return count
end

function GiftRow.isEmpty(row: Row): boolean
	return nextHome(row) == nil
end

-- Those whose time is up.
function GiftRow.late(row: Row, now: number): { Piece }
	local found = {}
	for index = 1, #row.Kinds do
		local piece = row.Out[index]
		if piece and now >= piece.Until then
			table.insert(found, piece)
		end
	end
	return found
end

-- The lying piece nearest to where somebody looks, over the floor. look: a flat direction of length 1.
function GiftRow.aimed(
	row: Row,
	x: number,
	z: number,
	lookX: number,
	lookZ: number,
	reach: number,
	degrees: number
): Piece?
	local best: Piece?, bestAngle = nil, math.rad(degrees)
	for _, piece in GiftRow.lying(row) do
		local dx, dz = piece.X - x, piece.Z - z
		local away = math.sqrt(dx * dx + dz * dz)
		if away > 0.5 and away <= reach then
			local angle = math.acos(math.clamp((dx * lookX + dz * lookZ) / away, -1, 1))
			if angle <= bestAngle then
				best, bestAngle = piece, angle
			end
		end
	end
	return best
end

-- One letter for each place in the row, for everybody's screen: 0 at home, 1 on its way or on the floor, 2 taken.
function GiftRow.text(row: Row): string
	local letters = {}
	for index = 1, #row.Kinds do
		local piece = row.Out[index]
		letters[index] = if not piece then "0" elseif piece.State == "Taken" then "2" else "1"
	end
	return table.concat(letters)
end

return GiftRow

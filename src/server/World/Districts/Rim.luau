--!strict
--[[
	The rim of the table: a plain wooden wall around the town, with the letters and numbers of a board on it, and behind it
	a wall nobody sees. On top stands what somebody has cleared off the table: to be looked at, and in nobody's way.
]]

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Cut = require("@game/ReplicatedStorage/Shared/MapKit/Cut")
local Signs = require("@game/ReplicatedStorage/Shared/MapKit/Signs")
local Standing = require("../Standing")
local Stationery = require("@game/ReplicatedStorage/Shared/MapKit/Stationery")

type Bench = Bench.Bench

local TABLE = Config.Place.Table
local EXPRESS = Config.Place.Express
local HALF, HIGH, WIDE = TABLE.HalfSize, TABLE.RimHeight, TABLE.RimWidth
local GATE = 9 -- half of the hole the Express drives through
local PIECE = 85 -- an eighth of a side: one letter each
local MARK = 9 -- studs: how large a letter is
local DRAWN: Bench.Options = { Drawn = true, Shadow = false }

local function edge(bench: Bench, from: number, to: number)
	Cut.even(from, to, PIECE, function(x, long)
		local middle = HALF + WIDE / 2
		bench:stand(long - 0.12, HIGH - 0.7, WIDE - 1, x, -0.1, middle + 0.5, "Walnut", { Vary = true })
		bench:stand(long - 0.12, 0.8, WIDE - 1, x, HIGH - 0.8, middle + 0.5, "Maple-", { Vary = true, Shadow = false })
	end)
	bench:stand(to - from, 0.5, 0.35, (from + to) / 2, 0.8, HALF + 0.85, "Brass", DRAWN)
end

-- Eight marks from left to right, for whoever stands in the town and looks at this side.
local function marks(bench: Bench, words: { string }, gate: number?)
	for i, word in words do
		local x = (4.5 - i) * PIECE
		if gate and math.abs(math.abs(x) - gate) < GATE + MARK then
			x -= math.sign(x) * (GATE + MARK) -- beside the tunnel
		end
		local plate = bench:stand(MARK, MARK, 0.1, x, 2, HALF + 0.98, "Walnut", DRAWN)
		Signs.write(plate, Enum.NormalId.Front, word, { Color = "Ivory", Fill = 0.98 })
	end
end

-- Captured pieces wait beside the board, in a row for each side: x along the rim, seen from inside.
local WHITE = { "Pawn", "Pawn", "Knight", "Pawn", "Bishop", "Pawn" }
local BLACK = { "Rook", "Pawn", "Pawn", "Knight", "Queen" }

local function captured(bench: Bench, kinds: { string }, paint: string)
	for i, kind in kinds do
		local at = CFrame.new((i - (#kinds + 1) / 2) * 10, 0, 0) * CFrame.Angles(0, math.rad((i * 37) % 40 - 20), 0)
		Standing.piece(bench, kind, if kind == "Pawn" then 7 else 9, at, paint, { Detail = 0.3, Solid = false })
	end
end

-- Every bench looks into the town (-z). One runs through what lies there: between it and the edge there is no room.
local function shelf(rim: Bench)
	local bench = rim:shown()
	local v = Vector3.new
	local middle = HALF + WIDE / 2
	local north, south = bench:at(0, HIGH, -middle, 180), bench:at(0, HIGH, middle)
	local west, east = bench:at(-middle, HIGH, 0, -90), bench:at(middle, HIGH, 0, 90)
	captured(east, WHITE, "Ivory")
	captured(west, BLACK, "Ebony")

	Stationery.pencil(north, 4.4, v(-318, 2.2, -1), v(-240, 2.2, 1), "Sky-")
	Stationery.book(north:at(-108, 0, 0), 44, 6, 7.4, { Title = "Rules (Unread)", Cover = "Felt" })
	Stationery.spool(north:at(66, 0, 0), 7, "Flag-")
	Stationery.spool(north:at(74, 0, 0.4), 4, "Brass")
	Stationery.pencil(north, 4, v(120, 2, 1), v(196, 2, -1), "Felt+")
	Stationery.sugar(north:at(270, 0, 0), 3.6, { 3, 2, 1 })

	Stationery.book(west:at(-230, 0, 0), 44, 6, 7.4, { Title = "Excuses, A to K", Cover = "Ink+" })
	Stationery.pencil(west, 4, v(-170, 2, 0), v(-96, 2, 1), "Brass")
	Stationery.spool(west:at(120, 0, 0), 7, "Sky-")
	Stationery.book(west:at(204, 0, 0), 44, 6, 7.4, { Title = "Lost on Purpose", Cover = "Sky--" })

	Stationery.book(east:at(-220, 0, 0), 44, 6, 7.4, { Title = "Excuses, L to Z", Cover = "Flag--" })
	Stationery.sugar(east:at(-150, 0, 0), 3.6, { 3, 2 })
	Stationery.pencil(east, 4.2, v(130, 2.1, 0), v(214, 2.1, 1), "Flag-")

	Stationery.pencil(south, 4, v(-318, 2, 1), v(-246, 2, -1), "Felt+")
	Stationery.spool(south:at(-128, 0, 0), 7, "Felt+")
	Stationery.sugar(south:at(128, 0, 0), 3.6, { 3, 2, 1 })
	Stationery.pencil(south, 4, v(246, 2, -1), v(318, 2, 1), "Brass")
end

return function(folder: Instance, at: CFrame)
	local bench = Bench.new(folder, at, Config.Place.Seed)
	local letters = { "h", "g", "f", "e", "d", "c", "b", "a" }
	local numbers = { "8", "7", "6", "5", "4", "3", "2", "1" }
	local function backwards(list: { string }): { string }
		local out = {}
		for i = #list, 1, -1 do
			table.insert(out, list[i])
		end
		return out
	end
	-- South, east, north, west.
	for i, words in { letters, numbers, backwards(letters), backwards(numbers) } do
		local own = bench:at(0, 0, 0, (i - 1) * 90)
		-- North and south have the gates of the Express.
		local gate = if i % 2 == 1 then EXPRESS.X else nil
		if gate then
			edge(own, -HALF - WIDE, -gate - GATE)
			edge(own, -gate + GATE, gate - GATE)
			edge(own, gate + GATE, HALF + WIDE)
		else
			edge(own, -HALF - 1, HALF + 1) -- up to the face of the other two
		end
		marks(own, words, gate)
		-- Brass corners, like on an old travelling set.
		local corner = own:at(-HALF - WIDE / 2, HIGH, HALF + WIDE / 2)
		corner:slab(WIDE - 1, WIDE - 1, 0, 0, 0.06, "Brass", { Shadow = false })
		corner:disc(2.4, 0.5, CFrame.new(0, 0.3, 0), "Brass+", DRAWN)

		local thick = 8
		own:block(
			Vector3.new(HALF * 2 + WIDE * 2 + thick * 2, TABLE.WallHeight, thick),
			CFrame.new(0, TABLE.WallHeight / 2, HALF + WIDE + thick / 2),
			"Ink",
			{ Hidden = true, Name = "Wall" }
		)
	end
	shelf(bench)
end

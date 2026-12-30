--!strict
--[[
	Ground: the table top itself: felt mats and the wooden streets between them. Owner: MAP.
	The table shows as a dark joint around every mat and board, so no surface is larger than 40 studs and none lies on another.
]]

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Stationery = require("@game/ReplicatedStorage/Shared/MapKit/Stationery")

type Bench = Bench.Bench

local LARGEST = 34
local JOINT = 0.35
local HEM = 1.1
local PLANK = 17 -- length of the boards of a street

-- { from x, from z, to x, to z }. Streets first; mats fill what is left between streets and districts.
local STREETS: { { any } } = {
	{ -76, -204, -60, -168, "z" },
	{ -76, -152, -60, 58, "z" },
	{ -9, -204, 9, -168, "z" },
	{ -9, -152, 9, -110, "z" },
	{ -9, -82, 9, -57, "z" },
	{ -9, 57, 9, 58, "z" },
	{ -9, 72, 9, 84, "z" },
	{ -100, 72, -84, 204, "z" },
	{ 89, -96, 105, 58, "z" },
	{ -204, -168, 67, -152, "x" },
	{ 81, -168, 204, -152, "x" },
	{ -204, 58, 67, 72, "x" },
	{ 81, 58, 204, 72, "x" },
}
-- The two streets to the middle from west and east are rulers.
local RULERS = { { -116, -76 }, { -60, -57 }, { 57, 67 }, { 81, 89 }, { 105, 118 } }

local MATS: { { number } } = {
	-- north edge
	{ -204, -204, -76, -168 },
	{ -60, -204, -9, -168 },
	{ 9, -204, 67, -168 },
	{ 81, -204, 204, -168 },
	-- between the northern street and the middle
	{ -204, -152, -158, -48 },
	{ -158, -86, -76, -48 },
	{ -158, -152, -76, -146 },
	{ -116, -48, -76, -9 },
	{ -116, 9, -76, 58 },
	{ -60, -152, -13, -57 },
	{ 13, -152, 67, -57 },
	{ -13, -152, -9, -110 },
	{ 9, -152, 13, -110 },
	{ -13, -82, -9, -57 },
	{ 9, -82, 13, -57 },
	{ -60, -57, -57, -9 },
	{ -60, 9, -57, 58 },
	{ 57, -57, 67, -9 },
	{ 57, 9, 67, 58 },
	{ -57, 57, -9, 58 },
	{ 9, 57, 57, 58 },
	-- west edge
	{ -204, -48, -176, 58 },
	{ -176, 48, -116, 58 },
	-- south
	{ -204, 72, -100, 104 },
	{ -204, 104, -166, 204 },
	{ -166, 148, -100, 204 },
	{ -110, 104, -100, 148 },
	{ -84, 72, -9, 84 },
	{ 9, 72, 67, 84 },
	{ -84, 84, -70, 204 },
	{ -70, 184, 67, 204 },
	{ 54, 84, 67, 184 },
	-- east
	{ 81, -152, 89, 58 },
	{ 89, -152, 204, -140 },
	{ 194, -140, 204, -96 },
	{ 105, -96, 204, -42 },
	{ 105, -42, 118, -9 },
	{ 105, 9, 118, 14 },
	{ 105, 14, 204, 58 },
	{ 174, -42, 204, 14 },
	{ 81, 72, 88, 204 },
	{ 88, 72, 196, 74 },
	{ 196, 72, 204, 204 },
	{ 88, 158, 196, 204 },
}

local PLAIN: Bench.Options = { Shadow = false }

-- Where the stairs of the subway go down, { from x, from z, to x, to z }: the walls around them included, and the part of it
-- that is a hole in the table itself.
local WAYS_DOWN: { { number } }, HOLES: { { number } } = {}, {}
do
	local stairs = Config.Place.Subway.Stairs
	for _, entrance in Config.Place.Subway.Entrances do
		local x, z, way = entrance.Street[1], entrance.Street[2], entrance.Way
		local half = stairs.Width / 2
		local first, last = x + way * stairs.Apron, x + way * (stairs.Apron + stairs.Open)
		local edge = last + way * stairs.Wall
		table.insert(
			HOLES,
			{ math.min(first, last), z - half - stairs.Wall, math.max(first, last), z + half + stairs.Wall }
		)
		table.insert(
			WAYS_DOWN,
			{ math.min(x, edge), z - half - stairs.Wall, math.max(x, edge), z + half + stairs.Wall }
		)
	end
end

-- What is left of a rectangle when others are cut out of it.
local function without(whole: { number }, holes: { { number } }): { { number } }
	local rest = { whole }
	for _, hole in holes do
		local pieces = {}
		for _, one in rest do
			local x0, z0 = math.max(one[1], hole[1]), math.max(one[2], hole[2])
			local x1, z1 = math.min(one[3], hole[3]), math.min(one[4], hole[4])
			if x0 >= x1 or z0 >= z1 then
				table.insert(pieces, one)
				continue
			end
			for _, piece in
				{
					{ one[1], one[2], x0, one[4] },
					{ x1, one[2], one[3], one[4] },
					{ x0, one[2], x1, z0 },
					{ x0, z1, x1, one[4] },
				}
			do
				if piece[3] - piece[1] > 0.01 and piece[4] - piece[2] > 0.01 then
					table.insert(pieces, piece)
				end
			end
		end
		rest = pieces
	end
	return rest
end

-- Cuts a length into equal pieces that are not longer than `most`.
local function cut(from: number, to: number, most: number, fn: (middle: number, size: number) -> ())
	local count = math.max(1, math.ceil((to - from) / most - 0.01))
	local size = (to - from) / count
	for i = 1, count do
		fn(from + (i - 0.5) * size, size)
	end
end

local function mat(bench: Bench, x: number, z: number, width: number, depth: number, paint: string)
	local w, d = width - JOINT, depth - JOINT
	if math.min(w, d) < 8 then
		bench:slab(w, d, x, z, 0, paint, PLAIN)
		return
	end
	bench:slab(w, d, x, z, -0.05, "Felt-", PLAIN)
	bench:slab(w - HEM * 2, d - HEM * 2, x, z, 0, paint, PLAIN)
end

local function mats(bench: Bench)
	for index, whole in MATS do
		for _, plan in without(whole, WAYS_DOWN) do
			cut(plan[1], plan[3], LARGEST, function(x, width)
				cut(plan[2], plan[4], LARGEST, function(z, depth)
					local even = (math.floor(x / 20) + math.floor(z / 20) + index) % 2 == 0
					mat(bench, x, z, width, depth, if even then "Felt+" else "Felt++")
				end)
			end)
		end
	end
end

local function street(bench: Bench, plan: { any })
	local x0, z0, x1, z1 = plan[1], plan[2], plan[3], plan[4]
	local alongX = plan[5] == "x"
	local wide = if alongX then z1 - z0 else x1 - x0
	local middle = if alongX then (z0 + z1) / 2 else (x0 + x1) / 2
	local edge = 0.9
	cut(if alongX then x0 else z0, if alongX then x1 else z1, PLANK, function(at, long)
		local floor = wide - edge * 2 - JOINT
		local boards = { Vary = true, Shadow = false, Material = Enum.Material.WoodPlanks }
		if alongX then
			bench:slab(long - 0.15, floor, at, middle, 0, "Maple", boards)
		else
			bench:slab(floor, long - 0.15, middle, at, 0, "Maple", boards)
		end
	end)
	cut(if alongX then x0 else z0, if alongX then x1 else z1, 60, function(at, long)
		for side = -1, 1, 2 do
			local off = middle + side * (wide / 2 - edge / 2 - JOINT / 2)
			if alongX then
				bench:slab(long, edge, at, off, 0.05, "Walnut", PLAIN)
			else
				bench:slab(edge, long, off, at, 0.05, "Walnut", PLAIN)
			end
		end
	end)
end

return function(folder: Instance, at: CFrame)
	local bench = Bench.new(folder, at, Config.Place.Seed)
	local size = Config.Place.Table.HalfSize * 2 + Config.Place.Table.RimWidth * 2
	local deep = Config.Place.Table.Depth
	-- The table: what shows in every joint, and what everything stands on. In four parts, less the holes for the
	-- stairs of the subway.
	local half = size / 2
	for x = -half, 0, half do
		for z = -half, 0, half do
			for _, piece in without({ x, z, x + half, z + half }, HOLES) do
				bench:block(
					Vector3.new(piece[3] - piece[1], deep, piece[4] - piece[2]),
					CFrame.new((piece[1] + piece[3]) / 2, -0.15 - deep / 2, (piece[2] + piece[4]) / 2),
					"Walnut--",
					{ Shadow = false, Name = "Table" }
				)
			end
		end
	end
	mats(bench)
	for _, plan in STREETS do
		street(bench, plan)
	end
	for _, plan in RULERS do
		cut(plan[1], plan[2], 20, function(x, long)
			Stationery.ruler(bench:at(x, 0, 0, -90), 18 - JOINT, long - 0.15, 0, math.round(x + 204 - long / 2))
		end)
	end
end

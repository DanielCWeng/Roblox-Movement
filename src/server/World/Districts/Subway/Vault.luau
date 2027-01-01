--!strict
--[[
	Vault: what carries the table: two rows of columns, beams from column to column, and between them a vault that rises
	over the track. The columns lose their tiles where somebody is thrown at them; the wood inside holds.
	Stairs that hang down into the hall have cut it open: there it ends at beams of its own.
]]

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Cut = require("@game/ReplicatedStorage/Shared/MapKit/Cut")
local Stairs = require("./Stairs")
local Tiles = require("./Tiles")
local WaysDown = require("@game/ReplicatedStorage/Shared/Core/WaysDown")

type Bench = Bench.Bench

local PLAN = Config.Place.Subway
local HALL, VAULT, COLUMN, STAIRS = PLAN.Hall, PLAN.Vault, PLAN.Columns, PLAN.Stairs
local HIGH = PLAN.Ceiling - PLAN.Floor
local DRAWN: Bench.Options = { Drawn = true, Shadow = false }
local GLOW: Bench.Options = { Drawn = true, Shadow = false, Material = Enum.Material.Neon }
local PLASTER: Bench.Options = { Shadow = true, Material = Enum.Material.SmoothPlastic }
local TILED: Bench.Options = { Shadow = false, Material = Enum.Material.SmoothPlastic }

local BEAM = 3 -- how wide the beams from column to column are
local RIB = 2.4
local OUTER = COLUMN.Z - BEAM / 2 -- where the vault meets them
local AISLE = COLUMN.Z + BEAM / 2
local THICK = 1.2
local TILES = 12 -- how high a column is tiled
local CHEEK = 10 -- studs of run from there on in which the walls of a stairwell are still over the vault
local SADDLE = 19 -- how long the wood on top of a column is
local HIDES = 6.1 * STAIRS.Tread / STAIRS.Rise -- studs of run after which the stairs come down through the vault: just under the table
-- One row over the track, as long as the hall, and one over each platform.
local LAMPS = { Long = 24, Aisle = 65 }
local PIECE = PLAN.Bay * 2 -- the longest part of a ceiling

type Well = { Box: Cut.Box, Way: { number } }
local wells: { Well } = {}
for _, way in WaysDown.all() do
	if not (way.Plan.Turn or way.Plan.Walled) then
		local top = way.Flights[1]
		local half = STAIRS.Width / 2 + STAIRS.Wall
		local box = WaysDown.strip(top.X, top.Z, top.Way, HIDES, STAIRS.Covered, half)
		table.insert(wells, { Box = box, Way = top.Way })
	end
end

-- The holes in a strip of ceiling from one z to another. A sloping strip is cut across.
local function holesIn(z0: number, z1: number, across: boolean): { Cut.Box }
	local list = {}
	for _, well in wells do
		local box = well.Box
		if box[2] < z1 and box[4] > z0 then
			table.insert(list, if across then { box[1], z0, box[3], z1 } else box)
		end
	end
	return list
end

-- Would something at this place hang in a stairwell, or in the air over open stairs? Around it `margin` studs.
local function inStairs(x: number, z: number, margin: number): boolean
	for _, way in WaysDown.all() do
		for _, flight in way.Flights do
			local box = WaysDown.boxOf(flight)
			if x > box[1] - margin and x < box[3] + margin and z > box[2] - margin and z < box[4] + margin then
				return true
			end
		end
	end
	return false
end

-- A board from (z0, y0) to (z1, y1), long along x: its underside runs through both points.
local function sloped(
	bench: Bench,
	x: number,
	long: number,
	from: Vector3,
	to: Vector3,
	thick: number,
	paint: string,
	o: Bench.Options
)
	local way = to - from
	local frame = CFrame.lookAlong((from + to) / 2 + Vector3.new(x, 0, 0), way.Unit)
	bench:block(Vector3.new(long, thick, way.Magnitude), frame * CFrame.new(0, thick / 2, 0), paint, o)
end

local function column(bench: Bench)
	local wide = COLUMN.Width
	bench:stand(wide + 2, 1.4, wide + 2, 0, 0, 0, "Walnut-", { Shadow = false })
	bench:stand(wide - 1, TILES, wide - 1, 0, 1.4, 0, "Ivory-", TILED) -- behind the tiles
	-- As wide as the tiles under it: no lip for feet.
	bench:stand(wide, COLUMN.Height - 1.4 - TILES, wide, 0, 1.4 + TILES, 0, "Ivory-", TILED)
	local face = bench:brittle({ Look = "Stone", Backed = true })
	face:stand(wide, TILES, wide, 0, 1.4, 0, "Felt", TILED)
	bench:stand(wide + 0.6, 0.8, wide + 0.6, 0, 1.4 + TILES, 0, "Brass", DRAWN)
	bench:stand(wide + 0.4, 1.2, wide + 0.4, 0, 24, 0, "Lamp", GLOW)
	bench:stand(wide + 1.6, 3, wide + 1.6, 0, COLUMN.Height - 3, 0, "Walnut-", DRAWN)
	-- What makes a row of posts an arcade: a beam as heavy as the post, under the one that runs through.
	bench:stand(SADDLE, 3.4, wide - 1, 0, COLUMN.Height, 0, "Walnut-", DRAWN)
end

local function beams(bench: Bench, side: number)
	Cut.even(HALL[1], HALL[3], PIECE, function(x, long)
		bench:stand(long, HIGH - COLUMN.Height, BEAM, x, COLUMN.Height, side * COLUMN.Z, "Walnut-", { Shadow = true })
	end)
end

local function ceiling(bench: Bench)
	Cut.even(HALL[1], HALL[3], PIECE, function(x, long)
		bench:stand(long, THICK, VAULT.CrownHalf * 2, x, VAULT.Crown, 0, "Ivory--", PLASTER)
		for side = -1, 1, 2 do
			local near, far = side * VAULT.CrownHalf, side * OUTER
			local z0, z1 = math.min(near, far), math.max(near, far)
			for _, piece in Cut.without({ x - long / 2, z0, x + long / 2, z1 }, holesIn(z0, z1, true)) do
				sloped(
					bench,
					(piece[1] + piece[3]) / 2,
					piece[3] - piece[1],
					Vector3.new(0, VAULT.Crown, near),
					Vector3.new(0, VAULT.Spring, far),
					THICK,
					"Ivory--",
					PLASTER
				)
			end
			local a, b = side * AISLE, if side < 0 then HALL[2] else HALL[4]
			local y0, y1 = math.min(a, b), math.max(a, b)
			for _, piece in Cut.without({ x - long / 2, y0, x + long / 2, y1 }, holesIn(y0, y1, false)) do
				bench:stand(
					piece[3] - piece[1],
					THICK,
					piece[4] - piece[2],
					(piece[1] + piece[3]) / 2,
					VAULT.Aisle,
					(piece[2] + piece[4]) / 2,
					"Ivory--",
					PLASTER
				)
			end
		end
	end)
end

-- Across the hall from column to column, where no stairs are in the way.
local function rib(bench: Bench, x: number)
	bench:stand(RIB, 1.6, VAULT.CrownHalf * 2, x, VAULT.Crown - 1.6, 0, "Walnut-", DRAWN)
	for side = -1, 1, 2 do
		if not inStairs(x, side * (VAULT.CrownHalf + OUTER) / 2, RIB) then
			sloped(
				bench,
				x,
				RIB,
				Vector3.new(0, VAULT.Crown - 1.6, side * VAULT.CrownHalf),
				Vector3.new(0, VAULT.Spring - 1.6, side * OUTER),
				1.6,
				"Walnut-",
				DRAWN
			)
		end
		if not inStairs(x, side * LAMPS.Aisle, RIB) then
			local long = HALL[4] - AISLE
			bench:stand(RIB, 1.6, long, x, VAULT.Aisle - 1.6, side * (AISLE + long / 2), "Walnut-", DRAWN)
		end
	end
end

-- Around the hole that a stairwell makes: beams along it, and one over the last step under the table, with a sign.
local function edges(bench: Bench)
	for _, well in wells do
		local box, side = well.Box, math.sign(well.Box[2])
		local long, x = box[3] - box[1], (box[1] + box[3]) / 2
		local front = if well.Way[1] < 0 then box[1] else box[3]
		local nave = math.abs(box[2] + box[4]) / 2 < COLUMN.Z
		local z0, z1 = box[2], box[4]
		if nave then
			local near, far = side * VAULT.CrownHalf, side * OUTER
			z0, z1 = math.min(near, far), math.max(near, far)
			for _, gap in { { z0, box[2] }, { box[4], z1 } } do
				bench:stand(
					long,
					HIGH - VAULT.Spring,
					gap[2] - gap[1],
					x,
					VAULT.Spring,
					(gap[1] + gap[2]) / 2,
					"Walnut-",
					DRAWN
				)
			end
		end
		-- Between the vault and the table there is nothing: closed, or the sky shows in the gaps beside the steps.
		local back = if well.Way[1] < 0 then box[3] else box[1]
		local over = -PLAN.Floor - Stairs.fall(HIDES) - 0.2
		local low = if nave then VAULT.Spring else VAULT.Aisle
		bench:stand(0.4, over - low, z1 - z0, back, low, (z0 + z1) / 2, "Walnut-", DRAWN)
		if not nave then
			local cheek = STAIRS.Wall * 0.9
			for _, z in { z0 + STAIRS.Wall / 2, z1 - STAIRS.Wall / 2 } do
				bench:stand(CHEEK, HIGH - low, cheek, back + well.Way[1] * CHEEK / 2, low, z, "Ivory", DRAWN)
			end
		end
		local foot = if nave then VAULT.Spring else VAULT.Aisle - 2
		bench:stand(1.6, HIGH - foot, z1 - z0, front, foot, (z0 + z1) / 2, "Walnut-", DRAWN)
	end
end

-- A lamp on two cords from the vault.
local function lamp(bench: Bench, low: number, high: number)
	Tiles.lamp(bench, LAMPS.Long, low)
	for side = -1, 1, 2 do
		bench:stand(0.4, high - low - 1, 0.4, side * LAMPS.Long * 0.36, low + 1, 0, "Brass-", DRAWN)
	end
end

local function lamps(bench: Bench)
	Cut.even(HALL[1], HALL[3], PLAN.Bay, function(x)
		lamp(bench:at(x, 0, PLAN.Line.Z), PLAN.Lamps.Nave, VAULT.Crown)
		for side = -1, 1, 2 do
			local z = side * LAMPS.Aisle
			if not inStairs(x, z, LAMPS.Long / 2) then
				lamp(bench:at(x, 0, z), PLAN.Lamps.Aisle, VAULT.Aisle)
			end
		end
	end)
end

return function(bench: Bench)
	for side = -1, 1, 2 do
		beams(bench, side)
		for x = HALL[1] + PLAN.Bay, HALL[3] - PLAN.Bay, PLAN.Bay do
			column(bench:at(x, 0, side * COLUMN.Z))
		end
	end
	for x = HALL[1] + PLAN.Bay, HALL[3] - PLAN.Bay, PLAN.Bay do
		rib(bench, x)
	end
	ceiling(bench)
	edges(bench)
	lamps(bench)
end

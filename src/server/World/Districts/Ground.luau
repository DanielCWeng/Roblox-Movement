--!strict
--[[
	Ground: the table top itself. Around the Board four rulers, the avenue; along the rim dark planks, the back street;
	between the houses green felt. All of it is level: what looks like an edge is only a joint. The districts and the
	stairs of the subway are cut out of it, so nothing lies on anything else.
]]

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Cut = require("@game/ReplicatedStorage/Shared/MapKit/Cut")
local Stationery = require("@game/ReplicatedStorage/Shared/MapKit/Stationery")
local WaysDown = require("@game/ReplicatedStorage/Shared/Core/WaysDown")

type Bench = Bench.Bench

local PLAN = Config.Place
local EDGE = PLAN.Table.HalfSize
local NEAR, FAR = PLAN.Avenue.From, PLAN.Avenue.To
local HOUSES = 168 -- from the middle to where the back street begins
local TRACK = 6.8 -- half of what the rails of the Express take (Districts/Tracks)

local LARGEST = 38
local JOINT = 0.35
local HEM = 1.1
local PLANK = 26
local RULER = 28 -- length of one piece of the avenue
local SMALLEST = 1 -- studs: a sliver less wide is left to the table

local PLAIN: Bench.Options = { Shadow = false }

-- Boxes are { from x, from z, to x, to z }.
local FELT: { Cut.Box } = {
	{ -HOUSES, -HOUSES, HOUSES, -FAR },
	{ -HOUSES, FAR, HOUSES, HOUSES },
	{ -HOUSES, -FAR, -FAR, FAR },
	{ FAR, -FAR, HOUSES, FAR },
}
local STREETS: { { Box: Cut.Box, AlongX: boolean } } = {
	{ Box = { -HOUSES, -EDGE, HOUSES, -HOUSES }, AlongX = true },
	{ Box = { -HOUSES, HOUSES, HOUSES, EDGE }, AlongX = true },
	{ Box = { -EDGE, -EDGE, -HOUSES, EDGE }, AlongX = false },
	{ Box = { HOUSES, -EDGE, EDGE, EDGE }, AlongX = false },
}

-- What other builders lay their own floor in, and where the table itself is open.
local TAKEN: { Cut.Box }, HOLES: { Cut.Box } = {}, {}
for _, district in PLAN.Districts do
	local x, z, wide, deep = district.At[1], district.At[2], district.Size[1] / 2, district.Size[2] / 2
	table.insert(TAKEN, { x - wide, z - deep, x + wide, z + deep })
end
table.insert(TAKEN, { PLAN.Express.X - TRACK, -EDGE, PLAN.Express.X + TRACK, EDGE })
for _, way in WaysDown.all() do
	table.insert(TAKEN, way.Pit)
	table.insert(HOLES, way.Hole)
end

-- What of a box is free, in pieces that aren't larger than a mat or a plank may be.
local function pieces(
	box: Cut.Box,
	wide: number,
	deep: number,
	fn: (x: number, z: number, width: number, depth: number) -> ()
)
	for _, plan in Cut.without(box, TAKEN) do
		if plan[3] - plan[1] < SMALLEST or plan[4] - plan[2] < SMALLEST then
			continue
		end
		Cut.even(plan[1], plan[3], wide, function(x, width)
			Cut.even(plan[2], plan[4], deep, function(z, depth)
				fn(x, z, width, depth)
			end)
		end)
	end
end

local function felt(bench: Bench)
	for _, box in FELT do
		pieces(box, LARGEST, LARGEST, function(x, z, width, depth)
			local w, d = width - JOINT, depth - JOINT
			if math.min(w, d) < 8 then
				bench:slab(w, d, x, z, 0, "Felt+", PLAIN)
				return
			end
			bench:slab(w, d, x, z, -0.05, "Felt-", PLAIN)
			bench:slab(w - HEM * 2, d - HEM * 2, x, z, 0, "Felt+", PLAIN)
		end)
	end
end

local function streets(bench: Bench)
	local boards = { Vary = true, Shadow = false, Material = Enum.Material.WoodPlanks }
	for _, street in STREETS do
		local wide = if street.AlongX then PLANK else EDGE
		local deep = if street.AlongX then EDGE else PLANK
		pieces(street.Box, wide, deep, function(x, z, width, depth)
			bench:slab(width - 0.15, depth - 0.15, x, z, 0, "Walnut+", boards)
		end)
	end
end

local function avenue(bench: Bench)
	local middle, wide = (NEAR + FAR) / 2, FAR - NEAR
	for turn = 0, 270, 90 do
		-- North and south go through, the other two end at them.
		local half = if turn % 180 == 0 then FAR else NEAR
		local side = bench:at(0, 0, 0, turn)
		Cut.even(-half, half, RULER, function(x, long)
			local from = math.round(x + half - long / 2)
			Stationery.ruler(side:at(x, 0, middle, -90), wide - JOINT, long - 0.15, 0, from)
		end)
	end
end

-- The table: what shows in every joint, and what everything stands on. In four parts, less the holes for the stairs.
local function top(bench: Bench)
	local half = EDGE + PLAN.Table.RimWidth
	local deep = PLAN.Table.Depth
	for x = -half, 0, half do
		for z = -half, 0, half do
			for _, piece in Cut.without({ x, z, x + half, z + half }, HOLES) do
				bench:block(
					Vector3.new(piece[3] - piece[1], deep, piece[4] - piece[2]),
					CFrame.new((piece[1] + piece[3]) / 2, -0.15 - deep / 2, (piece[2] + piece[4]) / 2),
					"Walnut--",
					{ Shadow = false, Name = "Table" }
				)
			end
		end
	end
end

return function(folder: Instance, at: CFrame)
	local bench = Bench.new(folder, at, PLAN.Seed)
	top(bench)
	avenue(bench)
	felt(bench)
	streets(bench)
end

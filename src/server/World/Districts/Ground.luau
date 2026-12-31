--!strict
--[[
	Ground: the table top itself. Three rings of streets that go right through from rim to rim (Config.Place.Streets), all of one
	quiet colour, and between them blocks of another; only the Board has strong squares. Around it the street is a ruler. All of
	it is level: what looks like an edge is only a joint. The districts and the stairs of the subway are cut out of it, so
	nothing lies on anything else.
]]

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Cut = require("@game/ReplicatedStorage/Shared/MapKit/Cut")
local Stationery = require("@game/ReplicatedStorage/Shared/MapKit/Stationery")
local WaysDown = require("@game/ReplicatedStorage/Shared/Core/WaysDown")

type Bench = Bench.Bench

local PLAN = Config.Place
local EDGE = PLAN.Table.HalfSize
local TRACK = 6.8 -- half of what the rails of the Express take (Districts/Tracks)

local LARGEST = 40 -- studs from joint to joint
local JOINT = 0.2
local RULER = 28 -- length of one piece of the ruler
local SMALLEST = 1 -- studs: a sliver less wide is left to the table

local PLAIN: Bench.Options = { Shadow = false, Material = Enum.Material.SmoothPlastic }

-- One way from rim to rim cut into streets and what lies between them: from, to, and which street it is.
type Strip = { From: number, To: number, Street: number? }
local STRIPS: { Strip } = {}
do
	local marks: { Strip } = {}
	for i, street in PLAN.Streets do
		table.insert(marks, { From = street.From, To = street.To, Street = i })
		table.insert(marks, { From = -street.To, To = -street.From, Street = i })
	end
	table.sort(marks, function(a, b)
		return a.From < b.From
	end)
	local at = -EDGE
	for _, mark in marks do
		if mark.From > at then
			table.insert(STRIPS, { From = at, To = mark.From })
		end
		table.insert(STRIPS, mark)
		at = mark.To
	end
end

-- What other builders lay their own floor in, and where the table itself is open.
local TAKEN: { Cut.Box }, HOLES: { Cut.Box } = {}, {}
for _, district in PLAN.Districts do
	local x, z, wide, deep = district.At[1], district.At[2], district.Size[1] / 2, district.Size[2] / 2
	table.insert(TAKEN, { x - wide, z - deep, x + wide, z + deep })
end
for side = -1, 1, 2 do
	local x = side * PLAN.Express.X
	table.insert(TAKEN, { x - TRACK, -EDGE, x + TRACK, EDGE })
end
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

local function plain(bench: Bench, box: Cut.Box, paint: string)
	pieces(box, LARGEST, LARGEST, function(x, z, width, depth)
		bench:slab(width - JOINT, depth - JOINT, x, z, 0, paint, PLAIN)
	end)
end

-- Along the Board the avenue is a ruler: there one counts the studs.
local function ruler(bench: Bench, box: Cut.Box, alongX: boolean)
	local x, z = (box[1] + box[3]) / 2, (box[2] + box[4]) / 2
	local wide, long = box[3] - box[1], box[4] - box[2]
	if alongX then
		wide, long = long, wide
	end
	local own = bench:at(x, 0, z, if alongX then -90 else 0)
	Cut.even(-long / 2, long / 2, RULER, function(at, piece)
		Stationery.ruler(
			own:at(0, 0, -at),
			wide - JOINT,
			piece - JOINT,
			0,
			math.round(at + long / 2 - piece / 2),
			"Street"
		)
	end)
end

local function town(bench: Bench)
	local inside = PLAN.Streets[1].From
	for _, across in STRIPS do
		for _, down in STRIPS do
			local box = { across.From, down.From, across.To, down.To }
			if across.Street == 1 and down.To == inside then
				ruler(bench, box, false)
			elseif down.Street == 1 and across.To == inside then
				ruler(bench, box, true)
			else
				plain(bench, box, if across.Street or down.Street then "Street" else "Lawn")
			end
		end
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
	town(bench)
end

--!strict
--[[
	Ground: the table top itself. Three rings of streets that go right through from rim to rim (Config.Place.Streets): the
	avenue of rulers around the Board, the back street of dark planks, the rim street of paper; where two of them cross lie
	four squares. The blocks between them are green felt. All of it is level: what looks like an edge is only a joint. The
	districts and the stairs of the subway are cut out of it, so nothing lies on anything else.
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

local LARGEST = 38
local JOINT = 0.35
local HEM = 1.1
local PLANK = 26
local SHEET = 40
local RULER = 28 -- length of one piece of the avenue
local SMALLEST = 1 -- studs: a sliver less wide is left to the table

local PLAIN: Bench.Options = { Shadow = false }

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

local function felt(bench: Bench, box: Cut.Box)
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

local BOARDS: Bench.Options = { Vary = true, Shadow = false, Material = Enum.Material.WoodPlanks }
local PAPER: Bench.Options = { Vary = true, Shadow = false, Material = Enum.Material.SmoothPlastic }

-- Rulers only along the Board: there one counts the studs. Further out the same wood goes on without marks.
local function avenue(bench: Bench, box: Cut.Box, alongX: boolean)
	local inner = if alongX then box[3] - box[1] else box[4] - box[2]
	if math.abs(inner - PLAN.Streets[1].From * 2) > 1 then
		local wide, deep = if alongX then PLANK else EDGE, if alongX then EDGE else PLANK
		pieces(box, wide, deep, function(x, z, width, depth)
			bench:slab(width - 0.15, depth - 0.15, x, z, 0, "Maple", BOARDS)
		end)
		return
	end
	local x, z = (box[1] + box[3]) / 2, (box[2] + box[4]) / 2
	local wide = if alongX then box[4] - box[2] else box[3] - box[1]
	local own = bench:at(x, 0, z, if alongX then -90 else 0)
	Cut.even(-inner / 2, inner / 2, RULER, function(at, long)
		Stationery.ruler(own:at(0, 0, -at), wide - JOINT, long - 0.15, 0, math.round(at + inner / 2 - long / 2))
	end)
end

local function street(bench: Bench, kind: number, box: Cut.Box, alongX: boolean)
	if kind == 1 then
		avenue(bench, box, alongX)
		return
	end
	local isPaper = kind == 3
	local most = if isPaper then SHEET else PLANK
	local wide, deep = if alongX then most else EDGE, if alongX then EDGE else most
	pieces(box, wide, deep, function(x, z, width, depth)
		local paint, options = if isPaper then "Ivory-" else "Walnut+", if isPaper then PAPER else BOARDS
		bench:slab(width - 0.15, depth - 0.15, x, z, 0, paint, options)
	end)
end

local function crossing(bench: Bench, box: Cut.Box)
	local x, z = (box[1] + box[3]) / 2, (box[2] + box[4]) / 2
	for i, part in
		{ { box[1], box[2], x, z }, { x, box[2], box[3], z }, { box[1], z, x, box[4] }, { x, z, box[3], box[4] } }
	do
		pieces(part, EDGE, EDGE, function(px, pz, width, depth)
			local paint = if i == 1 or i == 4 then "Maple+" else "Walnut+"
			bench:slab(width - 0.1, depth - 0.1, px, pz, 0, paint, PLAIN)
		end)
	end
end

local function town(bench: Bench)
	for _, across in STRIPS do
		for _, down in STRIPS do
			local box = { across.From, down.From, across.To, down.To }
			if across.Street and down.Street then
				crossing(bench, box)
			elseif across.Street then
				street(bench, across.Street, box, false)
			elseif down.Street then
				street(bench, down.Street, box, true)
			else
				felt(bench, box)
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

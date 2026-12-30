--!strict
--[[
	Panels: how a block of the map is cut before anything happens to it. Owner: MAP. Pure module; docs/v3/MAP.md, section 5.

	A block is divided into rows, each row into panels with joints that don't line up with the row below, a thick block into
	layers as well. The same block is cut the same way on the server and on every client, so a message only has to name
	panels. Coordinates are the block's own, from its middle. "Along" runs with a row, "Up" from row to row, "Deep" through.
]]

export type Axis = string -- "X", "Y" or "Z"
export type Box = { X: number, Y: number, Z: number, SizeX: number, SizeY: number, SizeZ: number }
export type Panel = { Box: Box, Row: number, Column: number, Layer: number, From: number, To: number, Edge: boolean }
export type Cut = {
	Along: Axis,
	Up: Axis,
	Deep: Axis,
	Size: { [Axis]: number },
	Rows: { number }, -- where they begin, and at last where the block ends
	Layers: { number },
	Panels: { Panel },
	At: { [number]: { [number]: { number } } }, -- [row][layer] -> indices of its panels in order
}
export type Set = { [number]: true }

local WIDE, HIGH, THICK = 3.4, 4, 4 -- studs: what a panel should measure
local SOLID = 5 -- thicker than this a block is cut into layers
local JITTER = 0.22 -- of a panel's width
local MOST = 90 -- panels of a block: each is one character in a message
local FIRST = 33 -- the character of panel 1: "!"
local SAME = 1e-4

local Panels = {}

-- A number from 0 to 1 that is the same everywhere.
local function chance(seed: number, a: number, b: number): number
	local n = math.sin(seed * 12.9898 + a * 78.233 + b * 37.719) * 43758.5453
	return n - math.floor(n)
end

local function even(length: number, count: number): { number }
	local edges = table.create(count + 1)
	for i = 0, count do
		edges[i + 1] = -length / 2 + length * i / count
	end
	return edges
end

local function pieces(length: number, wanted: number): number
	return math.max(1, math.round(length / wanted))
end

-- Which way a block is cut: through its thinnest side; what stands has its rows one above the other.
local function axes(size: { [Axis]: number }): (Axis, Axis, Axis)
	local deep: Axis = "X"
	for _, axis in { "Z", "Y" } do
		if size[axis] < size[deep] - SAME then
			deep = axis
		end
	end
	if deep == "Y" then
		if size.X >= size.Z then
			return "X", "Z", "Y"
		end
		return "Z", "X", "Y"
	end
	return if deep == "X" then "Z" else "X", "Y", deep
end

--[[
	x, y, z: the block's size. seed: any number that server and client share. round: a cylinder, whose axis is X; it is only
	cut across. whole: it isn't cut at all.
]]
function Panels.cut(x: number, y: number, z: number, seed: number, round: boolean?, whole: boolean?): Cut
	local size: { [Axis]: number } = { X = x, Y = y, Z = z }
	local along, up, deep = axes(size)
	local rows, columns, layers = 1, 1, 1
	if round then
		along, up, deep = "X", "Y", "Z"
		columns = pieces(x, HIGH)
	elseif not whole then
		local scale = 1
		repeat
			rows = pieces(size[up], HIGH * scale)
			columns = pieces(size[along], WIDE * scale)
			layers = if size[deep] > SOLID then pieces(size[deep], THICK * scale) else 1
			scale *= 1.12
		until rows * columns * layers <= MOST
	end
	local cut: Cut = {
		Along = along,
		Up = up,
		Deep = deep,
		Size = size,
		Rows = even(size[up], rows),
		Layers = even(size[deep], layers),
		Panels = {},
		At = {},
	}
	for row = 1, rows do
		local joints = even(size[along], columns)
		for i = 2, columns do
			local shift = if row % 2 == 0 then 0.25 else -0.25
			joints[i] += size[along] / columns * (shift + (chance(seed, row, i) - 0.5) * 2 * JITTER)
		end
		cut.At[row] = {}
		for layer = 1, layers do
			local own = {}
			for column = 1, columns do
				local box: any = {}
				local function span(axis: Axis, from: number, to: number)
					box[axis] = (from + to) / 2
					box[`Size{axis}`] = to - from
				end
				span(along, joints[column], joints[column + 1])
				span(up, cut.Rows[row], cut.Rows[row + 1])
				span(deep, cut.Layers[layer], cut.Layers[layer + 1])
				table.insert(cut.Panels, {
					Box = box,
					Row = row,
					Column = column,
					Layer = layer,
					From = joints[column],
					To = joints[column + 1],
					Edge = row == 1 or row == rows or column == 1 or column == columns,
				})
				table.insert(own, #cut.Panels)
			end
			cut.At[row][layer] = own
		end
	end
	return cut
end

-- How far a point is from a box.
function Panels.gap(box: Box, x: number, y: number, z: number): number
	local dx = math.max(0, math.abs(x - box.X) - box.SizeX / 2)
	local dy = math.max(0, math.abs(y - box.Y) - box.SizeY / 2)
	local dz = math.max(0, math.abs(z - box.Z) - box.SizeZ / 2)
	return math.sqrt(dx * dx + dy * dy + dz * dz)
end

-- The panel nearest to a point, of those that are still there, and how far away it is.
function Panels.nearest(cut: Cut, gone: Set, x: number, y: number, z: number): (number?, number)
	local best: number?, distance = nil, math.huge
	for i, panel in cut.Panels do
		if not gone[i] then
			local gap = Panels.gap(panel.Box, x, y, z)
			if gap < distance - SAME then
				best, distance = i, gap
			end
		end
	end
	return best, distance
end

local function neighbours(cut: Cut, index: number): { number }
	local panel = cut.Panels[index]
	local list = {}
	local same = cut.At[panel.Row][panel.Layer]
	for _, column in { panel.Column - 1, panel.Column + 1 } do
		if same[column] then
			table.insert(list, same[column])
		end
	end
	for _, layer in { panel.Layer - 1, panel.Layer + 1 } do
		if cut.At[panel.Row][layer] then
			table.insert(list, cut.At[panel.Row][layer][panel.Column])
		end
	end
	for _, row in { panel.Row - 1, panel.Row + 1 } do
		local beside: { number } = if cut.At[row] then cut.At[row][panel.Layer] else {}
		for _, other in beside do
			local that = cut.Panels[other]
			if that.From < panel.To - 0.3 and that.To > panel.From + 0.3 then
				table.insert(list, other)
			end
		end
	end
	return list
end
Panels.neighbours = neighbours

-- What hangs in the air once these are gone: panels without a way to an edge of the block, where its neighbours hold it.
function Panels.loose(cut: Cut, gone: Set): { number }
	local held: Set, open = {}, {}
	for i, panel in cut.Panels do
		if panel.Edge and not gone[i] then
			held[i] = true
			table.insert(open, i)
		end
	end
	while #open > 0 do
		for _, other in neighbours(cut, table.remove(open) :: number) do
			if not gone[other] and not held[other] then
				held[other] = true
				table.insert(open, other)
			end
		end
	end
	local loose = {}
	for i in cut.Panels do
		if not gone[i] and not held[i] then
			table.insert(loose, i)
		end
	end
	return loose
end

type Bar = { From: number, To: number, Low: number, High: number, Near: number, Far: number }

-- What is left, as few boxes: panels side by side become one, then rows and layers that begin and end alike.
function Panels.left(cut: Cut, gone: Set): { Box }
	local bars: { Bar } = {}
	local function add(row: number, layer: number, from: number, to: number)
		local bar: Bar = {
			From = from,
			To = to,
			Low = cut.Rows[row],
			High = cut.Rows[row + 1],
			Near = cut.Layers[layer],
			Far = cut.Layers[layer + 1],
		}
		for _, other in bars do
			if math.abs(other.From - from) > SAME or math.abs(other.To - to) > SAME then
				continue
			end
			if other.Low == bar.Low and other.High == bar.High and other.Far == bar.Near then
				other.Far = bar.Far
				return
			end
		end
		table.insert(bars, bar)
	end
	for row, layers in cut.At do
		for layer, own in layers do
			local from: number? = nil
			for _, index in own do
				local panel = cut.Panels[index]
				if gone[index] then
					if from then
						add(row, layer, from, panel.From)
						from = nil
					end
				elseif not from then
					from = panel.From
				end
			end
			if from then
				add(row, layer, from, cut.Panels[own[#own]].To)
			end
		end
	end
	local boxes: { Box } = {}
	local used: { [Bar]: true } = {}
	for i, bar in bars do
		if used[bar] then
			continue
		end
		for k = i + 1, #bars do
			local other = bars[k]
			if
				not used[other]
				and other.Low == bar.High
				and other.Near == bar.Near
				and other.Far == bar.Far
				and math.abs(other.From - bar.From) < SAME
				and math.abs(other.To - bar.To) < SAME
			then
				bar.High = other.High
				used[other] = true
			end
		end
		local box: any = {}
		local function span(axis: Axis, from: number, to: number)
			box[axis] = (from + to) / 2
			box[`Size{axis}`] = to - from
		end
		span(cut.Along, bar.From, bar.To)
		span(cut.Up, bar.Low, bar.High)
		span(cut.Deep, bar.Near, bar.Far)
		table.insert(boxes, box)
	end
	return boxes
end

-- Panels as text, one character each, for attributes and messages.
function Panels.write(set: Set): string
	local list = {}
	for index in set do
		table.insert(list, index)
	end
	table.sort(list)
	for i, index in list do
		list[i] = string.char(FIRST + index - 1) :: any
	end
	return table.concat(list :: any)
end

function Panels.read(text: string): Set
	local set: Set = {}
	for i = 1, #text do
		set[string.byte(text, i) - FIRST + 1] = true
	end
	return set
end

--[[
	What is left of a stick once parts of it are gone: from, to: its ends; holes: { from, to } each. Scraps shorter than
	`least` go, too.
]]
function Panels.rest(from: number, to: number, holes: { { number } }, least: number): { { number } }
	table.sort(holes, function(a, b)
		return a[1] < b[1]
	end)
	local list, at = {}, from
	for _, hole in holes do
		if hole[1] - at >= least then
			table.insert(list, { at, math.min(hole[1], to) })
		end
		at = math.max(at, hole[2])
	end
	if to - at >= least then
		table.insert(list, { at, to })
	end
	return list
end

return Panels

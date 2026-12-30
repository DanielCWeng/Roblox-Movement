--!strict
--[[
	Shapes: chess pieces and clock digits as flat cut-outs, for impact frames. Owner: SCENES.
	A shape is a list of slabs and discs, one unit tall, its foot at 0; `Shapes.draw` puts it on a sheet with an edge around it.
]]

local ClientTypes = require("../ClientTypes")

type Drawing = ClientTypes.Drawing

-- x, y: the middle; wide, high; turn in degrees. A disc has a radius instead.
type Slab = { X: number, Y: number, Wide: number, High: number, Turn: number?, Radius: number? }
export type Shape = { Slab }

local Shapes = {}

local function slab(x: number, y: number, wide: number, high: number, turn: number?): Slab
	return { X = x, Y = y, Wide = wide, High = high, Turn = turn }
end
local function disc(x: number, y: number, radius: number): Slab
	return { X = x, Y = y, Wide = 0, High = 0, Radius = radius }
end

local FOOT = { slab(0, 0.05, 0.56, 0.1), slab(0, 0.13, 0.44, 0.08) }
local function onFoot(rest: Shape): Shape
	local all = table.clone(FOOT) :: Shape
	return table.move(rest, 1, #rest, #all + 1, all)
end

Shapes.King = onFoot({
	slab(0, 0.36, 0.24, 0.42),
	slab(0, 0.24, 0.32, 0.14),
	slab(0, 0.58, 0.42, 0.06),
	slab(-0.07, 0.7, 0.18, 0.22, 14),
	slab(0.07, 0.7, 0.18, 0.22, -14),
	slab(0, 0.8, 0.36, 0.05),
	slab(0, 0.91, 0.07, 0.2),
	slab(0, 0.92, 0.2, 0.065),
}) :: Shape

-- It looks to the left.
Shapes.Knight = onFoot({
	slab(0.02, 0.26, 0.34, 0.2),
	slab(0.07, 0.44, 0.28, 0.4, -14),
	slab(0.05, 0.66, 0.3, 0.3, 24),
	slab(-0.13, 0.66, 0.36, 0.17, 28),
	slab(-0.24, 0.58, 0.14, 0.13, 28),
	slab(0.05, 0.88, 0.08, 0.2, 10),
	slab(0.15, 0.85, 0.08, 0.18, -8),
}) :: Shape

Shapes.Pawn = onFoot({
	slab(0, 0.32, 0.22, 0.34),
	slab(0, 0.52, 0.36, 0.07),
	disc(0, 0.72, 0.2),
}) :: Shape

--       a
--     f   b
--       g
--     e   c
--       d
local LIT: { [string]: string } = {
	["0"] = "abcdef",
	["1"] = "bc",
	["2"] = "abged",
	["3"] = "abgcd",
	["4"] = "fgbc",
	["5"] = "afgcd",
	["6"] = "afgedc",
	["7"] = "abc",
	["8"] = "abcdefg",
	["9"] = "abcdfg",
	["-"] = "g",
}
local BARS: { [string]: Slab } = {
	a = slab(0, 0.94, 0.46, 0.13),
	g = slab(0, 0.5, 0.46, 0.13),
	d = slab(0, 0.06, 0.46, 0.13),
	f = slab(-0.2, 0.72, 0.13, 0.5),
	b = slab(0.2, 0.72, 0.13, 0.5),
	e = slab(-0.2, 0.28, 0.13, 0.5),
	c = slab(0.2, 0.28, 0.13, 0.5),
}
local STEP, COLON = 0.66, 0.36 -- from one digit to the next, and past two dots

-- A time or a score as on a tournament clock: digits, "-", ":" and spaces.
function Shapes.digits(text: string): Shape
	local all: Shape = {}
	local wide = 0
	for sign in string.gmatch(text, ".") do
		wide += if sign == ":" then COLON else STEP
	end
	local x = -wide / 2
	for sign in string.gmatch(text, ".") do
		local step = if sign == ":" then COLON else STEP
		local middle = x + step / 2
		if sign == ":" then
			table.insert(all, slab(middle, 0.3, 0.13, 0.13))
			table.insert(all, slab(middle, 0.7, 0.13, 0.13))
		end
		for bar in string.gmatch(LIT[sign] or "", ".") do
			local lit = BARS[bar]
			table.insert(all, slab(middle + lit.X, lit.Y, lit.Wide, lit.High))
		end
		x += step
	end
	return all
end

export type Options = {
	Turn: number?, -- degrees
	Edge: Color3?,
	EdgeWide: number?, -- in sheet units, default 0.05
	Layer: number?, -- needs two; default 2, behind the figures
	At: { number }?, -- on the sheet; otherwise its foot stands on the point the drawing is about
	Off: { number }?, -- from that point
	Mirror: boolean?,
}

-- tall: in sheet units, 2 is the height of the picture.
function Shapes.draw(shape: Shape, tall: number, color: Color3, options: Options?): Drawing
	local o: Options = options or {}
	local layer, turn, side = o.Layer or 2, o.Turn or 0, if o.Mirror then -1 else 1
	local a = math.rad(turn)
	local c, s = math.cos(a), math.sin(a)
	return function(canvas, x, y)
		local at, off = o.At, o.Off or { 0, 0 }
		local px, py = (if at then at[1] else x) + off[1], (if at then at[2] else y) + off[2]
		local function pass(on: number, tint: Color3, fat: number)
			for _, one in shape do
				local dx, dy = one.X * tall * side, one.Y * tall
				local mx, my = px + dx * c - dy * s, py + dx * s + dy * c
				if one.Radius then
					canvas:Disc(on, mx, my, one.Radius * tall + fat, tint)
				else
					canvas:Block(
						on,
						mx,
						my,
						one.Wide * tall + fat * 2,
						one.High * tall + fat * 2,
						turn + (one.Turn or 0) * side,
						tint
					)
				end
			end
		end
		if o.Edge then
			pass(layer, o.Edge, o.EdgeWide or 0.05)
		end
		pass(layer + 1, color, 0)
	end
end

return Shapes

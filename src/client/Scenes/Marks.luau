--!strict
--[[
	Marks: the strokes of impact frames and of what is drawn over a running shot. Owner: SCENES.
	Each returns a ClientTypes.Drawing; `Marks.all` puts several on top of each other. A character's own shapes are made the
	same way, from Block, Disc and Spike of the canvas.
]]

local Canvas = require("./Canvas")
local ClientTypes = require("../ClientTypes")

type Drawing = ClientTypes.Drawing

-- Every kind of mark reads those that mean something to it. Lengths in sheet units: 1 is half the height of the picture.
export type Options = {
	Count: number?,
	Wide: number?, -- of one stroke
	Inner: number?, -- how far from the spot the lines stop
	Reach: number?, -- how far from the spot it goes
	Size: number?, -- of one square
	Turn: number?, -- degrees
	Free: number?, -- half the height of the strip that stays empty
	Out: boolean?, -- squares grow outwards
	Layer: number?,
}

local BEHIND, FRONT = Canvas.BEHIND, Canvas.FRONT
local EDGE = 2.3 -- farther out than the corner of any screen

local Marks = {}

function Marks.all(drawings: { Drawing }): Drawing
	return function(canvas, x, y, random, u)
		for _, draw in drawings do
			draw(canvas, x, y, random, u)
		end
	end
end

-- Focus lines: spikes from outside the picture that point at the spot and stop `inner` before it.
function Marks.lines(color: Color3, options: Options?): Drawing
	local o: Options = options or {}
	local count, inner, wide = o.Count or 46, o.Inner or 0.55, o.Wide or 0.09
	return function(canvas, x, y, random)
		for i = 1, count do
			local turn = (i + random:NextNumber(-0.45, 0.45)) / count * 360
			local a = math.rad(turn)
			local from = inner * random:NextNumber(0.8, 1.7)
			local long = EDGE + math.abs(x) - from
			canvas:Spike(
				o.Layer or BEHIND - 4,
				x + math.cos(a) * (from + long),
				y + math.sin(a) * (from + long),
				turn + 180,
				long,
				wide * random:NextNumber(0.4, 1.9),
				color
			)
		end
	end
end

-- A drawn explosion: spikes of uneven length out of the spot, in rings of colours from the outside in.
function Marks.burst(colors: { Color3 }, radius: number, options: Options?): Drawing
	local o: Options = options or {}
	local count, layer = o.Count or 13, o.Layer or BEHIND - 3
	return function(canvas, x, y, random)
		local lengths, turns = {}, {}
		for i = 1, count do
			lengths[i] = radius * (if i % 2 == 0 then random:NextNumber(0.55, 0.75) else random:NextNumber(0.9, 1.35))
			turns[i] = (i + random:NextNumber(-0.22, 0.22)) / count * 360
		end
		for ring, color in colors do
			local share = 1 - (ring - 1) / #colors * 0.78
			canvas:Disc(layer + ring - 1, x, y, radius * 0.42 * share, color)
			for i = 1, count do
				canvas:Spike(layer + ring - 1, x, y, turns[i], lengths[i] * share, radius * 7.2 / count * share, color)
			end
		end
	end
end

-- Cracks: jagged lines from the spot to the edge, thick at the spot, each with a branch or two.
function Marks.cracks(color: Color3, options: Options?): Drawing
	local o: Options = options or {}
	local count, wide, reach = o.Count or 7, o.Wide or 0.075, o.Reach or 2
	return function(canvas, x, y, random)
		local layer = o.Layer or BEHIND
		local function crack(px: number, py: number, turn: number, left: number, thick: number, branches: number)
			while left > 0 do
				local long = random:NextNumber(0.13, 0.34)
				local a = math.rad(turn + random:NextNumber(-38, 38))
				local nx, ny = px + math.cos(a) * long, py + math.sin(a) * long
				canvas:Block(layer, (px + nx) / 2, (py + ny) / 2, long + thick * 0.6, thick, math.deg(a), color)
				if branches > 0 and random:NextNumber() < 0.35 then
					branches -= 1
					crack(
						nx,
						ny,
						turn + random:NextNumber(35, 65) * (if random:NextNumber() < 0.5 then -1 else 1),
						left * 0.4,
						thick * 0.55,
						0
					)
				end
				px, py, left = nx, ny, left - long
				thick = math.max(0.012, thick * 0.8)
			end
		end
		for i = 1, count do
			crack(x, y, (i + random:NextNumber(-0.3, 0.3)) / count * 360, reach * random:NextNumber(0.6, 1.1), wide, 2)
		end
	end
end

-- Parallel strokes across the whole picture, for a thing that flies: turn is the way it goes, in degrees.
function Marks.streaks(color: Color3, turn: number, options: Options?): Drawing
	local o: Options = options or {}
	local count, wide = o.Count or 34, o.Wide or 0.05
	return function(canvas, x, y, random)
		local a = math.rad(turn)
		local dx, dy = math.cos(a), math.sin(a)
		for i = 1, count do
			local off = (i / count * 2 - 1) * EDGE * 0.85 + random:NextNumber(-0.04, 0.04)
			if math.abs(off) < (o.Free or 0) then
				continue
			end
			local long = random:NextNumber(0.7, 2.8)
			local along = random:NextNumber(-EDGE, EDGE * 0.4)
			canvas:Spike(
				o.Layer or BEHIND - 4,
				x + dx * along - dy * off,
				y + dy * along + dx * off,
				turn,
				long,
				wide * random:NextNumber(0.4, 1.6),
				color
			)
		end
	end
end

-- Our halftone: a chessboard whose squares shrink with their distance from the spot (`out` false) or grow with it.
function Marks.squares(color: Color3, options: Options?): Drawing
	local o: Options = options or {}
	local size, reach, turn = o.Size or 0.16, o.Reach or 1.5, o.Turn or 45
	return function(canvas, x, y)
		local a = math.rad(turn)
		local c, s = math.cos(a), math.sin(a)
		local most = math.ceil(EDGE * 1.2 / size)
		for i = -most, most do
			for j = -most, most do
				local px, py = x + (i * c - j * s) * size, y + (i * s + j * c) * size
				if (i + j) % 2 ~= 0 or math.abs(px) > 1.95 or math.abs(py) > 1.05 then
					continue
				end
				local away = math.sqrt((px - x) ^ 2 + (py - y) ^ 2) / reach
				local share = if o.Out then math.clamp(away - 0.35, 0, 1) else math.clamp(1.15 - away, 0, 1)
				if share > 0.08 then
					canvas:Block(o.Layer or BEHIND - 6, px, py, size * share * 1.02, size * share * 1.02, turn, color)
				end
			end
		end
	end
end

-- One cut through the picture: a long thin lens shape through the spot.
function Marks.slash(color: Color3, turn: number, wide: number?, layer: number?): Drawing
	return function(canvas, x, y)
		local half = (wide or 0.12)
		canvas:Spike(layer or FRONT, x, y, turn, EDGE * 1.5, half, color)
		canvas:Spike(layer or FRONT, x, y, turn + 180, EDGE * 1.5, half, color)
	end
end

-- Dark or coloured bars above and below, that close to `open` (0 shut, 1 nothing).
function Marks.slit(color: Color3, open: number, turn: number?): Drawing
	return function(canvas, x, y)
		local a = math.rad(turn or 0)
		for side = -1, 1, 2 do
			local off = side * (open + 1.5)
			canvas:Block(FRONT + 6, x - math.sin(a) * off, y + math.cos(a) * off, 6, 3, turn or 0, color)
		end
	end
end

return Marks

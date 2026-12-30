--!strict
--[[
	His impact frames: signal green, bone and the blue of the night. What others draw as focus lines are rings here, like a
	crop circle seen from above; a knight's head as big as the picture bites, and a saucer looks in from the top.
]]

local Canvas = require("../../../Scenes/Canvas")
local ClientTypes = require("../../../ClientTypes")
local Marks = require("../../../Scenes/Marks")
local Shapes = require("../../../Scenes/Shapes")

type Picture = ClientTypes.Picture
type Drawing = ClientTypes.Drawing

local GREEN, BONE = Color3.fromRGB(122, 236, 112), Color3.fromRGB(248, 244, 232)
local INK, MOSS, INDIGO = Color3.fromRGB(14, 18, 44), Color3.fromRGB(32, 92, 72), Color3.fromRGB(66, 68, 172)
local BEHIND, FRONT = Canvas.BEHIND, Canvas.FRONT

local Impacts = {}

-- Rings around the spot, from the outside in, in turns of these colours. Drawn by hand: none of them quite round.
function Impacts.rings(colors: { Color3 }, count: number, step: number): Drawing
	return function(canvas, x, y, random)
		for i = count, 1, -1 do
			canvas:Disc(
				math.max(1, BEHIND - 3 - i),
				x + random:NextNumber(-0.02, 0.02) * i,
				y + random:NextNumber(-0.02, 0.02) * i,
				step * (i - 0.4),
				colors[i % #colors + 1]
			)
		end
	end
end

-- The ship as a cut-out: a flat disc, a dome, lamps. x, y: its middle.
function Impacts.saucer(x: number, y: number, wide: number, turn: number, color: Color3, lamps: Color3): Drawing
	local a = math.rad(turn)
	local function at(dx: number, dy: number): (number, number)
		return x + (dx * math.cos(a) - dy * math.sin(a)) * wide, y + (dx * math.sin(a) + dy * math.cos(a)) * wide
	end
	return function(canvas)
		local cx, cy = at(0, 0.13)
		canvas:Disc(3, cx, cy, wide * 0.2, color)
		for _, slab in { { 0, 0.02, 1, 0.09 }, { 0, 0.07, 0.72, 0.08 }, { 0, -0.05, 0.66, 0.07 } } do
			local px, py = at(slab[1], slab[2])
			canvas:Block(4, px, py, slab[3] * wide, slab[4] * wide, turn, color)
		end
		for i = -4, 4 do
			local px, py = at(i * 0.105, 0.015)
			canvas:Block(5, px, py, wide * 0.05, wide * 0.045, turn, lamps)
		end
	end
end

-- Light that falls from the top of the picture on the spot.
function Impacts.beam(color: Color3, heart: Color3, wide: number): Drawing
	return function(canvas, x, y)
		for pass, tint in { color, heart } do
			local w = wide * (if pass == 1 then 1 else 0.55)
			canvas:Spike(BEHIND - 4 + pass, x, y - 0.75, 90, 7, w * 1.35, tint)
		end
	end
end

local function knight(
	tall: number,
	turn: number,
	color: Color3,
	edge: Color3,
	off: { number },
	mirror: boolean?
): Drawing
	return Marks.all({
		Shapes.draw(
			Shapes.Knight,
			tall,
			color,
			{ Turn = turn, Edge = edge, Off = off, Layer = BEHIND - 3, Mirror = mirror }
		),
	})
end

-- A knight's head in front of everything, with an eye.
local EYE = { { X = -0.03, Y = 0.71, Wide = 0, High = 0, Radius = 0.032 } }
local function headOn(tall: number, turn: number, off: { number }): Drawing
	return Marks.all({
		Shapes.draw(Shapes.Knight, tall, BONE, { Turn = turn, Edge = INK, EdgeWide = 0.07, Off = off, Layer = FRONT }),
		Shapes.draw(EYE, tall, INK, { Turn = turn, Off = off, Layer = FRONT + 2 }),
	})
end

-- The knight bites. by: who holds it.
function Impacts.bite(by: number, part: string): { Picture }
	local point = { Of = by, Part = part }
	return {
		{
			Paper = BONE,
			Ink = INK,
			Edge = BONE,
			EdgeWidth = 0.16,
			Point = point,
			Draw = Marks.all({
				Marks.lines(INK, { Inner = 0.85, Count = 40, Wide = 0.07 }),
				Marks.burst({ INK, GREEN, BONE }, 0.8, { Count = 11 }),
			}),
		},
		{
			Paper = INK,
			Ink = GREEN,
			Edge = INK,
			EdgeWidth = 0.18,
			Eyes = INK,
			Point = point,
			Zoom = 0.85,
			Roll = -6,
			Draw = headOn(2.9, 10, { 0.55, -1.95 }),
		},
		{
			Paper = GREEN,
			Ink = INK,
			Edge = BONE,
			EdgeWidth = 0.1,
			Point = point,
			Zoom = 1.15,
			Roll = 5,
			Seconds = 0.09,
			Draw = Impacts.rings({ GREEN, BONE, MOSS }, 6, 0.3),
		},
	}
end

-- The light goes on.
function Impacts.taken(of: number): { Picture }
	local body = { Of = of, Part = "UpperTorso" }
	return {
		{
			Paper = INK,
			Ink = INK,
			Edge = GREEN,
			EdgeWidth = 0.09,
			Eyes = BONE,
			Point = body,
			Draw = Marks.all({ Impacts.beam(MOSS, GREEN, 1.5), Impacts.saucer(0, 0.98, 1.9, -6, INDIGO, BONE) }),
		},
		{
			Paper = GREEN,
			Ink = INK,
			Edge = BONE,
			EdgeWidth = 0.12,
			Point = body,
			Zoom = 1.2,
			Roll = 6,
			Seconds = 0.09,
			Draw = Marks.all({
				Marks.streaks(BONE, 90, { Count = 26, Wide = 0.07, Free = 0.35 }),
				Impacts.beam(BONE, BONE, 1.1),
			}),
		},
	}
end

-- The last row of its lamps is lit: 64 of them, all on whoever stands below.
function Impacts.arrives(): { Picture }
	return {
		{
			Paper = INK,
			Ink = GREEN,
			Edge = INK,
			Draw = Marks.all({
				Impacts.saucer(0, 0.42, 3.4, -7, GREEN, INK),
				Marks.streaks(MOSS, 90, { Count = 22, Wide = 0.05, Free = 0.8 }),
			}),
		},
		{
			Paper = GREEN,
			Ink = INK,
			Edge = BONE,
			EdgeWidth = 0.2,
			Roll = 5,
			Seconds = 0.09,
			Draw = Marks.all({
				Marks.lines(INK, { Inner = 1.2, Wide = 0.1, Count = 40 }),
				Impacts.saucer(0, 0.5, 2.9, 6, INK, BONE),
			}),
		},
	}
end

-- Somebody comes back down.
function Impacts.splat(at: ClientTypes.Spot): { Picture }
	return {
		{
			Paper = BONE,
			Ink = INK,
			Edge = GREEN,
			Point = at,
			Draw = Marks.all({
				Marks.streaks(INK, -88, { Count = 40, Wide = 0.08, Free = 0.4 }),
				Marks.burst({ INK, BONE }, 0.5, { Count = 9 }),
			}),
		},
		{
			Paper = GREEN,
			Ink = INK,
			Edge = BONE,
			EdgeWidth = 0.14,
			Point = at,
			Zoom = 1.1,
			Roll = -5,
			Draw = Marks.all({
				Impacts.rings({ MOSS, GREEN }, 6, 0.32),
				Marks.cracks(INK, { Count = 11, Wide = 0.1, Layer = BEHIND - 1 }),
			}),
		},
		{
			Paper = INK,
			Ink = BONE,
			Edge = INK,
			Eyes = INK,
			Point = at,
			Zoom = 1.25,
			Roll = 5,
			Seconds = 0.09,
			Draw = Marks.all({
				Marks.burst({ MOSS, GREEN }, 1.15, { Count = 17 }),
				knight(1.5, -14, BONE, INK, { 0.15, 0.1 }, true),
			}),
		},
	}
end

-- A scream nobody hears.
function Impacts.scream(): { Picture }
	local head = { Of = 1, Part = "Head" }
	return {
		{
			Paper = INK,
			Ink = GREEN,
			Edge = INK,
			Eyes = BONE,
			Close = { Of = 1, Part = "Head", Studs = 4.4, Fov = 36, Side = 8, Up = -12, Roll = 6 },
			Point = head,
			Seconds = 0.09,
			Draw = Impacts.rings({ INK, MOSS }, 6, 0.36),
		},
		{
			Paper = BONE,
			Ink = INK,
			Edge = BONE,
			Eyes = GREEN,
			Close = { Of = 1, Part = "Head", Studs = 6.4, Fov = 50, Side = -12, Up = -18, Roll = -8, Around = 6 },
			Point = head,
			Seconds = 0.09,
			Draw = Marks.all({ Impacts.rings({ GREEN, BONE }, 6, 0.34), Marks.lines(INK, { Inner = 1.2, Wide = 0.1 }) }),
		},
	}
end

-- Two eyes as big as the picture, and who they look at.
local function eyes(paper: Color3, white: Color3, pupil: Color3, open: number, look: { number }): Drawing
	return function(canvas)
		for side = -1, 1, 2 do
			canvas:Disc(2, side * 0.72, 0.3, 0.56, white)
			canvas:Disc(3, side * 0.72 + look[1] * 0.2, 0.3 + look[2] * 0.22, 0.24, pupil)
			-- A heavy lid each, that leaves this much of it free.
			canvas:Block(5, side * 0.72, 0.3 + 0.56 + 0.4 - 1.12 * (1 - open), 1.3, 0.86, side * -7, paper)
		end
	end
end

function Impacts.eyes(): { Picture }
	return {
		{ Paper = INK, Ink = MOSS, Edge = GREEN, EdgeWidth = 0.05, Draw = eyes(INK, GREEN, INK, 0.35, { 0, -1 }) },
		{
			Paper = GREEN,
			Ink = INK,
			Edge = BONE,
			Zoom = 1.1,
			Roll = -4,
			Seconds = 0.1,
			Draw = Marks.all({
				Marks.lines(INK, { Inner = 1.35, Wide = 0.12, Count = 44 }),
				eyes(GREEN, BONE, INK, 0.92, { 0, -1 }),
			}),
		},
	}
end

-- The base of a king that weighs as much as a house.
function Impacts.stomp(at: ClientTypes.Spot): { Picture }
	return {
		{
			Paper = GREEN,
			Ink = INK,
			Edge = BONE,
			Point = at,
			Draw = Marks.all({
				Marks.streaks(INK, -90, { Count = 40, Wide = 0.09, Free = 0.5 }),
				Shapes.draw(Shapes.King, 2.5, INK, { Edge = BONE, Off = { 0, 0.55 } }),
			}),
		},
		{
			Paper = INK,
			Ink = BONE,
			Edge = INK,
			EdgeWidth = 0.18,
			Eyes = INK,
			Point = at,
			Roll = 5,
			Draw = Marks.all({
				Impacts.rings({ INK, INDIGO }, 5, 0.42),
				Shapes.draw(Shapes.King, 2.5, INK, { Edge = GREEN, Layer = BEHIND - 1 }),
				Marks.cracks(BONE, { Count = 9, Wide = 0.1, Layer = BEHIND }),
			}),
		},
		{
			Paper = BONE,
			Ink = INK,
			Edge = GREEN,
			Point = at,
			Zoom = 1.2,
			Roll = -6,
			Seconds = 0.09,
			Draw = Marks.all({
				Marks.lines(INK, { Inner = 0.9, Wide = 0.13, Count = 30 }),
				Marks.burst({ INDIGO, GREEN }, 1, { Count = 13 }),
				Shapes.draw(Shapes.King, 2.7, INK, { Edge = BONE, Layer = BEHIND - 1 }),
			}),
		},
	}
end

-- Hello. Very close.
function Impacts.hello(): { Picture }
	return {
		{
			Paper = GREEN,
			Ink = INK,
			Edge = BONE,
			EdgeWidth = 0.1,
			Eyes = BONE,
			Close = { Of = 1, Part = "Head", Studs = 4.4, Fov = 46, Side = 0, Up = -8, Roll = -7, Around = 3 },
			Point = { Of = 1, Part = "Head" },
			Seconds = 0.12,
			Draw = Impacts.rings({ GREEN, BONE, MOSS }, 7, 0.3),
		},
	}
end

return Impacts

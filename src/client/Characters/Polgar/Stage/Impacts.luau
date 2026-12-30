--!strict
--[[
	Her impact frames: paper, wine and one red. Where others have speed lines she has thread, pulled tight through the point
	from one edge of the picture to the other, and the shape behind the blow is a crown.
]]

local Canvas = require("../../../Scenes/Canvas")
local ClientTypes = require("../../../ClientTypes")
local Look = require("../Look")
local Marks = require("../../../Scenes/Marks")
local Shapes = require("../../../Scenes/Shapes")

type Picture = ClientTypes.Picture
type Drawing = ClientTypes.Drawing
type Spot = ClientTypes.Spot

local PAPER, INK, RED, BRASS = Look.Paper, Color3.fromRGB(28, 12, 20), Color3.fromRGB(200, 48, 66), Look.Brass
local WINE = Color3.fromRGB(94, 26, 40)
local BEHIND, FRONT = Canvas.BEHIND, Canvas.FRONT
local LONG = 5 -- across any screen

local Impacts = {}

-- Threads right through the picture, all of them close to the point.
function Impacts.threads(color: Color3, count: number, wide: number, layer: number?): Drawing
	return function(canvas, x, y, random)
		for i = 1, count do
			local turn = (i + random:NextNumber(-0.35, 0.35)) / count * 180
			local a = math.rad(turn)
			local off = random:NextNumber(-0.22, 0.22)
			canvas:Block(
				layer or (BEHIND - 3),
				x - math.sin(a) * off,
				y + math.cos(a) * off,
				LONG,
				wide * random:NextNumber(0.5, 1.5),
				turn,
				color
			)
		end
	end
end

-- A paper crown, its foot at (px, py) or over the point.
function Impacts.crown(color: Color3, wide: number, layer: number, at: { number }?, tilt: number?): Drawing
	return function(canvas, x, y)
		local px, py = if at then at[1] else x, if at then at[2] else y
		local turn = tilt or 0
		local a = math.rad(turn)
		local function on(dx: number, dy: number): (number, number)
			return px + dx * math.cos(a) - dy * math.sin(a), py + dx * math.sin(a) + dy * math.cos(a)
		end
		local bx, by = on(0, wide * 0.12)
		canvas:Block(layer, bx, by, wide, wide * 0.24, turn, color)
		for i = -2, 2 do
			-- A spike points where it is thin: up.
			local sx, sy = on(i * wide * 0.2, wide * 0.2)
			canvas:Spike(layer, sx, sy, turn + 90, wide * (if i % 2 == 0 then 0.5 else 0.38), wide * 0.21, color)
			local dx, dy = on(i * wide * 0.2, wide * (if i % 2 == 0 then 0.7 else 0.58))
			canvas:Disc(layer, dx, dy, wide * 0.045, color)
		end
	end
end

-- Twelve and a half, as written on a score sheet.
function Impacts.score(color: Color3, tall: number, at: { number }, layer: number, edge: Color3?): Drawing
	local small = tall * 0.46
	return Marks.all({
		Shapes.draw(Shapes.digits("12"), tall, color, { At = at, Layer = layer, Edge = edge }),
		Shapes.draw(
			Shapes.digits("1"),
			small,
			color,
			{ At = { at[1] + tall * 0.78, at[2] + tall * 0.54 }, Layer = layer, Edge = edge }
		),
		Shapes.draw(
			Shapes.digits("2"),
			small,
			color,
			{ At = { at[1] + tall * 1.12, at[2] }, Layer = layer, Edge = edge }
		),
		function(canvas)
			canvas:Block(layer + 1, at[1] + tall * 0.95, at[2] + tall * 0.5, tall * 1.05, tall * 0.07, 62, color)
		end,
	})
end

-- A cut that counts: the figures in ink, the line in red, and only the line. turn: degrees of the cut on the sheet.
function Impacts.cut(point: Spot, turn: number): { Picture }
	return {
		{
			Paper = PAPER,
			Ink = INK,
			Edge = PAPER,
			EdgeWidth = 0.15,
			Point = point,
			Draw = Marks.all({
				Impacts.threads(WINE, 9, 0.022),
				Marks.burst({ INK, RED, PAPER }, 0.6, { Count = 13 }),
			}),
		},
		{
			Paper = INK,
			Ink = RED,
			Edge = INK,
			EdgeWidth = 0.18,
			Eyes = INK,
			Point = point,
			Zoom = 1.12,
			Roll = 7,
			Draw = Marks.all({
				Impacts.threads(PAPER, 7, 0.018),
				Marks.slash(PAPER, turn, 0.12),
			}),
		},
		{
			Paper = RED,
			Ink = INK,
			Edge = PAPER,
			EdgeWidth = 0.09,
			Point = point,
			Zoom = 0.96,
			Roll = -4,
			Seconds = 0.09,
			Draw = Marks.all({
				Marks.streaks(WINE, turn, { Count = 28, Wide = 0.07, Free = 0.24 }),
				Marks.slash(PAPER, turn, 0.17, FRONT),
				Marks.slash(INK, turn + 3, 0.03, FRONT + 1),
			}),
		},
	}
end

-- The crown comes off: it is bigger than both of them.
function Impacts.crownOff(point: Spot): { Picture }
	return {
		{
			Paper = INK,
			Ink = PAPER,
			Edge = INK,
			Eyes = INK,
			Point = point,
			Draw = Marks.all({
				Impacts.crown(RED, 1.7, 3, { 0.1, -0.35 }, -8),
				Marks.lines(WINE, { Inner = 1.15, Wide = 0.09, Count = 38 }),
			}),
			Zoom = 1.06,
		},
		{
			Paper = PAPER,
			Ink = INK,
			Edge = PAPER,
			EdgeWidth = 0.14,
			Point = point,
			Roll = 9,
			Zoom = 1.12,
			Draw = Marks.all({
				Impacts.crown(BRASS, 1.5, 3, { 0.24, 0.02 }, -34),
				Marks.slash(RED, 12, 0.15),
			}),
		},
		{
			Paper = RED,
			Ink = INK,
			Edge = PAPER,
			EdgeWidth = 0.09,
			Point = point,
			Seconds = 0.09,
			Draw = Marks.all({
				Impacts.crown(PAPER, 1.1, 3, { 0.62, 0.36 }, -78),
				Marks.slash(INK, 12, 0.07),
			}),
		},
	}
end

-- Half a point. The number is the picture.
function Impacts.half(point: Spot, turn: number): { Picture }
	return {
		{
			Paper = PAPER,
			Ink = INK,
			Edge = PAPER,
			Point = point,
			Draw = Marks.all({ Marks.slash(RED, turn, 0.1), Impacts.threads(WINE, 5, 0.014) }),
			Zoom = 1.1,
		},
		{
			Paper = INK,
			Ink = WINE,
			Edge = INK,
			Eyes = PAPER,
			Point = point,
			Seconds = 0.12,
			Draw = Marks.all({
				Impacts.score(BRASS, 1.15, { -0.55, -0.6 }, 2),
				Marks.slash(PAPER, turn, 0.035),
			}),
		},
	}
end

return Impacts

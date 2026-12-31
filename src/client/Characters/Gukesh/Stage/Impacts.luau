--!strict
--[[
	His impact frames: ivory, night blue and one marigold. Where others have speed lines he has squares inside squares, closer and closer to
	the point, and one woven line right through it. The first picture of his finisher is nearly empty: that is the loud one.
]]

local Canvas = require("../../../Scenes/Canvas")
local ClientTypes = require("../../../ClientTypes")
local Look = require("../Look")
local Marks = require("../../../Scenes/Marks")
local Shapes = require("../../../Scenes/Shapes")

type Picture = ClientTypes.Picture
type Drawing = ClientTypes.Drawing
type Spot = ClientTypes.Spot

local PAPER, INK, GOLD, STONE = Look.Paper, Color3.fromRGB(16, 20, 46), Look.Gold, Look.Stone
local BLUE = Color3.fromRGB(48, 74, 168)
local BEHIND, FRONT = Canvas.BEHIND, Canvas.FRONT
local LONG = 5 -- across any screen

local Impacts = {}

-- Squares inside squares round the point. inner: half the side of the smallest; grows: the next one is so much larger.
function Impacts.nested(
	color: Color3,
	inner: number,
	grows: number,
	wide: number,
	turn: number,
	layer: number?
): Drawing
	return function(canvas, x, y)
		local half, thick, tilt = inner, wide, turn
		while half < 2.6 do
			local a = math.rad(tilt)
			local c, s = math.cos(a), math.sin(a)
			for side = -1, 1, 2 do
				canvas:Block(
					layer or BEHIND - 3,
					x - s * half * side,
					y + c * half * side,
					half * 2 + thick,
					thick,
					tilt,
					color
				)
				canvas:Block(
					layer or BEHIND - 3,
					x + c * half * side,
					y + s * half * side,
					half * 2 + thick,
					thick,
					tilt + 90,
					color
				)
			end
			half *= grows
			thick *= grows
			tilt += 3
		end
	end
end

-- The border of his jacket, as wide as the picture.
function Impacts.woven(turn: number, wide: number, layer: number, ground: Color3, stitch: Color3): Drawing
	return function(canvas, x, y)
		canvas:Block(layer, x, y, LONG, wide, turn, ground)
		local a = math.rad(turn)
		for i = -9, 9 do
			local off = i * wide * 1.5
			canvas:Block(
				layer + 1,
				x + math.cos(a) * off,
				y + math.sin(a) * off,
				wide * 0.52,
				wide * 0.52,
				turn + 45,
				stitch
			)
		end
	end
end

-- An open hand that counts.
function Impacts.blow(point: Spot, turn: number): { Picture }
	return {
		{
			Paper = PAPER,
			Ink = INK,
			Edge = PAPER,
			EdgeWidth = 0.15,
			Point = point,
			Draw = Marks.all({
				Impacts.nested(BLUE, 0.42, 1.55, 0.05, turn),
				Marks.burst({ INK, GOLD, PAPER }, 0.5, { Count = 8 }),
			}),
		},
		{
			Paper = INK,
			Ink = GOLD,
			Edge = INK,
			EdgeWidth = 0.18,
			Eyes = INK,
			Point = point,
			Zoom = 1.12,
			Roll = 5,
			Draw = Marks.all({ Impacts.nested(PAPER, 0.3, 1.7, 0.03, turn + 8), Marks.slash(PAPER, turn, 0.08) }),
		},
		{
			Paper = GOLD,
			Ink = INK,
			Edge = PAPER,
			EdgeWidth = 0.09,
			Point = point,
			Zoom = 0.96,
			Roll = -3,
			Seconds = 0.09,
			Draw = Marks.all({
				Impacts.woven(turn, 0.34, BEHIND - 4, STONE, INK),
				Marks.slash(PAPER, turn, 0.12, FRONT),
			}),
		},
	}
end

-- The seventh. The number is the picture.
function Impacts.seventh(point: Spot): { Picture }
	return {
		{
			Paper = INK,
			Ink = PAPER,
			Edge = INK,
			Eyes = INK,
			Point = point,
			Zoom = 1.08,
			Draw = Marks.all({
				Shapes.draw(Shapes.digits("7"), 1.7, GOLD, { At = { -0.9, -0.85 }, Layer = 2, Turn = -4 }),
				Impacts.nested(BLUE, 0.6, 1.5, 0.04, 6),
			}),
		},
		Impacts.blow(point, 6)[3],
	}
end

-- One quiet move: a sheet with almost nothing on it, and then all of it.
function Impacts.quiet(point: Spot): { Picture }
	return {
		{
			Paper = PAPER,
			Ink = INK,
			Point = point,
			Zoom = 0.8,
			Seconds = 0.14,
			Draw = Impacts.nested(GOLD, 0.5, 40, 0.035, 0),
		},
		{
			Paper = INK,
			Ink = PAPER,
			Edge = INK,
			Eyes = INK,
			Point = point,
			Zoom = 1.1,
			Roll = 4,
			Draw = Marks.all({ Impacts.nested(GOLD, 0.34, 1.42, 0.07, 4), Impacts.nested(BLUE, 0.4, 1.42, 0.03, 10) }),
		},
		{
			Paper = GOLD,
			Ink = INK,
			Edge = PAPER,
			EdgeWidth = 0.09,
			Point = point,
			Roll = -5,
			Seconds = 0.1,
			Draw = Marks.all({
				Impacts.woven(90, 0.5, BEHIND - 4, STONE, INK),
				Impacts.nested(PAPER, 0.5, 1.8, 0.09, -6),
			}),
		},
	}
end

return Impacts

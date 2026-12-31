--!strict
--[[
	Their impact frames: half pink, half teal, and ink. Where others have speed lines they have bars, like a level that hits the
	top, and across the sheet lies whatever did it: a card, or a queen.
]]

local Canvas = require("../../../Scenes/Canvas")
local ClientTypes = require("../../../ClientTypes")
local Look = require("../Look")
local Marks = require("../../../Scenes/Marks")

type Picture = ClientTypes.Picture
type Drawing = ClientTypes.Drawing
type Spot = ClientTypes.Spot

local PAPER, INK, PINK, TEAL = Look.Paper, Color3.fromRGB(26, 14, 38), Look.Pink, Look.Teal
local BEHIND, FRONT = Canvas.BEHIND, Canvas.FRONT
local EDGE = 1.9 -- past the side of any sheet

local Impacts = {}

-- The sheet in two halves along a slanting line through the point.
function Impacts.halves(left: Color3, right: Color3, turn: number): Drawing
	return function(canvas, x, y)
		local a = math.rad(turn)
		for side = -1, 1, 2 do
			canvas:Block(
				1,
				x + math.cos(a) * side * EDGE,
				y + math.sin(a) * side * EDGE,
				EDGE * 2,
				EDGE * 4,
				turn,
				if side < 0 then left else right
			)
		end
	end
end

-- Bars from the lower edge up, highest at the point.
function Impacts.bars(color: Color3, high: number, layer: number?): Drawing
	return function(canvas, x, _, random)
		for i = -11, 11 do
			local far = math.abs(i) / 11
			local tall = high * (1 - far * 0.7) * random:NextNumber(0.6, 1.1)
			canvas:Block(layer or (BEHIND - 4), x + i * 0.17, -1.05 + tall / 2, 0.1, tall, 0, color)
		end
	end
end

-- Three points on a band: their queen's crown, whichever way it falls.
function Impacts.crown(color: Color3, wide: number, at: { number }, turn: number, layer: number): Drawing
	return function(canvas)
		local a = math.rad(turn)
		local function on(x: number, y: number): (number, number)
			return at[1] + x * math.cos(a) - y * math.sin(a), at[2] + x * math.sin(a) + y * math.cos(a)
		end
		local bx, by = on(0, 0)
		canvas:Block(layer, bx, by, wide, wide * 0.22, turn, color)
		for i = -1, 1 do
			local px, py = on(i * wide * 0.36, wide * (if i == 0 then 0.42 else 0.34))
			canvas:Block(layer, px, py, wide * 0.17, wide * (if i == 0 then 0.72 else 0.56), turn - i * 13, color)
			local dx, dy = on(i * wide * 0.45, wide * (if i == 0 then 0.84 else 0.68))
			canvas:Block(layer, dx, dy, wide * 0.2, wide * 0.2, turn + 45, color)
		end
	end
end

-- One of the two lands it. color: hers; turn: degrees of the blow on the sheet.
function Impacts.blow(point: Spot, color: Color3, turn: number): { Picture }
	return {
		{
			Paper = PAPER,
			Ink = INK,
			Edge = PAPER,
			EdgeWidth = 0.14,
			Point = point,
			Draw = Marks.all({ Impacts.bars(color, 1.7), Marks.burst({ INK, color, PAPER }, 0.55, { Count = 12 }) }),
		},
		{
			Paper = INK,
			Ink = PAPER,
			Edge = INK,
			EdgeWidth = 0.16,
			Eyes = INK,
			Point = point,
			Zoom = 1.12,
			Roll = 6,
			Draw = Marks.all({ Impacts.bars(color, 1.2), Marks.slash(color, turn, 0.15) }),
		},
		{
			Paper = color,
			Ink = INK,
			Edge = PAPER,
			EdgeWidth = 0.09,
			Point = point,
			Zoom = 0.96,
			Roll = -4,
			Seconds = 0.08,
			Draw = Marks.all({
				Marks.streaks(INK, turn, { Count = 24, Wide = 0.06, Free = 0.26 }),
				Marks.slash(PAPER, turn, 0.1, FRONT),
			}),
		},
	}
end

-- Both at once: the sheet belongs half to each.
function Impacts.both(point: Spot, turn: number): { Picture }
	return {
		{
			Paper = PAPER,
			Ink = INK,
			Edge = PAPER,
			EdgeWidth = 0.14,
			Point = point,
			Draw = Marks.all({ Impacts.halves(PINK, TEAL, turn), Marks.burst({ INK, PAPER }, 0.62, { Count = 14 }) }),
		},
		{
			Paper = INK,
			Ink = PAPER,
			Edge = INK,
			EdgeWidth = 0.17,
			Eyes = INK,
			Point = point,
			Zoom = 1.14,
			Roll = 8,
			Draw = Marks.all({
				Impacts.bars(PINK, 1.9),
				Impacts.bars(TEAL, 1.1, BEHIND - 3),
				Marks.slash(PAPER, turn + 90, 0.06),
			}),
		},
		{
			Paper = PAPER,
			Ink = INK,
			Edge = PAPER,
			EdgeWidth = 0.09,
			Point = point,
			Zoom = 0.95,
			Roll = -5,
			Seconds = 0.09,
			Draw = Marks.all({
				Impacts.halves(TEAL, PINK, turn),
				Marks.streaks(PAPER, turn + 90, { Count = 26, Wide = 0.06, Free = 0.26 }),
			}),
		},
	}
end

-- She comes back down, crown first.
function Impacts.queenDown(point: Spot): { Picture }
	return {
		{
			Paper = PINK,
			Ink = INK,
			Edge = PAPER,
			EdgeWidth = 0.12,
			Point = point,
			Draw = Marks.all({
				Marks.lines(PAPER, { Inner = 0.8, Wide = 0.08, Count = 34 }),
				Impacts.crown(PAPER, 1.5, { 0, 0.62 }, 180, 4),
			}),
		},
		{
			Paper = INK,
			Ink = PINK,
			Edge = INK,
			Eyes = PAPER,
			Point = point,
			Roll = 5,
			Zoom = 1.1,
			Draw = Marks.all({
				Impacts.crown(PAPER, 2, { 0, 0.42 }, 176, 3),
				Marks.cracks(TEAL, { Count = 9, Wide = 0.07 }),
			}),
		},
		{
			Paper = PAPER,
			Ink = INK,
			Edge = PAPER,
			EdgeWidth = 0.1,
			Point = point,
			Zoom = 0.94,
			Seconds = 0.1,
			Draw = Marks.all({
				Impacts.crown(PINK, 2.4, { 0, 0.2 }, 172, 3),
				Marks.burst({ TEAL, PAPER }, 0.7, { Count = 12 }),
			}),
		},
	}
end

return Impacts

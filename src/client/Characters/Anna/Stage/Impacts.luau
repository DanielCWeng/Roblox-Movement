--!strict
--[[
	Her impact frames: milk, ink and spots. Where others have speed lines she has the pattern of a cow, and what one sees behind the
	blow is a face that is as big as the sheet and not even angry.
]]

local Canvas = require("../../../Scenes/Canvas")
local ClientTypes = require("../../../ClientTypes")
local Look = require("../Look")
local Marks = require("../../../Scenes/Marks")

type Picture = ClientTypes.Picture
type Drawing = ClientTypes.Drawing
type Spot = ClientTypes.Spot

local PAPER, INK, SKY, PINK = Look.Milk, Color3.fromRGB(36, 30, 44), Look.Sky, Look.Pink
local BEHIND = Canvas.BEHIND

local Impacts = {}

-- Spots all over the sheet, none on the point.
function Impacts.spots(color: Color3, count: number, layer: number?): Drawing
	return function(canvas, x, y, random)
		for i = 1, count do
			local a = i * 2.39996
			local away = 0.62 + 1.5 * math.sqrt(i / count)
			local size = random:NextNumber(0.22, 0.46) * (0.7 + away * 0.4)
			local px, py = x + math.cos(a) * away * 1.25, y + math.sin(a) * away * 0.8
			local on = layer or (BEHIND - 4)
			canvas:Disc(on, px, py, size * 0.5, color)
			canvas:Disc(on, px + size * 0.42, py + size * random:NextNumber(-0.25, 0.25), size * 0.38, color)
			canvas:Block(on, px + size * 0.2, py, size * 0.7, size * 0.6, random:NextNumber(-30, 30), color)
		end
	end
end

-- A cow's face from the front, wide studs of the sheet across.
function Impacts.face(coat: Color3, blaze: Color3, wide: number, at: { number }, layer: number): Drawing
	return function(canvas)
		local x, y, w = at[1], at[2], wide
		for side = -1, 1, 2 do
			canvas:Block(layer, x + side * w * 0.72, y + w * 0.2, w * 0.56, w * 0.24, side * -18, coat) -- ears
			canvas:Spike(layer, x + side * w * 0.34, y + w * 0.42, 90 - side * 24, w * 0.42, w * 0.18, blaze) -- horns
		end
		canvas:Block(layer + 1, x, y, w, w * 0.96, 0, coat)
		canvas:Block(layer + 2, x, y + w * 0.04, w * 0.3, w * 0.9, 0, blaze)
		canvas:Block(layer + 2, x, y - w * 0.42, w * 0.98, w * 0.46, 0, PINK)
		for side = -1, 1, 2 do
			canvas:Disc(layer + 3, x + side * w * 0.24, y - w * 0.4, w * 0.07, coat) -- nostrils
			canvas:Disc(layer + 3, x + side * w * 0.32, y + w * 0.12, w * 0.12, blaze)
			canvas:Disc(layer + 4, x + side * w * 0.32, y + w * 0.09, w * 0.07, coat)
			canvas:Block(layer + 5, x + side * w * 0.32, y + w * 0.2, w * 0.28, w * 0.12, side * 6, coat) -- half closed
		end
	end
end

-- She hits somebody. turn: degrees of the blow on the sheet.
function Impacts.butt(point: Spot, turn: number): { Picture }
	return {
		{
			Paper = PAPER,
			Ink = INK,
			Edge = PAPER,
			EdgeWidth = 0.14,
			Point = point,
			Draw = Marks.all({ Impacts.spots(INK, 13), Marks.burst({ INK, SKY, PAPER }, 0.6, { Count = 12 }) }),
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
			Draw = Marks.all({ Impacts.spots(PAPER, 13), Marks.slash(SKY, turn, 0.14) }),
		},
		{
			Paper = SKY,
			Ink = INK,
			Edge = PAPER,
			EdgeWidth = 0.09,
			Point = point,
			Zoom = 0.96,
			Roll = -4,
			Seconds = 0.08,
			Draw = Marks.streaks(PAPER, turn, { Count = 26, Wide = 0.06, Free = 0.26 }),
		},
	}
end

-- Six hundred kilos sit down.
function Impacts.sits(point: Spot): { Picture }
	return {
		{
			Paper = PAPER,
			Ink = INK,
			Edge = PAPER,
			EdgeWidth = 0.13,
			Point = point,
			Draw = Marks.all({ Impacts.spots(INK, 16), Marks.lines(INK, { Inner = 0.9, Wide = 0.06, Count = 30 }) }),
		},
		{
			Paper = INK,
			Ink = PAPER,
			Edge = INK,
			Eyes = INK,
			Point = point,
			Roll = 4,
			Zoom = 1.1,
			Draw = Marks.all({
				Impacts.face(Color3.fromRGB(74, 66, 84), PAPER, 1.15, { 0, 0.3 }, BEHIND - 8),
				Marks.cracks(SKY, { Count = 9, Wide = 0.06 }),
			}),
		},
		{
			Paper = PINK,
			Ink = INK,
			Edge = PAPER,
			EdgeWidth = 0.1,
			Point = point,
			Zoom = 0.94,
			Seconds = 0.1,
			Draw = Marks.all({ Impacts.spots(PAPER, 12), Marks.burst({ INK, PAPER }, 0.7, { Count = 12 }) }),
		},
	}
end

return Impacts

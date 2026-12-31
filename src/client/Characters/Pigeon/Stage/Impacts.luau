--!strict
--[[
	Its impact frames: paper, feather blue and one orange. Behind the blow there is no explosion but an eye: round, and it doesn't
	know what it has done.
]]

local Canvas = require("../../../Scenes/Canvas")
local ClientTypes = require("../../../ClientTypes")
local Look = require("../Look")
local Marks = require("../../../Scenes/Marks")
local Shapes = require("../../../Scenes/Shapes")

type Picture = ClientTypes.Picture
type Drawing = ClientTypes.Drawing
type Spot = ClientTypes.Spot

local PAPER, INK, ORANGE, BLUE = Look.Paper, Color3.fromRGB(26, 28, 44), Look.Orange, Color3.fromRGB(112, 128, 160)
local BEHIND = Canvas.BEHIND

local Impacts = {}

-- An eye as big as the picture. look: where the black of it is, seen from the middle, in shares of the eye.
function Impacts.eye(big: number, at: { number }?, look: { number }?): Drawing
	return function(canvas, x, y)
		local px, py = if at then at[1] else x, if at then at[2] else y
		local lx, ly = if look then look[1] * big else 0, if look then look[2] * big else 0
		canvas:Disc(BEHIND - 3, px, py, big, INK)
		canvas:Disc(BEHIND - 2, px, py, big * 0.92, ORANGE)
		canvas:Disc(BEHIND - 1, px + lx, py + ly, big * 0.42, INK)
		canvas:Disc(BEHIND, px + lx + big * 0.14, py + ly + big * 0.16, big * 0.1, PAPER)
	end
end

-- Quills round the point: thick at the end, with a gap between any two.
local function quills(color: Color3, count: number, inner: number): Drawing
	return function(canvas, x, y, random)
		for i = 1, count do
			local turn = i / count * 360 + random:NextNumber(-4, 4)
			local a = math.rad(turn)
			local far = inner + random:NextNumber(0.5, 1.1)
			canvas:Block(
				BEHIND - 4,
				x + math.cos(a) * far,
				y + math.sin(a) * far,
				far * 1.1,
				random:NextNumber(0.07, 0.15),
				turn,
				color
			)
		end
	end
end

-- A blow, three pictures. turn: the way it goes on the sheet, in degrees.
function Impacts.blow(point: Spot, turn: number): { Picture }
	return {
		{
			Paper = PAPER,
			Ink = INK,
			Edge = PAPER,
			EdgeWidth = 0.15,
			Point = point,
			Draw = Marks.all({ quills(BLUE, 22, 0.5), Marks.burst({ INK, ORANGE, PAPER }, 0.55, { Count = 11 }) }),
		},
		{
			Paper = INK,
			Ink = PAPER,
			Edge = INK,
			EdgeWidth = 0.18,
			Eyes = ORANGE,
			Point = point,
			Zoom = 1.12,
			Roll = 6,
			Draw = Marks.all({ quills(BLUE, 16, 0.7), Impacts.eye(0.62) }),
		},
		{
			Paper = ORANGE,
			Ink = INK,
			Edge = PAPER,
			EdgeWidth = 0.09,
			Point = point,
			Zoom = 0.96,
			Roll = -4,
			Seconds = 0.09,
			Draw = Marks.all({
				Marks.streaks(PAPER, turn, { Count = 26, Wide = 0.06, Free = 0.24 }),
				Marks.slash(INK, turn, 0.05),
			}),
		},
	}
end

-- Mate, and nobody is more surprised than the one who did it.
function Impacts.mate(point: Spot): { Picture }
	return {
		{
			Paper = INK,
			Ink = PAPER,
			Edge = INK,
			Eyes = INK,
			Point = point,
			Zoom = 1.06,
			Draw = Marks.all({
				Marks.lines(BLUE, { Inner = 1.1, Wide = 0.08, Count = 34 }),
				Impacts.eye(0.8, { -0.5, 0.2 }, { 0.3, -0.2 }),
			}),
		},
		{
			Paper = PAPER,
			Ink = INK,
			Edge = PAPER,
			EdgeWidth = 0.14,
			Point = point,
			Roll = 7,
			Zoom = 1.12,
			Draw = Marks.all({
				Shapes.draw(Shapes.digits("1-0"), 1.2, ORANGE, { At = { -1.1, -0.5 }, Layer = 2 }),
				Marks.slash(INK, -14, 0.05),
			}),
		},
		{
			Paper = ORANGE,
			Ink = INK,
			Edge = PAPER,
			EdgeWidth = 0.09,
			Point = point,
			Seconds = 0.09,
			Draw = quills(PAPER, 26, 0.6),
		},
	}
end

return Impacts

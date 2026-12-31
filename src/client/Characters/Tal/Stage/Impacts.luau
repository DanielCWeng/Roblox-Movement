--!strict
--[[
	His impact frames: near-black fir, ivory and one ember. What the others have as lines he has as the lining of a cape: squares in a fan
	that opens from the point. In the dark before a blow there is nothing but eyes.
]]

local Canvas = require("../../../Scenes/Canvas")
local ClientTypes = require("../../../ClientTypes")
local Look = require("../Look")
local Marks = require("../../../Scenes/Marks")
local Shapes = require("../../../Scenes/Shapes")

type Picture = ClientTypes.Picture
type Drawing = ClientTypes.Drawing
type Spot = ClientTypes.Spot

local PAPER, INK, EMBER, FIR = Look.Paper, Look.Ink, Look.Ember, Look.Fir
local BEHIND, FRONT = Canvas.BEHIND, Canvas.FRONT

local Impacts = {}

-- The lining: squares in rays from the point, larger the farther out. from, to: degrees the fan covers.
function Impacts.lining(color: Color3, from: number, to: number, rays: number, start: number, layer: number?): Drawing
	return function(canvas, x, y)
		local step = (to - from) / rays
		for ray = 0, rays - 1 do
			local turn = math.rad(from + (ray + 0.5) * step)
			local out, ring = start, 0
			while out < 2.7 do
				local size = out * math.rad(step) * 0.98
				if (ray + ring) % 2 == 0 then
					canvas:Block(
						layer or BEHIND - 3,
						x + math.cos(turn) * out,
						y + math.sin(turn) * out,
						size,
						size,
						math.deg(turn),
						color
					)
				end
				out += size
				ring += 1
			end
		end
	end
end

-- Black, and two eyes in it.
function Impacts.dark(size: number): Drawing
	return function(canvas, x, y)
		canvas:Block(FRONT + 6, 0, 0, 6, 4, 0, INK)
		for side = -1, 1, 2 do
			canvas:Block(FRONT + 8, x + side * size * 1.2, y, size * 1.5, size * 0.62, side * 9, EMBER)
		end
	end
end

function Impacts.blow(point: Spot, turn: number): { Picture }
	return {
		{
			Paper = INK,
			Ink = PAPER,
			Edge = INK,
			EdgeWidth = 0.16,
			Eyes = INK,
			Point = point,
			Draw = Marks.all({
				Impacts.lining(FIR, turn - 180, turn + 180, 18, 0.34),
				Marks.burst({ EMBER, PAPER }, 0.46, { Count = 9 }),
			}),
		},
		{
			Paper = PAPER,
			Ink = INK,
			Edge = PAPER,
			EdgeWidth = 0.16,
			Point = point,
			Zoom = 1.12,
			Roll = -5,
			Draw = Marks.all({
				Impacts.lining(INK, turn - 70, turn + 70, 9, 0.4),
				Marks.slash(EMBER, turn, 0.1),
			}),
		},
		{
			Paper = EMBER,
			Ink = INK,
			Edge = PAPER,
			EdgeWidth = 0.09,
			Point = point,
			Zoom = 0.96,
			Roll = 4,
			Seconds = 0.09,
			Draw = Marks.all({
				Impacts.lining(PAPER, turn - 180, turn + 180, 14, 0.7),
				Marks.slash(INK, turn + 90, 0.07),
			}),
		},
	}
end

-- Everything he gave away comes back at once.
function Impacts.taken(point: Spot): { Picture }
	return {
		{
			Paper = INK,
			Ink = INK,
			Edge = EMBER,
			EdgeWidth = 0.1,
			Eyes = EMBER,
			Point = point,
			Zoom = 0.9,
			Seconds = 0.14,
			Draw = Marks.all({
				Shapes.draw(
					Shapes.Knight,
					1.5,
					FIR,
					{ At = { -1.25, -0.8 }, Layer = 2, Edge = EMBER, EdgeWide = 0.03 }
				),
				Shapes.draw(Shapes.King, 1.7, FIR, { At = { 1.25, -0.8 }, Layer = 2, Edge = EMBER, EdgeWide = 0.03 }),
				Shapes.draw(Shapes.Pawn, 1.1, FIR, { At = { 0.1, -0.2 }, Layer = 2, Edge = EMBER, EdgeWide = 0.03 }),
			}),
		},
		Impacts.blow(point, 90)[2],
		Impacts.blow(point, 90)[3],
	}
end

return Impacts

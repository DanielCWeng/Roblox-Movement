--!strict
--[[
	His impact frames: a show. Marquee gold, raspberry, stage violet; cones of light instead of focus lines, a sunburst like
	an old poster behind whoever is the attraction, bulbs round the edge of the picture.
]]

local Canvas = require("../../../Scenes/Canvas")
local ClientTypes = require("../../../ClientTypes")
local Glitter = require("../Glitter")
local Marks = require("../../../Scenes/Marks")

type Picture = ClientTypes.Picture
type Drawing = ClientTypes.Drawing

local GOLD, ROSE, IVORY = Glitter.Gold, Glitter.Raspberry, Glitter.Ivory
local INK, VIOLET, PALE = Color3.fromRGB(26, 14, 52), Color3.fromRGB(78, 44, 156), Color3.fromRGB(255, 226, 140)
local BEHIND, FRONT = Canvas.BEHIND, Canvas.FRONT

local Impacts = {}

-- An old poster: broad rays from the spot to the edge, in turns with the paper.
function Impacts.rays(color: Color3, count: number, turn: number?): Drawing
	return function(canvas, x, y)
		for i = 1, count do
			local angle = i / count * 360 + (turn or 0)
			local a = math.rad(angle)
			-- A spike is thin at its point: it starts outside the picture and its point lies in the spot.
			local far = 3.6
			canvas:Spike(
				2,
				x + math.cos(a) * far,
				y + math.sin(a) * far,
				angle + 180,
				far,
				2 * far * math.tan(math.pi / count / 2),
				color
			)
		end
	end
end

-- Light bulbs round the edge of the picture, every second one brighter.
function Impacts.bulbs(lit: Color3, dim: Color3): Drawing
	return function(canvas)
		local across, down = 11, 6
		for i = 0, across do
			local x = -1.58 + 3.16 * i / across
			for side = -1, 1, 2 do
				canvas:Disc(FRONT, x, side * 0.88, 0.055, if (i + side) % 2 == 0 then lit else dim)
			end
		end
		for i = 1, down - 1 do
			local y = -0.88 + 1.76 * i / down
			for side = -1, 1, 2 do
				canvas:Disc(FRONT, side * 1.58, y, 0.055, if (i + side) % 2 == 0 then dim else lit)
			end
		end
	end
end

-- A spotlight from above: from `from` on the upper edge down on the spot, and the pool it makes.
function Impacts.cone(color: Color3, from: number, wide: number, layer: number?): Drawing
	return function(canvas, x, y)
		local top = 1.5
		local foot = y - wide * 0.25
		local dx, dy = from - x, top - foot
		canvas:Spike(layer or 3, x, foot, math.deg(math.atan2(dy, dx)), math.sqrt(dx * dx + dy * dy), wide, color)
		canvas:Disc(layer or 3, x, foot, wide / 2, color)
	end
end

-- Five points, like the one on the floor of his stage.
function Impacts.star(color: Color3, radius: number, turn: number?, layer: number?): Drawing
	return function(canvas, x, y)
		local on = layer or BEHIND - 2
		canvas:Disc(on, x, y, radius * 0.4, color)
		for i = 0, 4 do
			canvas:Spike(on, x, y, 90 + i * 72 + (turn or 0), radius, radius * 0.62, color)
		end
	end
end

-- Rings of a loudspeaker. Not around the spot but from it to one side: way in degrees.
function Impacts.sound(color: Color3, way: number): Drawing
	return function(canvas, x, y)
		for ring = 1, 6 do
			for i = -4, 4 do
				local a = math.rad(way + i * 7)
				local r = ring * 0.34
				canvas:Block(
					BEHIND - 2,
					x + math.cos(a) * r,
					y + math.sin(a) * r,
					0.045 + ring * 0.012,
					r * 0.145,
					way + i * 7,
					color
				)
			end
		end
	end
end

-- Boop. Nearly nothing in the picture: that is what makes it funny, and then frightening.
function Impacts.boop(of: number): { Picture }
	return {
		{
			Paper = IVORY,
			Ink = INK,
			Edge = IVORY,
			Eyes = IVORY,
			Point = { Of = of, Part = "RightHand" },
			Zoom = 1.15,
			Seconds = 0.1,
			Draw = Impacts.star(GOLD, 0.24, 12, FRONT),
		},
	}
end

-- The new place is there at once, like a slide that has been pushed in.
function Impacts.show(): { Picture }
	local middle = { Of = 1, Part = "UpperTorso" }
	return {
		{
			Paper = GOLD,
			Ink = INK,
			Edge = IVORY,
			EdgeWidth = 0.08,
			Eyes = GOLD,
			Point = middle,
			Draw = Marks.all({ Impacts.rays(PALE, 14), Impacts.bulbs(IVORY, ROSE) }),
			Seconds = 0.09,
		},
		{
			Paper = INK,
			Ink = GOLD,
			Edge = INK,
			Eyes = INK,
			Point = middle,
			Zoom = 1.25,
			Roll = -6,
			Draw = Marks.all({ Impacts.rays(VIOLET, 14, 12), Impacts.bulbs(GOLD, ROSE) }),
			Seconds = 0.09,
		},
	}
end

-- Bolted down, in two lights.
function Impacts.caught(of: number): { Picture }
	return {
		{
			Paper = INK,
			Ink = INK,
			Edge = GOLD,
			EdgeWidth = 0.08,
			Eyes = IVORY,
			Point = { Of = of, Part = "LowerTorso" },
			Draw = Marks.all({
				Impacts.cone(VIOLET, -1.5, 1.5, 2),
				Impacts.cone(ROSE, 1.3, 1.3, 3),
				Impacts.cone(PALE, 0.1, 0.95, 4),
			}),
			Seconds = 0.09,
		},
		{
			Paper = GOLD,
			Ink = INK,
			Edge = GOLD,
			Point = { Of = of, Part = "LowerTorso" },
			Zoom = 1.15,
			Roll = 5,
			Draw = Marks.lines(INK, { Inner = 0.95, Wide = 0.1, Count = 34 }),
			Seconds = 0.08,
		},
	}
end

-- Loudspeakers, a microphone on the floor, a finger: whatever it was, it was loud. of: whom it hits; way: where it goes.
function Impacts.loud(of: number, way: number): { Picture }
	local chest = { Of = of, Part = "UpperTorso" }
	return {
		{
			Paper = IVORY,
			Ink = INK,
			Edge = GOLD,
			EdgeWidth = 0.14,
			Point = chest,
			Draw = Marks.all({
				Marks.lines(INK, { Inner = 0.8, Wide = 0.08, Count = 40 }),
				Marks.burst({ INK, GOLD, IVORY }, 0.75, { Count = 13 }),
			}),
		},
		{
			Paper = INK,
			Ink = GOLD,
			Edge = INK,
			EdgeWidth = 0.18,
			Eyes = INK,
			Point = chest,
			Roll = -7,
			Draw = Marks.all({ Impacts.sound(ROSE, way), Impacts.sound(VIOLET, way + 180) }),
		},
		{
			Paper = ROSE,
			Ink = INK,
			Edge = GOLD,
			EdgeWidth = 0.1,
			Point = chest,
			Zoom = 1.12,
			Roll = 6,
			Draw = Marks.all({
				Impacts.rays(VIOLET, 11),
				Impacts.star(IVORY, 0.95, 14),
				Impacts.bulbs(GOLD, IVORY),
			}),
			Seconds = 0.09,
		},
	}
end

-- In the dark somebody grins.
function Impacts.grin(): { Picture }
	return {
		{
			Paper = INK,
			Ink = INK,
			Edge = ROSE,
			EdgeWidth = 0.035,
			Eyes = GOLD,
			Close = { Of = 1, Part = "Head", Studs = 3.6, Fov = 40, Side = 14, Up = -0.9, Roll = 8, Around = 2 },
			Point = { Of = 1, Part = "Head" },
			Draw = Impacts.cone(VIOLET, 0.5, 1.9, 2),
			Seconds = 0.13,
		},
	}
end

local function crown(color: Color3, tall: number): Drawing
	return function(canvas, x, y)
		for i = -2, 2 do
			local high = tall * (if i % 2 == 0 then 1 else 0.72)
			local px = x + i * tall * 0.42
			canvas:Spike(4, px, y, 90 + i * -7, high, tall * 0.5, color)
			canvas:Disc(4, px + math.sin(math.rad(i * 7)) * high, y + high, tall * 0.075, color)
		end
		canvas:Block(4, x, y - tall * 0.02, tall * 2.1, tall * 0.2, 0, color)
	end
end

-- The stars are a crown, and it fits.
function Impacts.crowned(): { Picture }
	return {
		{
			Paper = INK,
			Ink = INK,
			Edge = GOLD,
			EdgeWidth = 0.1,
			Point = { Of = 1, Part = "Head" },
			Draw = function(canvas, x, y, random, u)
				Impacts.rays(VIOLET, 12)(canvas, x, y + 0.45, random, u)
				crown(GOLD, 0.62)(canvas, x, y + 0.24, random, u)
			end,
			Seconds = 0.1,
		},
		{
			Paper = GOLD,
			Ink = INK,
			Edge = IVORY,
			EdgeWidth = 0.08,
			Point = { Of = 1, Part = "Head" },
			Zoom = 1.3,
			Roll = -5,
			Draw = function(canvas, x, y, random, u)
				Impacts.rays(PALE, 12, 15)(canvas, x, y + 0.45, random, u)
				crown(ROSE, 0.7)(canvas, x, y + 0.27, random, u)
				Impacts.bulbs(IVORY, ROSE)(canvas, x, y, random, u)
			end,
			Seconds = 0.1,
		},
	}
end

-- A round is decided: one star, in the colour of the lamp.
function Impacts.decided(won: boolean): { Picture }
	local paper = if won then GOLD else VIOLET
	return {
		{
			Paper = paper,
			Ink = INK,
			Edge = IVORY,
			EdgeWidth = 0.1,
			Eyes = paper,
			Point = { Of = 1, Part = "Head" },
			Draw = Marks.all({
				Impacts.rays(if won then PALE else INK, 13),
				Impacts.bulbs(if won then IVORY else INK, ROSE),
			}),
			Roll = if won then -4 else 4,
			Seconds = 0.12,
		},
	}
end

-- Somebody takes a picture, and another one. of: who is in it.
function Impacts.photographs(of: number, part: string): { Picture }
	local at = { Of = of, Part = part }
	return {
		{
			Paper = IVORY,
			Ink = INK,
			Edge = IVORY,
			Eyes = IVORY,
			Point = at,
			Draw = Marks.all({
				Impacts.star(GOLD, 0.8, 8),
				Marks.lines(ROSE, { Inner = 1, Wide = 0.07, Count = 32 }),
			}),
		},
		{
			Paper = INK,
			Ink = IVORY,
			Edge = INK,
			EdgeWidth = 0.16,
			Eyes = INK,
			Point = at,
			Zoom = 1.2,
			Roll = 6,
			Draw = Marks.all({ Impacts.rays(VIOLET, 10, 9), Impacts.star(ROSE, 1.05, -10) }),
			Seconds = 0.09,
		},
	}
end

return Impacts

--!strict
--[[
	His impact frames: cut paper and old film. Black, white and one grey, straight edges only: a door of light, one line
	through the whole picture, the perforated edge of a film. No bursts, nothing that glows, no colour, ever.
]]

local Canvas = require("../../../Scenes/Canvas")
local ClientTypes = require("../../../ClientTypes")
local Marks = require("../../../Scenes/Marks")

type Picture = ClientTypes.Picture
type Drawing = ClientTypes.Drawing
type Spot = ClientTypes.Spot

local WHITE, INK, GREY = Color3.fromRGB(236, 240, 244), Color3.fromRGB(12, 14, 19), Color3.fromRGB(118, 126, 135)
local BEHIND, FRONT = Canvas.BEHIND, Canvas.FRONT

local Impacts = {}

-- A door that stands open behind the spot, and the light it throws on the floor.
local function door(light: Color3, shade: Color3, tall: number, off: number?): Drawing
	return function(canvas, x, y)
		local middle, wide = x + (off or 0), tall * 0.52
		canvas:Block(BEHIND - 4, middle, y - 0.1, wide, tall, 0, light)
		for i = 1, 4 do
			-- Wider and paler towards the bottom edge of the picture.
			canvas:Block(
				BEHIND - 5,
				middle - 0.1 * i,
				y - 0.1 - tall / 2 - 0.12 * i,
				wide + 0.34 * i,
				0.14,
				0,
				light:Lerp(shade, 0.2 * i)
			)
		end
		canvas:Block(BEHIND - 3, middle + wide / 2 + 0.09, y - 0.06, 0.13, tall * 1.06, 0, light:Lerp(shade, 0.72))
	end
end

-- The edge of a film above and below, with its holes: squares again.
local function film(strip: Color3, hole: Color3, slip: number): Drawing
	return function(canvas)
		for side = -1, 1, 2 do
			canvas:Block(FRONT + 3, 0, side * 0.93, 5, 0.24, 0, strip)
			for i = -9, 9 do
				canvas:Block(FRONT + 4, i * 0.24 + slip, side * 0.93, 0.11, 0.11, 0, hole)
			end
		end
	end
end

-- Broad straight beams that all come from the spot, as light does through a shutter.
local function beams(color: Color3, count: number, wide: number, first: number): Drawing
	return function(canvas, x, y)
		for i = 0, count - 1 do
			local turn = first + i / count * 360
			local a = math.rad(turn)
			-- Pointed at the spot, wide at the edge.
			canvas:Spike(BEHIND - 5, x + math.cos(a) * 3, y + math.sin(a) * 3, turn + 180, 3, wide, color)
		end
	end
end

-- The queen as a flat shape, standing on her crown: point of the spear downwards.
local function queen(tall: number, turn: number, color: Color3, under: Color3): Drawing
	return function(canvas, x, y)
		local a = math.rad(turn)
		local up, right = Vector2.new(-math.sin(a), math.cos(a)), Vector2.new(math.cos(a), math.sin(a))
		for pass, tint in { under, color } do
			local fat, on = if pass == 1 then 0.045 else 0, FRONT + pass
			local function slab(from: number, to: number, wide: number, side: number?)
				local at = Vector2.new(x, y) + up * ((from + to) / 2 * tall) + right * ((side or 0) * tall)
				canvas:Block(on, at.X, at.Y, wide * tall + fat, (to - from) * tall + fat, turn, tint)
			end
			slab(0.9, 1, 0.36)
			slab(0.82, 0.91, 0.28)
			slab(0.36, 0.84, 0.14)
			slab(0.3, 0.37, 0.27)
			slab(0.14, 0.32, 0.2)
			for tooth = -1, 1 do
				slab(0.04, 0.16, 0.05, tooth * 0.09)
			end
		end
	end
end

-- Only his eyes, in the slit of a shutter that closes.
function Impacts.eyes(of: number, seconds: number?): Picture
	return {
		Paper = INK,
		Ink = WHITE,
		Edge = INK,
		EdgeWidth = 0.035, -- this close, a wider line of brows and hair would cover the face
		Eyes = INK,
		Close = { Of = of, Part = "Head", Studs = 1.8, Fov = 40, Side = 6, Around = 0.78 },
		Point = { Of = of, Part = "Head" },
		Draw = Marks.slit(INK, 0.3),
		Seconds = seconds or 0.08,
	}
end

function Impacts.hit(by: number, part: string, turn: number?): { Picture }
	local point = { Of = by, Part = part }
	return {
		{
			Paper = WHITE,
			Ink = INK,
			Edge = WHITE,
			Point = point,
			Draw = Marks.all({ beams(GREY, 9, 0.5, 11), Marks.slash(INK, turn or 28, 0.05, BEHIND - 1) }),
		},
		{
			Paper = INK,
			Ink = WHITE,
			Edge = INK,
			EdgeWidth = 0.18,
			Eyes = INK,
			Point = point,
			Zoom = 1.2,
			Roll = -4,
			Draw = Marks.all({ door(GREY, INK, 1.7, 0.2), Marks.slash(WHITE, turn or 28, 0.12) }),
		},
		{
			Paper = GREY,
			Ink = INK,
			Edge = WHITE,
			EdgeWidth = 0.07,
			Point = point,
			Zoom = 1.45,
			Roll = 5,
			Seconds = 0.09,
			Draw = Marks.all({ beams(WHITE, 7, 0.7, 30), film(INK, WHITE, 0.04) }),
		},
	}
end

-- One line, from one edge of the world to the other, and they stand on both sides of it.
function Impacts.line(point: Spot): { Picture }
	return {
		{
			Paper = WHITE,
			Ink = INK,
			Edge = WHITE,
			Point = point,
			Draw = Marks.slash(INK, 2, 0.03, BEHIND - 1),
		},
		{
			Paper = INK,
			Ink = WHITE,
			Edge = INK,
			Eyes = INK,
			Point = point,
			Zoom = 1.3,
			Roll = -6,
			Draw = Marks.all({ door(GREY, INK, 1.9, -0.5), Marks.slash(WHITE, 2, 0.2) }),
		},
		{
			Paper = WHITE,
			Ink = INK,
			Edge = GREY,
			EdgeWidth = 0.1,
			Point = point,
			Zoom = 1.6,
			Roll = 3,
			Seconds = 0.1,
			Draw = Marks.all({ beams(GREY, 11, 0.36, 4), Marks.slash(INK, 2, 0.09), film(INK, WHITE, 0.11) }),
		},
	}
end

function Impacts.queen(at: Spot): { Picture }
	return {
		{
			Paper = INK,
			Ink = GREY,
			Edge = INK,
			Eyes = INK,
			Point = at,
			Draw = Marks.all({
				Marks.streaks(WHITE, -72, { Count = 30, Wide = 0.035, Free = 0.3 }),
				queen(1.7, 14, WHITE, INK),
			}),
		},
		{
			Paper = WHITE,
			Ink = INK,
			Edge = WHITE,
			Point = at,
			Zoom = 1.25,
			Roll = 5,
			Seconds = 0.1,
			Draw = Marks.all({
				beams(GREY, 13, 0.4, 8),
				queen(1.7, 14, INK, WHITE),
				film(INK, WHITE, 0.06),
			}),
		},
	}
end

-- Black, and one thin upright line of light: the gap of a door.
function Impacts.gap(at: Spot): Picture
	return {
		Paper = INK,
		Ink = INK,
		Edge = GREY,
		EdgeWidth = 0.04,
		Eyes = GREY,
		Point = at,
		Seconds = 0.09,
		Draw = function(canvas, x, y)
			canvas:Block(BEHIND - 2, x, y, 0.035, 1.5, 0, WHITE)
			canvas:Spike(BEHIND - 3, x, y - 0.75, -90, 1, 0.5, GREY)
		end,
	}
end

return Impacts

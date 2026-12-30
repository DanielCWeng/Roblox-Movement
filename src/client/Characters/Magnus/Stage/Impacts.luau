--!strict
--[[
	His impact frames: ivory, one dull gold, lacquer black, and nothing that is round or splashes. First there is almost
	nothing: a black picture in which one hairline shows where everybody is. Then all of it at once. Cracks run straight, like
	the veins of a marble slab that has been broken over an edge.
]]

local Canvas = require("../../../Scenes/Canvas")
local ClientTypes = require("../../../ClientTypes")
local Marks = require("../../../Scenes/Marks")

type Picture = ClientTypes.Picture
type Drawing = ClientTypes.Drawing
type Spot = ClientTypes.Spot

local IVORY, GOLD, LACQUER = Color3.fromRGB(238, 230, 212), Color3.fromRGB(196, 160, 78), Color3.fromRGB(16, 17, 22)
local BEHIND, FRONT = Canvas.BEHIND, Canvas.FRONT

local Impacts = {}

-- Straight cracks: every one a long blade out of the spot, with a thinner one that leaves it at an angle.
local function splits(color: Color3, count: number, wide: number, layer: number): Drawing
	return function(canvas, x, y, random)
		for i = 1, count do
			local turn = (i + random:NextNumber(-0.32, 0.32)) / count * 360
			local long = random:NextNumber(0.9, 2.6)
			canvas:Spike(layer, x, y, turn, long, wide * random:NextNumber(0.5, 1.4), color)
			local a, from = math.rad(turn), long * random:NextNumber(0.2, 0.45)
			local side = if i % 2 == 0 then 34 else -34
			canvas:Spike(
				layer,
				x + math.cos(a) * from,
				y + math.sin(a) * from,
				turn + side,
				long * 0.45,
				wide * 0.45,
				color
			)
		end
	end
end

-- The edge of a table, seen from its side: everything under this line is black.
local function edge(color: Color3, line: Color3, drop: number, turn: number): Drawing
	return function(canvas, x, y)
		local a = math.rad(turn)
		canvas:Block(BEHIND - 5, x + math.sin(a) * (drop + 1.5), y - math.cos(a) * (drop + 1.5), 7, 3, turn, color)
		canvas:Block(BEHIND - 4, x + math.sin(a) * drop, y - math.cos(a) * drop, 7, 0.02, turn, line)
	end
end

-- A king as a flat shape, lying over by `turn` degrees around its foot; `tall` in sheet units.
local function king(tall: number, turn: number, color: Color3, under: Color3, layer: number): Drawing
	return function(canvas, x, y)
		local a = math.rad(turn)
		local up, right = Vector2.new(-math.sin(a), math.cos(a)), Vector2.new(math.cos(a), math.sin(a))
		for pass, tint in { under, color } do
			local fat, on = if pass == 1 then 0.05 else 0, layer + pass
			local function slab(from: number, to: number, wide: number, side: number?)
				local at = Vector2.new(x, y) + up * ((from + to) / 2 * tall) + right * ((side or 0) * tall)
				canvas:Block(on, at.X, at.Y, wide * tall + fat, (to - from) * tall + fat, turn, tint)
			end
			slab(0, 0.1, 0.4)
			slab(0.08, 0.16, 0.32)
			slab(0.15, 0.62, 0.17)
			slab(0.58, 0.64, 0.32)
			slab(0.63, 0.8, 0.26)
			slab(0.79, 1, 0.055)
			slab(0.86, 0.92, 0.18)
		end
	end
end

-- Nothing yet: black in black, one hairline around everybody.
local function outline(point: Spot, seconds: number?): Picture
	return {
		Paper = LACQUER,
		Ink = LACQUER,
		Edge = IVORY,
		EdgeWidth = 0.035,
		Eyes = IVORY,
		Point = point,
		Seconds = seconds or 0.08,
	}
end

function Impacts.slam(point: Spot): { Picture }
	return {
		outline(point),
		{
			Paper = IVORY,
			Ink = LACQUER,
			Edge = IVORY,
			Point = point,
			Zoom = 1.15,
			Draw = Marks.all({ edge(LACQUER, GOLD, 0.02, -4), splits(LACQUER, 15, 0.13, BEHIND - 2) }),
		},
		{
			Paper = LACQUER,
			Ink = IVORY,
			Edge = LACQUER,
			EdgeWidth = 0.18,
			Eyes = LACQUER,
			Point = point,
			Zoom = 1.35,
			Roll = 6,
			Draw = Marks.all({
				Marks.squares(GOLD, { Size = 0.26, Out = true, Turn = 0 }),
				splits(IVORY, 11, 0.17, FRONT),
			}),
		},
		{
			Paper = GOLD,
			Ink = LACQUER,
			Edge = IVORY,
			Point = point,
			Zoom = 1.7,
			Roll = -5,
			Draw = Marks.all({ splits(IVORY, 9, 0.3, BEHIND - 2), splits(LACQUER, 13, 0.08, BEHIND) }),
			Seconds = 0.08,
		},
	}
end

-- of the fist itself: how a plain blow of his looks.
function Impacts.blow(by: number, part: string): { Picture }
	local point = { Of = by, Part = part }
	return {
		outline(point, 0.06),
		{
			Paper = IVORY,
			Ink = LACQUER,
			Edge = GOLD,
			EdgeWidth = 0.07,
			Point = point,
			Zoom = 1.25,
			Roll = -6,
			Draw = splits(LACQUER, 17, 0.12, BEHIND - 2),
		},
		{
			Paper = LACQUER,
			Ink = GOLD,
			Edge = LACQUER,
			EdgeWidth = 0.18,
			Eyes = LACQUER,
			Point = point,
			Zoom = 1.5,
			Roll = 4,
			Seconds = 0.09,
			Draw = Marks.all({
				Marks.squares(IVORY, { Size = 0.24, Out = true, Turn = 0 }),
				splits(IVORY, 7, 0.1, BEHIND + 1),
			}),
		},
	}
end

-- He was bored, and it still didn't get through.
function Impacts.answer(by: number, part: string): { Picture }
	local point = { Of = by, Part = part }
	return {
		{
			Paper = LACQUER,
			Ink = LACQUER,
			Edge = IVORY,
			EdgeWidth = 0.05,
			Eyes = IVORY,
			Point = point,
			Draw = Marks.slash(IVORY, 88, 0.05),
			Seconds = 0.08,
		},
		{
			Paper = IVORY,
			Ink = LACQUER,
			Edge = GOLD,
			EdgeWidth = 0.08,
			Point = point,
			Zoom = 1.3,
			Roll = 5,
			Seconds = 0.09,
			Draw = Marks.all({ Marks.squares(GOLD, { Size = 0.3, Turn = 0 }), splits(LACQUER, 12, 0.1, BEHIND - 2) }),
		},
	}
end

-- Both eyes, open for the first time.
function Impacts.eyes(of: number): Picture
	return {
		Paper = LACQUER,
		Ink = IVORY,
		Edge = LACQUER,
		Eyes = LACQUER,
		Close = { Of = of, Part = "Head", Studs = 2.4, Fov = 40, Side = -5, Around = 0.9 },
		Point = { Of = of, Part = "Head" },
		Draw = Marks.all({
			Marks.slit(LACQUER, 0.34),
			function(canvas)
				for side = -1, 1, 2 do
					canvas:Block(FRONT + 8, 0, side * 0.36, 7, 0.018, 0, GOLD)
				end
			end,
		}),
		Seconds = 0.12,
	}
end

-- Everything that stood around him goes down at once, away from him.
function Impacts.court(at: Spot): { Picture }
	local function fallen(color: Color3, under: Color3): Drawing
		return function(canvas, x, y, random, u)
			for side = -1, 1, 2 do
				for i = 1, 3 do
					king(0.95 - 0.12 * i, side * -(28 + 14 * i), color, under, FRONT + i)(
						canvas,
						x + side * (0.42 + 0.42 * i),
						y + 0.05 * i,
						random,
						u
					)
				end
			end
		end
	end
	return {
		{
			Paper = IVORY,
			Ink = LACQUER,
			Edge = IVORY,
			Point = at,
			Draw = Marks.all({ splits(GOLD, 13, 0.16, BEHIND - 2), fallen(LACQUER, IVORY) }),
		},
		{
			Paper = LACQUER,
			Ink = IVORY,
			Edge = LACQUER,
			Eyes = LACQUER,
			Point = at,
			Zoom = 1.25,
			Draw = Marks.all({
				Marks.squares(GOLD, { Size = 0.28, Out = true, Turn = 0 }),
				fallen(IVORY, LACQUER),
				splits(IVORY, 9, 0.07, BEHIND),
			}),
			Seconds = 0.1,
		},
	}
end

-- A king that goes down. at: its foot.
function Impacts.resigns(at: Spot): Picture
	return {
		Paper = GOLD,
		Ink = LACQUER,
		Edge = IVORY,
		Point = at,
		Roll = -3,
		Seconds = 0.12,
		Draw = Marks.all({
			splits(IVORY, 9, 0.22, BEHIND - 4),
			king(1.25, 62, LACQUER, IVORY, FRONT),
		}),
	}
end

-- And one that stands again. The quietest of his pictures: a hairline, and a small gold king.
function Impacts.stands(at: Spot): Picture
	return {
		Paper = LACQUER,
		Ink = LACQUER,
		Edge = IVORY,
		EdgeWidth = 0.03,
		Eyes = IVORY,
		Point = at,
		Seconds = 0.14,
		Draw = king(0.62, 0, GOLD, LACQUER, FRONT),
	}
end

-- All of it is gone: one line where the ground was.
function Impacts.bare(): { Picture }
	return {
		{
			Paper = IVORY,
			Ink = LACQUER,
			Edge = IVORY,
			Point = Vector3.new(0, 0, -8),
			Draw = Marks.lines(LACQUER, { Inner = 0.9, Count = 40, Wide = 0.06 }),
		},
		{
			Paper = LACQUER,
			Ink = IVORY,
			Edge = LACQUER,
			Eyes = LACQUER,
			Point = Vector3.new(0, 0, -8),
			Draw = edge(LACQUER, IVORY, 0, 0),
			Seconds = 0.12,
		},
	}
end

return Impacts

--!strict
--[[
	His impact frames: brass and violet paper, marker spikes like his signature, the double exclamation mark and the arrow of
	an analysis board. `hit` is what a blow of his looks like, `slam` the rook that falls from above, `blunder` the moment
	somebody reads a number, `fork` the clean hit of a counter.
]]

local Canvas = require("../../../Scenes/Canvas")
local ClientTypes = require("../../../ClientTypes")
local Marks = require("../../../Scenes/Marks")

type Picture = ClientTypes.Picture
type Drawing = ClientTypes.Drawing

local BRASS, VIOLET = Color3.fromRGB(235, 176, 58), Color3.fromRGB(98, 62, 190)
local INK, CREAM = Color3.fromRGB(26, 17, 48), Color3.fromRGB(250, 240, 220)

local Impacts = {}

-- "!!" as thick marker strokes, leaning like handwriting.
local function brilliant(x: number, y: number, size: number, color: Color3, under: Color3): Drawing
	return function(canvas)
		for side = -1, 1, 2 do
			local cx = x + side * 0.17 * size
			for pass, tint in { under, color } do
				local fat, layer = (if pass == 1 then 0.05 else 0) * size, Canvas.FRONT + 1 + pass
				canvas:Spike(
					layer,
					cx + 0.1 * size,
					y + 0.42 * size,
					258,
					0.78 * size + fat,
					0.3 * size + fat * 2,
					tint
				)
				canvas:Block(
					layer,
					cx + 0.12 * size,
					y + 0.44 * size,
					0.27 * size + fat * 2,
					0.1 * size + fat * 2,
					-12,
					tint
				)
				canvas:Block(
					layer,
					cx - 0.08 * size,
					y - 0.46 * size,
					0.17 * size + fat * 2,
					0.17 * size + fat * 2,
					-12,
					tint
				)
			end
		end
	end
end

-- "??" the same way: a hook of strokes, a stem and a square dot.
local function blunder(x: number, y: number, size: number, color: Color3, under: Color3): Drawing
	return function(canvas)
		for side = -1, 1, 2 do
			local cx = x + side * 0.36 * size
			for pass, tint in { under, color } do
				local fat, layer = (if pass == 1 then 0.07 else 0) * size, Canvas.FRONT + 1 + pass
				local thick = 0.17 * size + fat
				local px, py = nil :: number?, nil :: number?
				for step = 0, 6 do
					-- From the left end of the hook over the top and back to the middle.
					local a = math.rad(165 - step * 38)
					local out = if step == 6 then 0.12 else 0.23
					local nx, ny = cx + math.cos(a) * out * size, y + 0.24 * size + math.sin(a) * out * size
					if px and py then
						local long = math.sqrt((nx - px) ^ 2 + (ny - py) ^ 2)
						local turn = math.deg(math.atan2(ny - py, nx - px))
						canvas:Block(layer, (nx + px) / 2, (ny + py) / 2, long + thick * 0.7, thick, turn, tint)
					end
					px, py = nx, ny
				end
				canvas:Block(layer, cx - 0.02 * size, y - 0.14 * size, thick, 0.26 * size + fat, -6, tint)
				canvas:Block(layer, cx - 0.05 * size, y - 0.46 * size, 0.18 * size + fat, 0.18 * size + fat, -8, tint)
			end
		end
	end
end

-- The rook as a flat shape, its foot on the spot; `tall` in sheet units.
local function rook(tall: number, color: Color3, edge: Color3, layer: number): Drawing
	return function(canvas, x, y)
		for pass, tint in { edge, color } do
			local fat, on = if pass == 1 then 0.05 else 0, layer + pass
			local function slab(from: number, to: number, wide: number)
				canvas:Block(on, x, y + (from + to) / 2 * tall, wide * tall + fat, (to - from) * tall + fat, 0, tint)
			end
			slab(0, 0.12, 0.66)
			slab(0.1, 0.2, 0.54)
			slab(0.18, 0.7, 0.36)
			slab(0.68, 0.76, 0.5)
			slab(0.74, 0.86, 0.58)
			for tooth = -1, 1 do
				canvas:Block(
					on,
					x + tooth * 0.215 * tall,
					y + 0.92 * tall,
					0.15 * tall + fat,
					0.16 * tall + fat,
					0,
					tint
				)
			end
		end
	end
end

-- at: where it lands.
function Impacts.slam(at: Vector3): { Picture }
	return {
		{
			Paper = CREAM,
			Ink = INK,
			Edge = CREAM,
			Point = at,
			Draw = Marks.all({
				Marks.lines(INK, { Inner = 0.8, Count = 60, Wide = 0.12 }),
				rook(1.5, INK, CREAM, Canvas.BEHIND - 2),
			}),
		},
		{
			Paper = INK,
			Ink = CREAM,
			Edge = INK,
			Point = at,
			Zoom = 1.18,
			Roll = 5,
			Draw = Marks.all({
				Marks.squares(VIOLET, { Size = 0.24, Out = true }),
				Marks.burst({ BRASS, CREAM }, 0.62, { Count = 17 }),
				rook(1.5, INK, BRASS, Canvas.BEHIND - 1),
				Marks.cracks(CREAM, { Count = 11, Wide = 0.1, Layer = Canvas.FRONT }),
			}),
		},
		{
			Paper = BRASS,
			Ink = INK,
			Edge = CREAM,
			Point = at,
			Zoom = 1.4,
			Roll = -4,
			Seconds = 0.09,
			Draw = Marks.all({
				Marks.lines(CREAM, { Inner = 0.5, Wide = 0.2, Count = 26 }),
				Marks.burst({ VIOLET, INK }, 0.95, { Count = 11 }),
				rook(1.5, CREAM, INK, Canvas.BEHIND - 1),
			}),
		},
	}
end

-- of: whose eyes read it.
function Impacts.blunder(of: number): { Picture }
	return {
		{
			Paper = INK,
			Ink = BRASS,
			Edge = INK,
			Eyes = INK,
			Close = { Of = of, Part = "Head", Studs = 2.1, Fov = 40, Side = -14, Up = 0.1, Roll = 9, Around = 0.9 },
			Point = { Of = of, Part = "Head" },
			Draw = Marks.all({
				Marks.lines(VIOLET, { Inner = 0.85, Wide = 0.16, Count = 30 }),
				Marks.slit(INK, 0.36, 9),
			}),
			Seconds = 0.09,
		},
		{
			Paper = CREAM,
			Ink = VIOLET,
			Edge = INK,
			Eyes = CREAM,
			Close = { Of = of, Part = "Head", Studs = 5.2, Fov = 44, Side = 12, Up = -0.6, Roll = -6 },
			Point = { Of = of, Part = "Head" },
			Draw = Marks.all({
				Marks.lines(INK, { Inner = 0.9, Wide = 0.08, Count = 56 }),
				blunder(-1.0, 0.32, 0.95, BRASS, INK),
			}),
			Seconds = 0.1,
		},
	}
end

function Impacts.hit(by: number, part: string): { Picture }
	local point = { Of = by, Part = part }
	return {
		{
			Paper = CREAM,
			Ink = INK,
			Edge = CREAM,
			EdgeWidth = 0.16,
			Point = point,
			Draw = Marks.all({ Marks.lines(INK, { Inner = 0.62 }), Marks.burst({ INK, BRASS, CREAM }, 0.85) }),
		},
		{
			Paper = INK,
			Ink = BRASS,
			Edge = INK,
			EdgeWidth = 0.2,
			Eyes = INK,
			Point = point,
			Zoom = 1.25,
			Roll = -7,
			Draw = Marks.all({ Marks.squares(VIOLET, { Size = 0.2 }), Marks.cracks(CREAM, { Count = 9 }) }),
		},
		{
			Paper = VIOLET,
			Ink = INK,
			Edge = CREAM,
			EdgeWidth = 0.08,
			Point = point,
			Seconds = 0.1,
			Draw = Marks.all({
				Marks.lines(INK, { Inner = 0.9, Wide = 0.14, Count = 28 }),
				Marks.burst({ BRASS, CREAM }, 0.4),
				brilliant(1.05, 0.38, 0.8, CREAM, INK),
			}),
		},
	}
end

-- He comes down in front of everybody, arms wide.
function Impacts.lands(at: Vector3): { Picture }
	return {
		{
			Paper = VIOLET,
			Ink = CREAM,
			Edge = INK,
			Eyes = INK,
			Point = at,
			Draw = Marks.all({
				Marks.streaks(INK, -90, { Count = 40, Wide = 0.06, Free = 0.25 }),
				Marks.squares(INK, { Size = 0.26, Out = true }),
			}),
		},
		{
			Paper = CREAM,
			Ink = INK,
			Edge = BRASS,
			Point = at,
			Zoom = 1.2,
			Roll = -4,
			Draw = Marks.all({
				Marks.burst({ INK, VIOLET, BRASS }, 1.05, { Count = 19 }),
				Marks.cracks(INK, { Count = 9, Wide = 0.09, Layer = Canvas.FRONT }),
			}),
		},
		{
			Paper = INK,
			Ink = BRASS,
			Edge = INK,
			EdgeWidth = 0.2,
			Eyes = INK,
			Point = at,
			Zoom = 1.45,
			Roll = 3,
			Seconds = 0.1,
			Draw = Marks.all({
				Marks.lines(VIOLET, { Inner = 0.8, Wide = 0.16 }),
				brilliant(1.15, 0.42, 0.7, CREAM, INK),
			}),
		},
	}
end

-- A number slams down on somebody. at: them.
function Impacts.number(at: ClientTypes.Spot): { Picture }
	return {
		{
			Paper = INK,
			Ink = VIOLET,
			Edge = CREAM,
			EdgeWidth = 0.06,
			Point = at,
			Draw = Marks.all({
				Marks.streaks(BRASS, -90, { Count = 34, Wide = 0.05, Free = 0.3 }),
				Marks.squares(BRASS, { Size = 0.2, Out = true }),
			}),
		},
		{
			Paper = BRASS,
			Ink = INK,
			Edge = CREAM,
			Point = at,
			Zoom = 1.3,
			Roll = 4,
			Seconds = 0.09,
			Draw = Marks.all({ Marks.lines(INK, { Inner = 0.75, Count = 38 }), Marks.cracks(CREAM, { Count = 7 }) }),
		},
	}
end

-- The counter: one clean line through the picture, then his "!!".
function Impacts.answer(by: number, part: string): { Picture }
	local point = { Of = by, Part = part }
	return {
		{
			Paper = INK,
			Ink = VIOLET,
			Edge = CREAM,
			EdgeWidth = 0.05,
			Point = point,
			Draw = Marks.all({
				Marks.slash(CREAM, 24, 0.16),
				Marks.burst({ BRASS, CREAM }, 0.5, { Count = 9, Layer = Canvas.FRONT + 2 }),
			}),
		},
		{
			Paper = CREAM,
			Ink = INK,
			Edge = BRASS,
			Point = point,
			Zoom = 1.3,
			Roll = 6,
			Seconds = 0.1,
			Draw = Marks.all({
				Marks.squares(BRASS, { Size = 0.2, Out = true }),
				Marks.lines(INK, { Inner = 0.75, Count = 34 }),
				brilliant(-1.1, 0.42, 0.7, VIOLET, INK),
			}),
		},
	}
end

-- The pin goes in: everything falls along one steep line.
function Impacts.pin(at: ClientTypes.Spot): { Picture }
	return {
		{
			Paper = BRASS,
			Ink = INK,
			Edge = CREAM,
			Point = at,
			Draw = Marks.all({
				Marks.streaks(INK, -64, { Count = 40, Wide = 0.07, Free = 0.12 }),
				Marks.slash(CREAM, -64, 0.1),
			}),
		},
		{
			Paper = INK,
			Ink = CREAM,
			Edge = VIOLET,
			Eyes = INK,
			Point = at,
			Zoom = 1.3,
			Roll = -8,
			Draw = Marks.all({
				Marks.squares(VIOLET, { Size = 0.22 }),
				Marks.cracks(BRASS, { Count = 9, Wide = 0.09 }),
				Marks.burst({ BRASS, CREAM }, 0.42, { Count = 11 }),
			}),
			Seconds = 0.1,
		},
	}
end

-- The number and the letter of the end of a game, "1-0", as blocks.
function Impacts.oneNil(): Picture
	return {
		Paper = VIOLET,
		Ink = INK,
		Edge = CREAM,
		Seconds = 0.12,
		Draw = Marks.all({
			Marks.lines(INK, { Inner = 1.1, Wide = 0.12, Count = 36 }),
			function(canvas)
				for pass, tint in { INK, CREAM } do
					local fat, layer = if pass == 1 then 0.07 else 0, Canvas.FRONT + pass
					canvas:Block(layer, -1.12, 0.35, 0.15 + fat, 0.72 + fat, -6, tint)
					canvas:Block(layer, -1.24, 0.62, 0.2 + fat, 0.12 + fat, 32, tint)
					canvas:Block(layer, -0.8, 0.33, 0.24 + fat, 0.12 + fat, -4, tint)
					for side = -1, 1, 2 do
						canvas:Block(layer, -0.4 + side * 0.18, 0.33, 0.14 + fat, 0.6 + fat, -6, tint)
						canvas:Block(layer, -0.4 + side * 0.03, 0.33 + side * 0.3, 0.42 + fat, 0.14 + fat, -6, tint)
					end
				end
			end,
		}),
	}
end

return Impacts

--!strict
--[[
	His impact frames: mint, paper white and night. Where others get speed lines he gets move arrows, and behind the blow
	stands the dial of a chess clock with its amber hand. Between two pictures a second is gone.
]]

local Canvas = require("../../../Scenes/Canvas")
local ClientTypes = require("../../../ClientTypes")
local Look = require("../Look")
local Marks = require("../../../Scenes/Marks")
local Shapes = require("../../../Scenes/Shapes")

type Picture = ClientTypes.Picture
type Drawing = ClientTypes.Drawing
type Canvas = ClientTypes.Canvas

local MINT, AMBER, PAPER = Color3.fromRGB(98, 224, 208), Look.Amber, Look.Paper
local INK, DEEP = Color3.fromRGB(8, 14, 24), Color3.fromRGB(20, 74, 82)
local BEHIND, FRONT = Canvas.BEHIND, Canvas.FRONT

local Impacts = {}

-- From x, y in the direction `turn`: a shaft and a head, like an arrow on an analysis board.
local function arrow(
	canvas: Canvas,
	layer: number,
	x: number,
	y: number,
	turn: number,
	long: number,
	wide: number,
	color
)
	local a = math.rad(turn)
	local head = math.min(wide * 3.2, long * 0.6)
	local shaft = long - head * 0.95
	canvas:Block(layer, x + math.cos(a) * shaft / 2, y + math.sin(a) * shaft / 2, shaft, wide, turn, color)
	canvas:Spike(layer, x + math.cos(a) * shaft, y + math.sin(a) * shaft, turn, head, wide * 3.1, color)
end

-- Arrows from everywhere to the spot. They stop `inner` before it; out: they fly away from it instead.
function Impacts.arrows(colors: { Color3 }, count: number, inner: number, wide: number, out: boolean?): Drawing
	return function(canvas, x, y, random)
		for i = 1, count do
			local turn = (i + random:NextNumber(-0.3, 0.3)) / count * 360
			local a = math.rad(turn)
			local near = inner * random:NextNumber(0.85, 1.5)
			local long = if out then random:NextNumber(0.6, 1.3) else 2.6 + math.abs(x) - near
			local from = if out then near else near + long
			arrow(
				canvas,
				BEHIND - 4 + i % 2,
				x + math.cos(a) * from,
				y + math.sin(a) * from,
				if out then turn else turn + 180,
				long,
				wide * random:NextNumber(0.6, 1.5),
				colors[i % #colors + 1]
			)
		end
	end
end

-- The dial of his clock: twelve marks and a hand, which stands at `turn` degrees from noon.
function Impacts.dial(color: Color3, hand: Color3, radius: number, turn: number, layer: number?): Drawing
	return function(canvas, x, y)
		local on = layer or 3
		for i = 1, 12 do
			local a = math.rad(90 - i * 30)
			local quarter = i % 3 == 0
			local long = radius * (if quarter then 0.3 else 0.17)
			local away = radius - long / 2
			canvas:Block(
				on,
				x + math.cos(a) * away,
				y + math.sin(a) * away,
				long,
				radius * (if quarter then 0.11 else 0.055),
				90 - i * 30,
				color
			)
		end
		canvas:Spike(on + 1, x, y, 90 - turn, radius * 1.25, radius * 0.16, hand)
		canvas:Disc(on + 2, x, y, radius * 0.1, hand)
	end
end

-- The kick: arrows, then the clock that stops with it, then only the way it went.
function Impacts.kick(by: number, part: string, turn: number): { Picture }
	local point = { Of = by, Part = part }
	return {
		{
			Paper = PAPER,
			Ink = INK,
			Edge = PAPER,
			EdgeWidth = 0.16,
			Point = point,
			Draw = Marks.all({
				Impacts.arrows({ INK, INK, DEEP }, 22, 0.75, 0.05),
				Marks.burst({ INK, MINT, PAPER }, 0.72, { Count = 15 }),
			}),
		},
		{
			Paper = INK,
			Ink = MINT,
			Edge = INK,
			EdgeWidth = 0.2,
			Eyes = INK,
			Point = point,
			Zoom = 1.3,
			Roll = 8,
			Draw = Marks.all({
				Impacts.dial(PAPER, AMBER, 1, 38),
				Marks.burst({ AMBER, PAPER }, 0.34, { Count = 11 }),
			}),
		},
		{
			Paper = MINT,
			Ink = INK,
			Edge = PAPER,
			EdgeWidth = 0.09,
			Point = point,
			Zoom = 1.12,
			Roll = -5,
			Seconds = 0.09,
			Draw = Marks.all({
				Marks.streaks(INK, turn, { Count = 30, Wide = 0.09, Free = 0.3 }),
				Marks.slash(PAPER, turn, 0.14, BEHIND - 2),
				Marks.slash(AMBER, turn + 4, 0.04, FRONT),
			}),
		},
	}
end

-- Every move at once goes into one eye.
function Impacts.overload(of: number): { Picture }
	local head = { Of = of, Part = "Head" }
	return {
		{
			Paper = INK,
			Ink = MINT,
			Edge = INK,
			Eyes = PAPER,
			Close = { Of = of, Part = "Head", Studs = 2.6, Fov = 42, Side = -10, Up = 0.1, Roll = -8 },
			Point = head,
			Seconds = 0.09,
			Draw = Marks.all({
				Impacts.arrows({ PAPER, MINT, AMBER }, 20, 0.95, 0.06),
				Marks.slit(INK, 0.42, -8),
			}),
		},
		{
			Paper = PAPER,
			Ink = INK,
			Edge = MINT,
			EdgeWidth = 0.1,
			Close = { Of = of, Part = "Head", Studs = 5.4, Fov = 46, Side = 16, Up = -0.8, Roll = 7 },
			Point = head,
			Draw = Marks.all({ Impacts.arrows({ INK, DEEP, AMBER }, 26, 0.8, 0.075) }),
		},
	}
end

-- One second, as two pictures: before and after.
function Impacts.flick(): { Picture }
	return {
		{
			Paper = INK,
			Ink = MINT,
			Edge = INK,
			Draw = Marks.all({
				Marks.lines(DEEP, { Inner = 1, Wide = 0.12, Count = 40 }),
				Shapes.draw(Shapes.digits("1:00"), 1.05, PAPER, { At = { 0, -0.15 }, Turn = -5, Edge = DEEP }),
			}),
			Zoom = 1.1,
			Seconds = 0.1,
		},
		{
			Paper = MINT,
			Ink = INK,
			Edge = PAPER,
			Draw = Marks.all({
				Marks.squares(PAPER, { Size = 0.2, Out = true }),
				Shapes.draw(Shapes.digits("0:59"), 1.25, INK, { At = { 0, -0.2 }, Turn = 7, Edge = PAPER }),
			}),
			Zoom = 1.3,
			Roll = 6,
			Seconds = 0.1,
		},
	}
end

-- He has taken his headphones off: from now on he listens.
function Impacts.awake(): { Picture }
	local head = { Of = 1, Part = "Head" }
	return {
		{
			Paper = INK,
			Ink = DEEP,
			Edge = MINT,
			EdgeWidth = 0.05,
			Eyes = AMBER,
			Close = { Of = 1, Part = "Head", Studs = 2.4, Fov = 40, Side = 0, Up = 0.05, Roll = 5 },
			Point = head,
			Seconds = 0.09,
			Draw = Marks.all({
				Marks.lines(MINT, { Inner = 1.1, Wide = 0.05, Count = 40 }),
				Marks.slit(INK, 0.34, 5),
			}),
		},
		{
			Paper = MINT,
			Ink = INK,
			Edge = PAPER,
			EdgeWidth = 0.13,
			Eyes = AMBER,
			Close = { Of = 1, Part = "Head", Studs = 6.4, Fov = 50, Side = 14, Up = -1.6, Roll = -7 },
			Point = head,
			Seconds = 0.08,
			Draw = Marks.all({
				Impacts.dial(INK, INK, 0.98, 0),
				Marks.squares(DEEP, { Size = 0.17, Out = true, Reach = 1.9 }),
			}),
		},
		{
			Paper = INK,
			Ink = PAPER,
			Edge = MINT,
			EdgeWidth = 0.1,
			Eyes = INK,
			Close = { Of = 1, Part = "Head", Studs = 8.5, Fov = 54, Side = -16, Up = -2.6, Roll = 9 },
			Point = head,
			Seconds = 0.08,
			Draw = Impacts.arrows({ MINT, AMBER, PAPER }, 15, 0.7, 0.07, true),
		},
	}
end

-- A king as big as the picture comes down and stands.
function Impacts.landing(at: ClientTypes.Spot, tall: number): { Picture }
	return {
		{
			Paper = AMBER,
			Ink = INK,
			Edge = PAPER,
			Point = at,
			Draw = Marks.all({
				Marks.streaks(INK, -76, { Count = 36, Wide = 0.08, Free = 0.36 }),
				Shapes.draw(Shapes.King, tall, INK, { Turn = 14, Edge = PAPER, Off = { 0.05, 0.1 } }),
			}),
		},
		{
			Paper = INK,
			Ink = PAPER,
			Edge = INK,
			EdgeWidth = 0.18,
			Point = at,
			Zoom = 1.15,
			Roll = -5,
			Draw = Marks.all({
				Marks.burst({ DEEP, MINT }, tall * 0.6, { Count = 17 }),
				Shapes.draw(Shapes.King, tall, INK, { Edge = PAPER, Layer = BEHIND - 1 }),
				Marks.cracks(PAPER, { Count = 9, Wide = 0.09, Layer = FRONT }),
			}),
		},
		{
			Paper = MINT,
			Ink = INK,
			Edge = PAPER,
			Point = at,
			Zoom = 1.3,
			Roll = 4,
			Seconds = 0.09,
			Draw = Marks.all({
				Impacts.arrows({ INK, DEEP, PAPER }, 15, tall * 0.55, 0.075, true),
				Shapes.draw(Shapes.King, tall * 1.1, PAPER, { Edge = INK, Layer = BEHIND - 1 }),
			}),
		},
	}
end

-- A fist that is stopped by a hand nobody aimed.
function Impacts.caught(by: number, part: string): { Picture }
	local point = { Of = by, Part = part }
	return {
		{
			Paper = INK,
			Ink = DEEP,
			Edge = MINT,
			EdgeWidth = 0.05,
			Eyes = PAPER,
			Point = point,
			Draw = Marks.all({
				Marks.squares(DEEP, { Size = 0.2 }),
				Marks.burst({ MINT, PAPER }, 0.55, { Count = 9, Layer = FRONT }),
			}),
		},
		{
			Paper = PAPER,
			Ink = INK,
			Edge = MINT,
			EdgeWidth = 0.12,
			Point = point,
			Zoom = 1.35,
			Roll = -7,
			Seconds = 0.1,
			Draw = Marks.all({
				Impacts.dial(MINT, AMBER, 0.95, 0),
				Marks.lines(INK, { Inner = 1.15, Wide = 0.07, Count = 44 }),
			}),
		},
	}
end

-- What is left on his clock when the other one's flag falls.
function Impacts.time(text: string): Picture
	return {
		Paper = INK,
		Ink = MINT,
		Edge = INK,
		Eyes = INK,
		Seconds = 0.12,
		Zoom = 1.1,
		Roll = 5,
		Draw = Marks.all({
			Impacts.arrows({ DEEP }, 24, 1.1, 0.07),
			Shapes.draw(
				Shapes.digits(text),
				0.85,
				AMBER,
				{ At = { 0, 0 }, Turn = -5, Edge = INK, EdgeWide = 0.07, Layer = BEHIND - 2 }
			),
		}),
	}
end

return Impacts

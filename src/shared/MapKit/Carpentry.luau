--!strict
-- Carpentry: walls, stairs, columns, lamps and furniture. Everything stands around the origin of its bench.

local Bench = require("./Bench")
local Signs = require("./Signs")
local Paint = require("./Paint")

type Bench = Bench.Bench

local DRAWN: Bench.Options = { Drawn = true, Shadow = false }

local Carpentry = {}

-- Stairs that go up towards -z: the first riser is at z = 0, the top of the last one at `height`. No step is higher
-- than feet can walk. Returns how deep they are.
function Carpentry.stairs(bench: Bench, width: number, height: number, run: number, paint: string): number
	local count = math.ceil(height / 1.05)
	local rise, deep = height / count, run / count
	for i = 1, count do
		bench:stand(width, rise * i, deep, 0, 0, -(i - 0.5) * deep, paint, { Vary = true, Shadow = i == count })
	end
	return run
end

-- A ramp up towards -z, from the floor at z = 0 to `height` at z = -run.
function Carpentry.ramp(
	bench: Bench,
	width: number,
	height: number,
	run: number,
	paint: string,
	options: Bench.Options?
)
	bench:wedge(
		Vector3.new(width, height, run),
		CFrame.new(0, height / 2, -run / 2) * CFrame.Angles(0, math.pi, 0),
		paint,
		options
	)
end

-- A round column with foot and head.
function Carpentry.column(bench: Bench, width: number, height: number, paint: string, trim: string)
	bench:disc(width * 1.5, 0.6, CFrame.new(0, 0.3, 0), trim, DRAWN)
	bench:disc(width * 1.25, 0.6, CFrame.new(0, 0.9, 0), Paint.darker(paint), { Drawn = true })
	bench:disc(width, height, CFrame.new(0, height / 2, 0), paint)
	bench:disc(width * 1.2, 0.5, CFrame.new(0, height - 1.1, 0), trim, { Drawn = true })
	bench:block(
		Vector3.new(width * 1.6, 0.9, width * 1.6),
		CFrame.new(0, height - 0.45, 0),
		Paint.darker(paint),
		{ Drawn = true }
	)
end

-- A frame around a doorway that looks to -z: two posts and a beam, standing out from the wall. Only
-- drawn: whoever comes in at the edge of the doorway slides along the wall behind it.
function Carpentry.frame(bench: Bench, width: number, height: number, thick: number, paint: string)
	for side = -1, 1, 2 do
		bench:stand(0.8, height + 0.8, thick, side * (width / 2 + 0.4), 0, 0, paint, DRAWN)
	end
	bench:stand(width, 0.8, thick, 0, height, 0, paint, DRAWN)
end

-- A strip lamp or bulb that shines. range in studs; the whole place may have 24 of these.
function Carpentry.light(
	part: BasePart,
	paint: string,
	brightness: number,
	range: number,
	shadows: boolean?
): PointLight
	local light = Instance.new("PointLight")
	light.Color = Paint.color(paint)
	light.Brightness = brightness
	light.Range = range
	light.Shadows = shadows == true
	light.Parent = part
	return light
end

-- A table for one game: board, clock, two chairs. Everything belongs to one thing that breaks. Its cloth hangs down to the
-- floor and is the one block a body meets; the chairs are only looked at.
function Carpentry.chessTable(bench: Bench, cloth: string)
	bench:stand(7, 2.98, 5.6, 0, 0, 0, cloth)
	bench:stand(7.3, 0.3, 5.9, 0, 2.7, 0, "Walnut", DRAWN)
	local board = bench:stand(3.2, 0.12, 3.2, -0.4, 3, 0, "Ivory", DRAWN)
	Carpentry.checks(board, 8)
	Carpentry.inPlay(board)
	-- The clock, one button always pressed.
	bench:stand(0.7, 0.8, 1.7, 2.5, 3, 0, "Maple", DRAWN)
	for side = -1, 1, 2 do
		bench:block(Vector3.new(0.06, 0.5, 0.5), CFrame.new(2.13, 3.4, side * 0.4), "Ivory", DRAWN)
		bench:stand(0.3, if side < 0 then 0.1 else 0.22, 0.3, 2.5, 3.8, side * 0.4, "Brass", DRAWN)
	end
	for side = -1, 1, 2 do
		local chair = bench:at(-0.4, 0, side * 4.6, if side < 0 then 180 else 0)
		chair:stand(2.4, 0.4, 2.2, 0, 1.6, 0, "Maple-", DRAWN)
		chair:stand(2.4, 2.4, 0.35, 0, 1.9, 1, "Maple-", { Vary = true, Drawn = true })
		for x = -1, 1, 2 do
			chair:stand(0.35, 1.7, 1.9, x * 0.95, 0, 0, "Walnut-", DRAWN)
		end
	end
end

-- Paints chess squares on the top of a part.
function Carpentry.checks(part: BasePart, count: number, dark: string?)
	local gui = Signs.canvas(part, Enum.NormalId.Top, math.clamp(math.floor(120 / part.Size.X), 4, 30), "Squares")
	for row = 0, count - 1 do
		for column = row % 2, count - 1, 2 do
			local square = Instance.new("Frame")
			square.BorderSizePixel = 0
			square.BackgroundColor3 = Paint.color(dark or "Walnut")
			square.Position = UDim2.fromScale(column / count, row / count)
			square.Size = UDim2.fromScale(1 / count, 1 / count)
			square.Parent = gui
		end
	end
end

-- A game stands on this board. Its pieces are only a picture, so every client makes its own (client/World/BoardPiecesSystem).
function Carpentry.inPlay(board: BasePart, position: string?)
	board:AddTag("InPlay")
	board:SetAttribute("Position", position)
end

-- A low bench made of a domino on two buttons. No higher than a step, so that whoever runs into it is on it.
function Carpentry.seat(bench: Bench, long: number)
	bench:stand(long, 0.5, 2.2, 0, 0.85, 0, "Maple", { Vary = true })
	for side = -1, 1, 2 do
		bench:stand(0.8, 0.85, 2, side * (long / 2 - 0.9), 0, 0, "Walnut", DRAWN)
	end
end

return Carpentry

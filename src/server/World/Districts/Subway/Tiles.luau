--!strict
-- Tiles: walls, ceilings and floors of the subway: ivory tiles, a wainscot in the colour of the station, a brass line.
-- Owner: MAP. y = 0 is the platform.

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Paint = require("@game/ReplicatedStorage/Shared/MapKit/Paint")
local Signs = require("@game/ReplicatedStorage/Shared/MapKit/Signs")

type Bench = Bench.Bench

local DRAWN: Bench.Options = { Drawn = true, Shadow = false }
local GLOW: Bench.Options = { Drawn = true, Shadow = false, Material = Enum.Material.Neon }
local TILED: Bench.Options = { Shadow = false, Material = Enum.Material.SmoothPlastic }
local LONGEST = 30
local THICK = 1.5
local FACE = 0.5 -- studs of a wall that can break; behind it comes the wood of the table, which can't
local WAINSCOT = 4.2
local SQUARE = 4.6 -- studs: the pattern of the floors

local Tiles = {
	High = Config.Place.Subway.Ceiling - Config.Place.Subway.Floor,
	Opening = 13, -- height of a passage
	Colors = { "Felt", "Sky--" }, -- by station
}

-- Cuts a length into equal pieces that are not longer than `most`. Where a wall has no length, there is none.
function Tiles.cut(from: number, to: number, most: number, fn: (middle: number, long: number) -> ())
	if to - from < 0.05 then
		return
	end
	local count = math.max(1, math.ceil((to - from) / most - 0.01))
	local long = (to - from) / count
	for i = 1, count do
		fn(from + (i - 0.5) * long, long)
	end
end

-- What a wall down here consists of: a face that breaks where it is hit, and raw wood behind it, so that nobody gets out.
-- The face is z = 0 of the bench and looks to -z; `thick` is both together.
function Tiles.clad(
	bench: Bench,
	long: number,
	high: number,
	thick: number,
	x: number,
	foot: number,
	paint: string,
	o: Bench.Options
)
	local face = bench:brittle({ Look = "Stone", Backed = true })
	face:stand(long, high, FACE, x, foot, FACE / 2, paint, o)
	bench:stand(long, high, thick - FACE, x, foot, (thick + FACE) / 2, "Walnut-", { Shadow = true })
end

-- A wall along the x axis of the bench, from one x to another; its face is z = 0 and looks to -z.
function Tiles.wall(bench: Bench, from: number, to: number, color: string, low: number?)
	local foot = low or 0
	Tiles.cut(from, to, LONGEST, function(x, long)
		Tiles.clad(bench, long, Tiles.High - foot, THICK, x, foot, "Ivory", TILED)
		if foot == 0 then
			bench:stand(long, WAINSCOT, 0.3, x, 0, 0, color, DRAWN)
			bench:stand(long, 0.35, 0.5, x, WAINSCOT, 0, "Brass", DRAWN)
		end
		bench:stand(long, 1.6, 0.3, x, Tiles.High - 3.4, 0, color, DRAWN)
	end)
end

-- The same with a passage in it, framed in brass.
function Tiles.wallWithPassage(bench: Bench, from: number, to: number, a: number, b: number, color: string)
	if a > from then
		Tiles.wall(bench, from, a, color)
	end
	if b < to then
		Tiles.wall(bench, b, to, color)
	end
	Tiles.wall(bench, a, b, color, Tiles.Opening)
	for _, x in { a + 0.3, b - 0.3 } do
		bench:stand(0.6, Tiles.Opening, THICK + 0.5, x, 0, THICK / 2, "Brass-", { Drawn = true })
	end
	bench:stand(b - a, 0.6, THICK + 0.5, (a + b) / 2, Tiles.Opening, THICK / 2, "Brass-", DRAWN)
end

-- Ivory and the colour of the station, laid like a board. The squares are painted on: one part, one canvas.
function Tiles.floor(bench: Bench, x0: number, z0: number, x1: number, z1: number, thick: number, dark: string)
	Tiles.cut(x0, x1, LONGEST, function(x, wide)
		local slab = bench:block(
			Vector3.new(wide, thick, z1 - z0),
			CFrame.new(x, -thick / 2, (z0 + z1) / 2),
			"Ivory-",
			{ Shadow = false, Material = Enum.Material.SmoothPlastic }
		)
		local columns, rows = math.round(wide / SQUARE), math.round((z1 - z0) / SQUARE)
		local gui = Signs.canvas(slab, Enum.NormalId.Top, 5, "Squares")
		gui.MaxDistance = 220
		for row = 0, rows - 1 do
			for column = row % 2, columns - 1, 2 do
				local square = Instance.new("Frame")
				square.BorderSizePixel = 0
				square.BackgroundColor3 = Paint.color(dark)
				square.Position = UDim2.fromScale(column / columns, row / rows)
				square.Size = UDim2.fromScale(1 / columns, 1 / rows)
				square.Parent = gui
			end
		end
	end)
end

-- Its shadow is what makes it dark down here: the table above lets the sun through.
function Tiles.ceiling(bench: Bench, x0: number, z0: number, x1: number, z1: number)
	Tiles.cut(x0, x1, 40, function(x, wide)
		Tiles.cut(z0, z1, 40, function(z, deep)
			bench:stand(wide, 0.5, deep, x, Tiles.High, z, "Ink", { Shadow = true })
		end)
	end)
end

-- A lamp under the ceiling: a strip of light in a brass tray, long along the x axis of the bench.
function Tiles.lamp(bench: Bench, long: number, high: number): BasePart
	bench:stand(long + 0.8, 0.5, 1.9, 0, high, 0, "Brass-", DRAWN)
	return bench:stand(long, 0.35, 1.2, 0, high - 0.35, 0, "Lamp", GLOW)
end

-- A rib across the vault: pilasters at both walls, braces, a beam. Across: along the x axis of the bench.
function Tiles.rib(bench: Bench, from: number, to: number, color: string)
	local high = Tiles.High
	bench:stand(to - from, 1.1, 1.6, (from + to) / 2, high - 1.1, 0, color, { Drawn = true, Shadow = false })
	for side = -1, 1, 2 do
		local x = if side < 0 then from else to
		bench:stand(0.7, high, 1.6, x - side * 0.35, 0, 0, color, { Shadow = false })
		bench:block(
			Vector3.new(7, 1, 1.4),
			CFrame.new(x - side * 2.6, high - 3, 0) * CFrame.Angles(0, 0, math.rad(-45 * side)),
			color,
			DRAWN
		)
	end
end

return Tiles

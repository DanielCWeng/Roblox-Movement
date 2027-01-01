--!strict
--[[
	Stairs: one flight and what may be beside it. The bench stands at its upper edge, on the level one comes from, and looks
	down (-z). Distances along a flight are studs of run, heights are over the line of its steps.
]]

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Tiles = require("./Tiles")

type Bench = Bench.Bench

local PLAN = Config.Place.Subway.Stairs
local HALF = PLAN.Width / 2
local FALL = PLAN.Rise / PLAN.Tread -- studs down for one along
local SLOPE = math.atan(FALL)
local PLAIN: Bench.Options = { Shadow = false, Material = Enum.Material.SmoothPlastic }
local DRAWN: Bench.Options = { Drawn = true, Shadow = false }
local UNDER = 2.6 -- from the line of the steps down to the boards that carry them
local BOARDS = 1.6
local HEADROOM = 6.5 -- what is lower is no place to go

local Stairs = { Under = UNDER + BOARDS }

-- How far down the line of the steps is after so many studs of run.
function Stairs.fall(run: number): number
	return run * FALL
end

-- A block that goes down with the steps, from one distance to another, `low` to `high` over their line.
function Stairs.sloped(
	bench: Bench,
	from: number,
	to: number,
	x: number,
	wide: number,
	low: number,
	high: number,
	paint: string,
	options: Bench.Options
): Part
	local middle = (from + to) / 2
	return bench:block(
		Vector3.new(wide, (high - low) * math.cos(SLOPE), (to - from) / math.cos(SLOPE)),
		CFrame.new(x, (low + high) / 2 - middle * FALL, -middle) * CFrame.Angles(-SLOPE, 0, 0),
		paint,
		options
	)
end

-- The steps and the boards under them. onFloor: the last step is the floor they lead to; a landing or a corridor only begins behind it.
function Stairs.steps(bench: Bench, count: number, onFloor: boolean)
	for i = 1, if onFloor then count - 1 else count do
		bench:block(
			Vector3.new(PLAN.Width, PLAN.Rise * 1.5, PLAN.Tread + 0.1),
			CFrame.new(0, -PLAN.Rise * (i + 0.75), -(i - 0.5) * PLAN.Tread),
			if i % 6 == 0 then "Maple+" else "Ivory-",
			{ Shadow = false, Vary = true, Material = Enum.Material.SmoothPlastic }
		)
	end
	local run = count * PLAN.Tread
	-- They end where they would go through the floor.
	Stairs.sloped(bench, 0, run - Stairs.Under / FALL, 0, PLAN.Width, -Stairs.Under, -UNDER, "Walnut", {
		Shadow = true,
	})
end

-- Under the last steps of a flight that hangs free in the hall: solid up to where somebody fits in, so that nobody gets caught there.
function Stairs.toe(bench: Bench, run: number)
	local inside = UNDER + BOARDS / 2 -- its slope lies in the boards
	local deep, high = (HEADROOM + Stairs.Under - inside) / FALL, HEADROOM + Stairs.Under - inside
	bench:wedge(
		Vector3.new(PLAN.Width + PLAN.Wall * 2, high, deep),
		CFrame.new(0, high / 2 - Stairs.fall(run), deep / 2 + inside / FALL - run),
		"Walnut",
		PLAIN
	)
end

-- On both sides something to lean on, and to slide down.
function Stairs.balustrades(bench: Bench, from: number, to: number)
	for side = -1, 1, 2 do
		local x = side * (HALF + PLAN.Wall / 2)
		Stairs.sloped(bench, from, to, x, PLAN.Wall, -Stairs.Under, 3.48, "Ivory", PLAIN)
		Stairs.sloped(bench, from, to, x, PLAN.Wall + 0.5, 3, 3.5, "Walnut", DRAWN)
	end
end

-- Between walls: a wainscot and a rail that go down with the steps.
function Stairs.trim(bench: Bench, from: number, to: number)
	for side = -1, 1, 2 do
		Stairs.sloped(bench, from, to, side * HALF, 0.3, -0.6, 4.2, Tiles.Color, DRAWN)
		Stairs.sloped(bench, from, to, side * (HALF - 0.3), 0.9, 4.2, 4.7, "Brass", DRAWN)
	end
end

-- The walls of a stairwell that hangs from the table: straight above, below as steep as the stairs.
function Stairs.well(bench: Bench, to: number)
	for side = -1, 1, 2 do
		local x = side * (HALF + PLAN.Wall / 2)
		bench:wedge(
			Vector3.new(PLAN.Wall, to * FALL, to),
			CFrame.new(x, -to * FALL / 2 - 0.1, -to / 2) * CFrame.Angles(math.pi, 0, 0),
			"Ivory",
			{ Shadow = true, Material = Enum.Material.SmoothPlastic }
		)
	end
end

-- Through the table: upright walls, and a ceiling that goes down with the steps.
function Stairs.tube(bench: Bench, from: number, to: number)
	for side = -1, 1, 2 do
		local x = side * (HALF + PLAN.Wall / 2)
		local low, high = -to * FALL - Stairs.Under, PLAN.Headroom + 1 - from * FALL
		bench:stand(PLAN.Wall, high - low, to - from, x, low, -(from + to) / 2, "Ivory-", {
			Shadow = true,
			Material = Enum.Material.SmoothPlastic,
		})
	end
	Stairs.sloped(bench, from, to, 0, PLAN.Width, PLAN.Headroom, PLAN.Headroom + 1, "Ivory--", {
		Shadow = true,
		Material = Enum.Material.SmoothPlastic,
	})
end

-- What somebody on the table sees instead of the hall, which isn't drawn for them (client/World/FarDetailSystem).
-- `at` studs along, from one height to another.
function Stairs.dark(bench: Bench, at: number, low: number, high: number)
	local dark = bench:stand(PLAN.Width, high - low, 0.2, 0, low, -at, "Ebony", {
		Drawn = true,
		Shadow = false,
		Material = Enum.Material.SmoothPlastic,
	})
	dark:SetAttribute("Curtain", true)
end

return Stairs

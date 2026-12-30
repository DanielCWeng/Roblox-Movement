--!strict
--[[
	The line: bed, rails and the tunnel between the stations, with a niche every few steps to stand in while the train goes by.
	Owner: MAP.
]]

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Signs = require("@game/ReplicatedStorage/Shared/MapKit/Signs")
local Tiles = require("./Tiles")

type Bench = Bench.Bench

local PLAN = Config.Place.Subway
local LINE = PLAN.Line
local BED = LINE.Bed - PLAN.Floor
local HIGH = LINE.TunnelCeiling - LINE.Bed
local FROM, TO = PLAN.Stations[1].Box[3], PLAN.Stations[2].Box[1]
local DRAWN: Bench.Options = { Drawn = true, Shadow = false }
local GLOW: Bench.Options = { Drawn = true, Shadow = false, Material = Enum.Material.Neon }
local BRICK: Bench.Options = { Shadow = true, Vary = true, Material = Enum.Material.SmoothPlastic }
local FACE: Bench.Options = { Shadow = false, Vary = true, Material = Enum.Material.SmoothPlastic }
local SLEEPERS = 6
-- Read through the windows, one after another, in either direction. By side: north, then south.
local BOARDS: { { { any } } } = {
	{ { -10, "HE NEVER TURNS." }, { 42, "HE NEVER JUMPS." }, { 94, "HE JUST ARRIVES." } },
	{ { -36, "KNIGHTS GO IN CIRCLES." }, { 16, "ROOKS WAIT FOR A GAP." }, { 68, "SIT DOWN. IT'S A LONG DIAGONAL." } },
}

local function track(bench: Bench)
	Tiles.cut(LINE.From, LINE.To, 36, function(x, long)
		bench:slab(long, LINE.HalfWidth * 2, x, 0, BED, "Ink--", { Shadow = false, Material = Enum.Material.Fabric })
		for side = -1, 1, 2 do
			bench:slab(long - 0.1, 0.6, x, side * 3.4, BED + 0.5, "Brass-", { Shadow = false })
		end
	end)
	for x = LINE.From + 5, LINE.To - 5, SLEEPERS do
		bench:slab(1.6, 10.4, x, 0, BED + 0.12, "Walnut-", { Vary = true, Shadow = false })
	end
end

-- The bench stands at the wall, on the bed; the niche goes away from it to +z.
local function niche(bench: Bench, number: number)
	local wide, deep = PLAN.NicheSize[1], PLAN.NicheSize[2]
	bench:slab(wide, deep, 0, deep / 2, 0.1, "Ivory--", { Shadow = false, Material = Enum.Material.SmoothPlastic })
	for side = -1, 1, 2 do
		bench:stand(1, HIGH, deep, side * (wide / 2 + 0.5), 0, deep / 2, "Ink", BRICK)
	end
	if number ~= PLAN.LostProperty.Niche then
		bench:stand(wide + 2, HIGH, 1, 0, 0, deep + 0.5, "Ink", BRICK)
	end
	bench:stand(wide + 2, 1, deep, 0, PLAN.NicheHeight, deep / 2, "Ink-", { Shadow = false })
	-- A lit frame: one sees from afar where to run.
	for side = -1, 1, 2 do
		bench:stand(0.4, PLAN.NicheHeight - 0.6, 0.4, side * (wide / 2 - 0.2), 0.1, 0.1, "Lamp", GLOW)
	end
	bench:stand(wide, 0.5, 0.4, 0, PLAN.NicheHeight - 0.5, 0.1, "Lamp", GLOW)
end

local function walls(bench: Bench)
	for side = -1, 1, 2 do
		-- Every wall looks to -z of its own bench; on the northern side x runs backwards.
		local wall = bench:at(0, BED, side * LINE.HalfWidth, if side < 0 then 180 else 0)
		local function own(x: number): number
			return if side < 0 then -x else x
		end
		local holes: { { number } } = {}
		for number, plan in PLAN.Niches do
			if plan.Side == side then
				table.insert(holes, { own(plan.X), number })
			end
		end
		table.sort(holes, function(a, b)
			return a[1] < b[1]
		end)
		local from = math.min(own(FROM), own(TO))
		local last = math.max(own(FROM), own(TO))
		local function stretch(to: number)
			Tiles.cut(from, to, 40, function(x, long)
				Tiles.clad(wall, long, HIGH, 1, x, 0, "Ink", FACE)
				wall:stand(long, 0.5, 0.3, x, 9.4, -0.05, "Felt--", DRAWN)
				wall:stand(long, 0.35, 0.3, x, 8.6, -0.05, "Flag--", DRAWN)
				wall:stand(long, 0.3, 0.3, x, 14.6, -0.4, "Ebony", DRAWN) -- a cable
			end)
		end
		for _, hole in holes do
			stretch(hole[1] - PLAN.NicheSize[1] / 2)
			from = hole[1] + PLAN.NicheSize[1] / 2
			wall:stand(PLAN.NicheSize[1], HIGH - PLAN.NicheHeight, 1, hole[1], PLAN.NicheHeight, 0.5, "Ink", BRICK)
			niche(wall:at(hole[1], 0, 0), hole[2])
		end
		stretch(last)
		for _, plan in BOARDS[if side < 0 then 1 else 2] do
			local board = wall:stand(13, 4, 0.36, own(plan[1]), 7.6, -0.09, "Ebony", DRAWN)
			Signs.write(board, Enum.NormalId.Front, plan[2], { Color = "Lamp", Glow = true, Fill = 0.8, Lines = 2 })
		end
	end
	Tiles.cut(FROM, TO, 40, function(x, long)
		bench:stand(long, 1, LINE.HalfWidth * 2 + 2, x, BED + HIGH, 0, "Ink-", { Shadow = true })
	end)
	-- Ribs, so that one sees how fast one goes.
	Tiles.cut(FROM, TO, 20, function(x, long)
		local at = x + long / 2
		if at < TO - 1 then
			bench:stand(1.2, 0.5, LINE.HalfWidth * 2, at, BED + HIGH - 0.5, 0, "Walnut--", DRAWN)
			for side = -1, 1, 2 do
				bench:block(
					Vector3.new(1.2, 0.7, 3.6),
					CFrame.new(at, BED + HIGH - 1.2, side * (LINE.HalfWidth - 1.1))
						* CFrame.Angles(math.rad(45 * side), 0, 0),
					"Walnut--",
					DRAWN
				)
			end
		end
	end)
end

return function(bench: Bench)
	local own = bench:at(0, 0, LINE.Z)
	track(own)
	walls(own)
end

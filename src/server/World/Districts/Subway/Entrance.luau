--!strict
--[[
	A way down from the street: two pawns with lit heads, a sign, a hole in the table, stairs. Owner: MAP.
	The stairs are as wide as a street and no steeper than a ramp of the books, so one can fight and dash on them.
]]

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Signs = require("@game/ReplicatedStorage/Shared/MapKit/Signs")
local Tiles = require("./Tiles")

type Bench = Bench.Bench

local PLAN = Config.Place.Subway
local STAIRS = PLAN.Stairs
local DEPTH = -PLAN.Floor
local DRAWN: Bench.Options = { Drawn = true, Shadow = false }
local PARAPET = 3.4
local ENDS = 5.6 -- studs by which rail and wainscot are shorter than the stairs, or they would stick out of the wall

-- A lamp post for a street of pieces: the pawn's head is the light.
local function pawn(bench: Bench)
	bench:disc(3.4, 0.9, CFrame.new(0, 0.45, 0), "Ebony", { Material = Enum.Material.SmoothPlastic })
	bench:disc(2.6, 0.7, CFrame.new(0, 1.2, 0), "Brass")
	bench:disc(1.5, 6, CFrame.new(0, 4.4, 0), "Ebony", { Material = Enum.Material.SmoothPlastic })
	bench:disc(2.5, 0.5, CFrame.new(0, 7.4, 0), "Brass", DRAWN)
	bench:ball(3, CFrame.new(0, 8.9, 0), "Lamp", { Drawn = true, Shadow = false, Material = Enum.Material.Neon })
end

local function sign(bench: Bench, name: string)
	local half = STAIRS.Width / 2
	for side = -1, 1, 2 do
		bench:stand(0.8, 15, 0.8, side * (half + 1.1), 0, 0, "Walnut-")
	end
	bench:stand(STAIRS.Width + 4.4, 4.4, 0.9, 0, 11.4, 0, "Walnut", { Drawn = true })
	bench:stand(STAIRS.Width + 5, 0.5, 1.5, 0, 15.8, 0, "Brass", DRAWN)
	local board = bench:stand(STAIRS.Width + 3.4, 3.6, 1.1, 0, 11.8, 0, "Felt", { Drawn = true, Shadow = false })
	local plate = bench:stand(13, 1.5, 1, 0, 9.8, 0, "Ivory", { Drawn = true, Shadow = false })
	for _, face in { Enum.NormalId.Front, Enum.NormalId.Back } do
		Signs.write(board, face, "SUBWAY", { Color = "Ivory", Fill = 0.88 })
		Signs.write(plate, face, `{name}  ·  {PLAN.Name}`, { Font = "Text", Fill = 0.8 })
	end
end

-- The bench stands at the edge of the street, on its level; the stairs go down towards -z.
local function outside(bench: Bench, name: string)
	local half, open = STAIRS.Width / 2, STAIRS.Apron + STAIRS.Open
	bench:slab(STAIRS.Width + 2, STAIRS.Apron, 0, -STAIRS.Apron / 2, 0, "Ivory--", {
		Shadow = false,
		Material = Enum.Material.SmoothPlastic,
	})
	for side = -1, 1, 2 do
		local x = side * (half + STAIRS.Wall / 2)
		bench:stand(STAIRS.Wall, PARAPET - 0.4, open - 2.6, x, -0.1, -open / 2 - 1.3, "Walnut")
		bench:stand(STAIRS.Wall + 0.5, 0.4, open - 2.6, x, PARAPET - 0.5, -open / 2 - 1.3, "Maple", { Shadow = false })
		pawn(bench:at(side * (half + 1.1), 0, -1.3))
	end
	bench:stand(STAIRS.Width + 2, PARAPET - 0.4, STAIRS.Wall, 0, -0.1, -open - 0.5, "Walnut")
	bench:stand(STAIRS.Width + 2.5, 0.4, STAIRS.Wall + 0.5, 0, PARAPET - 0.5, -open - 0.5, "Maple", { Shadow = false })
	sign(bench:at(0, 0, -0.5), name)
	-- Across the edge of the table, read on the way down.
	local lintel = bench:stand(STAIRS.Width, 5.4, 0.5, 0, -6, -open + 0.1, "Ivory", { Shadow = false })
	Signs.write(lintel, Enum.NormalId.Back, string.upper(name), { Fill = 0.62 })
	bench:stand(STAIRS.Width, 0.4, 0.8, 0, -6.4, -open + 0.2, "Brass", DRAWN)
end

return function(bench: Bench, entrance: any)
	local station = PLAN.Stations[entrance.Station]
	local color = Tiles.Colors[entrance.Station]
	-- Down is where the bench looks to.
	local own = bench:at(entrance.Street[1], DEPTH, entrance.Street[2], if entrance.Way < 0 then 90 else -90)
	outside(own, station.Name)

	local half = STAIRS.Width / 2
	local rise, deep = DEPTH / STAIRS.Steps, STAIRS.Run / STAIRS.Steps
	for i = 1, STAIRS.Steps - 1 do
		own:block(
			Vector3.new(STAIRS.Width, rise * 1.6, deep + 0.1),
			CFrame.new(0, -rise * i - rise * 0.8, -STAIRS.Apron - (i - 0.5) * deep),
			if i % 6 == 0 then "Maple+" else "Ivory-",
			{ Shadow = false, Vary = true, Material = Enum.Material.SmoothPlastic }
		)
	end
	-- The last step is the floor of the hall.
	own:stand(STAIRS.Width, 1, deep + 0.1, 0, -DEPTH - 1, -STAIRS.Apron - STAIRS.Run + deep / 2, "Ivory--", {
		Shadow = false,
		Material = Enum.Material.SmoothPlastic,
	})
	local long = STAIRS.Run + STAIRS.Apron
	local slope = math.atan2(DEPTH, STAIRS.Run)
	local way = math.sqrt(DEPTH * DEPTH + STAIRS.Run * STAIRS.Run)
	for side = -1, 1, 2 do
		local x = side * (half + STAIRS.Wall / 2)
		own:stand(STAIRS.Wall, DEPTH, long, x, -DEPTH - 0.1, -long / 2, "Ivory", {
			Material = Enum.Material.SmoothPlastic,
		})
		-- The wainscot and a rail run down with the steps.
		local lean = CFrame.new(side * half, -DEPTH / 2, -STAIRS.Apron - STAIRS.Run / 2) * CFrame.Angles(-slope, 0, 0)
		own:block(Vector3.new(0.3, 4.6, way - ENDS), lean * CFrame.new(0, 1.6, 0), color, DRAWN)
		own:block(Vector3.new(0.9, 0.5, way - ENDS), lean * CFrame.new(-side * 0.3, 3.4, 0), "Brass", DRAWN)
	end
	-- Where the table begins again, a plastered ceiling keeps the sun out.
	local covered = STAIRS.Run - STAIRS.Open
	own:stand(
		STAIRS.Width,
		0.4,
		covered,
		0,
		PLAN.Ceiling,
		-STAIRS.Apron - STAIRS.Open - covered / 2,
		"Ink",
		{ Shadow = true }
	)
end

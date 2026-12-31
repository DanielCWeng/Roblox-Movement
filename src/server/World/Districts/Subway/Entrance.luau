--!strict
--[[
	A way down: on the street two pawns with lit heads, a sign and a hole in the table; below it stairs, as wide as a street.
	Some hang free in the hall and send a bridge over the track, others run through the table and come out of a wall
	(Config.Place.Subway.Entrances, Core/WaysDown).
]]

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Bridge = require("./Bridge")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Signs = require("@game/ReplicatedStorage/Shared/MapKit/Signs")
local Stairs = require("./Stairs")
local Tiles = require("./Tiles")
local WaysDown = require("@game/ReplicatedStorage/Shared/Core/WaysDown")

type Bench = Bench.Bench

local PLAN = Config.Place.Subway
local STAIRS = PLAN.Stairs
local HALF = STAIRS.Width / 2
local PLAIN: Bench.Options = { Shadow = false, Material = Enum.Material.SmoothPlastic }
local PLASTER: Bench.Options = { Shadow = true, Material = Enum.Material.SmoothPlastic }
local DRAWN: Bench.Options = { Drawn = true, Shadow = false }
local PARAPET = 3.4
local DARK_AT = 44 -- studs of run: deeper than anybody on the street looks

-- Degrees that turn a bench so that it looks along a way.
local function turnOf(way: { number }): number
	return math.deg(math.atan2(-way[1], -way[2]))
end

-- A lamp post for a street of pieces: the pawn's head is the light.
local function pawn(bench: Bench)
	bench:disc(3.2, 1.4, CFrame.new(0, 0.7, 0), "Brass")
	bench:disc(1.5, 6, CFrame.new(0, 4.4, 0), "Ebony", { Material = Enum.Material.SmoothPlastic })
	bench:disc(2.5, 0.5, CFrame.new(0, 7.4, 0), "Brass", DRAWN)
	bench:ball(3, CFrame.new(0, 8.9, 0), "Lamp", { Drawn = true, Shadow = false, Material = Enum.Material.Neon })
end

local function sign(bench: Bench)
	for side = -1, 1, 2 do
		bench:stand(0.8, 15, 0.8, side * (HALF + 1.1), 0, 0, "Walnut-")
	end
	bench:stand(STAIRS.Width + 4.4, 4.4, 0.9, 0, 11.4, 0, "Walnut", { Drawn = true })
	bench:stand(STAIRS.Width + 5, 0.5, 1.5, 0, 15.8, 0, "Brass", DRAWN)
	local board = bench:stand(STAIRS.Width + 3.4, 3.6, 1.1, 0, 11.8, 0, "Felt", DRAWN)
	local plate = bench:stand(13, 1.5, 1, 0, 9.8, 0, "Ivory", DRAWN)
	for _, face in { Enum.NormalId.Front, Enum.NormalId.Back } do
		Signs.write(board, face, "SUBWAY", { Color = "Ivory", Fill = 0.88 })
		Signs.write(plate, face, PLAN.Name, { Fill = 0.8 })
	end
end

-- The bench stands at the edge of the street; the stairs go down towards -z.
local function outside(bench: Bench)
	local open = STAIRS.Apron + STAIRS.Open
	bench:slab(STAIRS.Width + 2, STAIRS.Apron, 0, -STAIRS.Apron / 2, 0, "Ivory--", PLAIN)
	for side = -1, 1, 2 do
		local x = side * (HALF + STAIRS.Wall / 2)
		bench:stand(STAIRS.Wall, PARAPET - 0.4, open - 2.6, x, -0.1, -open / 2 - 1.3, "Walnut")
		bench:stand(STAIRS.Wall + 0.5, 0.4, open - 2.6, x, PARAPET - 0.5, -open / 2 - 1.3, "Maple", { Shadow = false })
		pawn(bench:at(side * (HALF + 1.1), 0, -1.3))
	end
	bench:stand(STAIRS.Width + 2, PARAPET - 0.4, STAIRS.Wall, 0, -0.1, -open - 0.5, "Walnut")
	bench:stand(STAIRS.Width + 2.5, 0.4, STAIRS.Wall + 0.5, 0, PARAPET - 0.5, -open - 0.5, "Maple", { Shadow = false })
	sign(bench:at(0, 0, -0.5))
	-- Across the edge of the table, read on the way down.
	local lintel = bench:stand(STAIRS.Width, 5.4, 0.5, 0, -6, -open + 0.1, "Ivory", { Shadow = false })
	Signs.write(lintel, Enum.NormalId.Back, string.upper(PLAN.Name), { Fill = 0.62 })
	bench:stand(STAIRS.Width, 0.4, 0.8, 0, -6.4, -open + 0.2, "Brass", DRAWN)
end

-- Where the stairs lead, for whoever looks for a way up. The bench looks at the reader.
local function wayUp(bench: Bench, high: number, words: string)
	bench:stand(17, 3.6, 0.6, 0, high, 0, "Walnut", DRAWN)
	local board = bench:stand(16.4, 3, 0.4, 0, high + 0.3, -0.2, "Ebony", DRAWN)
	Signs.write(board, Enum.NormalId.Front, string.upper(words), { Color = "Lamp", Glow = true, Fill = 0.7 })
end

-- In the hall: a stairwell that hangs from the ceiling, and free steps from there on.
local function free(town: Bench, way: WaysDown.WayDown)
	local first = way.Flights[1]
	local turn = turnOf(first.Way)
	local own = town:at(first.X, first.Y, first.Z, turn)
	Stairs.well(own, STAIRS.Covered)
	Stairs.trim(own, 2, STAIRS.Covered)
	Stairs.dark(own, DARK_AT, -DARK_AT, PLAN.Ceiling)
	local covered = STAIRS.Covered - STAIRS.Open
	own:stand(STAIRS.Width, 0.4, covered, 0, PLAN.Ceiling, -STAIRS.Open - covered / 2, "Ink", { Shadow = true })
	for _, flight in way.Flights do
		local bench = town:at(flight.X, flight.Y, flight.Z, turn)
		local isLast = flight == way.Flights[#way.Flights]
		Stairs.steps(bench, flight.Steps, isLast)
		-- The last ones end inside the posts at their foot.
		local to = if isLast then flight.Run - 1.4 else flight.Run
		Stairs.balustrades(bench, if flight == first then STAIRS.Covered else 0, to)
	end
	-- One pier, where the last of the ceiling is left behind.
	local y = first.Y - STAIRS.Covered / first.Run * first.Drop - Stairs.Under
	own:stand(STAIRS.Width - 4, y - PLAN.Floor, 3, 0, PLAN.Floor, -STAIRS.Covered + 2, "Ivory-", PLAIN)
	local last = way.Flights[#way.Flights]
	local foot = town:at(last.X, PLAN.Floor, last.Z, turn):at(0, 0, -last.Run - 0.5)
	for side = -1, 1, 2 do
		foot:stand(1.4, 12.6, 1.4, side * (HALF + STAIRS.Wall / 2), 0, 0, "Walnut-", { Shadow = false })
	end
	wayUp(foot, 9, way.Plan.Leads)
	if way.Bridge then
		local landing = way.Floors[1]
		local box = landing.Box
		town:stand(
			box[3] - box[1],
			2,
			box[4] - box[2],
			(box[1] + box[3]) / 2,
			landing.Y - 2,
			(box[2] + box[4]) / 2,
			"Maple",
			{ Shadow = true, Material = Enum.Material.WoodPlanks }
		)
		Bridge.from(town:at(0, PLAN.Floor, 0), way.Bridge.X, way.Bridge.Side, box)
	end
end

-- Through the table, in one line, out of the wall of the hall.
local function walled(town: Bench, way: WaysDown.WayDown)
	local flight = way.Flights[1]
	local bench = town:at(flight.X, flight.Y, flight.Z, turnOf(flight.Way))
	local wall = if flight.Way[2] > 0 then PLAN.Hall[2] else PLAN.Hall[4]
	local inside = math.abs(wall - flight.Z)
	Stairs.steps(bench, flight.Steps, true)
	Stairs.well(bench, STAIRS.Open)
	Stairs.tube(bench, STAIRS.Open, inside - 0.3) -- not flush with the wall of the hall
	Stairs.trim(bench, 2, inside)
	Stairs.dark(bench, DARK_AT, -DARK_AT, PLAN.Ceiling)
	Stairs.balustrades(bench, inside, flight.Run)
	local high = flight.Y - inside / flight.Run * flight.Drop + STAIRS.Headroom
	wayUp(bench:at(0, high, -inside), 1.6, way.Plan.Leads)
	Tiles.lamp(bench:at(0, high - 1.4, -inside + 1.4), 12, 0)
end

-- Two flights with a landing between them, and a corridor to the hall. `deep`: a bench for what nobody on the table sees.
local function corner(town: Bench, deep: Bench, way: WaysDown.WayDown)
	local first, second = way.Flights[1], way.Flights[2]
	local down = town:at(first.X, first.Y, first.Z, turnOf(first.Way))
	Stairs.steps(down, first.Steps, false)
	Stairs.well(down, STAIRS.Open)
	Stairs.tube(down, STAIRS.Open, first.Run)
	Stairs.trim(down, 2, first.Run)

	local landing, corridor = way.Floors[1], way.Floors[2]
	local box = landing.Box
	local x, z = (box[1] + box[3]) / 2, (box[2] + box[4]) / 2
	local corner = town:at(x, landing.Y, z, turnOf(first.Way))
	Tiles.floor(corner, { -HALF, -HALF, HALF, HALF }, 0, 1)
	corner:stand(STAIRS.Width + 2, 1, STAIRS.Width + 2, 0, STAIRS.Headroom, 0, "Ivory--", PLASTER)
	-- Opposite to where one comes from, and opposite to where one goes to.
	Tiles.clad(corner:at(0, 0, -HALF, 180), STAIRS.Width + 2, STAIRS.Headroom, 0, 0)
	Tiles.clad(town:at(x, landing.Y, z, turnOf(second.Way)):at(0, 0, HALF), STAIRS.Width + 2, STAIRS.Headroom, 0, 0)
	Tiles.lamp(corner, 10, STAIRS.Headroom - 2)

	local on = deep:at(second.X, second.Y, second.Z, turnOf(second.Way))
	Stairs.steps(on, second.Steps, false)
	Stairs.tube(on, 0, second.Run)
	Stairs.trim(on, 1, second.Run)
	local dark = town:at(second.X, second.Y, second.Z, turnOf(second.Way))
	Stairs.dark(dark, 0.3, 0, STAIRS.Headroom)

	local hall = corridor.Box
	local long, middle = hall[4] - hall[2], (hall[2] + hall[4]) / 2
	local own = deep:at(x, corridor.Y, middle)
	Tiles.floor(own, { -HALF, -long / 2, HALF, long / 2 }, 0, 1)
	own:stand(STAIRS.Width + 2, 1, long, 0, STAIRS.Headroom, 0, "Ivory--", PLASTER)
	for side = -1, 1, 2 do
		Tiles.wall(own:at(side * HALF, 0, 0, 90 * side), -long / 2, long / 2, {})
	end
	Tiles.lamp(own:at(0, 0, 0, 90), 12, STAIRS.Headroom - 2)
	local wall = if second.Way[2] < 0 then PLAN.Hall[4] else PLAN.Hall[2]
	wayUp(deep:at(x, corridor.Y, wall, turnOf(second.Way)), STAIRS.Headroom + 1.6, way.Plan.Leads)
end

-- y = 0 of both benches is the table.
return function(town: Bench, deep: Bench, way: WaysDown.WayDown)
	local street = way.Plan.Street
	outside(town:at(street[1], 0, street[2], turnOf(way.Plan.Way)))
	if way.Plan.Turn then
		corner(town, deep, way)
	elseif way.Plan.Walled then
		walled(town, way)
	else
		free(town, way)
	end
end

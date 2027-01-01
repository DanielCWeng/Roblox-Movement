--!strict
--[[
	A way down: on the street a matchbox sleeve with stairs in it, as wide as a street, and a roof one can fight on; it stands
	against the wall of a house. Below it some stairs hang free in the hall, others run through the table and come out of a
	wall (Config.Place.Subway.Entrances, Core/WaysDown).
]]

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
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
local GLOW: Bench.Options = { Drawn = true, Shadow = false, Material = Enum.Material.Neon }
local DARK_AT = 44 -- studs of run: deeper than anybody on the street looks

-- Degrees that turn a bench so that it looks along a way.
local function turnOf(way: { number }): number
	return math.deg(math.atan2(-way[1], -way[2]))
end

-- The bench stands at the edge of the street; the stairs go down towards -z.
local function sleeve(bench: Bench)
	local plan = STAIRS.Sleeve
	local open = STAIRS.Apron + STAIRS.Open
	local long, wide = open + STAIRS.Wall, STAIRS.Width + STAIRS.Wall * 2
	bench:slab(wide, STAIRS.Apron, 0, -STAIRS.Apron / 2, 0, "Ivory--", PLAIN)
	local box = bench:brittle({ Look = "Wood" })
	for side = -1, 1, 2 do
		local x = side * (HALF + STAIRS.Wall / 2)
		box:stand(STAIRS.Wall, plan.Inside + 0.1, long, x, -0.1, -long / 2, "Flag--", PLASTER)
		-- What one strikes a match on, and what is in it.
		local face = box:at(side * (wide / 2 + 0.04), 0, -long / 2, 90 * -side)
		face:stand(long - 2, 1.4, 0.1, 0, 0.8, 0, "Walnut--", DRAWN)
		local name = face:stand(22, 4, 0.1, 0, 3.1, 0, "Ivory", DRAWN)
		Signs.write(name, Enum.NormalId.Front, "SUBWAY", { Color = "Flag--", Fill = 0.94 })
	end
	box:stand(STAIRS.Width, plan.Inside + 0.1, STAIRS.Wall, 0, -0.1, -long + STAIRS.Wall / 2, "Flag--", PLASTER)
	box:stand(wide, plan.Roof - plan.Inside, long, 0, plan.Inside, -long / 2, "Flag--", PLASTER)
	local label = box:slab(wide - 3, long - 4, 0, -long / 2, plan.Roof + 0.04, "Ivory", DRAWN)
	Signs.write(label, Enum.NormalId.Top, string.upper(PLAN.Name), { Fill = 0.5, Lines = 2 })
	-- Over the way in, for whoever looks for it from far away. Nobody bumps into it.
	local front = box:stand(wide + 0.4, 2.6, 0.5, 0, plan.Roof - 2.5, 0.2, "Ebony", DRAWN)
	Signs.write(front, Enum.NormalId.Back, "SUBWAY", { Color = "Lamp", Glow = true, Fill = 0.9 })
	box:stand(STAIRS.Width - 2, 0.2, 0.8, 0, plan.Inside - 0.2, -8, "Lamp", GLOW)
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
		if isLast then
			Stairs.toe(bench, flight.Run)
		end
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
	Stairs.toe(bench, flight.Run)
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
	sleeve(town:at(street[1], 0, street[2], turnOf(way.Plan.Way)))
	if way.Plan.Turn then
		corner(town, deep, way)
	elseif way.Plan.Walled then
		walled(town, way)
	else
		free(town, way)
	end
end

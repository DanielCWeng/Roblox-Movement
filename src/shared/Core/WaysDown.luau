--!strict
--[[
	WaysDown: how the stairs of the subway run, worked out from Config.Place.Subway: where the table has holes, every flight,
	landing and corridor, and where a wall of the hall has to be open. Whoever builds, tests or asks where somebody is
	uses the same numbers. Pure module. Boxes are { from x, from z, to x, to z }.
]]

local Place = require("../Config/Place")

export type Box = { number }
-- X, Y, Z: the middle of its upper edge. It goes down along Way ({ x, z }).
export type Flight = { X: number, Y: number, Z: number, Way: { number }, Steps: number, Drop: number, Run: number }
export type Floor = { Box: Box, Y: number, Kind: string } -- "Landing" or "Corridor"
export type WayDown = {
	Plan: any, -- its line in Config.Place.Subway.Entrances
	Flights: { Flight },
	Floors: { Floor },
	Hole: Box, -- in the table, walls included
	Pit: Box, -- what of the street it takes: hole, apron and parapet
	Bridge: { X: number, Side: number }?, -- where a bridge begins at it, on which side of the track
}

local PLAN = Place.Subway
local STAIRS = PLAN.Stairs
local HALF = STAIRS.Width / 2

local WaysDown = {}

-- A box from one distance along a way to another, so wide to both sides of its middle line.
function WaysDown.strip(x: number, z: number, way: { number }, from: number, to: number, half: number): Box
	local ax, az = x + way[1] * from, z + way[2] * from
	local bx, bz = x + way[1] * to, z + way[2] * to
	local wx, wz = math.abs(way[2]) * half, math.abs(way[1]) * half
	return { math.min(ax, bx) - wx, math.min(az, bz) - wz, math.max(ax, bx) + wx, math.max(az, bz) + wz }
end

local function flight(x: number, y: number, z: number, way: { number }, drop: number): Flight
	local steps = math.round(drop / STAIRS.Rise)
	return { X = x, Y = y, Z = z, Way = way, Steps = steps, Drop = drop, Run = steps * STAIRS.Tread }
end

local function wayDown(plan: any): WayDown
	local way = plan.Way
	local sx, sz = plan.Street[1], plan.Street[2]
	local x, z = sx + way[1] * STAIRS.Apron, sz + way[2] * STAIRS.Apron
	local walls = HALF + STAIRS.Wall
	local own: WayDown = {
		Plan = plan,
		Flights = {},
		Floors = {},
		Hole = WaysDown.strip(x, z, way, 0, STAIRS.Open, walls),
		Pit = WaysDown.strip(sx, sz, way, 0, STAIRS.Apron + STAIRS.Open + STAIRS.Wall, walls),
		Bridge = nil,
	}
	local deep = -PLAN.Floor
	if plan.Turn then
		local first = flight(x, 0, z, way, deep / 2)
		local lx, lz = x + way[1] * first.Run, z + way[2] * first.Run
		local landing = WaysDown.strip(lx, lz, way, 0, STAIRS.Width, HALF)
		-- From the middle of the landing to its edge, and down from there.
		local cx, cz = lx + way[1] * HALF, lz + way[2] * HALF
		local turn = plan.Turn
		local second = flight(cx + turn[1] * HALF, -deep / 2, cz + turn[2] * HALF, turn, deep / 2)
		local footZ = second.Z + turn[2] * second.Run
		local wall = if turn[2] < 0 then PLAN.Hall[4] else PLAN.Hall[2]
		own.Flights = { first, second }
		own.Floors = {
			{ Kind = "Landing", Y = -deep / 2, Box = landing },
			{
				Kind = "Corridor",
				Y = PLAN.Floor,
				Box = { cx - HALF, math.min(footZ, wall), cx + HALF, math.max(footZ, wall) },
			},
		}
	elseif plan.Bridge then
		local first = flight(x, 0, z, way, deep - PLAN.Bridges.Height)
		local lx = x + way[1] * first.Run
		local footX = lx + way[1] * STAIRS.Landing
		own.Flights = { first, flight(footX, PLAN.Floor + PLAN.Bridges.Height, z, way, PLAN.Bridges.Height) }
		own.Floors = {
			{
				Kind = "Landing",
				Y = PLAN.Floor + PLAN.Bridges.Height,
				Box = WaysDown.strip(lx, z, way, 0, STAIRS.Landing, HALF),
			},
		}
		own.Bridge = { X = (lx + footX) / 2, Side = math.sign(z - PLAN.Line.Z) }
	else
		own.Flights = { flight(x, 0, z, way, deep) }
	end
	return own
end

local all: { WayDown } = {}
for _, plan in PLAN.Entrances do
	table.insert(all, wayDown(plan))
end

function WaysDown.all(): { WayDown }
	return all
end

-- The box of a flight: from its upper edge to its foot.
function WaysDown.boxOf(one: Flight): Box
	return WaysDown.strip(one.X, one.Z, one.Way, 0, one.Run, HALF)
end

-- The height of the steps under a place, also a little past either end.
function WaysDown.stepsAt(one: Flight, x: number, z: number): number
	local along = (x - one.X) * one.Way[1] + (z - one.Z) * one.Way[2]
	return one.Y - math.clamp(along / one.Run, 0, 1) * one.Drop
end

return WaysDown

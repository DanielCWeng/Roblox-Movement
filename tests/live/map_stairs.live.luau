--[[
	The ways down, walked by a player's own body with W pressed: down and up again without a stop. And the one place the
	Walker's grid is too coarse for: the table in the Cold Room, which one simply steps off.
	map_ways asks where one could get to; this one goes there.
]]

local roblox = require("@lune/roblox")

local Place = require("../../src/shared/Config/Place")
local Runner = require("./Runner")

local Vector3 = roblox.Vector3

local FLAT = Vector3.new(1, 0, 1)
local THERE = 3 -- studs from a point that count as having reached it
local OFF = 4.5 -- and how far off it in height one may be then: the stairs are at 45 degrees
local STANDS = 4 -- studs per second: slower is a stop
local LONGEST_STOP = 12 -- frames
local MOST = 16 -- seconds for one way
local TABLE_HIGH = 3.1

-- The middle of every flight's ends, from the street to the hall.
local function pathOf(way: any): { any }
	local street, along = way.Plan.Street, way.Plan.Way
	local list = { Vector3.new(street[1] - along[1] * 6, 0, street[2] - along[2] * 6) }
	for _, flight in way.Flights do
		local x, z = flight.Way[1], flight.Way[2]
		local far = flight.Run + 3
		table.insert(list, Vector3.new(flight.X + x, flight.Y - 1, flight.Z + z))
		table.insert(list, Vector3.new(flight.X + x * far, flight.Y - flight.Drop, flight.Z + z * far))
	end
	return list
end

local function backwards(list: { any }): { any }
	local other = {}
	for i = #list, 1, -1 do
		table.insert(other, list[i])
	end
	return other
end

return function(T: any)
	local runner = Runner.new({
		ping = 0.05,
		set = { "Place.Express.EverySeconds=100000", "Place.Subway.EverySeconds=100000" },
	})

	-- Keeps W pressed and looks at one point after the other. Returns the longest stop, and the whole way, in frames.
	local function walk(points: { any }): (number, number)
		runner:start(points[1], (points[2] - points[1]) * FLAT)
		runner:script(`0 W:{MOST}`)
		local frames, stop, longest, last = 0, 0, 0, runner:feet()
		for i = 2, #points do
			while true do
				local to = (points[i] - runner:feet()) * FLAT
				if to.Magnitude < THERE then
					break
				end
				runner.look = to.Unit
				runner:around(runner:feet())
				runner:frame()
				frames += 1
				local feet = runner:feet()
				stop = if (feet - last).Magnitude * 60 < STANDS then stop + 1 else 0
				longest, last = math.max(longest, stop), feet
				assert(frames < MOST * 60, `at {feet} on the way to {points[i]}`)
			end
			T.near(runner:feet().Y, points[i].Y, OFF, `the height at {points[i]}`)
		end
		return longest, frames
	end

	for i, way in runner.stage:module(runner.player, "WaysDown").all() do
		T.it(`the stairs from {way.Plan.Leads} ({i}), down and up`, function()
			local path = pathOf(way)
			for name, points in { down = path, up = backwards(path) } do
				local stop, frames = walk(points)
				print(string.format("  %s: %s in %.1f s", way.Plan.Leads, name, frames / 60))
				T.truthy(stop <= LONGEST_STOP, `stands still for {stop} frames`)
			end
		end)
	end

	T.it("from the table in the Cold Room one steps off, whichever way", function()
		local at = Place.Districts.ColdHall.At
		for _, look in { Vector3.xAxis, -Vector3.xAxis, Vector3.zAxis, -Vector3.zAxis } do
			runner:start(Vector3.new(at[1], TABLE_HIGH, at[2] + Place.ColdRoom.Table), look)
			runner:script("0 W:1.6, 1 A:0.9") -- two of the ways end on a chair, which one leaves sideways
			local lowest = math.huge
			for _ = 1, 125 do
				runner:frame()
				lowest = math.min(lowest, runner:feet().Y)
			end
			T.truthy(lowest < 1, `towards {look}: never lower than {lowest}`)
		end
	end)

	T.it("nothing went wrong on the way", function()
		T.eq(runner.client.errors, 0)
	end)
end

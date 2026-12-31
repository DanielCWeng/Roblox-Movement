local Clockwork = require("../../src/shared/Core/Clockwork")
local Feel = require("../../src/shared/Config/Feel")
local Place = require("../../src/shared/Config/Place")
local Regions = require("../../src/shared/Core/Regions")
local WaysDown = require("../../src/shared/Core/WaysDown")

local STREET = Place.Street

local function edges(district)
	return district.At[1] - district.Size[1] / 2,
		district.At[2] - district.Size[2] / 2,
		district.At[1] + district.Size[1] / 2,
		district.At[2] + district.Size[2] / 2
end

return function(T)
	T.describe("The map plan", function()
		T.it("leaves room to fight between a house and anything else", function()
			for a, one in Place.Districts do
				for b, two in Place.Districts do
					if a < b then
						local ax, az, aX, aZ = edges(one)
						local bx, bz, bX, bZ = edges(two)
						local gap = math.max(ax - bX, bx - aX, az - bZ, bz - aZ)
						local least = if one.Open and two.Open then 0 else STREET
						T.truthy(gap >= least, `{a} and {b} are {gap} apart`)
					end
				end
			end
		end)
		T.it("keeps the streets free of houses, right through from rim to rim", function()
			local streets = Place.Streets
			T.eq(streets[1].From, Place.Board.Squares * Place.Board.SquareSize / 2 + Place.Board.FrameWidth)
			T.eq(streets[#streets].To, Place.Table.HalfSize)
			T.truthy(streets[1].To - streets[1].From >= 40)
			for i, street in streets do
				T.truthy(street.To - street.From >= STREET, `street {i} is narrow`)
				for name, district in Place.Districts do
					local x, z, X, Z = edges(district)
					for _, side in { { x, X }, { -X, -x }, { z, Z }, { -Z, -z } } do
						local clear = side[1] >= street.To or side[2] <= street.From
						T.truthy(district.Open or clear, `{name} stands on street {i}`)
					end
				end
			end
		end)
		T.it("has a town around the Board: two rings of houses of different heights, under the Tower", function()
			local inner, outer = 0, 0
			for name, district in Place.Districts do
				if district.Open then
					continue
				end
				local out = math.max(math.abs(district.At[1]), math.abs(district.At[2])) > Place.Streets[2].From
				inner += if out then 0 else 1
				outer += if out then 1 else 0
				T.truthy(name == "ClockTower" or district.Top < Place.Districts.ClockTower.Top + Place.Tower.King, name)
			end
			T.truthy(inner >= 5 and outer >= 14, `{inner} and {outer} houses`)
		end)
		T.it("hangs every bridge from roof to roof over a street", function()
			for i, span in Place.Spans.All do
				for _, stop in { span.From, span.To } do
					local over = false
					for _, district in Place.Districts do
						local x, z, X, Z = edges(district)
						local on = stop[1] > x - 8 and stop[1] < X + 8 and stop[2] > z - 8 and stop[2] < Z + 8
						over = over or on
					end
					T.truthy(over, `bridge {i} ends in the air at {stop[1]}, {stop[2]}`)
				end
				T.truthy(span.Y >= 16, `bridge {i} hangs into the street`)
			end
		end)
		T.it("keeps districts on the table and off the rails", function()
			local rail = Place.Express
			for name, district in Place.Districts do
				local x, z, X, Z = edges(district)
				local half = Place.Table.HalfSize
				T.truthy(math.min(x, z) >= -half and math.max(X, Z) <= half, `{name} hangs over the rim`)
				for side = -1, 1, 2 do
					local track = side * rail.X
					T.truthy(X < track - rail.HalfWidth or x > track + rail.HalfWidth, `{name} is on the rails`)
				end
			end
		end)
		T.it("spawns nobody in a building, on the rails or off the table", function()
			for i, spawn in Place.Spawns do
				for name, district in Place.Districts do
					local x, z, X, Z = edges(district)
					local inside = spawn[1] > x - 4 and spawn[1] < X + 4 and spawn[2] > z - 4 and spawn[2] < Z + 4
					T.falsy(inside, `spawn {i} is in {name}`)
				end
				T.truthy(
					math.abs(math.abs(spawn[1]) - Place.Express.X) > Place.Express.HalfWidth + 8,
					`spawn {i} is near the rails`
				)
				T.truthy(math.max(math.abs(spawn[1]), math.abs(spawn[2])) < Place.Table.HalfSize - 8, `spawn {i}`)
			end
		end)
	end)

	T.describe("The subway's plan", function()
		local plan = Place.Subway
		local hall = plan.Hall
		local high = plan.Ceiling - plan.Floor
		local function apart(a: { number }, b: { number }): number
			return math.max(a[1] - b[3], b[1] - a[3], a[2] - b[4], b[2] - a[4])
		end
		-- Over the steps of a flight at this place: how high they are.
		local function footOf(way): WaysDown.Flight
			return way.Flights[#way.Flights]
		end
		T.it(
			"is one hall under the middle of the town, high and wide, with room to fight on both sides of the track",
			function()
				T.truthy(hall[3] - hall[1] >= 400, "it is short")
				T.truthy(plan.Vault.Crown >= 45 and plan.Vault.Aisle >= 45 and plan.Vault.Crown < high)
				for _, wall in { -hall[2], hall[4] } do
					local deep = wall - math.abs(plan.Line.Z) - plan.Line.HalfWidth
					T.truthy(deep >= 60, `a platform is only {deep} deep`)
				end
			end
		)
		T.it("has wide stairs all over the table, clear of spawns, rails, the Board and the pawns", function()
			local ways = WaysDown.all()
			T.truthy(#ways >= 4 and plan.Stairs.Width >= 16)
			T.truthy(plan.Stairs.Rise <= Feel.Walk.StepUp, "a step is too high to be walked up")
			local spawns = table.clone(Place.Spawns)
			table.insert(spawns, Place.FirstSpawn)
			local x, z, X, Z = edges(Place.Districts.Board)
			for i, way in ways do
				local own = way.Pit
				for k, spawn in spawns do
					local point = { spawn[1], spawn[2], spawn[1], spawn[2] }
					T.truthy(apart(own, point) >= 12, `entrance {i} is {apart(own, point)} from spawn {k}`)
				end
				T.truthy(apart(own, { x, z, X, Z }) >= STREET, `entrance {i} is at the Board`)
				for side = -1, 1, 2 do
					local track = side * Place.Express.X
					T.truthy(own[1] > track + 10 or own[3] < track - 10, `entrance {i} is on the rails`)
				end
				for name, district in Place.Districts do
					T.truthy(apart(own, { edges(district) }) >= 0, `entrance {i} is in {name}`)
				end
				for _, pawn in Place.Throwables.At do
					local point = { pawn[1], pawn[2], pawn[1], pawn[2] }
					T.truthy(pawn[3] or apart(own, point) >= 4, `a pawn stands in entrance {i}`)
				end
				for k, other in ways do
					T.truthy(i == k or apart(own, other.Pit) >= 60, `entrances {i} and {k} are neighbours`)
				end
			end
			for k, spawn in spawns do
				local nearest = math.huge
				for _, way in ways do
					local street = way.Plan.Street
					nearest = math.min(nearest, math.sqrt((street[1] - spawn[1]) ^ 2 + (street[2] - spawn[2]) ^ 2))
				end
				T.truthy(nearest <= 155, `from spawn {k} it is {nearest} studs to the subway`)
			end
		end)
		T.it("leads every flight of stairs down to the platforms, and never onto the track", function()
			for i, way in WaysDown.all() do
				local foot = footOf(way)
				T.near(foot.Y - foot.Drop, plan.Floor, 1e-6, `entrance {i}`)
				local x, z = foot.X + foot.Way[1] * foot.Run, foot.Z + foot.Way[2] * foot.Run
				T.truthy(math.abs(x) < hall[3] - 5, `entrance {i} ends in the end wall`)
				T.truthy(math.abs(z) - plan.Stairs.Width / 2 > plan.Line.HalfWidth, `entrance {i} ends on the track`)
				for _, flight in way.Flights do
					T.near(flight.Steps * plan.Stairs.Rise, flight.Drop, 1e-6, "steps of different heights")
				end
			end
		end)
		T.it("knows how high the steps are, so that nobody on top of their ceiling counts as inside", function()
			for i, way in WaysDown.all() do
				for _, flight in way.Flights do
					for _, share in { 0, 0.5, 1 } do
						local x = flight.X + flight.Way[1] * flight.Run * share
						local z = flight.Z + flight.Way[2] * flight.Run * share
						local steps = flight.Y - flight.Drop * share
						T.near(WaysDown.stepsAt(flight, x, z), steps, 1e-6, `entrance {i}`)
					end
					local beyond = flight.Run + 5
					local x, z = flight.X + flight.Way[1] * beyond, flight.Z + flight.Way[2] * beyond
					T.near(WaysDown.stepsAt(flight, x, z), flight.Y - flight.Drop, 1e-6, "past the last step")
				end
			end
		end)
		T.it("touches neither the drawer nor the duel boards nor the domains", function()
			local at, size = Place.Drawer.At, Place.Drawer.Size
			local drawer = {
				at[1] - size[1] / 2 - 1,
				at[3] - size[3] / 2 - 1,
				at[1] + size[1] / 2 + 1,
				at[3] + size[3] / 2 + 1,
			}
			local lost = plan.LostProperty
			local back = hall[4] + lost.Deep + lost.Size[2]
			local areas = { hall, { lost.X - lost.Size[1] / 2, hall[4], lost.X + lost.Size[1] / 2, back } }
			for _, way in WaysDown.all() do
				for _, flight in way.Flights do
					table.insert(areas, WaysDown.boxOf(flight))
				end
				for _, floor in way.Floors do
					table.insert(areas, floor.Box)
				end
			end
			for _, area in areas do
				T.truthy(apart(area, drawer) > 0, "digs into the drawer")
				T.truthy(math.max(-area[1], -area[2], area[3], area[4]) < Place.Table.HalfSize, "sticks out")
			end
			T.truthy(Place.Rescue.RoomWithin > Place.Rescue.Slack, "whoever slips through a wall counts as fallen")
			T.truthy(Place.DuelBoards.First[2] > 0 and Place.DomainSlots.First[2] > 0, "they have come down")
		end)
		T.it("lets the train through its tunnels and under the bridges, and people onto its roof", function()
			local train = plan.Train
			T.truthy(train.Height < plan.Tunnel.Height)
			T.truthy(train.Width / 2 < plan.Line.HalfWidth)
			T.truthy(plan.Bridges.Height - 1.2 > train.Height, "it takes the bridges along")
			T.truthy(plan.Bridges.Height - train.Height < 6, "too far down to jump")
			T.truthy(plan.Bridges.Half > plan.Line.HalfWidth, "a bridge stands on the track")
		end)
	end)

	T.describe("The clockwork", function()
		local subway = Place.Subway
		T.it("sends the subway through the whole hall, every second time the other way, and gives a warning", function()
			local every, lasts = subway.EverySeconds, Clockwork.subwaySeconds()
			T.truthy(lasts < every / 5, "it is there too often")
			local behind = subway.Hall[3] + subway.Tunnel.Deep + subway.Train.Length / 2
			for number = 70, 71 do
				local start = number * every
				local first, last = Clockwork.subway(start + 0.001), Clockwork.subway(start + lasts - 0.001)
				T.truthy(first.Running and last.Running)
				T.near(math.abs(first.X), behind, 0.5, "seen to appear")
				T.near(last.X, -first.X, 0.5, "seen to vanish")
				T.eq(first.Direction, math.sign(last.X - first.X))
				T.eq(first.Direction, if number % 2 == 0 then 1 else -1)
				T.truthy(Clockwork.subway(start - 0.1).Warning)
				T.eq(Clockwork.subway(start - 0.1).Number, first.Number)
				T.falsy(Clockwork.subway(start - subway.WarnSeconds - 0.1).Warning)
				T.falsy(Clockwork.subway(start + lasts + 0.1).Running)
			end
			local middle = Clockwork.subway(70 * every + lasts / 2)
			T.near(middle.X, 0, 0.01)
			T.near(Clockwork.subway(70 * every - 9).Until, 9, 1e-6)
		end)
		local express, pendulum, weights = Place.Express, Place.Pendulum, Place.TowerWeights
		T.it("sends the Express round: from rim to rim, and the next one back on the other track", function()
			local directions = {}
			for number = 100, 101 do
				local start = number * express.EverySeconds
				local first = Clockwork.express(start + 0.01)
				local last = Clockwork.express(start + Clockwork.expressSeconds() - 0.01)
				T.truthy(first.Running and last.Running)
				T.truthy(math.abs(first.Z) > express.ToZ and math.abs(last.Z) > express.ToZ, "seen to appear or vanish")
				T.near(math.abs(last.Z - first.Z), Clockwork.expressSeconds() * express.Speed, 5)
				T.eq(first.Direction, math.sign(last.Z - first.Z))
				table.insert(directions, first.Direction)
				T.eq(first.X, first.Direction * express.X)
				T.eq(Clockwork.expressUntil(first, first.X), 0)
				T.near(Clockwork.expressUntil(first, -first.X), express.EverySeconds, 0.1)
			end
			T.eq(directions[1], -directions[2])
		end)
		T.it("warns before it comes, never while nothing comes", function()
			local start = 40 * express.EverySeconds
			T.truthy(Clockwork.express(start - express.WarnSeconds + 0.1).Warning)
			T.falsy(Clockwork.express(start - express.WarnSeconds - 0.1).Warning)
			T.falsy(Clockwork.express(start - 1).Running)
			T.near(Clockwork.express(start - 7).Until, 7, 1e-6)
		end)
		T.it("lets the pendulum swing through the arch and not through its walls", function()
			local widest, lowest = 0, math.huge
			for i = 0, 400 do
				local x, y = Clockwork.bob(1000 + i / 400 * pendulum.EverySeconds)
				widest, lowest = math.max(widest, math.abs(x)), math.min(lowest, y)
			end
			T.near(widest, 5, 0.6)
			T.truthy(lowest > 3 and lowest < 6, `{lowest} over the street: a body is 5 high`)
		end)
		T.it("the server knows how high the weights are, and that there is none beside them", function()
			local tower, start = Place.Districts.ClockTower.At, 40 * express.EverySeconds
			local x, z = tower[1] + weights.At[1], tower[2] + weights.At[2]
			T.near(Clockwork.weightAt(start, x, z) :: number, weights.Low, 0.01)
			T.near(Clockwork.weightAt(start + weights.UpSeconds + 1, x, z) :: number, weights.High, 0.01)
			T.near(Clockwork.weightAt(start, x, tower[2] - weights.At[2]) :: number, weights.High, 0.01)
			T.eq(Clockwork.weightAt(start, x, tower[2]), nil)
		end)
		T.it("moves a weight up, lets it stay, and has both back before the next Express", function()
			local start = 9 * express.EverySeconds
			T.near(Clockwork.weight(start), 0, 0.01)
			T.near(Clockwork.weight(start + weights.UpSeconds + 1), 1, 0.01)
			T.near(Clockwork.weight(start + express.EverySeconds - 1), 0, 0.01)
			local before = Clockwork.weight(start)
			for i = 1, 60 * weights.UpSeconds do
				local now = Clockwork.weight(start + i / 60)
				local speed = math.abs(now - before) * (weights.High - weights.Low) * 60
				T.truthy(speed < 20, `the weight moves at {speed} studs per second`)
				before = now
			end
		end)
	end)

	T.describe("Regions", function()
		T.it("know every district and the streets between them", function()
			for key, district in Place.Districts do
				T.eq(Regions.at(district.At[1], district.At[2]), key)
			end
			for _, spawn in Place.Spawns do
				T.eq(Regions.at(spawn[1], spawn[2]), "Outside")
			end
			local beside = Place.Streets[1].From + 2
			T.eq(Regions.at(beside, 0), "Outside")
			T.eq(Regions.at(beside, 0, 4), "Board")
		end)
	end)
end

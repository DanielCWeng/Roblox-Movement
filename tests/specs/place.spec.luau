local Clockwork = require("../../src/shared/Core/Clockwork")
local Place = require("../../src/shared/Config/Place")
local Regions = require("../../src/shared/Core/Regions")

local STREET = 14

local function edges(district)
	return district.At[1] - district.Size[1] / 2,
		district.At[2] - district.Size[2] / 2,
		district.At[1] + district.Size[1] / 2,
		district.At[2] + district.Size[2] / 2
end

return function(T)
	T.describe("The map plan", function()
		T.it("leaves a street between any two districts", function()
			for a, one in Place.Districts do
				for b, two in Place.Districts do
					if a < b then
						local ax, az, aX, aZ = edges(one)
						local bx, bz, bX, bZ = edges(two)
						local gap = math.max(ax - bX, bx - aX, az - bZ, bz - aZ)
						T.truthy(gap >= STREET, `{a} and {b} are {gap} apart`)
					end
				end
			end
		end)
		T.it("keeps districts on the table and off the rails", function()
			local rail = Place.Express
			for name, district in Place.Districts do
				local x, z, X, Z = edges(district)
				local half = Place.Table.HalfSize
				T.truthy(math.min(x, z) >= -half + 8 and math.max(X, Z) <= half - 8, `{name} hangs over the rim`)
				T.truthy(X < rail.X - rail.HalfWidth or x > rail.X + rail.HalfWidth, `{name} is on the rails`)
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
					math.abs(spawn[1] - Place.Express.X) > Place.Express.HalfWidth + 8,
					`spawn {i} is near the rails`
				)
				T.truthy(math.max(math.abs(spawn[1]), math.abs(spawn[2])) < Place.Table.HalfSize - 8, `spawn {i}`)
			end
		end)
	end)

	T.describe("The subway's plan", function()
		local plan = Place.Subway
		-- What it is dug out of the table and what it needs below, as { x, z, X, Z }.
		local function pit(entrance): { number }
			local stairs = plan.Stairs
			local far = entrance.Street[1] + entrance.Way * (stairs.Apron + stairs.Run)
			local half = stairs.Width / 2 + stairs.Wall
			return {
				math.min(entrance.Street[1], far),
				entrance.Street[2] - half,
				math.max(entrance.Street[1], far),
				entrance.Street[2] + half,
			}
		end
		local function apart(a: { number }, b: { number }): number
			return math.max(a[1] - b[3], b[1] - a[3], a[2] - b[4], b[2] - a[4])
		end
		T.it("has three wide entrances far apart, clear of spawns, rails, the Board and the pawns", function()
			T.truthy(#plan.Entrances >= 3 and plan.Stairs.Width >= 16)
			local spawns = table.clone(Place.Spawns)
			table.insert(spawns, Place.FirstSpawn)
			local board = Place.Districts.Board
			for i, entrance in plan.Entrances do
				local own = pit(entrance)
				for k, spawn in spawns do
					local point = { spawn[1], spawn[2], spawn[1], spawn[2] }
					T.truthy(apart(own, point) >= 12, `entrance {i} is {apart(own, point)} from spawn {k}`)
				end
				local x, z, X, Z = edges(board)
				T.truthy(apart(own, { x, z, X, Z }) >= STREET, `entrance {i} is at the Board`)
				T.truthy(own[1] > Place.Express.X + 10 or own[3] < Place.Express.X - 10, `entrance {i} is on the rails`)
				for _, pawn in Place.Throwables.At do
					local point = { pawn[1], pawn[2], pawn[1], pawn[2] }
					T.truthy(pawn[3] or apart(own, point) >= 4, `a pawn stands in entrance {i}`)
				end
				for k, other in plan.Entrances do
					T.truthy(i == k or apart(own, pit(other)) >= 80, `entrances {i} and {k} are neighbours`)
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
			local line = plan.Line
			local areas = { { line.From, line.Z - line.HalfWidth - 24, line.To, line.Z + line.HalfWidth + 7 } }
			for _, station in plan.Stations do
				table.insert(areas, station.Box)
			end
			for _, entrance in plan.Entrances do
				table.insert(areas, entrance.Hall)
			end
			for _, area in areas do
				T.truthy(apart(area, drawer) > 0, "digs into the drawer")
				T.truthy(math.max(-area[1], -area[2], area[3], area[4]) < Place.Table.HalfSize, "sticks out")
			end
			T.truthy(Place.Rescue.RoomWithin > Place.Rescue.Slack, "whoever slips through a wall counts as fallen")
			T.truthy(Place.DuelBoards.First[2] > 0 and Place.DomainSlots.First[2] > 0, "they have come down")
		end)
		T.it("is high enough for the camera, and the train fits its tunnel", function()
			local train = plan.Train
			T.truthy(plan.Ceiling - plan.Floor >= 18)
			T.truthy(plan.Floor + train.Height < plan.Line.TunnelCeiling)
			T.truthy(train.Width / 2 < plan.Line.HalfWidth)
			for _, station in plan.Stations do
				T.truthy(
					station.X - train.Length / 2 > station.Box[1] and station.X + train.Length / 2 < station.Box[3]
				)
			end
		end)
	end)

	T.describe("The clockwork", function()
		local subway = Place.Subway
		T.it("sends the subway from station to station without a jump", function()
			local time = subway.Timetable
			local round = 2 * (time.StandSeconds + time.RideSeconds)
			local start = 50 * round
			local before = Clockwork.subway(start)
			T.truthy(before.Stands and before.Station == 1)
			T.eq(before.X, subway.Stations[1].X)
			for i = 1, round * 60 do
				local now = Clockwork.subway(start + i / 60)
				T.truthy(math.abs(now.X - before.X) < 0.8, `{(now.X - before.X) * 60} studs per second`)
				T.near((now.X - before.X) * 60, (now.Speed + before.Speed) / 2, 0.5)
				T.truthy(now.Doors == 0 or now.Speed == 0, "the doors are open on the way")
				if now.Stands and not before.Stands then
					T.truthy(before.Warning, "it came without a warning")
					T.eq(now.Station, before.Station)
				end
				before = now
			end
			T.eq(before.X, subway.Stations[1].X)
		end)
		T.it("knows when the next subway comes", function()
			local time = subway.Timetable
			T.eq(Clockwork.nextTrain(0, 1), 0)
			T.near(Clockwork.nextTrain(0, 2), time.StandSeconds + time.RideSeconds, 1e-6)
			local now = time.StandSeconds + 1
			T.near(Clockwork.nextTrain(now, 1), time.RideSeconds - 1 + time.StandSeconds + time.RideSeconds, 1e-6)
		end)
		local express, pendulum, weights = Place.Express, Place.Pendulum, Place.TowerWeights
		T.it("sends the Express from rim to rim, every second one the other way", function()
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
			T.eq(Regions.at(58, 0), "Outside")
			T.eq(Regions.at(58, 0, 4), "Board")
		end)
	end)
end

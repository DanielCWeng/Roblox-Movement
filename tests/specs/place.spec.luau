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

	T.describe("The clockwork", function()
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

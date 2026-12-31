local Config = require("../../src/shared/Config")
local SeeThrough = require("../../src/shared/Core/SeeThrough")

local function places(count: number, ...: number): { { number } }
	local list = {}
	for i = 1, count do
		list[i] = { ... }
	end
	return list
end

return function(T)
	T.describe("SeeThrough", function()
		T.it("nothing in front: nothing is hidden and nothing thinned", function()
			T.eq(SeeThrough.hidden(places(10), 1), 0)
			T.eq(SeeThrough.kept(places(10), 0.3, 0.1), 1)
		end)
		T.it("what hides less than the limit stays as it is", function()
			local list = places(10)
			list[1], list[2] = { 1 }, { 1 }
			T.eq(SeeThrough.kept(list, 0.25, 0.1), 1)
		end)
		T.it("one solid thing over everything is thinned to the limit", function()
			local kept = SeeThrough.kept(places(10, 1), 0.3, 0.1)
			T.truthy(math.abs(SeeThrough.hidden(places(10, 1), kept) - 0.3) < 0.04, tostring(kept))
		end)
		T.it("ten things on top of each other as well", function()
			local list = places(10, 1, 1, 1, 0.9, 0.9, 0.5, 0.5, 1, 1, 1)
			T.truthy(SeeThrough.hidden(list, SeeThrough.kept(list, 0.3, 0.02)) <= 0.3)
		end)
		T.it("never more than allowed, however much there is", function()
			local list = places(10, 1, 1, 1, 1, 1, 1, 1, 1)
			T.eq(SeeThrough.kept(list, 0.1, 0.2), 0.2)
		end)
	end)

	T.describe("the limits of ClearView", function()
		local rules = Config.Art.ClearView
		T.it("aims below the third that is promised", function()
			T.truthy(rules.MostHidden < 1 / 3)
		end)
		T.it("is through within a tenth of a second", function()
			-- From everything hidden by one solid thing to a third: the share that has to go, at that pace.
			local kept = SeeThrough.kept(places(1, 1), rules.MostHidden, rules.LeastOpacity)
			local seconds = rules.FreeSeconds - rules.InSeconds * math.log((1 / 3 - kept) / (1 - kept))
			T.truthy(seconds < 0.1, `{seconds} s`)
		end)
		T.it("also holds behind a whole herd of cows", function()
			local herd = places(1, table.unpack(table.create(25, 1)))
			T.truthy(SeeThrough.hidden(herd, rules.LeastOpacity) < 1 / 3)
		end)
		T.it("phones look after oneself and the opponent at least", function()
			T.truthy(rules.Watched.Low >= 2)
		end)
	end)
end

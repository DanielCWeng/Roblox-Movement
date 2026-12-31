local Combos = require("../../src/shared/Combos")
local FirstCombo = require("../../src/shared/Core/FirstCombo")
local Roster = require("../Roster")
local Route = require("../../src/shared/Core/Route")

return function(T)
	local function walk(id: string, steps: { string })
		local route = Route.new(Roster.All[id], steps)
		for i, step in steps do
			Route.blow(route, (string.gsub(step, "^P(%d)$", "M1_%1")), true, i * 0.5, 2)
			T.eq(route.Done, i, `step {i}`)
		end
		T.truthy(route.Finished)
		T.eq(route.Damage, #steps * 2)
	end

	T.describe("Route", function()
		for id, routes in Combos do
			T.it(`{id}: every combo can be walked to its end, and so can the first one`, function()
				for _, combo in routes do
					walk(id, combo.Steps)
				end
				walk(id, FirstCombo.of(Roster.All[id]))
			end)
		end

		T.it("a combo breaks at the step where it broke", function()
			local route = Route.new(Roster.All.Gotham, { "P1", "P2", "P3", "KnightFork", "P1" })
			Route.blow(route, "M1_1", true, 1)
			Route.blow(route, "M1_2", true, 1.3)
			Route.blow(route, "M1_2", true, 1.3)
			T.eq(route.Done, 2, "the same step again is its second hit")
			Route.blow(route, "TheRook", true, 1.6)
			T.eq(route.Broke, 3)
			T.eq(route.Done, 0)
			Route.blow(route, "M1_1", true, 2)
			T.eq(route.Broke, nil)
			Route.wait(route, 9)
			T.eq(route.Broke, 2, "waited too long")
			Route.blow(route, "M1_1", true, 10)
			Route.blow(route, "M1_2", false, 10.3)
			T.eq(route.Broke, 2, "blocked")
		end)

		T.it("the last blow's second hit belongs to it, the next punch starts anew", function()
			local route = Route.new(Roster.All.Gotham, { "P1", "KnightFork" })
			Route.blow(route, "M1_1", true, 1, 3)
			Route.blow(route, "KnightFork", true, 1.4, 2)
			Route.blow(route, "KnightFork", true, 1.5, 5)
			T.truthy(route.Finished)
			T.eq(route.Damage, 10)
			Route.blow(route, "M1_1", true, 2, 3)
			T.eq(route.Finished, false)
			T.eq(route.Damage, 3)
		end)
	end)
end

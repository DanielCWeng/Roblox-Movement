-- How far moves reach, as the sparring partner sees it.
local MoveReach = require("../../src/shared/Core/MoveReach")
local Roster = require("../Roster")

return function(T)
	T.describe("MoveReach", function()
		T.it("adds the way a move carries to the size of its hit", function()
			local gotham = Roster.All.Gotham.Moves
			T.near(MoveReach.of(gotham.KnightFork), 17 * 0.9 + 8, 0.01)
			T.eq(MoveReach.of(gotham.CounterGambit), 0, "a counter is not an attack")
		end)
		T.it("knows a sensible number for everything a partner may press", function()
			for id, character in Roster.All do
				local lists = { character.Sparring.Openers, character.Sparring.Punishes, character.Sparring.Finishers }
				for _, list in lists do
					for _, name in list do
						local reach = MoveReach.of(character.Moves[name])
						T.truthy(reach >= 3 and reach <= 160, `{id}.{name} reaches {reach}`)
					end
				end
			end
		end)
	end)
end

local Config = require("../../src/shared/Config")
local Roster = require("../Roster")

return function(T)
	T.describe("The Pawn Shop", function()
		T.it("sells every id once, for a sensible price", function()
			local seen = {}
			for _, good in Config.Goods do
				T.falsy(seen[good.Id], `{good.Id} twice`)
				seen[good.Id] = true
				T.truthy(good.Price == 0 or (good.Price >= 100 and good.Price <= 2000), `{good.Id} costs {good.Price}`)
			end
			for _, id in Config.Game.NewProfile.Wheel do
				T.truthy(seen[id], `{id} is on the first emote wheel but doesn't exist`)
			end
		end)
		T.it("has one other set of colours for each character", function()
			local count = 0
			for _, good in Config.Goods do
				if good.Kind == "CostumeColors" then
					T.truthy(Roster.All[good.Character], `{good.Character} is nobody`)
					T.eq(#good.Colors, 3)
					count += 1
				end
			end
			local people = 0
			for _ in Roster.All do
				people += 1
			end
			T.eq(count, people)
		end)
	end)
end

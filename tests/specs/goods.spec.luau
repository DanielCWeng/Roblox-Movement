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
		T.it("has one other set of colours to buy for each character", function()
			local count = 0
			for _, good in Config.Goods do
				if good.Kind == "CostumeColors" then
					T.truthy(Roster.All[good.Character], `{good.Character} is nobody`)
					T.eq(#good.Colors, 3)
					count += if good.Earned then 0 else 1
				end
			end
			local people = 0
			for _ in Roster.All do
				people += 1
			end
			T.eq(count, people)
		end)
		T.it("gives what is earned for a title of that character, and free", function()
			for _, good in Config.Goods do
				if good.Earned then
					local found = false
					for _, title in Roster.All[good.Character].Titles do
						found = found or title.Id == good.Earned
					end
					T.truthy(found, `{good.Id}: nobody has the title {good.Earned}`)
					T.eq(good.Price, 0, good.Id)
				end
			end
		end)
		T.it("an outfit has words of its own only where the character says something", function()
			for _, good in Config.Goods do
				if good.Outfit then
					local character = Roster.All[good.Character]
					local said = Roster.texts(good.Character)
					T.truthy(character.Outfits and character.Outfits[good.Outfit], `{good.Id} has no words`)
					for usual in character.Outfits[good.Outfit] do
						T.truthy(said[usual], `{good.Character} never says "{usual}"`)
					end
				end
			end
		end)
	end)
end

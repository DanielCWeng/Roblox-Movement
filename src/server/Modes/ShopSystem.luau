--!strict
-- ShopSystem: buying, wearing, the emote wheel, titles and settings: everything one does with one's own things.

local Asks = require("./Asks")
local Goods = require("./Goods")
local Profiles = require("./Profiles")
local Publish = require("./Publish")
local Purchases = require("./Purchases")
local Rules = require("../Fight/Rules")
local SavedSettings = require("./SavedSettings")

return {
	Needs = { "JoinSystem" },
	init = function()
		Rules.SceneSetting = function(player)
			return SavedSettings.get(player, "Scenes")
		end
		Rules.MayShuffle = function(player)
			return SavedSettings.get(player, "Shuffles")
		end
		Profiles.Loaded:Connect(function(player, data)
			Publish.set(player, "Settings", SavedSettings.page(data))
		end)
		local answers: { [string]: (Player, string) -> () } = {
			Buy = Goods.buy,
			Wear = Goods.wear,
			WheelSet = Goods.setWheel,
			TitleSet = Goods.setTitle,
			Setting = SavedSettings.set,
			ButtonPlace = SavedSettings.setButton,
		}
		for name, answer in answers do
			Asks.on(name, "Text", function(session, text)
				answer(session.Player, text)
			end)
		end
		Purchases.open()
	end,
}

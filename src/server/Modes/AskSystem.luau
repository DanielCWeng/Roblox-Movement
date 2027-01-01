--!strict
-- AskSystem: opens the ear for what clients ask, and shows the door to those who send nothing but rubbish.
-- Net refuses broken and too many messages without a word; a bad connection makes a handful of them, never thousands.

local Asks = require("./Asks")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Net = require("@game/ReplicatedStorage/Shared/Net")
local Sessions = require("./Sessions")

local RULES = Config.Game.Server

return {
	Needs = { "JoinSystem", "KnockoutSystem" },
	start = function()
		Asks.listen()
		local before: { [Player]: number } = setmetatable({}, { __mode = "k" }) :: any
		while true do
			task.wait(RULES.RefusedWindowSeconds)
			for player in Sessions.all() do
				local count = Net.refusedCount(player)
				if count - (before[player] or 0) >= RULES.KickAfterRefused then
					player:Kick("Your game sent too many wrong messages to the server. Please join again.")
				end
				before[player] = count
			end
		end
	end,
}

--!strict
-- Mine: this player's saved things, with what a new player has wherever the server hasn't told us yet.

local ClientState = require("../../Modes/ClientState")
local Config = require("@game/ReplicatedStorage/Shared/Config")

local NEW: { [string]: any } = Config.Game.NewProfile

local Mine = {}

function Mine.get(field: string): any
	local value = ClientState.State.Profile[field]
	return if value == nil then NEW[field] else value
end

function Mine.owns(good: any): boolean
	if good.Earned then
		return table.find(Mine.get("Titles"), good.Earned) ~= nil
	end
	return good.Price == 0 or table.find(Mine.get("Owned"), good.Id) ~= nil
end

-- kind of goods, or "CostumeColors/<character>" -> id
function Mine.worn(kind: string): string
	return Mine.get("Worn")[kind] or ""
end

function Mine.with(character: string): { Knockouts: number, Falls: number, Deeds: { [string]: any } }
	return Mine.get("Characters")[character] or { Knockouts = 0, Falls = 0, Deeds = {} }
end

-- Level, XP into it, XP it takes. The server counts.
function Mine.level(): (number, number, number)
	local profile = ClientState.State.Profile
	return profile.Level or 1, profile.LevelXp or 0, profile.LevelCost or 1
end

-- The name of one of Config.Game.Ranks.
function Mine.rank(): string
	return ClientState.State.Profile.RankName or Config.Game.Ranks[1].Name
end

return Mine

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
	return good.Price == 0 or table.find(Mine.get("Owned"), good.Id) ~= nil
end

-- kind of goods, or "CostumeColors/<character>" -> id
function Mine.worn(kind: string): string
	return Mine.get("Worn")[kind] or ""
end

function Mine.with(character: string): { Knockouts: number, Falls: number, Deeds: { [string]: any } }
	return Mine.get("Characters")[character] or { Knockouts = 0, Falls = 0, Deeds = {} }
end

return Mine

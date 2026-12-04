--!strict
--[[
	Character registry (Roblox side). To add a character: add <Name>.luau next to this file with a
	build(Config, MoveDefs) function, then list it below. Pure data modules; this file only wires them up.
]]

local Config = require(script.Parent.Config)
local MoveDefs = require(script.MoveDefs)

local Characters = {}

local defs: { [string]: any } = {
	Gotham = require(script.Gotham).build(Config, MoveDefs),
	TrainingDummy = require(script.TrainingDummy).build(Config, MoveDefs),
}

function Characters.get(id: string): any
	local def = defs[id]
	assert(def, "Unknown character " .. tostring(id))
	return def
end

function Characters.all(): { [string]: any }
	return defs
end

-- Look up a move on a character.
function Characters.move(characterId: string, moveId: string): any?
	local def = defs[characterId]
	return def and def.Moves[moveId]
end

return Characters

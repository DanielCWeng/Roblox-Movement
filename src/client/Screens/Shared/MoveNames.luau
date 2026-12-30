--!strict
-- MoveNames: what to write and draw for a move id as it comes from a fight, punches included.

local Names = require("@game/ReplicatedStorage/Shared/Names")
local Signs = require("../Signs")
local Words = require("../Words")

local MoveNames = {}

local function isPunch(id: string?): boolean
	return id ~= nil and string.sub(id, 1, 2) == "M1"
end

function MoveNames.name(character: any?, id: string?): string
	local move = character and id and character.Moves[id]
	if move then
		return Names.text(move.Name)
	end
	return if isPunch(id) then Words.PunchesName else ""
end

function MoveNames.sign(character: any?, id: string?): string
	if character and id and character.Moves[id] then
		return Signs.move(character, id)
	end
	return Signs.button(if isPunch(id) then "Punch" else "Warning")
end

return MoveNames

--!strict
--[[
	Characters: finds every character data file in this folder. Adding a character means adding a file here;
	no list has to be edited. A character without Order stays out of the character select.
]]

local Punches = require("./Core/Punches")
local Types = require("./Types")

type Character = Types.Character

local Characters = {}

local byId: { [string]: Character } = {}
local ordered: { Character } = {}

function Characters.add(character: Character)
	if byId[character.Id] then
		return
	end
	byId[character.Id] = character
	if character.Order then
		table.insert(ordered, character)
		table.sort(ordered, function(a, b)
			return (a.Order :: number) < (b.Order :: number)
		end)
	end
end

function Characters.get(id: string): Character
	local character = byId[id]
	assert(character, `no character called {id}`)
	return character
end

function Characters.has(id: string): boolean
	return byId[id] ~= nil
end

-- In the order of the character select.
function Characters.all(): { Character }
	return ordered
end

-- Skills by their id in the data file, punches by the ids of Core/Punches.
function Characters.move(id: string, move: string): Types.Move
	local character = Characters.get(id)
	local found = character.Moves[move] or Punches.get(character, move)
	assert(found, `{id} has no move called {move}`)
	return found
end

if script then
	for _, module in script:GetChildren() do
		if module:IsA("ModuleScript") then
			Characters.add((require :: any)(module))
		end
	end
end

return Characters

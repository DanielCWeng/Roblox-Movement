--!strict
--[[
	Characters: finds every character data file in this folder. Adding a character means adding a file here;
	no list has to be edited. A character without Order stays out of the character select.
]]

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
	table.insert(ordered, character)
	table.sort(ordered, function(a, b)
		return a.Order < b.Order
	end)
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

function Characters.move(id: string, move: string): Types.Move
	local found = Characters.get(id).Moves[move]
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

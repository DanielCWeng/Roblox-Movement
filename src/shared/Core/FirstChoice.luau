--!strict
--[[
	FirstChoice: in which order the characters stand there for somebody who knows none of them, and the plain word for how
	hard each one is. Everything follows from their own data and Config.Game.Introduction.
]]

local FirstChoice = {}

export type Word = "Easy" | "Medium" | "Hard"

type Character = { Id: string, Difficulty: number, Order: number? }

local PLACES: { [Word]: number } = { Easy = 1, Medium = 2, Hard = 3 }

function FirstChoice.word(difficulty: number): Word
	return if difficulty <= 2 then "Easy" elseif difficulty == 3 then "Medium" else "Hard"
end

-- The ones that are good to start with, then the easy ones, then the rest; inside each as in the character select.
function FirstChoice.order(characters: { Character }, good: { string }): { string }
	local function place(character: Character): number
		local first = table.find(good, character.Id)
		return if first then 0 else PLACES[FirstChoice.word(character.Difficulty)]
	end
	local all = table.clone(characters)
	table.sort(all, function(a, b)
		local before, after = place(a), place(b)
		return if before ~= after then before < after else (a.Order or 0) < (b.Order or 0)
	end)
	local ids = {}
	for i, character in all do
		ids[i] = character.Id
	end
	return ids
end

return FirstChoice

--!strict
--[[
	MoveFacts: what the move list says about each move of a character, taken from its data file and nowhere else, so that
	a change of balance changes the page as well. Pure.
]]

local Names = require("@game/ReplicatedStorage/Shared/Names")
local Punches = require("@game/ReplicatedStorage/Shared/Core/Punches")

export type Entry = {
	Id: string, -- the row
	Move: string?, -- a move id: can be shown on the figure
	Button: string?, -- of Control/Input
	Name: string,
	Hint: string,
	Labels: { string },
	Damage: number?, -- all hits together
	Cooldown: number?, -- seconds
	Variants: { Variant },
}
export type Variant = { How: "Air" | "Again" | "With", Button: string?, Move: string, Name: string, Hint: string }

local MoveFacts = {}

-- Everything a move does if all of it hits one person once.
function MoveFacts.damage(move: any): number?
	local sum = 0
	if move.Hits then
		for _, hit in move.Hits do
			sum += hit.Damage or 0
		end
	elseif move.Hit then
		local times = if move.Every then math.max(1, math.floor(move.Active / move.Every)) else 1
		sum = (move.Hit.Damage or 0) * times
	end
	return if sum > 0 then sum else nil
end

local function variants(character: any, move: any): { Variant }
	local list: { Variant } = {}
	local function add(how: any, id: string, button: string?)
		local other = character.Moves[id]
		if other then
			table.insert(list, {
				How = how,
				Button = button,
				Move = id,
				Name = Names.text(other.Name),
				Hint = other.Hint,
			})
		end
	end
	if move.Air then
		add("Air", move.Air)
	end
	if move.Again then
		add("Again", move.Again.Move)
	end
	local buttons = {}
	for button in move.With or {} do
		table.insert(buttons, button)
	end
	table.sort(buttons)
	for _, button in buttons do
		add("With", move.With[button], button)
	end
	return list
end

local function entry(character: any, id: string, button: string): Entry
	local move = character.Moves[id]
	return {
		Id = id,
		Move = id,
		Button = button,
		Name = Names.text(move.Name),
		Hint = move.Hint,
		Labels = move.Labels or {},
		Damage = MoveFacts.damage(move),
		Cooldown = move.Cooldown,
		Variants = variants(character, move),
	}
end

-- The skills in the order of their keys, then R.
function MoveFacts.skills(character: any, awakened: boolean): { Entry }
	local slots = if awakened then character.Awakening.Slots else character.Slots
	local special = (awakened and character.Awakening.Special) or character.Special
	local list = {}
	for i, id in slots do
		table.insert(list, entry(character, id, `Skill{i}`))
	end
	table.insert(list, entry(character, special, "Special"))
	return list
end

-- The four punches as one line.
function MoveFacts.punches(character: any): { Damage: number, Hint: string? }
	local sum = 0
	for i = 1, 4 do
		sum += (Punches.get(character, `M1_{i}`) :: any).Hit.Damage
	end
	return { Damage = sum, Hint = character.M1 and character.M1.Hint }
end

return MoveFacts

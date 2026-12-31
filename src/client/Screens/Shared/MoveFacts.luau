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
	Does: string?, -- what the button is for
	Hint: string,
	Labels: { string },
	Damage: number?, -- all hits together
	Cooldown: number?, -- seconds
	Variants: { Variant },
	Style: string?, -- the way of fighting it belongs to, for whoever has several
	Later: boolean?, -- not one of the skills they start with
}
export type Variant = { How: "Air" | "Again" | "With", Button: string?, Move: string, Name: string, Hint: string }

local MoveFacts = {}

-- Everything a move does if all of it hits one person once.
function MoveFacts.damage(move: any): number?
	local sum = 0
	if move.Whole then
		return move.Whole
	elseif move.Hits then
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
		Does = move.Does,
		Hint = move.Hint,
		Labels = move.Labels or {},
		Damage = MoveFacts.damage(move),
		Cooldown = move.Cooldown,
		Variants = variants(character, move),
	}
end

-- Whether the skills she starts with are a way of fighting without a name (on foot), beside the ones that have one.
local function startsUnnamed(character: any): boolean
	for _, id in character.Slots do
		local named = false
		for _, plan in character.Styles or {} do
			named = named or table.find(plan.Slots, id) ~= nil
		end
		if not named then
			return true
		end
	end
	return false
end

-- The name of the only way of fighting that has this skill; nil: all of them have it, or there is just one.
local function styleOf(character: any, id: string): string?
	if table.find(character.Slots, id) and startsUnnamed(character) then
		return nil
	end
	local only: string?
	for style, plan in character.Styles or {} do
		if table.find(plan.Slots, id) then
			if only then
				return nil
			end
			only = plan.Name or style
		end
	end
	return only
end

-- The skills in the order of their keys, those of the other ways of fighting after them, then R.
function MoveFacts.skills(character: any, awakened: boolean): { Entry }
	local slots = if awakened then character.Awakening.Slots else character.Slots
	local special = (awakened and character.Awakening.Special) or character.Special
	local list = {}
	local function add(id: string, button: string, later: boolean)
		local new = entry(character, id, button)
		new.Style, new.Later = styleOf(character, id), later
		table.insert(list, new)
	end
	for i, id in slots do
		add(id, `Skill{i}`, false)
	end
	if not awakened then
		local styles = {}
		for style in character.Styles or {} do
			table.insert(styles, style)
		end
		table.sort(styles)
		for _, style in styles do
			for i, id in character.Styles[style].Slots do
				if not table.find(slots, id) then
					add(id, `Skill{i}`, true)
				end
			end
		end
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

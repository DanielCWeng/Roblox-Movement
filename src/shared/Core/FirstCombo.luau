--!nonstrict
--[[
	FirstCombo: the one combo somebody new learns with a character: three punches, a skill that holds them, three punches, a
	skill that ends it. Found in the character's own numbers, so it follows every change to a kit; FirstCombo in the
	character's data says it by hand where the numbers can't. A character without a skill that holds gets the short one: three
	punches and the skill that ends it.

	A step is a punch ("P1" to "P3") or a move id, as in shared/Combos. Pure module.
]]

local ComboWalk = require("./ComboWalk")
local Types = require("../Types")

export type Combo = { string }

local SPARE = 2 -- frames the stun must last longer than the next blow needs: hands are never exact
local PUNCHES = { "P1", "P2", "P3" }
-- What nobody should have to think about while they learn: a second press, an answer to a blow, a gaze, a string that goes
-- on somewhere else.
local NOT_YET = { "TIMED", "COUNTER", "LOOK AWAY", "HOLD", "USE TWICE", "USE 3 TIMES", "SETS M1 TO 3" }
-- Params of moves that don't hit when they strike: something flies, burns or walks first.
local LATE = { "FlightFrames", "FuseFrames", "DelayFrames", "WarnFrames" }

local FirstCombo = {}

local known: { [Types.Character]: Combo } = {}

local function lastHit(move: any): any
	return if move.Hits then move.Hits[#move.Hits] else move.Hit
end

local function hasLabel(move: any, label: string): boolean
	return move.Labels ~= nil and table.find(move.Labels, label) ~= nil
end

local function isPlain(move: any): boolean
	for _, label in NOT_YET do
		if hasLabel(move, label) then
			return false
		end
	end
	local params = move.Params or {}
	for _, late in LATE do
		if params[late] then
			return false
		end
	end
	return move.Counter == nil and params.Close == nil and lastHit(move) ~= nil -- Close: another blow from near by
end

local function follows(character: any, id: string): boolean
	return ComboWalk.spare(character, { "P3", id }) >= SPARE
end

-- The skill in the middle: one made for it (Chain) before any other, and the lowest key first.
local function holding(character: any): string?
	local best, most = nil, 0
	for _, id in character.Slots do
		local move = character.Moves[id]
		if isPlain(move) and lastHit(move).Stun and follows(character, id) then
			local worth = if move.Chain then 2 else 1
			if worth > most and ComboWalk.spare(character, { id, "P1" }) >= SPARE then
				best, most = id, worth
			end
		end
	end
	return best
end

-- The skill at the end: whatever knocks them down hardest. What needs a target may wait for what that one does.
local function ending(character: any, besides: string?): string?
	local best, most = nil, 0
	local buttons = table.clone(character.Slots)
	table.insert(buttons, character.Special)
	for _, id in buttons do
		local move = character.Moves[id]
		if
			id ~= besides
			and isPlain(move)
			and not hasLabel(move, "TARGET")
			and lastHit(move).Down
			and follows(character, id)
		then
			local damage = 0
			for _, hit in move.Hits or { move.Hit } do
				damage += hit.Damage
			end
			if damage > most then
				best, most = id, damage
			end
		end
	end
	return best
end

local function find(character: any): Combo
	if character.FirstCombo then
		return character.FirstCombo
	end
	local middle = holding(character)
	local combo = table.clone(PUNCHES)
	if middle then
		table.insert(combo, middle)
		table.move(PUNCHES, 1, #PUNCHES, #combo + 1, combo)
	end
	table.insert(combo, ending(character, middle) or "P4")
	return combo
end

function FirstCombo.of(character: Types.Character): Combo
	local combo = known[character]
	if not combo then
		combo = find(character)
		known[character] = combo
	end
	return combo
end

return FirstCombo

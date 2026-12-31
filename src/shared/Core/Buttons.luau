--!strict
--[[
	Buttons: which move a press of a skill button means right now. The server decides with it, the client predicts and
	labels its buttons with it, so that both always agree. Pure module.

	Punches are chosen by Core/ComboChain and Core/M1Variant; block, dash, escape and G are not moves.
]]

local Shuffle = require("./Shuffle")
local Types = require("../Types")

local Buttons = {}

export type Situation = {
	Slots: { string },
	Special: string,
	Order: { number }?, -- while the skills lie on each other's buttons: Core/Shuffle
	Airborne: boolean,
	Casting: string?, -- the move being done
	Frame: number?, -- how far it is, from 1
}

-- Start: a new move. Again: the second press of the running one. With: a second button joins the wind-up.
export type Meaning = { Move: string, How: "Start" | "Again" | "With" }

local function indexOf(situation: Situation, button: string): number?
	local index = tonumber(string.match(button, "^Skill(%d)$"))
	return if index then Shuffle.skillOn(situation.Order, index) else nil
end

function Buttons.slotMove(situation: Situation, button: string): string?
	if button == "Special" then
		return situation.Special
	end
	local index = indexOf(situation, button)
	return if index then situation.Slots[index] else nil
end

-- Is this the button of the move being done? The air version and the second press of a move are still "its" button.
function Buttons.isOwn(character: Types.Character, situation: Situation, button: string): boolean
	local id, casting = Buttons.slotMove(situation, button), situation.Casting
	local slot = id and character.Moves[id]
	if not (slot and casting) then
		return false
	end
	return casting == id or slot.Air == casting or (slot.Again ~= nil and slot.Again.Move == casting)
end

function Buttons.meaning(character: Types.Character, situation: Situation, button: string): Meaning?
	local id = Buttons.slotMove(situation, button)
	if not id then
		return nil
	end
	local moves = character.Moves
	local casting = situation.Casting and moves[situation.Casting]
	if casting then
		local frame = situation.Frame or 0
		local again = casting.Again
		if again and Buttons.isOwn(character, situation, button) and frame >= again.From and frame <= again.To then
			return { Move = again.Move, How = "Again" }
		end
		local index = indexOf(situation, button)
		local with = casting.With and casting.With[if index then `Skill{index}` else button]
		if with and frame <= casting.Startup then
			return { Move = with, How = "With" }
		end
	end
	local air = moves[id].Air
	return { Move = if situation.Airborne and air then air else id, How = "Start" }
end

return Buttons

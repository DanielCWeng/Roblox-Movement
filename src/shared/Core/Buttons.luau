--!strict
--[[
	Buttons: which move a press of a skill button means right now. The server decides with it, the client predicts and
	labels its buttons with it, so that both always agree. Owner: CORE_KIT. Pure module.

	Punches are chosen by Core/ComboChain and Core/M1Variant; block, dash, escape and G are not moves.
]]

local Types = require("../Types")

local Buttons = {}

export type Situation = {
	Slots: { string },
	Special: string,
	Airborne: boolean,
	Casting: string?, -- the move being done
	Frame: number?, -- how far it is, from 1
}

-- Start: a new move. Again: the second press of the running one. With: a second button joins the wind-up.
export type Meaning = { Move: string, How: "Start" | "Again" | "With" }

function Buttons.slotMove(situation: Situation, button: string): string?
	if button == "Special" then
		return situation.Special
	end
	local index = tonumber(string.match(button, "^Skill(%d)$"))
	return if index then situation.Slots[index] else nil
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
		-- The air version and the second press of a move are still "its" button.
		local ownAgain = moves[id].Again
		local own = situation.Casting == id
			or moves[id].Air == situation.Casting
			or (ownAgain ~= nil and ownAgain.Move == situation.Casting)
		if again and own and frame >= again.From and frame <= again.To then
			return { Move = again.Move, How = "Again" }
		end
		local with = casting.With and casting.With[button]
		if with and frame <= casting.Startup then
			return { Move = with, How = "With" }
		end
	end
	local air = moves[id].Air
	return { Move = if situation.Airborne and air then air else id, How = "Start" }
end

return Buttons

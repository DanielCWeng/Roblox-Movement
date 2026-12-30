--!strict
--[[
	HookChoice: what a thrown cord does once it is out: carry its owner through the air, pull them to somebody, pull them to a
	wall, or fall short. The server decides with it and the client that threw it doesn't wait for the answer. Pure module.
]]

local Types = require("../Types")

export type Situation = {
	Held: boolean, -- the button is still down
	Swings: number, -- since the feet left the ground
	CanSwing: boolean, -- something high enough is in the sights
	HasTarget: boolean,
	HasWall: boolean, -- something to be pulled to
}

local HookChoice = {}

-- The id of the move it goes on as; nil: it stays what it is.
function HookChoice.choose(move: Types.Move, now: Situation): string?
	local params = move.Params or {} :: any
	if now.Held and now.CanSwing and move.Hold and now.Swings < params.Swings then
		return move.Hold
	elseif now.HasTarget then
		return params.Tap
	elseif now.HasWall then
		return params.TapWall
	end
	return nil
end

return HookChoice

--!strict
--[[
	Predict: starts the local player's moves at once and settles them with the server's answer. Owner: CORE_FEEL.
	What it starts right away: pose, motion, facing, slowdown, the first effect cue, the swing sound.
	What it never does: hits, damage, stun, cooldowns that stay. Those come from the server.
]]

local Predict = {}

-- Moves/MovePlayer (CORE_KIT) puts its two functions here; Predict calls them and never the other way round.
Predict.Start = nil :: ((moveId: string, castId: number) -> ())?
Predict.Undo = nil :: ((castId: number) -> ())?

-- Could this button do something now, as far as this client knows? Used for the look of the HUD as well.
function Predict.canPress(_button: string): boolean
	return false
end

return Predict

--!strict
--[[
	History: where everybody was a moment ago. Owner: CORE_FEEL.
	An attack is judged at the time its owner saw: now, minus their ping, minus the smoothing, at most
	Config.Feel.Network.MaxRewindSeconds. Dummies see the present.
]]

local FightTypes = require("../Fight/FightTypes")

type Fighter = FightTypes.Fighter

local History = {}

function History.record() end

function History.rewindFor(_attacker: Fighter): number
	return 0
end

-- The victim's root as the attacker saw it.
function History.seenBy(_attacker: Fighter, victim: Fighter): CFrame
	return victim.Root.CFrame
end

return History

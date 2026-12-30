--!strict
--[[
	MoveBudget: notices bodies that move faster than anything allowed them to. Owner: CORE_FEEL.
	A leaky bucket of studs: walking, dashes and pushes fill it, movement empties it. Lag can't empty it, because a body
	that arrives late has covered no more ground than its allowance. Numbers: Config.Feel.MoveBudget.
]]

local FightTypes = require("../Fight/FightTypes")

local MoveBudget = {}

-- We moved this body, or let it move: studs are added at once.
function MoveBudget.allow(_fighter: FightTypes.Fighter, _studs: number) end

-- Forget everything for a while: spawns, scenes, teleports.
function MoveBudget.forgive(_fighter: FightTypes.Fighter, _seconds: number) end

function MoveBudget.step(_dt: number) end

return MoveBudget

--!strict
--[[
	RookRules: THE ROOOOK! sacrifice maths.
	  - Casting costs HpCostFraction of CURRENT HP (never enough to kill: at least MinHealthAfterCost remains).
	  - On hit the exact HP paid is refunded (capped at max HP). On a miss it is gone.
	Pure module.
]]

local RookRules = {}

export type RookConfig = { HpCostFraction: number, MinHealthAfterCost: number }

-- HP the cast will cost at `currentHp`.
function RookRules.cost(currentHp: number, cfg: RookConfig): number
	local raw = currentHp * cfg.HpCostFraction
	return math.max(0, math.min(raw, currentHp - cfg.MinHealthAfterCost))
end

-- HP after the refund of `paid`, capped at `maxHp`.
function RookRules.refund(currentHp: number, paid: number, maxHp: number): number
	return math.min(maxHp, currentHp + paid)
end

return RookRules

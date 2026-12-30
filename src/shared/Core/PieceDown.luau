--!strict
--[[
	PieceDown: Knight Visitor's passive: how far down he is, and what that is worth. The server multiplies his damage with it,
	the client lights the antennae with it. Pure module.
]]

export type Rules = { MaxBonus: number, FullBonusAtHealthShare: number }

local PieceDown = {}

-- 0 with full health, 1 from FullBonusAtHealthShare of it downwards.
function PieceDown.share(health: number, maxHealth: number, rules: Rules): number
	local left = math.clamp(health / math.max(maxHealth, 1), 0, 1)
	return math.clamp((1 - left) / (1 - rules.FullBonusAtHealthShare), 0, 1)
end

-- What every hit of his is multiplied with.
function PieceDown.damage(health: number, maxHealth: number, rules: Rules): number
	return 1 + rules.MaxBonus * PieceDown.share(health, maxHealth, rules)
end

return PieceDown

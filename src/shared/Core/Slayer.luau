--!strict
-- Slayer: how much harder somebody hits those who have more health than they have. Pure module.

export type Rules = { PerHealth: number, Most: number }

local Slayer = {}

-- As a share on top of the damage.
function Slayer.bonus(rules: Rules, own: number, theirs: number): number
	return math.clamp((theirs - own) * rules.PerHealth, 0, rules.Most)
end

return Slayer

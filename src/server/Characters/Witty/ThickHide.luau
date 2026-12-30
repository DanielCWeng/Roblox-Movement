--!strict
--[[
	ThickHide: the Big King gets used to things. Every repetition of the same move does less to him; every other move in between
	makes him forget half a step of it. So one mixes. Pure module.
]]

export type Rules = { AdaptPerRepeat: number, AdaptMax: number }
export type Known = { [string]: number } -- by move, how used to it he is

local FORGETS = 0.5

local ThickHide = {}

-- The share of the damage that gets through, and remembers the hit.
function ThickHide.hit(known: Known, moveId: string, rules: Rules): number
	local times = known[moveId] or 0
	for other, count in table.clone(known) do
		if other ~= moveId then
			known[other] = math.max(0, count - FORGETS)
		end
	end
	known[moveId] = times + 1
	return 1 - math.min(rules.AdaptMax, rules.AdaptPerRepeat * times)
end

return ThickHide

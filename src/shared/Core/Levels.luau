--!strict
-- Levels: levels from XP and ranks from K.O.s. Numbers: Config.Game.Xp and Ranks. Owner: MODES. Pure.

export type Costs = { LevelBase: number, LevelStep: number }
export type Rank = { Name: string, At: number }

local Levels = {}

-- Level, XP into it, XP it takes. Everybody starts on level 1; n to n + 1 costs LevelBase + LevelStep * n.
function Levels.of(xp: number, costs: Costs): (number, number, number)
	local level, left = 1, math.max(0, xp)
	while true do
		local cost = costs.LevelBase + costs.LevelStep * level
		if left < cost then
			return level, left, cost
		end
		left -= cost
		level += 1
	end
end

-- Place in the list, and the rank itself.
function Levels.rank(knockouts: number, ranks: { Rank }): (number, Rank)
	for i = #ranks, 2, -1 do
		if knockouts >= ranks[i].At then
			return i, ranks[i]
		end
	end
	return 1, ranks[1]
end

return Levels

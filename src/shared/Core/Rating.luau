--!strict
-- Rating: the duel rating, the usual Elo formula. Numbers: Config.Game.Duel.Rating. Owner: MODES. Pure.

export type Rules = { Floor: number, K: number, KAfter: number, KAfterGames: number }

local Rating = {}

-- The share of points somebody is expected to take: 0.5 against an equal.
function Rating.expected(mine: number, theirs: number): number
	return 1 / (1 + 10 ^ ((theirs - mine) / 400))
end

-- How much my rating changes, in whole points. score: 1 won, 0.5 drawn, 0 lost. games: rated ones before this.
-- Whoever wins gets at least one point, and nobody falls below the floor.
function Rating.change(mine: number, theirs: number, score: number, games: number, rules: Rules): number
	local k = if games >= rules.KAfterGames then rules.KAfter else rules.K
	local change = math.round(k * (score - Rating.expected(mine, theirs)))
	if score == 1 then
		change = math.max(1, change)
	end
	return math.max(change, rules.Floor - mine)
end

return Rating

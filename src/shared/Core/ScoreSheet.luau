--!strict
-- ScoreSheet: a tournament in one awakening: whole points for big blows, halves for small ones, up to a goal. Pure module.

export type Rules = { Goal: number, BigFrom: number }

local ScoreSheet = {}

function ScoreSheet.worth(rules: Rules, damage: number): number
	return if damage <= 0 then 0 elseif damage >= rules.BigFrom then 1 else 0.5
end

function ScoreSheet.add(rules: Rules, score: number, damage: number): number
	return math.min(rules.Goal, score + ScoreSheet.worth(rules, damage))
end

function ScoreSheet.isFull(rules: Rules, score: number): boolean
	return score >= rules.Goal
end

-- "½", "3", "12½": the way it stands on a sheet.
function ScoreSheet.text(score: number): string
	local whole, half = math.floor(score), score % 1 >= 0.5
	return (if whole > 0 or not half then tostring(whole) else "") .. (if half then "½" else "")
end

return ScoreSheet

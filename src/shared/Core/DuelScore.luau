--!strict
-- DuelScore: rounds won, and when the duel is over. Best of three; rounds in which both fall are played again, but not
-- for ever. Numbers: Config.Game.Duel. Owner: MODES. Pure. The two sides are 1 and 2.

export type Rules = { BestOf: number, DrawnRoundsAreADraw: number }
export type Score = { Won: { number }, Drawn: number, Round: number }

local DuelScore = {}

function DuelScore.new(): Score
	return { Won = { 0, 0 }, Drawn = 0, Round = 1 }
end

-- A round is over; winner nil: both fell. Returns "Next", "Won" (and by whom) or "Drawn".
function DuelScore.round(score: Score, winner: number?, rules: Rules): (string, number?)
	if winner then
		score.Won[winner] += 1
		if score.Won[winner] > rules.BestOf // 2 then
			return "Won", winner
		end
	else
		score.Drawn += 1
		if score.Drawn >= rules.DrawnRoundsAreADraw then
			return "Drawn", nil
		end
	end
	score.Round += 1
	return "Next", nil
end

-- Would winning this round win the duel?
function DuelScore.decides(score: Score, side: number, rules: Rules): boolean
	return score.Won[side] + 1 > rules.BestOf // 2
end

return DuelScore

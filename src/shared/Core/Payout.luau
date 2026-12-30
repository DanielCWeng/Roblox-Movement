--!strict
-- Payout: K.O.s on the same person again and again are worth less, so that nobody farms a friend. Numbers:
-- Config.Game.Xp. Owner: MODES. Pure.

export type Rules = { SamePlayerFull: number, SamePlayerSeconds: number, SamePlayerRest: number }

local Payout = {}

-- times: when this winner has knocked this victim out before. Adds now, and says what this one is worth: 1 or the rest.
function Payout.share(times: { number }, now: number, rules: Rules): number
	while times[1] and now - times[1] > rules.SamePlayerSeconds do
		table.remove(times, 1)
	end
	if #times >= rules.SamePlayerFull then
		return rules.SamePlayerRest
	end
	table.insert(times, now)
	return 1
end

return Payout

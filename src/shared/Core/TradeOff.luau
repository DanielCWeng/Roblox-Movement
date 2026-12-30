--!strict
--[[
	TradeOff: which skill is taken off somebody, and the timetable of an endgame. Skills are numbered by their button, 1 to
	4, so that a trade outlives an awakening that changes what is on the buttons. Pure module; used by Magnus's kit.
]]

export type Skill = { Cooldown: number, ReadyIn: number } -- seconds: the whole cooldown, and what is left of it
export type Endgame = { TradeEvery: number, FirstTradeAt: number, FloorFrom: number, FloorTo: number }

local TradeOff = {}

-- The one that hurts most: what they are just using, else the ready one with the longest cooldown, else the one that would
-- be ready first. nil when nothing is left. using: the button of the skill that was interrupted.
function TradeOff.choose(skills: { Skill }, taken: { number }, using: number?): number?
	if using and skills[using] and not table.find(taken, using) then
		return using
	end
	local best: number? = nil
	for i, skill in skills do
		if table.find(taken, i) then
			continue
		end
		local other = best and skills[best]
		if not other then
			best = i
		elseif skill.ReadyIn <= 0 and other.ReadyIn <= 0 then
			best = if skill.Cooldown > other.Cooldown then i else best
		elseif skill.ReadyIn < other.ReadyIn then
			best = i
		end
	end
	return best
end

-- How many trades an endgame of so many seconds has, and when each of them is due. The one at its very end is left out.
function TradeOff.trades(params: Endgame, seconds: number): number
	return math.max(0, math.ceil((seconds - params.FirstTradeAt) / params.TradeEvery))
end

function TradeOff.at(params: Endgame, trade: number): number
	return params.FirstTradeAt + (trade - 1) * params.TradeEvery
end

-- The board gets smaller with every trade, and is as small as it gets after the last.
function TradeOff.floor(params: Endgame, seconds: number, trade: number): number
	local share = math.clamp(trade / math.max(1, TradeOff.trades(params, seconds)), 0, 1)
	return params.FloorFrom + (params.FloorTo - params.FloorFrom) * share
end

return TradeOff

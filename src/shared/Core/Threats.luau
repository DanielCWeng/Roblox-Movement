--!strict
--[[
	Threats: how Magnus counts the hits on one person. Ten and they blunder; left alone, the count runs dry. Pure module;
	the rules around it are in server/Characters/Magnus/TenThreats.
]]

export type Params = { HitsToFill: number, DecayAfterSeconds: number, DecayPerSecond: number }
export type Count = { Value: number, At: number } -- At: the last hit

local Threats = {}

-- What is left of a count by now.
function Threats.now(count: Count?, now: number, params: Params): number
	if not count then
		return 0
	end
	local idle = math.max(0, now - count.At - params.DecayAfterSeconds)
	return math.max(0, count.Value - math.floor(idle * params.DecayPerSecond))
end

-- One more hit, worth `amount`. The second result: that was the last one it took, and the count starts again.
function Threats.add(count: Count?, amount: number, now: number, params: Params): (Count, boolean)
	local value = Threats.now(count, now, params) + amount
	local full = value >= params.HitsToFill
	return { Value = if full then 0 else value, At = now }, full
end

return Threats

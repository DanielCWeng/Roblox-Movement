--!strict
-- Lamps: how many of the three lamps of "Fights On" burn, and what they are worth. Pure module.

export type Rules = { LampsAt: { number }, ParryFrames: number, CountFrames: number }

local Lamps = {}

-- behind: health that the other one has more. Awakened, all of them burn.
function Lamps.lit(rules: Rules, behind: number, awake: boolean): number
	if awake then
		return #rules.LampsAt
	end
	local lit = 0
	for _, from in rules.LampsAt do
		if behind >= from then
			lit += 1
		end
	end
	return lit
end

-- The parry window with so many lamps, in frames.
function Lamps.parry(rules: Rules, usual: number, lamps: number): number
	return usual + rules.ParryFrames * lamps
end

-- Frames between two moves he counts.
function Lamps.count(rules: Rules, usual: number, lamps: number): number
	return math.max(1, usual - rules.CountFrames * lamps)
end

return Lamps

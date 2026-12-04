--!strict
--[[
	ComboMeter: combo counter and damage-per-second for the training dummy display. Pure module.
]]

local ComboMeter = {}

export type Meter = {
	count: number,
	lastHit: number,
	comboDamage: number,
	events: { { t: number, dmg: number } },
}

function ComboMeter.new(): Meter
	return { count = 0, lastHit = -math.huge, comboDamage = 0, events = {} }
end

function ComboMeter.reset(m: Meter)
	m.count = 0
	m.lastHit = -math.huge
	m.comboDamage = 0
	table.clear(m.events)
end

-- Record a hit. Returns the combo count after this hit.
function ComboMeter.record(m: Meter, now: number, damage: number, resetAfter: number): number
	if now - m.lastHit > resetAfter then
		m.count = 0
		m.comboDamage = 0
	end
	m.count += 1
	m.comboDamage += damage
	m.lastHit = now
	table.insert(m.events, { t = now, dmg = damage })
	return m.count
end

function ComboMeter.currentCount(m: Meter, now: number, resetAfter: number): number
	if now - m.lastHit > resetAfter then
		return 0
	end
	return m.count
end

function ComboMeter.dps(m: Meter, now: number, window: number): number
	local total = 0
	for i = #m.events, 1, -1 do
		local e = m.events[i]
		if now - e.t > window then
			table.remove(m.events, i)
		else
			total += e.dmg
		end
	end
	return total / window
end

return ComboMeter

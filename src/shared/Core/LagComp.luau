--!strict
--[[
	LagComp: position history for lag-compensated hit checks.

	The server records every fighter's position each tick. When an attacker's swing goes active, the server checks
	the target where it was `rewind` seconds ago (the attacker's latency, capped at MaxRewindSeconds), so a hit
	that looked clean on the attacker's screen counts. Defensive actions (dash, block) are backdated by the
	defender's latency the same way, so a dodge that looked clean on the defender's screen counts too.

	Values are opaque: the caller supplies a lerp function (Vector3:Lerp in Roblox, a plain function in tests).
	Pure module.
]]

local LagComp = {}

export type Sample = { t: number, v: any }
export type History = { samples: { Sample }, keepSeconds: number }

function LagComp.newHistory(keepSeconds: number): History
	return { samples = {}, keepSeconds = keepSeconds }
end

function LagComp.push(h: History, t: number, v: any)
	table.insert(h.samples, { t = t, v = v })
	-- Trim old samples, but always keep at least two.
	local cutoff = t - h.keepSeconds
	while #h.samples > 2 and h.samples[2].t < cutoff do
		table.remove(h.samples, 1)
	end
end

function LagComp.clear(h: History)
	table.clear(h.samples)
end

-- Value at time `t`, interpolated. Clamps to the oldest/newest sample.
function LagComp.sample(h: History, t: number, lerp: (any, any, number) -> any): any?
	local s = h.samples
	local n = #s
	if n == 0 then
		return nil
	end
	if t >= s[n].t then
		return s[n].v
	end
	if t <= s[1].t then
		return s[1].v
	end
	-- Binary search for the bracketing pair.
	local lo, hi = 1, n
	while hi - lo > 1 do
		local mid = (lo + hi) // 2
		if s[mid].t <= t then
			lo = mid
		else
			hi = mid
		end
	end
	local a, b = s[lo], s[hi]
	local span = b.t - a.t
	local alpha = if span > 0 then (t - a.t) / span else 1
	return lerp(a.v, b.v, alpha)
end

-- How far to rewind for a given one-way latency.
function LagComp.rewindFor(latencySeconds: number, maxRewind: number): number
	if latencySeconds ~= latencySeconds then -- NaN guard
		return 0
	end
	return math.clamp(latencySeconds, 0, maxRewind)
end

return LagComp

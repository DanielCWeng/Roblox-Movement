--!strict
--[[
	EnPassantForced: the "en passant is forced" Easter egg (combat systems v2).

	An opportunity is one enemy dash or projectile. It counts as "could have been captured" if, at some moment
	while it existed, it was within En Passant's capture radius of Gotham while En Passant was ready (off
	cooldown) and Gotham was free to use it. If Gotham used En Passant at any point during the opportunity, it
	was taken. When the dash / projectile ends, an untaken "could have" opportunity pops a "?" (Mistake) over
	Gotham, at most once every CooldownSeconds.

	The server calls `observe` every tick for each live enemy dash/projectile (keyed by a unique id), and `close`
	when it's gone. Pure module.
]]

local EnPassantForced = {}

export type Opportunity = { could: boolean, used: boolean }
export type Tracker = { open: { [any]: Opportunity }, lastShownAt: number }

export type Moment = {
	inRange: boolean, -- the dash/projectile is within the capture radius
	enPassantReady: boolean, -- En Passant is off cooldown
	free: boolean, -- Gotham could press it (not in a move, stun, hitstop, ragdoll, cutscene)
	usingEnPassant: boolean, -- Gotham is in En Passant right now
}

function EnPassantForced.new(): Tracker
	return { open = {}, lastShownAt = -math.huge }
end

function EnPassantForced.reset(t: Tracker)
	table.clear(t.open)
	t.lastShownAt = -math.huge
end

function EnPassantForced.observe(t: Tracker, key: any, m: Moment)
	local o = t.open[key]
	if not o then
		o = { could = false, used = false }
		t.open[key] = o
	end
	if m.usingEnPassant then
		o.used = true
	elseif m.inRange and m.enPassantReady and m.free then
		o.could = true
	end
end

-- The opportunity ended. Returns true if the "?" should pop now.
function EnPassantForced.close(t: Tracker, key: any, now: number, cooldownSeconds: number): boolean
	local o = t.open[key]
	if not o then
		return false
	end
	t.open[key] = nil
	if o.could and not o.used and now - t.lastShownAt >= cooldownSeconds then
		t.lastShownAt = now
		return true
	end
	return false
end

-- Keys currently being tracked (the server closes the ones that disappeared).
function EnPassantForced.openKeys(t: Tracker): { any }
	local keys = {}
	for k in t.open do
		table.insert(keys, k)
	end
	return keys
end

return EnPassantForced

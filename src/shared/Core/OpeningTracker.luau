--!strict
--[[
	OpeningTracker: decides when the "Book" badge fires: the first hit that lands in a fight (an "opening" move).

	A fight is any two fighters exchanging blows. It starts with their first contact (a hit, block, parry or
	dodge between them) and ends once they leave each other alone for `newFightAfter` seconds; the next contact
	after that starts a new fight. Only the first LANDED hit of each fight counts.

	Pure module: no Roblox APIs (tested with Lune).
]]

local OpeningTracker = {}

export type Pair = { lastContact: number, booked: boolean }
export type Tracker = { pairs: { [string]: Pair } }

function OpeningTracker.new(): Tracker
	return { pairs = {} }
end

function OpeningTracker.reset(t: Tracker)
	table.clear(t.pairs)
end

local function key(a: number, b: number): string
	if a < b then
		return a .. ":" .. b
	end
	return b .. ":" .. a
end

-- Record one contact between fighters `a` and `b`. Returns true if this is the fight's opening landed hit.
function OpeningTracker.record(t: Tracker, a: number, b: number, now: number, landed: boolean, newFightAfter: number): boolean
	local k = key(a, b)
	local p: Pair = t.pairs[k] or { lastContact = now, booked = false }
	if now - p.lastContact > newFightAfter then
		p = { lastContact = now, booked = false }
	end
	t.pairs[k] = p
	p.lastContact = now
	if landed and not p.booked then
		p.booked = true
		return true
	end
	return false
end

return OpeningTracker

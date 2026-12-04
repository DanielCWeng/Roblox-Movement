--!strict
--[[
	KOVerdict: how a K.O. is presented (combat systems v2).
	  - A K.O. is a "Checkmate": the fallen fighter's king topples.
	  - Two fighters who K.O. each other within StalemateWindowSeconds are a double K.O.: "Stalemate".
	The server records every K.O., waits the window, then asks for the verdict (so a second K.O. can still turn a
	checkmate into a stalemate). Pure module; fighter ids are any comparable values.
]]

local KOVerdict = {}

export type Record = { victim: any, killer: any?, at: number }
export type Tracker = { records: { Record }, announced: { [any]: boolean } }

function KOVerdict.new(): Tracker
	return { records = {}, announced = {} }
end

function KOVerdict.reset(t: Tracker)
	table.clear(t.records)
	table.clear(t.announced)
end

function KOVerdict.record(t: Tracker, victim: any, killer: any?, at: number)
	table.insert(t.records, { victim = victim, killer = killer, at = at })
end

-- Forget records older than `keepSeconds` before `now`.
function KOVerdict.prune(t: Tracker, now: number, keepSeconds: number)
	for i = #t.records, 1, -1 do
		if now - t.records[i].at > keepSeconds then
			table.remove(t.records, i)
		end
	end
end

local function latest(t: Tracker, victim: any): Record?
	for i = #t.records, 1, -1 do
		if t.records[i].victim == victim then
			return t.records[i]
		end
	end
	return nil
end

-- The verdict for `victim`'s K.O.: "Checkmate", or "Stalemate" + the other fighter when the two K.O.'d each other
-- within `window` seconds. Returns nil if this K.O. was already announced as part of a stalemate.
function KOVerdict.verdict(t: Tracker, victim: any, window: number): (string?, any?)
	if t.announced[victim] then
		t.announced[victim] = nil
		return nil, nil
	end
	local r = latest(t, victim)
	if r and r.killer ~= nil and r.killer ~= victim then
		local other = latest(t, r.killer)
		if other and other.killer == victim and math.abs(other.at - r.at) <= window + 1e-9 then
			t.announced[r.killer] = true
			return "Stalemate", r.killer
		end
	end
	return "Checkmate", nil
end

return KOVerdict

--!strict
--[[
	PassiveTracker: Gotham's passive, "Internet's Chess Teacher".

	Tracks the moves each enemy uses against Gotham. If an enemy uses the same move twice in a row, the third use
	(and, if KeepTellingWhileRepeating, every further repeat) is telegraphed: the enemy glows yellow with a "?!"
	TellLeadSeconds before the move fires. Moves faster than that are delayed so the tell always has time to show.
	Pure module.
]]

local PassiveTracker = {}

export type Entry = { lastMove: string?, streak: number, lastTime: number }
export type Tracker = { byEnemy: { [any]: Entry } }

export type PassiveConfig = {
	TriggerOnUse: number,
	TellLeadSeconds: number,
	ForgetAfterSeconds: number,
	KeepTellingWhileRepeating: boolean,
}

function PassiveTracker.new(): Tracker
	return { byEnemy = {} }
end

function PassiveTracker.reset(t: Tracker)
	table.clear(t.byEnemy)
end

-- Record that `enemy` started `moveId` at `now`. Returns (telegraph, streak).
function PassiveTracker.record(t: Tracker, enemy: any, moveId: string, now: number, cfg: PassiveConfig): (boolean, number)
	local e = t.byEnemy[enemy]
	if not e then
		e = { lastMove = nil, streak = 0, lastTime = -math.huge }
		t.byEnemy[enemy] = e
	end
	if e.lastMove == moveId and now - e.lastTime <= cfg.ForgetAfterSeconds then
		e.streak += 1
	else
		e.streak = 1
	end
	e.lastMove = moveId
	e.lastTime = now
	local telegraph = if cfg.KeepTellingWhileRepeating
		then e.streak >= cfg.TriggerOnUse
		else e.streak == cfg.TriggerOnUse
	return telegraph, e.streak
end

-- Extra startup needed so the tell shows TellLeadSeconds before the move's first active frame.
function PassiveTracker.extraStartup(startupSeconds: number, cfg: PassiveConfig): number
	return math.max(0, cfg.TellLeadSeconds - startupSeconds)
end

return PassiveTracker

--!strict
--[[
	DashRules: dash direction, cooldowns, i-frame windows, shared-cooldown anti-abuse, perfect dodge.

	Spec (docs/mvp.md section 3):
	  Side dash  : i-frames frames 3-12, cooldown 2.0s
	  Back dash  : i-frames frames 2-9,  cooldown 2.5s
	  Front dash : no i-frames,          cooldown 1.5s
	  Side and back dash share a cooldown after two dashes in a row.
	  Perfect dodge: dodge i-frames absorb a hit within the last N frames before it would have landed.
	Pure module.
]]

local DashRules = {}

export type DashType = "Side" | "Back" | "Front"

export type DashTypeConfig = {
	TotalFrames: number,
	RecoveryFrames: number,
	IFrames: { From: number, To: number }?,
	CooldownSeconds: number,
	Distance: number,
}

export type DashConfig = {
	Side: DashTypeConfig,
	Back: DashTypeConfig,
	Front: DashTypeConfig,
	ConsecutiveWindowSeconds: number,
	SharedCooldownSeconds: number,
	DirectionThreshold: number,
}

export type State = {
	readyAt: { [string]: number },
	sharedLockUntil: number,
	lastEvasiveStart: number,
	evasiveStreak: number,
}

export type Commit = {
	dashType: DashType,
	duration: number, -- seconds
	iframesFrom: number?, -- clock time
	iframesTo: number?,
	sharedLockApplied: boolean,
}

function DashRules.new(): State
	return {
		readyAt = {},
		sharedLockUntil = -math.huge,
		lastEvasiveStart = -math.huge,
		evasiveStreak = 0,
	}
end

function DashRules.reset(s: State)
	table.clear(s.readyAt)
	s.sharedLockUntil = -math.huge
	s.lastEvasiveStart = -math.huge
	s.evasiveStreak = 0
end

-- Classify a camera-relative movement input. `forward` is +1 for W, -1 for S; `right` is +1 for D, -1 for A.
-- No input = front dash (like the anime battlegrounds games).
-- Returns the dash type and, for side dashes, the side (-1 left, +1 right).
function DashRules.classify(forward: number, right: number, cfg: DashConfig): (DashType, number)
	local mag = math.sqrt(forward * forward + right * right)
	if mag < 1e-3 then
		return "Front", 0
	end
	local f = forward / mag
	if f >= cfg.DirectionThreshold then
		return "Front", 0
	elseif f <= -cfg.DirectionThreshold then
		return "Back", 0
	end
	return "Side", if right >= 0 then 1 else -1
end

local function isEvasive(t: DashType): boolean
	return t == "Side" or t == "Back"
end

function DashRules.cooldownRemaining(s: State, t: DashType, now: number): number
	local own = s.readyAt[t] or -math.huge
	local readyAt = own
	if isEvasive(t) then
		readyAt = math.max(own, s.sharedLockUntil)
	end
	return math.max(0, readyAt - now)
end

function DashRules.canDash(s: State, t: DashType, now: number): (boolean, string?)
	if DashRules.cooldownRemaining(s, t, now) > 0 then
		if isEvasive(t) and now < s.sharedLockUntil then
			return false, "SharedCooldown"
		end
		return false, "Cooldown"
	end
	return true, nil
end

-- Commit a dash at `start` (already lag-compensated by the caller). Assumes canDash was checked.
function DashRules.commit(s: State, t: DashType, start: number, cfg: DashConfig, fps: number): Commit
	local d = cfg[t]
	s.readyAt[t] = start + d.CooldownSeconds
	local shared = false
	if isEvasive(t) then
		if start - s.lastEvasiveStart <= cfg.ConsecutiveWindowSeconds then
			s.evasiveStreak += 1
		else
			s.evasiveStreak = 1
		end
		s.lastEvasiveStart = start
		if s.evasiveStreak >= 2 then
			s.sharedLockUntil = start + cfg.SharedCooldownSeconds
			s.evasiveStreak = 0
			shared = true
		end
	end
	local commit: Commit = {
		dashType = t,
		duration = d.TotalFrames / fps,
		iframesFrom = nil,
		iframesTo = nil,
		sharedLockApplied = shared,
	}
	if d.IFrames then
		commit.iframesFrom = start + (d.IFrames.From - 1) / fps
		commit.iframesTo = start + d.IFrames.To / fps
	end
	return commit
end

-- Refund part of a dash's cooldown (perfect dodge reward). Also eases a shared lock by the same amount.
function DashRules.refund(s: State, t: DashType, seconds: number)
	local r = s.readyAt[t]
	if r then
		s.readyAt[t] = r - seconds
	end
	if isEvasive(t) and s.sharedLockUntil > -math.huge then
		s.sharedLockUntil -= seconds
	end
end

-- Perfect dodge rule: the dodge absorbed the hit AND started at most `windowFrames` before the hit landed.
function DashRules.isPerfectDodge(actionStart: number, hitTime: number, windowFrames: number, fps: number): boolean
	local lead = hitTime - actionStart
	return lead >= 0 and lead <= windowFrames / fps + 1e-6
end

return DashRules

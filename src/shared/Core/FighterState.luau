--!strict
--[[
	FighterState: the server-owned combat state of one fighter (HP, stun, ragdoll, i-frames, cutscene lock).

	All functions take an explicit `now` (seconds on the combat clock) so the logic is deterministic and testable.
	Pure module: no Roblox APIs.
]]

local FighterState = {}

export type StunKind = "Hitstun" | "GuardBreak" | "Parried" | "Ragdoll" | "GetUp" | "Stun"

export type IFrameWindow = {
	From: number, -- clock time the window opens
	To: number, -- clock time the window closes (exclusive)
	Source: string, -- "SideDash", "WakeUp", "Cutscene", ...
	IsDodge: boolean, -- counts for the perfect-dodge rule
	ActionStart: number, -- when the action that granted it started (used by the perfect-dodge rule)
}

export type State = {
	hp: number,
	maxHp: number,
	dead: boolean,
	stunUntil: number,
	stunKind: StunKind?,
	ragdollUntil: number,
	getUpUntil: number,
	lockedUntil: number, -- cutscene lock
	hitstopUntil: number,
	iframes: { IFrameWindow },
	ragdollStart: number, -- when the current/last knockdown started
	ragdollUnescapable: boolean, -- that knockdown can't be ragdoll-escaped (move data)
	zugzwangUntil: number, -- Zugzwang: can't block until then (the one status effect)
}

function FighterState.new(maxHp: number): State
	return {
		hp = maxHp,
		maxHp = maxHp,
		dead = false,
		stunUntil = -math.huge,
		stunKind = nil,
		ragdollUntil = -math.huge,
		getUpUntil = -math.huge,
		lockedUntil = -math.huge,
		hitstopUntil = -math.huge,
		iframes = {},
		ragdollStart = -math.huge,
		ragdollUnescapable = false,
		zugzwangUntil = -math.huge,
	}
end

function FighterState.reset(s: State)
	s.hp = s.maxHp
	s.dead = false
	s.stunUntil = -math.huge
	s.stunKind = nil
	s.ragdollUntil = -math.huge
	s.getUpUntil = -math.huge
	s.lockedUntil = -math.huge
	s.hitstopUntil = -math.huge
	table.clear(s.iframes)
	s.ragdollStart = -math.huge
	s.ragdollUnescapable = false
	s.zugzwangUntil = -math.huge
end

------------------------------------------------------------------------------------------------
-- Health
------------------------------------------------------------------------------------------------

-- Returns damage actually dealt and whether this hit killed the fighter.
function FighterState.takeDamage(s: State, amount: number): (number, boolean)
	if s.dead or amount <= 0 then
		return 0, false
	end
	local dealt = math.min(amount, s.hp)
	s.hp -= dealt
	if s.hp <= 0 then
		s.hp = 0
		s.dead = true
		return dealt, true
	end
	return dealt, false
end

function FighterState.heal(s: State, amount: number): number
	if s.dead or amount <= 0 then
		return 0
	end
	local healed = math.min(amount, s.maxHp - s.hp)
	s.hp += healed
	return healed
end

-- Damage that can never kill (the domain finisher: no lethal domains). Leaves at least 1 HP.
function FighterState.takeNonLethalDamage(s: State, amount: number): number
	if s.dead or amount <= 0 then
		return 0
	end
	local dealt = math.max(0, math.min(amount, s.hp - 1))
	s.hp -= dealt
	return dealt
end

-- Self-inflicted HP cost (e.g. THE ROOOOK!). Never kills: leaves at least `minRemaining`.
function FighterState.payHealth(s: State, amount: number, minRemaining: number): number
	local paid = math.max(0, math.min(amount, s.hp - minRemaining))
	s.hp -= paid
	return paid
end

------------------------------------------------------------------------------------------------
-- I-frames
------------------------------------------------------------------------------------------------

function FighterState.addIFrames(
	s: State,
	from: number,
	to: number,
	source: string,
	isDodge: boolean,
	actionStart: number?
): IFrameWindow
	local w: IFrameWindow = {
		From = from,
		To = to,
		Source = source,
		IsDodge = isDodge,
		ActionStart = actionStart or from,
	}
	table.insert(s.iframes, w)
	return w
end

-- Drop expired windows (keeps the list short).
function FighterState.pruneIFrames(s: State, now: number)
	for i = #s.iframes, 1, -1 do
		if s.iframes[i].To <= now then
			table.remove(s.iframes, i)
		end
	end
end

-- Remove every window granted by `source` (e.g. attacking cancels wake-up i-frames).
function FighterState.clearIFrames(s: State, source: string)
	for i = #s.iframes, 1, -1 do
		if s.iframes[i].Source == source then
			table.remove(s.iframes, i)
		end
	end
end

-- The window that makes the fighter invulnerable at `now`, if any. Cutscene locks also make you invulnerable.
-- Prefers dodge windows so the perfect-dodge rule can see them.
function FighterState.invulnerableWindow(s: State, now: number): IFrameWindow?
	local found: IFrameWindow? = nil
	for _, w in s.iframes do
		if now >= w.From and now < w.To then
			if w.IsDodge then
				return w
			end
			found = found or w
		end
	end
	return found
end

function FighterState.isInvulnerable(s: State, now: number): boolean
	return FighterState.invulnerableWindow(s, now) ~= nil
		or now < s.lockedUntil
		or (now >= s.ragdollUntil and now < s.getUpUntil)
end

------------------------------------------------------------------------------------------------
-- Stun / ragdoll / lock
------------------------------------------------------------------------------------------------

-- Apply a stun. A longer existing stun is never shortened.
function FighterState.applyStun(s: State, now: number, duration: number, kind: StunKind)
	local untilT = now + duration
	if untilT > s.stunUntil then
		s.stunUntil = untilT
		s.stunKind = kind
	end
end

function FighterState.clearStun(s: State)
	s.stunUntil = -math.huge
	s.stunKind = nil
end

function FighterState.isStunned(s: State, now: number): boolean
	return now < s.stunUntil
end

function FighterState.isRagdolled(s: State, now: number): boolean
	return now < s.ragdollUntil
end

-- Start a ragdoll. Returns false if already ragdolled and `extend` is false (anti-juggle).
-- Timeline: ragdoll -> get-up (invulnerable, cannot act) -> wake-up i-frames (can act).
function FighterState.startRagdoll(
	s: State,
	now: number,
	ragdollSeconds: number,
	getUpSeconds: number,
	wakeUpSeconds: number,
	extend: boolean,
	unescapable: boolean?
): boolean
	if FighterState.isRagdolled(s, now) and not extend then
		return false
	end
	s.ragdollStart = now
	s.ragdollUnescapable = unescapable == true
	s.ragdollUntil = now + ragdollSeconds
	s.getUpUntil = s.ragdollUntil + getUpSeconds
	FighterState.clearIFrames(s, "WakeUp")
	FighterState.addIFrames(s, s.getUpUntil, s.getUpUntil + wakeUpSeconds, "WakeUp", false, s.getUpUntil)
	FighterState.applyStun(s, now, ragdollSeconds + getUpSeconds, "Ragdoll")
	return true
end

function FighterState.isGettingUp(s: State, now: number): boolean
	return now >= s.ragdollUntil and now < s.getUpUntil
end

-- Ragdoll escape: the knockdown ends right now with no get-up and no wake-up i-frames (the escape's side dash
-- brings its own i-frames).
function FighterState.escapeRagdoll(s: State, now: number)
	s.ragdollUntil = now
	s.getUpUntil = now
	if s.stunKind == "Ragdoll" then
		FighterState.clearStun(s)
	end
	FighterState.clearIFrames(s, "WakeUp")
end

------------------------------------------------------------------------------------------------
-- Zugzwang (the one status effect): can't block, so you have to act
------------------------------------------------------------------------------------------------

function FighterState.applyZugzwang(s: State, now: number, seconds: number)
	s.zugzwangUntil = math.max(s.zugzwangUntil, now + seconds)
end

function FighterState.inZugzwang(s: State, now: number): boolean
	return now < s.zugzwangUntil
end

function FighterState.canBlock(s: State, now: number): boolean
	return not FighterState.inZugzwang(s, now)
end

function FighterState.lock(s: State, now: number, duration: number)
	s.lockedUntil = math.max(s.lockedUntil, now + duration)
end

function FighterState.unlock(s: State)
	s.lockedUntil = -math.huge
end

function FighterState.isLocked(s: State, now: number): boolean
	return now < s.lockedUntil
end

function FighterState.setHitstop(s: State, now: number, duration: number)
	s.hitstopUntil = math.max(s.hitstopUntil, now + duration)
end

function FighterState.inHitstop(s: State, now: number): boolean
	return now < s.hitstopUntil
end

-- Can this fighter start a new action right now? Returns the blocking reason if not.
function FighterState.canAct(s: State, now: number): (boolean, string?)
	if s.dead then
		return false, "Dead"
	elseif now < s.lockedUntil then
		return false, "Locked"
	elseif now < s.hitstopUntil then
		return false, "Hitstop"
	elseif now < s.getUpUntil then
		return false, if now < s.ragdollUntil then "Ragdoll" else "GettingUp"
	elseif now < s.stunUntil then
		return false, s.stunKind or "Stun"
	end
	return true, nil
end

return FighterState

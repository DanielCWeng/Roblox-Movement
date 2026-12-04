--!strict
--[[
	Takeback (Gotham's R special) and the touch-move rule (combat systems v2).

	Touch-move: once a skill's (or an M1's) wind-up has started it is committed. Pressing anything else during it
	is refused ("TouchMove"); the only way out is Takeback.

	Takeback, during the wind-up of an M1 or a skill:
	  - cancels it on the spot with no end lag (you can act immediately),
	  - that skill is NOT put on cooldown (its cooldown is cleared; an M1 string steps back one hit),
	  - Takeback itself goes on a short cooldown and costs a sliver of Eval (Config: Characters.Gotham.Takeback).
	It can't cancel dashes, evasive moves without a wind-up, or a domain's wind-up, and nothing after the wind-up.
	Pure module.
]]

local Takeback = {}

export type MoveInfo = {
	Category: string, -- "Attack" | "Evasive" | "Domain"
	Startup: number, -- frames
	IsDash: boolean,
	CooldownKey: string?,
	ComboIndex: number?,
}

export type Check = {
	move: MoveInfo?, -- the move in progress (nil = none)
	phase: string?, -- its MoveTimeline phase
	takebackReady: boolean, -- Takeback is off cooldown
}

-- Is this move something Takeback can undo (an M1 or a skill with a wind-up)?
function Takeback.isTakebackable(m: MoveInfo): boolean
	if m.IsDash or m.Category == "Domain" or m.Startup <= 0 then
		return false
	end
	return m.ComboIndex ~= nil or m.CooldownKey ~= nil
end

-- Can Takeback be used now? Returns ok, or false + why
-- ("Nothing" | "NotTakebackable" | "PastWindUp" | "Cooldown").
function Takeback.check(c: Check): (boolean, string?)
	local m = c.move
	if not m then
		return false, "Nothing"
	elseif not Takeback.isTakebackable(m) then
		return false, "NotTakebackable"
	elseif c.phase ~= "Startup" then
		return false, "PastWindUp"
	elseif not c.takebackReady then
		return false, "Cooldown"
	end
	return true, nil
end

export type Plan = {
	clearCooldown: string?, -- this skill's cooldown is cleared
	stepBackCombo: number?, -- the M1 string goes back to before this hit
	takebackCooldown: number,
	evalCost: number,
}

-- What a successful Takeback does (the caller applies it).
function Takeback.plan(m: MoveInfo, cfg: { CooldownSeconds: number, EvalCost: number }): Plan
	return {
		clearCooldown = m.CooldownKey,
		stepBackCombo = m.ComboIndex,
		takebackCooldown = cfg.CooldownSeconds,
		evalCost = cfg.EvalCost,
	}
end

-- The touch-move rule: what happens to an input that arrives while a move is running.
--   "Takeback"  the special during a takebackable wind-up (handled by Takeback.check)
--   "TouchMove" anything else during a wind-up: refused, the move is committed
--   "Busy"      after the wind-up (active/recovery): refused or buffered as usual
function Takeback.touchMove(m: MoveInfo, phase: string, actionType: string): string
	if phase == "Startup" and m.Startup > 0 and not m.IsDash then
		if actionType == "Special" then
			return "Takeback"
		end
		return "TouchMove"
	end
	return "Busy"
end

return Takeback

--!strict
--[[
	EvalBar: the awakening meter, shown as a chess evaluation.

	  - Fills from damage you deal (PerDamageDealt per point) and, more slowly, from damage you take (PerDamageTaken),
	    so whoever is losing gets their awakening too. A K.O. does not empty it.
	  - Shown as "+0.0" ... "+9.9"; full = "M1" (mate in one).
	  - At "M1", G awakens you for DurationSeconds. The bar empties and doesn't fill while you're awakened.
	  - While awakened, G opens your domain (once per awakening). If the domain's wind-up is hit, it's cancelled
	    and you can try again after DomainRetrySeconds.
	  - Takeback costs a sliver of the bar (`spend`).
	Pure module.
]]

local EvalBar = {}

export type EvalConfig = {
	Max: number,
	PerDamageDealt: number,
	PerDamageTaken: number,
	DisplayMaxPawns: number,
	MateText: string,
}

export type AwakeningConfig = {
	DurationSeconds: number,
	CooldownMultiplier: number,
	DomainsPerAwakening: number,
	DomainRetrySeconds: number,
}

export type Eval = {
	value: number,
	awakenedUntil: number,
	domainsOpened: number,
	domainRetryAt: number,
}

export type GPress = "Awaken" | "Domain" | "NotReady" | "NoDomain" | "DomainUsed" | "DomainRetry"

function EvalBar.new(): Eval
	return { value = 0, awakenedUntil = -math.huge, domainsOpened = 0, domainRetryAt = -math.huge }
end

function EvalBar.reset(e: Eval)
	e.value = 0
	e.awakenedUntil = -math.huge
	e.domainsOpened = 0
	e.domainRetryAt = -math.huge
end

function EvalBar.isAwakened(e: Eval, now: number): boolean
	return now < e.awakenedUntil
end

-- Damage you dealt. No gain while awakened.
function EvalBar.onDamageDealt(e: Eval, damage: number, cfg: EvalConfig, now: number): number
	if damage > 0 and not EvalBar.isAwakened(e, now) then
		e.value = math.min(cfg.Max, e.value + damage * cfg.PerDamageDealt)
	end
	return e.value
end

-- Damage you took. No gain while awakened.
function EvalBar.onDamageTaken(e: Eval, damage: number, cfg: EvalConfig, now: number): number
	if damage > 0 and not EvalBar.isAwakened(e, now) then
		e.value = math.min(cfg.Max, e.value + damage * cfg.PerDamageTaken)
	end
	return e.value
end

-- Spend up to `amount` (Takeback). Returns what was actually taken.
function EvalBar.spend(e: Eval, amount: number): number
	local paid = math.min(math.max(0, amount), e.value)
	e.value -= paid
	return paid
end

function EvalBar.fraction(e: Eval, cfg: EvalConfig): number
	return math.clamp(e.value / cfg.Max, 0, 1)
end

-- "M1": mate in one, ready to awaken.
function EvalBar.isMate(e: Eval, cfg: EvalConfig): boolean
	return e.value >= cfg.Max - 1e-9
end

-- What the bar shows: "+3.4", or "M1" when full.
function EvalBar.display(e: Eval, cfg: EvalConfig): string
	if EvalBar.isMate(e, cfg) then
		return cfg.MateText
	end
	local pawns = math.floor(EvalBar.fraction(e, cfg) * cfg.DisplayMaxPawns * 10 + 1e-6) / 10
	return string.format("+%.1f", math.min(pawns, cfg.DisplayMaxPawns))
end

-- What pressing G does right now. `hasDomain`: the character has a domain to open.
function EvalBar.pressG(e: Eval, now: number, evalCfg: EvalConfig, cfg: AwakeningConfig, hasDomain: boolean): GPress
	if EvalBar.isAwakened(e, now) then
		if not hasDomain then
			return "NoDomain"
		elseif e.domainsOpened >= cfg.DomainsPerAwakening then
			return "DomainUsed"
		elseif now < e.domainRetryAt then
			return "DomainRetry"
		end
		return "Domain"
	end
	if EvalBar.isMate(e, evalCfg) then
		return "Awaken"
	end
	return "NotReady"
end

-- Awaken: the bar is spent, the awakening runs for DurationSeconds.
function EvalBar.awaken(e: Eval, now: number, cfg: AwakeningConfig)
	e.value = 0
	e.awakenedUntil = now + cfg.DurationSeconds
	e.domainsOpened = 0
	e.domainRetryAt = -math.huge
end

function EvalBar.endAwakening(e: Eval, now: number)
	e.awakenedUntil = math.min(e.awakenedUntil, now)
end

-- The domain's wind-up finished: the domain is open (uses up this awakening's domain).
function EvalBar.domainOpened(e: Eval)
	e.domainsOpened += 1
end

-- The domain's wind-up was hit: it didn't open; try again after a short wait.
function EvalBar.domainCancelled(e: Eval, now: number, cfg: AwakeningConfig)
	e.domainRetryAt = now + cfg.DomainRetrySeconds
end

-- Cooldown multiplier for a skill started now (shorter while awakened).
function EvalBar.cooldownScale(e: Eval, now: number, cfg: AwakeningConfig): number
	return if EvalBar.isAwakened(e, now) then cfg.CooldownMultiplier else 1
end

return EvalBar

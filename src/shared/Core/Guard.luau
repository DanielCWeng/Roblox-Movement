--!strict
--[[
	Guard: block, parry window and the guard meter.

	Blocking stops M1s completely and most of a skill, and fills a meter; a full meter breaks the guard. The first frames of
	a press are a parry, unless block was let go just before (no parry by mashing). Numbers: Config.Feel.Block and Parry.
	Pure module.
]]

local Guard = {}

export type State = {
	blocking: boolean,
	blockStart: number,
	parryEligible: boolean, -- false if this press came too soon after the last release (anti-mash)
	lastRelease: number,
	meter: number,
	meterUpdatedAt: number,
}

export type BlockConfig = {
	SkillChip: number, -- share of a skill's damage that goes through; M1s do nothing
	GuardMeterMax: number,
	GuardRegenDelaySeconds: number,
	GuardRegenPerSecond: number,
	GuardBreakStunFrames: number,
	FrontArcDegrees: number,
}

export type ParryConfig = {
	WindowFrames: number,
	AttackerStunFrames: number,
	RepressLockoutFrames: number,
}

function Guard.new(): State
	return {
		blocking = false,
		blockStart = -math.huge,
		parryEligible = false,
		lastRelease = -math.huge,
		meter = 0,
		meterUpdatedAt = 0,
	}
end

function Guard.reset(g: State)
	g.blocking = false
	g.blockStart = -math.huge
	g.parryEligible = false
	g.lastRelease = -math.huge
	g.meter = 0
	g.meterUpdatedAt = 0
end

-- Bring the meter's passive drain up to date.
function Guard.update(g: State, now: number, cfg: BlockConfig)
	if not g.blocking and g.meter > 0 then
		local drainStart = math.max(g.meterUpdatedAt, g.lastRelease + cfg.GuardRegenDelaySeconds)
		if now > drainStart then
			g.meter = math.max(0, g.meter - (now - drainStart) * cfg.GuardRegenPerSecond)
		end
	end
	g.meterUpdatedAt = math.max(g.meterUpdatedAt, now)
end

function Guard.startBlock(g: State, now: number, blockCfg: BlockConfig, parryCfg: ParryConfig, fps: number)
	Guard.update(g, now, blockCfg)
	if g.blocking then
		return
	end
	g.blocking = true
	g.blockStart = now
	g.parryEligible = (now - g.lastRelease) >= parryCfg.RepressLockoutFrames / fps - 1e-9
end

-- The arm is free again while the button has been held since `pressedAt`: the guard goes up, and only what is left of the
-- parry window from the press counts.
function Guard.raise(g: State, now: number, pressedAt: number, mayParry: boolean, blockCfg: BlockConfig)
	Guard.update(g, now, blockCfg)
	if not g.blocking then
		g.blocking = true
		g.blockStart = pressedAt
		g.parryEligible = mayParry
	end
end

function Guard.endBlock(g: State, now: number, blockCfg: BlockConfig)
	Guard.update(g, now, blockCfg)
	if not g.blocking then
		return
	end
	g.blocking = false
	g.lastRelease = now
end

function Guard.isParryWindow(g: State, now: number, parryCfg: ParryConfig, fps: number): boolean
	return g.blocking
		and g.parryEligible
		and now >= g.blockStart
		and (now - g.blockStart) + 1e-7 < parryCfg.WindowFrames / fps
end

-- Is an attack coming from `angleDegrees` off the defender's facing inside the block arc?
function Guard.coversAngle(angleDegrees: number, cfg: BlockConfig): boolean
	return math.abs(angleDegrees) <= cfg.FrontArcDegrees / 2
end

-- A blocked hit fills the meter. True if that broke the guard.
function Guard.absorb(g: State, guardDamage: number, now: number, cfg: BlockConfig): boolean
	Guard.update(g, now, cfg)
	g.meter += guardDamage
	if g.meter >= cfg.GuardMeterMax then
		Guard.breakGuard(g, now)
		return true
	end
	return false
end

-- Force a guard break (M1 hit 4). Empties the meter and drops the block.
function Guard.breakGuard(g: State, now: number)
	g.meter = 0
	g.blocking = false
	g.lastRelease = now
	g.meterUpdatedAt = now
end

function Guard.fraction(g: State, cfg: BlockConfig): number
	return math.clamp(g.meter / cfg.GuardMeterMax, 0, 1)
end

return Guard

--!strict
--[[
	ComboChain: which M1 of the 4-hit string a click becomes.

	Rules (docs/mvp.md section 2):
	  - The next M1 must be pressed within ChainWindowFrames of the last swing's active frames ending, or the
	    string resets to hit 1.
	  - Hit 4 ends the string. After it, a short StringEndCooldown stops infinite loops.
	  - Clicks during the current swing are buffered if they come within InputBufferFrames of the swing ending
	    (handled by the caller with `shouldBuffer`).
	Pure module.
]]

local ComboChain = {}

export type Chain = {
	lastIndex: number, -- 0 = no string in progress
	chainDeadline: number, -- the next hit must be pressed before this time
	stringLockedUntil: number, -- after hit 4
	hitsLanded: number, -- hits of the current string that connected (for the "!" clean-combo annotation)
	target: any?, -- who the current string has been hitting
}

export type M1Config = {
	ChainWindowFrames: number,
	InputBufferFrames: number,
	StringEndCooldownFrames: number,
	Hits: { any },
}

function ComboChain.new(): Chain
	return {
		lastIndex = 0,
		chainDeadline = -math.huge,
		stringLockedUntil = -math.huge,
		hitsLanded = 0,
		target = nil,
	}
end

function ComboChain.reset(c: Chain)
	c.lastIndex = 0
	c.chainDeadline = -math.huge
	c.stringLockedUntil = -math.huge
	c.hitsLanded = 0
	c.target = nil
end

-- Is the string on its post-hit-4 cooldown?
function ComboChain.isLocked(c: Chain, now: number): boolean
	return now < c.stringLockedUntil
end

-- Which hit (1..#Hits) does a press at `pressTime` become?
function ComboChain.nextIndex(c: Chain, pressTime: number, cfg: M1Config): number
	local count = #cfg.Hits
	if c.lastIndex == 0 or c.lastIndex >= count or pressTime > c.chainDeadline then
		return 1
	end
	return c.lastIndex + 1
end

-- Call when a swing starts. `totalSeconds` is the swing's full length (used to lock after the last hit).
function ComboChain.onSwingStart(c: Chain, index: number, now: number, totalSeconds: number, cfg: M1Config, fps: number)
	if index == 1 then
		c.hitsLanded = 0
		c.target = nil
	end
	c.lastIndex = index
	-- Until the active frames end, the deadline is open-ended (buffered presses are always valid).
	c.chainDeadline = math.huge
	if index >= #cfg.Hits then
		c.stringLockedUntil = now + totalSeconds + cfg.StringEndCooldownFrames / fps
	end
end

-- Call when the swing's active frames end (hit or whiff). Opens the chain window.
function ComboChain.onActiveEnd(c: Chain, now: number, cfg: M1Config, fps: number)
	c.chainDeadline = now + cfg.ChainWindowFrames / fps
end

-- Record a landed hit. Returns true if this completes a clean string (every hit landed on the same target).
function ComboChain.onHitLanded(c: Chain, index: number, target: any, cfg: M1Config): boolean
	if index == 1 or c.target ~= target then
		c.target = target
		c.hitsLanded = 0
	end
	c.hitsLanded += 1
	return index == #cfg.Hits and c.hitsLanded == #cfg.Hits
end

-- Takeback undid swing `index` during its wind-up: the string steps back so the next press is that hit again,
-- and a cancelled hit 4 no longer locks the string.
function ComboChain.takeBack(c: Chain, index: number, now: number, cfg: M1Config, fps: number)
	c.lastIndex = math.max(0, index - 1)
	c.chainDeadline = if c.lastIndex > 0 then now + cfg.ChainWindowFrames / fps else -math.huge
	if index >= #cfg.Hits then
		c.stringLockedUntil = -math.huge
	end
end

-- Should a press that arrives while a swing is still running be buffered?
function ComboChain.shouldBuffer(remainingSeconds: number, cfg: M1Config, fps: number): boolean
	return remainingSeconds <= cfg.InputBufferFrames / fps
end

return ComboChain

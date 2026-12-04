--!strict
--[[
	ChessClock: every fighter's clock (combat systems v2). It replaces an "evasive bar".

	  - A ragdoll escape spends EscapeCostSeconds; you need at least that much time to escape.
	  - Landing a hit adds IncrementSeconds (a chess increment). The clock also refills slowly on its own.
	  - Below LowTimeSeconds you're in a time scramble (the client ticks and speeds up the music).
	  - Some knockdowns are unescapable (move data `Unescapable = true`), and you can't escape in the first
	    EscapeEarliestFrames of a knockdown.
	Times are seconds on the combat clock. Pure module.
]]

local ChessClock = {}

export type Config = {
	StartSeconds: number,
	MaxSeconds: number,
	EscapeCostSeconds: number,
	IncrementSeconds: number,
	RefillPerSecond: number,
	LowTimeSeconds: number,
	EscapeEarliestFrames: number,
}

export type Clock = {
	time: number, -- seconds left as of `at`
	at: number, -- when `time` was last brought up to date
}

-- What the escape check needs to know about the knockdown.
export type Knockdown = {
	ragdolled: boolean,
	unescapable: boolean,
	since: number, -- when the ragdoll started (after the hit's hitstop)
}

function ChessClock.new(cfg: Config, now: number): Clock
	return { time = math.min(cfg.StartSeconds, cfg.MaxSeconds), at = now }
end

function ChessClock.reset(c: Clock, cfg: Config, now: number)
	c.time = math.min(cfg.StartSeconds, cfg.MaxSeconds)
	c.at = now
end

-- Bring the clock up to `now` (applies the slow refill). Returns the time left.
function ChessClock.settle(c: Clock, cfg: Config, now: number): number
	local dt = now - c.at
	if dt > 0 then
		c.time = math.min(cfg.MaxSeconds, c.time + dt * cfg.RefillPerSecond)
		c.at = now
	end
	return c.time
end

function ChessClock.remaining(c: Clock, cfg: Config, now: number): number
	return ChessClock.settle(c, cfg, now)
end

-- A landed hit: add the increment (never above the max).
function ChessClock.increment(c: Clock, cfg: Config, now: number): number
	ChessClock.settle(c, cfg, now)
	c.time = math.min(cfg.MaxSeconds, c.time + cfg.IncrementSeconds)
	return c.time
end

-- Take `seconds` off the clock if there is that much. Returns true if it was paid.
function ChessClock.spend(c: Clock, cfg: Config, now: number, seconds: number): boolean
	ChessClock.settle(c, cfg, now)
	if c.time + 1e-9 < seconds then
		return false
	end
	c.time = math.max(0, c.time - seconds)
	return true
end

-- Time scramble: below LowTimeSeconds.
function ChessClock.isLow(c: Clock, cfg: Config, now: number): boolean
	return ChessClock.settle(c, cfg, now) < cfg.LowTimeSeconds - 1e-9
end

-- Can this fighter ragdoll-escape right now? Returns ok, or false + why
-- ("NotDown" | "Unescapable" | "TooEarly" | "NoTime").
function ChessClock.canEscape(c: Clock, cfg: Config, now: number, knock: Knockdown, fps: number): (boolean, string?)
	if not knock.ragdolled then
		return false, "NotDown"
	elseif knock.unescapable then
		return false, "Unescapable"
	elseif now - knock.since < cfg.EscapeEarliestFrames / fps - 1e-9 then
		return false, "TooEarly"
	elseif ChessClock.settle(c, cfg, now) + 1e-9 < cfg.EscapeCostSeconds then
		return false, "NoTime"
	end
	return true, nil
end

-- Check and pay for an escape in one go.
function ChessClock.escape(c: Clock, cfg: Config, now: number, knock: Knockdown, fps: number): (boolean, string?)
	local ok, why = ChessClock.canEscape(c, cfg, now, knock, fps)
	if not ok then
		return false, why
	end
	ChessClock.spend(c, cfg, now, cfg.EscapeCostSeconds)
	return true, nil
end

-- "0:09.8": how a chess clock shows the last seconds.
function ChessClock.format(seconds: number): string
	local s = math.max(0, seconds)
	local minutes = math.floor(s / 60)
	local rest = s - minutes * 60
	-- Round down to tenths so the display never shows more time than there is.
	rest = math.floor(rest * 10 + 1e-6) / 10
	return string.format("%d:%04.1f", minutes, rest)
end

return ChessClock

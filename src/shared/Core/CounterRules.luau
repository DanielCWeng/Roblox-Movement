--!strict
--[[
	CounterRules: counters hit back (combat systems v2).
	  - A counter move opens a window (its active frames, ~0.6 s). A melee attack that lands on you inside the
	    window is countered: you take nothing and hit back. Projectiles aren't countered.
	  - When the counter lands, its cooldown resets.
	HitResolver asks `isArmed`; the server calls `onLanded` when the counter-strike connects.
	Pure module.
]]

local CounterRules = {}

export type Config = {
	StartupFrames: number,
	WindowFrames: number,
}

-- The counter window, in seconds from the start of the counter move: [from, to).
function CounterRules.window(cfg: Config, fps: number): (number, number)
	return cfg.StartupFrames / fps, (cfg.StartupFrames + cfg.WindowFrames) / fps
end

function CounterRules.windowSeconds(cfg: Config, fps: number): number
	return cfg.WindowFrames / fps
end

-- Is a counter started at `start` armed at `now`? `phase` is the move's MoveTimeline phase (counters are armed
-- during their active frames; pass it when the move may have been paused by hitstop).
function CounterRules.isArmed(phase: string): boolean
	return phase == "Active"
end

-- Does this attack get countered? Melee only (projectiles, scripted cutscene hits and unblockables don't).
function CounterRules.qualifies(attack: { [string]: any }): boolean
	return attack.Counterable ~= false and attack.Blockable ~= false
end

-- The counter landed: its cooldown resets. `cooldowns` is a Cooldowns table, `Cooldowns` the module.
function CounterRules.onLanded(Cooldowns: any, cooldowns: any, key: string)
	Cooldowns.clear(cooldowns, key)
end

return CounterRules

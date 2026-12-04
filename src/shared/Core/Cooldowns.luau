--!strict
--[[
	Cooldowns: named cooldown timers. Pure module.
]]

local Cooldowns = {}

export type Cooldowns = { readyAt: { [string]: number } }

function Cooldowns.new(): Cooldowns
	return { readyAt = {} }
end

function Cooldowns.isReady(cd: Cooldowns, key: string, now: number): boolean
	local t = cd.readyAt[key]
	return t == nil or now >= t
end

function Cooldowns.remaining(cd: Cooldowns, key: string, now: number): number
	local t = cd.readyAt[key]
	if t == nil then
		return 0
	end
	return math.max(0, t - now)
end

-- Start (or overwrite) a cooldown. A longer running cooldown is kept.
function Cooldowns.start(cd: Cooldowns, key: string, now: number, seconds: number)
	local t = now + seconds
	local existing = cd.readyAt[key]
	if existing == nil or t > existing then
		cd.readyAt[key] = t
	end
end

-- Take `seconds` off a running cooldown.
function Cooldowns.refund(cd: Cooldowns, key: string, seconds: number)
	local t = cd.readyAt[key]
	if t ~= nil then
		cd.readyAt[key] = t - seconds
	end
end

function Cooldowns.clear(cd: Cooldowns, key: string)
	cd.readyAt[key] = nil
end

function Cooldowns.reset(cd: Cooldowns)
	table.clear(cd.readyAt)
end

return Cooldowns

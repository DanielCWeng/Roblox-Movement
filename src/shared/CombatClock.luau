--[[
	CombatClock: the shared combat clock (Core/ScaledClock) on top of workspace:GetServerTimeNow().

	Server: owns the time scale (slow motion) and broadcasts snapshots.
	Client: mirrors the server's snapshots, so every client agrees on combat time.
	Every combat timer (frame data, stuns, cooldowns, i-frames) uses CombatClock.now().
]]

local RunService = game:GetService("RunService")

local ScaledClock = require(script.Parent.Core.ScaledClock)
local Net = require(script.Parent.Net)

local CombatClock = {}

local clock = ScaledClock.new(workspace:GetServerTimeNow())
local sources: { [string]: number? } = {}
local changed = Instance.new("BindableEvent")
CombatClock.Changed = changed.Event

function CombatClock.realNow(): number
	return workspace:GetServerTimeNow()
end

function CombatClock.now(): number
	return ScaledClock.now(clock, workspace:GetServerTimeNow())
end

function CombatClock.scale(): number
	return clock.scale
end

-- Convert combat seconds into real seconds at the current scale (for task.delay).
function CombatClock.toReal(combatSeconds: number): number
	return combatSeconds / math.max(clock.scale, 1e-3)
end

-- task.delay in combat time.
function CombatClock.delay(combatSeconds: number, fn: (...any) -> (), ...: any): thread
	return task.delay(CombatClock.toReal(combatSeconds), fn, ...)
end

local function broadcast()
	Net.get("Clock"):FireAllClients(clock.realAnchor, clock.gameAnchor, clock.scale)
end

local function recompute()
	local list = {}
	for _, s in sources do
		table.insert(list, s)
	end
	local newScale = ScaledClock.combine(list)
	if newScale ~= clock.scale then
		ScaledClock.setScale(clock, workspace:GetServerTimeNow(), newScale)
		broadcast()
		changed:Fire(newScale)
	end
end

-- Server: set (or clear with nil) a named slow-motion source. The slowest active source wins.
function CombatClock.setSource(name: string, scale: number?)
	assert(RunService:IsServer(), "CombatClock.setSource is server-only")
	sources[name] = scale
	recompute()
end

-- Server: slow motion for `realSeconds` of real time.
local tokens: { [string]: number } = {}
function CombatClock.slowMo(name: string, scale: number, realSeconds: number)
	tokens[name] = (tokens[name] or 0) + 1
	local token = tokens[name]
	CombatClock.setSource(name, scale)
	task.delay(realSeconds, function()
		if tokens[name] == token then
			CombatClock.setSource(name, nil)
		end
	end)
end

function CombatClock.init()
	if RunService:IsServer() then
		local Players = game:GetService("Players")
		Players.PlayerAdded:Connect(function(p)
			Net.get("Clock"):FireClient(p, clock.realAnchor, clock.gameAnchor, clock.scale)
		end)
	else
		Net.get("Clock").OnClientEvent:Connect(function(realAnchor: number, gameAnchor: number, scale: number)
			local old = clock.scale
			ScaledClock.apply(clock, realAnchor, gameAnchor, scale)
			if old ~= scale then
				changed:Fire(scale)
			end
		end)
	end
end

return CombatClock

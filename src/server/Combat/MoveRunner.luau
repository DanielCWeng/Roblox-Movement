--[[
	MoveRunner: runs moves through their startup / active / recovery frames on the server.

	Each move's `Kind` selects a behaviour module (src/server/MoveKinds or a character folder) that can implement:
	  canStart(fighter, move, args, now) -> ok, reason
	  onStart(inst, now)  onActiveStart(inst, now)  onActiveTick(inst, now)  onActiveEnd(inst, now)
	  onEnd(inst, now)    onCancel(inst, now, reason)
	  startArgs(inst) -> table sent to clients with MoveStart (directions, targets...)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local FighterState = require(Shared.Core.FighterState)
local MoveTimeline = require(Shared.Core.MoveTimeline)
local Cooldowns = require(Shared.Core.Cooldowns)
local ComboChain = require(Shared.Core.ComboChain)
local Frames = require(Shared.Core.Frames)
local EvalBar = require(Shared.Core.EvalBar)
local CombatClock = require(Shared.CombatClock)

local Services = require(script.Parent.Parent.Services)

local Hooks = require(script.Parent.Hooks)
local Broadcast = require(script.Parent.Broadcast)
local Registry = require(script.Parent.Registry)

local MoveRunner = {}

local FPS = Config.FPS
local kinds: { [string]: any } = {}
local instCounter = 0

-- Register every ModuleScript under `folder` (recursively) that declares a `Kind`.
function MoveRunner.registerKinds(folder: Instance)
	for _, d in folder:GetDescendants() do
		if d:IsA("ModuleScript") then
			local ok, mod = pcall(require, d)
			if ok and type(mod) == "table" and type(mod.Kind) == "string" then
				kinds[mod.Kind] = mod
			elseif not ok then
				warn("[MoveRunner] failed to load", d:GetFullName(), mod)
			end
		end
	end
end

function MoveRunner.kind(name: string): any?
	return kinds[name]
end

-- I-frame source name used for perfect-dodge refunds.
local function iframeSource(move: any): string
	if move.IsDash and move.Params.DashType then
		return move.Params.DashType .. "Dash"
	end
	return move.CooldownKey or move.Id
end

-- Send the owning player their cooldowns (for the HUD).
function MoveRunner.sendCooldowns(fighter: any)
	if not fighter.player then
		return
	end
	local list = {}
	for key, t in fighter.cooldowns.readyAt do
		list[key] = t
	end
	local NEVER = -1e9 -- "never used" is sent as a very old time (infinities don't travel well)
	-- Dash cooldowns (side/back include the shared anti-abuse lock).
	for _, dt in { "Side", "Back", "Front" } do
		local own = fighter.dash.readyAt[dt] or -math.huge
		local readyAt = own
		if dt ~= "Front" then
			readyAt = math.max(own, fighter.dash.sharedLockUntil)
		end
		list["Dash" .. dt] = math.max(readyAt, NEVER)
	end
	Broadcast.to(fighter.player, { Type = "Cooldowns", ReadyAt = list })
end

-- Start `move` for `fighter`. `start` may be backdated (lag compensation for defensive moves).
-- Returns the move instance, or nil + reason.
function MoveRunner.start(fighter: any, move: any, args: { [string]: any }?, start: number, now: number): (any?, string?)
	local kind = kinds[move.Kind]
	if not kind then
		return nil, "NoKind:" .. tostring(move.Kind)
	end
	args = args or {}
	if kind.canStart then
		local ok, why = kind.canStart(fighter, move, args, now)
		if not ok then
			return nil, why or "CannotStart"
		end
	end

	-- Passives (e.g. Gotham's tell) may add startup to a repeated move.
	local extra = 0
	if move.Trackable then
		for _, e in Hooks.fire("MoveStarting", fighter, move, now) do
			extra = math.max(extra, e)
		end
	end

	instCounter += 1
	local tl = MoveTimeline.new(start, move.Startup, move.Active, move.Recovery, FPS, extra)
	local inst = {
		id = instCounter,
		fighter = fighter,
		move = move,
		args = args,
		timeline = tl,
		start = start,
		activeStarted = false,
		activeEnded = false,
		hitCount = 0,
		hitTargets = {},
		data = {},
		pendingProjectiles = 0,
	}
	fighter.current = inst

	-- Attacking cancels wake-up i-frames (no i-frames on any attack's startup).
	if move.Category == "Attack" then
		FighterState.clearIFrames(fighter.state, "WakeUp")
	end

	-- Cooldown (shorter while awakened).
	if move.CooldownKey and move.CooldownSeconds > 0 then
		local scale = EvalBar.cooldownScale(fighter.eval, start, Config.Awakening)
		Cooldowns.start(fighter.cooldowns, move.CooldownKey, start, move.CooldownSeconds * scale)
	end

	-- I-frames from the move data (shifted by any extra startup).
	local iframes = nil
	if move.IFrames then
		local a, b = Frames.windowToSeconds(move.IFrames, FPS)
		local from, to = start + a, start + b
		if move.Category == "Attack" and not move.AllowStartupIFrames then
			from += extra
			to += extra
		end
		FighterState.addIFrames(fighter.state, from, to, iframeSource(move), move.IsDodge, start)
		iframes = { From = from, To = to }
	end

	if kind.onStart then
		kind.onStart(inst, now)
	end

	local startArgs = if kind.startArgs then kind.startArgs(inst) else nil
	Broadcast.all({
		Type = "MoveStart",
		Model = fighter.model,
		MoveId = move.Id,
		CharacterId = fighter.characterId,
		Start = start,
		ExtraStartup = extra,
		Startup = move.Startup,
		Active = move.Active,
		Recovery = move.Recovery,
		IFrames = iframes,
		Args = startArgs,
		InstId = inst.id,
	})
	if iframes then
		Broadcast.all({
			Type = "IFrames",
			Model = fighter.model,
			From = iframes.From,
			To = iframes.To,
			Source = iframeSource(move),
		})
	end
	fighter:sync(now)
	MoveRunner.sendCooldowns(fighter)
	return inst, nil
end

local function finish(fighter: any, inst: any, now: number)
	local move = inst.move
	local kind = kinds[move.Kind]
	if kind and kind.onEnd then
		kind.onEnd(inst, now)
	end
	if fighter.current == inst then
		fighter.current = nil
	end
	if move.Category == "Attack" and inst.pendingProjectiles == 0 then
		Hooks.fire("MoveEnded", fighter, move, inst, now)
	end
	fighter:sync(now)
end

-- Stop the fighter's current move (hit, parried, cutscene...). No recovery is played.
function MoveRunner.cancel(fighter: any, reason: string)
	local inst = fighter.current
	if not inst then
		return
	end
	local now = CombatClock.now()
	local kind = kinds[inst.move.Kind]
	if kind and kind.onCancel then
		kind.onCancel(inst, now, reason)
	end
	fighter.current = nil
	fighter.buffered = nil
	-- Cancelled attacks never connected: they count as whiffs unless a projectile is still flying.
	if inst.move.Category == "Attack" and inst.hitCount == 0 and inst.pendingProjectiles == 0 and inst.activeStarted then
		Hooks.fire("MoveEnded", fighter, inst.move, inst, now)
	end
	Broadcast.all({ Type = "MoveCancel", Model = fighter.model, MoveId = inst.move.Id, Reason = reason })
	fighter:sync(now)
end

-- Advance one fighter's move. Runs at least one active tick even if a lag spike skipped the whole window.
local function step(fighter: any, now: number)
	local inst = fighter.current
	if not inst then
		return
	end
	local move = inst.move
	local kind = kinds[move.Kind]
	local phase = MoveTimeline.phase(inst.timeline, now)
	if phase ~= "Startup" and not inst.activeStarted then
		inst.activeStarted = true
		if kind and kind.onActiveStart then
			kind.onActiveStart(inst, now)
		end
		if fighter.current ~= inst then
			return
		end
	end
	if inst.activeStarted and not inst.activeEnded then
		if kind and kind.onActiveTick then
			kind.onActiveTick(inst, now)
		end
		if fighter.current ~= inst then
			return
		end
		if phase == "Recovery" or phase == "Done" then
			inst.activeEnded = true
			if move.Params and move.Params.ComboIndex then
				ComboChain.onActiveEnd(fighter.combo, now, Config.M1, FPS)
			end
			if kind and kind.onActiveEnd then
				kind.onActiveEnd(inst, now)
			end
			if fighter.current ~= inst then
				return
			end
		end
	end
	if phase == "Done" then
		finish(fighter, inst, now)
		local buffered = fighter.buffered
		fighter.buffered = nil
		if buffered and Services.Combat then
			Services.Combat.handle(fighter, buffered, now)
		end
	end
end

function MoveRunner.tick(now: number)
	for _, fighter in Registry.all() do
		if fighter.current then
			step(fighter, now)
		end
	end
end

-- Remaining move time for the fighter's current move.
function MoveRunner.remaining(fighter: any, now: number): number
	local inst = fighter.current
	if not inst then
		return 0
	end
	return MoveTimeline.remaining(inst.timeline, now)
end

return MoveRunner

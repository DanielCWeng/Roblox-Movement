--[[
	Combat: turns fighter inputs (from players or the dummy's brain) into moves, and runs the server tick.

	Inputs (`action` tables):
	  { Type = "M1" }
	  { Type = "Dash", Forward = number, Right = number, Dir = Vector3? }   -- camera-relative input
	  { Type = "Block", Down = boolean }
	  { Type = "Skill", Slot = "Skill1" | "Skill2" | "Skill3" | "Domain", Right = number?, Dir = Vector3? }
	  { Type = "Move", MoveId = string, ... }                                -- dummy brain only
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Net = require(Shared.Net)
local CombatClock = require(Shared.CombatClock)
local FighterState = require(Shared.Core.FighterState)
local Guard = require(Shared.Core.Guard)
local DashRules = require(Shared.Core.DashRules)
local ComboChain = require(Shared.Core.ComboChain)
local Cooldowns = require(Shared.Core.Cooldowns)
local MoveTimeline = require(Shared.Core.MoveTimeline)

local Services = require(script.Parent.Parent.Services)
local Registry = require(script.Parent.Registry)
local MoveRunner = require(script.Parent.MoveRunner)
local Hooks = require(script.Parent.Hooks)
local Broadcast = require(script.Parent.Broadcast)
local Physics = require(script.Parent.Physics)

local Combat = {}

local FPS = Config.FPS
local MAX_ACTIONS_PER_SECOND = 40

local function reject(fighter: any, action: any, reason: string?)
	if fighter.player then
		Broadcast.to(fighter.player, { Type = "Rejected", Action = action.Type, Slot = action.Slot, Reason = reason })
	end
	return false, reason
end

local function releaseBlock(fighter: any, now: number)
	if fighter.guard.blocking then
		Guard.endBlock(fighter.guard, now, Config.Block)
		fighter:sync(now)
	end
end

-- Should an input that arrives mid-move be remembered and fired when the move ends?
local function tryBuffer(fighter: any, action: any, now: number): boolean
	local inst = fighter.current
	if not inst then
		return false
	end
	if ComboChain.shouldBuffer(MoveTimeline.remaining(inst.timeline, now), Config.M1, FPS) then
		fighter.buffered = action
		return true
	end
	return false
end

local function handleM1(fighter: any, action: any, pressTime: number, now: number)
	if fighter.guard.blocking then
		return reject(fighter, action, "Blocking")
	end
	if ComboChain.isLocked(fighter.combo, now) then
		return reject(fighter, action, "StringCooldown")
	end
	local index = ComboChain.nextIndex(fighter.combo, pressTime, Config.M1)
	local move = fighter.def.Moves["M1_" .. index]
	if not move then
		return reject(fighter, action, "NoMove")
	end
	local total = (move.Startup + move.Active + move.Recovery) / FPS
	local inst, why = MoveRunner.start(fighter, move, action, now, now)
	if not inst then
		return reject(fighter, action, why)
	end
	ComboChain.onSwingStart(fighter.combo, index, now, total, Config.M1, FPS)
	return true
end

local function handleDash(fighter: any, action: any, pressTime: number, now: number)
	local dashType, side = DashRules.classify(action.Forward or 0, action.Right or 0, Config.Dash)
	if action.ForceType then
		dashType = action.ForceType
	end
	local ok, why = DashRules.canDash(fighter.dash, dashType, now)
	if not ok then
		return reject(fighter, action, why)
	end
	releaseBlock(fighter, now)
	local moveId = if action.MoveId then action.MoveId else "Dash_" .. dashType
	local move = fighter.def.Moves[moveId]
	if not move then
		return reject(fighter, action, "NoMove")
	end
	-- Defensive actions are backdated by the player's latency so a dodge that looked clean on their screen counts.
	local start = math.max(pressTime, now - Config.LagComp.MaxRewindSeconds)
	if not action.MoveId then
		DashRules.commit(fighter.dash, dashType, start, Config.Dash, FPS)
	end
	local args = { DashType = dashType, Side = side, Dir = action.Dir }
	local inst, reason = MoveRunner.start(fighter, move, args, start, now)
	if not inst then
		return reject(fighter, action, reason)
	end
	return true
end

local function handleSkill(fighter: any, action: any, pressTime: number, now: number)
	local moveId = action.MoveId or fighter.def.Slots[action.Slot]
	local move = moveId and fighter.def.Moves[moveId]
	if not move then
		return reject(fighter, action, "NoMove")
	end
	if move.CooldownKey and not Cooldowns.isReady(fighter.cooldowns, move.CooldownKey, now) then
		return reject(fighter, action, "Cooldown")
	end
	releaseBlock(fighter, now)
	local start = now
	if move.Category == "Evasive" then
		start = math.max(pressTime, now - Config.LagComp.MaxRewindSeconds)
	end
	local inst, why = MoveRunner.start(fighter, move, action, start, now)
	if not inst then
		return reject(fighter, action, why)
	end
	return true
end

-- Process one input. `pressTime` defaults to now (already backdated by the caller for players).
function Combat.handle(fighter: any, action: any, pressTime: number?): (boolean, string?)
	local now = CombatClock.now()
	local press = pressTime or now
	if not fighter:alive() then
		return false, "Dead"
	end

	if action.Type == "Block" then
		fighter.blockHeld = action.Down == true
		if fighter.blockHeld then
			if not fighter.current and FighterState.canAct(fighter.state, now) then
				Guard.startBlock(
					fighter.guard,
					math.max(press, now - Config.LagComp.MaxRewindSeconds),
					Config.Block,
					Config.Parry,
					FPS
				)
				fighter.extra.blockPressedAt = now
			end
		else
			releaseBlock(fighter, now)
		end
		fighter:sync(now)
		return true
	end

	-- Mid-move: buffer or reject.
	if fighter.current then
		if action.Type == "M1" or action.Type == "Dash" or action.Type == "Skill" then
			if tryBuffer(fighter, action, now) then
				return true, "Buffered"
			end
		end
		return reject(fighter, action, "Busy")
	end

	local canAct, why = FighterState.canAct(fighter.state, now)
	if not canAct then
		return reject(fighter, action, why)
	end

	if action.Type == "M1" then
		return handleM1(fighter, action, press, now)
	elseif action.Type == "Dash" then
		return handleDash(fighter, action, press, now)
	elseif action.Type == "Skill" or action.Type == "Move" then
		return handleSkill(fighter, action, press, now)
	end
	return reject(fighter, action, "UnknownAction")
end

-- Ragdoll after the hitstop, then stand up with get-up + wake-up i-frames.
function Combat.scheduleRagdoll(target: any, delaySeconds: number, ragdollSeconds: number)
	local token = (target.extra.ragdollToken or 0) + 1
	target.extra.ragdollToken = token
	CombatClock.delay(delaySeconds, function()
		if target.extra.ragdollToken ~= token or not target.model.Parent then
			return
		end
		Physics.ragdoll(target, true)
		CombatClock.delay(ragdollSeconds, function()
			if target.extra.ragdollToken ~= token or not target.model.Parent then
				return
			end
			Physics.ragdoll(target, false)
			local s = target.state
			Broadcast.all({ Type = "GetUp", Model = target.model, Seconds = Config.Ragdoll.GetUpFrames / FPS })
			for _, w in s.iframes do
				if w.Source == "WakeUp" then
					Broadcast.all({ Type = "IFrames", Model = target.model, From = w.From, To = w.To, Source = "WakeUp" })
				end
			end
			-- The get-up itself is invulnerable too: show the tell for it.
			Broadcast.all({
				Type = "IFrames",
				Model = target.model,
				From = s.ragdollUntil,
				To = s.getUpUntil,
				Source = "GetUp",
			})
		end)
	end)
end

function Combat.onKO(target: any, attacker: any?)
	Hooks.fire("KO", target, attacker)
	if target.isDummy then
		if Services.Dummy then
			Services.Dummy.onKO(target)
		end
	else
		target.humanoid.Health = 0
	end
end

-- Full reset of one fighter (dummy menu "Reset").
function Combat.resetFighter(fighter: any)
	local now = CombatClock.now()
	MoveRunner.cancel(fighter, "Reset")
	fighter.extra.ragdollToken = (fighter.extra.ragdollToken or 0) + 1
	if fighter.model:GetAttribute("Ragdolled") then
		Physics.ragdoll(fighter, false)
	end
	FighterState.reset(fighter.state)
	Guard.reset(fighter.guard)
	DashRules.reset(fighter.dash)
	ComboChain.reset(fighter.combo)
	Cooldowns.reset(fighter.cooldowns)
	fighter.blockHeld = false
	fighter.buffered = nil
	fighter:sync(now)
	MoveRunner.sendCooldowns(fighter)
end

local actionCounts: { [Player]: { t: number, n: number } } = {}

local function onPlayerAction(player: Player, action: any)
	if type(action) ~= "table" or type(action.Type) ~= "string" then
		return
	end
	-- Light rate limit.
	local rc = actionCounts[player]
	local real = os.clock()
	if not rc or real - rc.t > 1 then
		rc = { t = real, n = 0 }
		actionCounts[player] = rc
	end
	rc.n += 1
	if rc.n > MAX_ACTIONS_PER_SECOND then
		return
	end
	local fighter = Registry.fromPlayer(player)
	if not fighter then
		return
	end
	-- Sanitise.
	local clean = {
		Type = action.Type,
		Down = action.Down == true,
		Forward = if type(action.Forward) == "number" then math.clamp(action.Forward, -1, 1) else 0,
		Right = if type(action.Right) == "number" then math.clamp(action.Right, -1, 1) else 0,
		Slot = if type(action.Slot) == "string" then action.Slot else nil,
		Dir = if typeof(action.Dir) == "Vector3" and action.Dir.Magnitude > 1e-3 then action.Dir.Unit else nil,
	}
	if clean.Type == "Move" then
		return -- dummy-only
	end
	local now = CombatClock.now()
	Combat.handle(fighter, clean, now - fighter:rewind())
end

function Combat.tick(dt: number)
	local now = CombatClock.now()
	Registry.record(now)
	for _, f in Registry.all() do
		FighterState.pruneIFrames(f.state, now)
		Guard.update(f.guard, now, Config.Block)
		-- Holding block through a move or stun: start blocking as soon as you're free (no parry window).
		if f.blockHeld and not f.guard.blocking and not f.current and FighterState.canAct(f.state, now) then
			Guard.startBlock(f.guard, now, Config.Block, Config.Parry, FPS)
			f.guard.parryEligible = false
		end
		if f.guard.blocking and (FighterState.isStunned(f.state, now) or f.state.dead) then
			Guard.endBlock(f.guard, now, Config.Block)
		end
	end
	MoveRunner.tick(now)
	Hooks.fire("Tick", now, dt)
	for _, f in Registry.all() do
		f:sync(now)
	end
end

function Combat.init()
	Net.get("Action").OnServerEvent:Connect(onPlayerAction)
	Players.PlayerRemoving:Connect(function(p)
		actionCounts[p] = nil
	end)
	RunService.Heartbeat:Connect(Combat.tick)
end

return Combat

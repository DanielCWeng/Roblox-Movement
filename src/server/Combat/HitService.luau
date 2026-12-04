--[[
	HitService: applies a hit from an attacker to a target.

	Decides the outcome with the pure HitResolver, then applies every consequence: damage, hitstun, guard break,
	parry stun, ragdoll, knockback, hitstop on both fighters, screen shake tier, annotations, combo meter,
	perfect-dodge slow-mo, and fires hooks so passives and the domain can react.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local FighterState = require(Shared.Core.FighterState)
local Guard = require(Shared.Core.Guard)
local DashRules = require(Shared.Core.DashRules)
local HitResolver = require(Shared.Core.HitResolver)
local ComboChain = require(Shared.Core.ComboChain)
local ComboMeter = require(Shared.Core.ComboMeter)
local Cooldowns = require(Shared.Core.Cooldowns)
local OpeningTracker = require(Shared.Core.OpeningTracker)
local MoveTimeline = require(Shared.Core.MoveTimeline)
local ChessClock = require(Shared.Core.ChessClock)
local EvalBar = require(Shared.Core.EvalBar)
local CounterRules = require(Shared.Core.CounterRules)
local CombatClock = require(Shared.CombatClock)
local Vec = require(Shared.Util.Vec)

local Services = require(script.Parent.Parent.Services)
local Hooks = require(script.Parent.Hooks)
local Broadcast = require(script.Parent.Broadcast)
local Physics = require(script.Parent.Physics)

local HitService = {}

local FPS = Config.FPS
local openings = OpeningTracker.new()
local DEPS = { FighterState = FighterState, Guard = Guard, DashRules = DashRules }

local function frames(n: number): number
	return n / FPS
end

-- Freeze both fighters for the hitstop. The attacker's move timeline pauses so its recovery is pushed back.
function HitService.hitstop(attacker: any?, target: any?, seconds: number, now: number)
	if seconds <= 0 then
		return
	end
	for _, f in { attacker, target } do
		if f then
			FighterState.setHitstop(f.state, now, seconds)
			if f.current and Config.Hitstop.PausesAttackerTimeline then
				MoveTimeline.addPause(f.current.timeline, now, seconds)
			end
			Physics.freeze(f, seconds)
		end
	end
end

-- Reward a perfect dodge: slow-mo for everyone, "!!" above the dodger, refund on the dodge's cooldown.
function HitService.perfectDodge(dodger: any, attacker: any?, source: string?)
	local PD = Config.PerfectDodge
	dodger.extra.lastPerfectDodgeAt = CombatClock.now()
	CombatClock.slowMo("PerfectDodge", PD.SlowMoScale, PD.SlowMoSeconds)
	Broadcast.annotate(dodger.model, "Brilliant")
	Broadcast.all({
		Type = "PerfectDodge",
		Model = dodger.model,
		Attacker = attacker and attacker.model,
		Seconds = PD.SlowMoSeconds,
	})
	if source == "SideDash" then
		DashRules.refund(dodger.dash, "Side", PD.CooldownRefundSeconds)
	elseif source == "BackDash" then
		DashRules.refund(dodger.dash, "Back", PD.CooldownRefundSeconds)
	elseif source then
		Cooldowns.refund(dodger.cooldowns, source, PD.CooldownRefundSeconds)
	end
	if Services.MoveRunner then
		Services.MoveRunner.sendCooldowns(dodger)
	end
end

-- Options:
--   direction   Vector3   knockback direction (defaults to attacker facing)
--   origin      Vector3   where the attack comes from (for block direction; defaults to attacker position)
--   inst        table     the attacker's move instance (for M1 combo bookkeeping, perfect-dodge dedupe)
--   damage      number    override damage
--   noCancel    boolean   don't cancel the target's current move
--   extraEvent  table     merged into the Hit event (for move-specific visuals)
--   force       boolean   scripted cutscene hit: skips dodge/block/parry (the target is cutscene-locked)
--   knockbackDelay number extra combat seconds before knockback (e.g. until a cutscene ends)
--   projectile  boolean   the hit comes from a projectile (can't be countered)
-- Returns the resolver result, or nil if the target could not be hit at all.
function HitService.apply(attacker: any, target: any, move: any, hit: any, opts: { [string]: any }?): any?
	local o = opts or {}
	if not target:alive() then
		return nil
	end
	local now = CombatClock.now()
	local origin: Vector3 = o.origin or attacker.root.Position
	local toAttacker = origin - target.root.Position
	local angle = Vec.angleBetweenFlat(target:look(), toAttacker)

	local attack = {
		Damage = o.damage or hit.Damage,
		GuardDamage = hit.GuardDamage,
		Parryable = hit.Parryable,
		Blockable = hit.Blockable,
		BreaksGuard = hit.BreaksGuard,
		Counterable = hit.Counterable ~= false and not o.projectile,
	}
	-- Is the target in a counter stance with its window open?
	local counterArmed = false
	local tinst = target.current
	if tinst and tinst.move.Kind == "Counter" and not tinst.data.countered then
		counterArmed = CounterRules.isArmed(MoveTimeline.phase(tinst.timeline, now))
	end
	local ctx = {
		now = now,
		angleFromFacing = angle,
		fps = FPS,
		perfectDodgeFrames = Config.PerfectDodge.WindowFrames,
		counterArmed = counterArmed,
	}
	local result
	if o.force then
		result = { outcome = "Hit", damage = attack.Damage, perfectDodge = false, dodgeSource = nil, guardBroken = false }
	else
		result = HitResolver.resolve(DEPS, target.state, target.guard, attack, ctx, Config.Block, Config.Parry)
	end
	local inst = o.inst
	local outcome = result.outcome
	local shake = hit.Shake or "Light"
	local hitstop = frames(hit.HitstopFrames or 0)
	local direction = Vec.flat(o.direction or attacker:look())

	-- "Book": the first hit that lands in a fight between these two.
	local landed = outcome == "Hit" or outcome == "GuardBreak"
	if OpeningTracker.record(openings, attacker.id, target.id, now, landed, Config.Annotations.BookNewFightAfterSeconds) then
		Broadcast.annotate(attacker.model, "Book")
	end

	local event = {
		Type = "Hit",
		Attacker = attacker.model,
		Target = target.model,
		MoveId = move.Id,
		Outcome = outcome,
		Damage = 0,
		Hitstop = 0,
		Shake = shake,
		Position = target.root.Position,
		Combo = 0,
	}

	if outcome == "Dodged" then
		if result.perfectDodge then
			local key = "perfect_" .. target.id
			if not (inst and inst.data[key]) then
				if inst then
					inst.data[key] = true
				end
				HitService.perfectDodge(target, attacker, result.dodgeSource)
			end
		end
		event.Perfect = result.perfectDodge
		Hooks.fire("Dodged", attacker, target, move, result, now)
		Broadcast.all(event)
		return result
	end

	if outcome == "Countered" then
		-- The counter-move takes it from here (Characters/Gotham/Counter.luau): it hits back.
		event.Shake = "Light"
		Broadcast.all(event)
		Hooks.fire("Countered", attacker, target, move, now)
		return result
	end

	if outcome == "Parried" then
		local stun = frames(Config.Parry.AttackerStunFrames)
		local hs = frames(Config.Hitstop.ParryFrames)
		HitService.hitstop(attacker, target, hs, now)
		if Services.MoveRunner then
			Services.MoveRunner.cancel(attacker, "Parried")
		end
		FighterState.applyStun(attacker.state, now, hs + stun, "Parried")
		Broadcast.annotate(target.model, "Great")
		Broadcast.annotate(attacker.model, "Mistake")
		event.Hitstop = hs
		event.Shake = "Light"
		event.StunSeconds = stun
		attacker:sync(now)
		target:sync(now)
		Hooks.fire("HitApplied", attacker, target, move, result, now)
		Broadcast.all(event)
		return result
	end

	-- Damage (domain multiplier etc. through hooks).
	local damage = result.damage
	for _, mult in Hooks.fire("ModifyDamage", attacker, target, damage, move) do
		damage *= mult
	end
	local dealt, died
	if hit.NonLethal then
		dealt, died = FighterState.takeNonLethalDamage(target.state, damage), false
	else
		dealt, died = FighterState.takeDamage(target.state, damage)
	end
	event.Damage = dealt
	if dealt > 0 then
		event.Combo = ComboMeter.record(target.meter, now, dealt, Config.ComboMeter.ResetAfterSeconds)
		-- Eval bar: damage dealt fills the attacker's, damage taken dips the target's.
		EvalBar.onDamageDealt(attacker.eval, dealt, Config.Eval, now)
		EvalBar.onDamageTaken(target.eval, dealt, Config.Eval)
	end
	-- Clock: a landed hit adds the increment.
	if outcome == "Hit" or outcome == "GuardBreak" then
		ChessClock.increment(attacker.clock, Config.Clock, now)
	end

	if outcome == "Blocked" then
		hitstop *= Config.Hitstop.BlockedMultiplier
		HitService.hitstop(attacker, target, hitstop, now)
		FighterState.applyStun(target.state, now, hitstop + frames(hit.Hitstun) * 0.5, "Stun")
		event.Hitstop = hitstop
		event.Shake = "Light"
		Broadcast.annotate(target.model, "Good") -- a hit fully blocked
	elseif outcome == "GuardBreak" then
		HitService.hitstop(attacker, target, hitstop, now)
		if not o.noCancel and Services.MoveRunner then
			Services.MoveRunner.cancel(target, "GuardBreak")
		end
		FighterState.applyStun(target.state, now, hitstop + frames(Config.Block.GuardBreakStunFrames), "GuardBreak")
		Broadcast.sound("GuardBreak", target.model)
		Broadcast.annotate(target.model, "Blunder") -- getting guard-broken
		event.Hitstop = hitstop
		event.StunSeconds = frames(Config.Block.GuardBreakStunFrames)
	else -- "Hit"
		HitService.hitstop(attacker, target, hitstop, now)
		if not o.noCancel and Services.MoveRunner then
			Services.MoveRunner.cancel(target, "Hit")
		end
		-- Being hit drops your block and any wake-up protection.
		Guard.endBlock(target.guard, now, Config.Block)
		event.Hitstop = hitstop
		if hit.Ragdoll then
			local R = Config.Ragdoll
			local ragdollFrames = if hit.RagdollFrames > 0 then hit.RagdollFrames else R.DefaultFrames
			local started = FighterState.startRagdoll(
				target.state,
				now + hitstop,
				frames(ragdollFrames),
				frames(R.GetUpFrames),
				frames(R.WakeUpIFrames),
				R.HitsExtendRagdoll,
				hit.Unescapable
			)
			if started then
				event.Ragdoll = true
				event.Unescapable = hit.Unescapable
				event.RagdollSeconds = frames(ragdollFrames)
				event.WakeUp = { From = target.state.getUpUntil, To = target.state.getUpUntil + frames(R.WakeUpIFrames) }
				if Services.Combat then
					Services.Combat.scheduleRagdoll(target, hitstop, frames(ragdollFrames))
				end
			end
		elseif hit.Hitstun > 0 then
			FighterState.applyStun(target.state, now, hitstop + frames(hit.Hitstun), "Hitstun")
			event.StunSeconds = frames(hit.Hitstun)
		end
		-- Zugzwang: the one status effect. The target can't block for a while.
		if hit.Zugzwang then
			local Z = Config.Zugzwang
			FighterState.applyZugzwang(target.state, now, Z.Seconds)
			event.Zugzwang = Z.Seconds
			Broadcast.sound("Zugzwang", target.model)
		end
		-- Knockback after the freeze.
		local kb = direction * hit.KnockbackSpeed + Vector3.new(0, hit.KnockupSpeed or 0, 0)
		if kb.Magnitude > 0 then
			CombatClock.delay(hitstop + (o.knockbackDelay or 0), function()
				if target:alive() then
					Physics.knockback(target, kb, frames(math.max(hit.KnockbackFrames, 1)))
				end
			end)
		end
		-- M1 clean combo: "Best" (star).
		if inst and move.Params and move.Params.ComboIndex then
			local clean = ComboChain.onHitLanded(attacker.combo, move.Params.ComboIndex, target, Config.M1)
			if clean and Config.M1.CleanComboAnnotation then
				Broadcast.annotate(attacker.model, "Best")
			end
		end
	end

	if inst then
		inst.hitCount += 1
	end
	if o.extraEvent then
		for k, v in o.extraEvent do
			event[k] = v
		end
	end
	event.HP = target.state.hp
	attacker:sync(now)
	target:sync(now)
	Hooks.fire("HitApplied", attacker, target, move, result, now)
	Broadcast.all(event)
	if died and Services.Combat then
		Services.Combat.onKO(target, attacker)
	end
	return result
end

Hooks.on("Reset", function()
	OpeningTracker.reset(openings)
end)

return HitService

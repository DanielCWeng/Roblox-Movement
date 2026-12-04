--[[
	Brain: what the training dummy (dummy 1) does in each behaviour mode. The sparring dummy has its own brain
	(src/shared/Core/SparringBrain.luau). It "presses buttons" through Combat.handle,
	exactly like a player, so every rule (cooldowns, stun, i-frames, passive tells) applies to it too.

	  Idle       stands still, faces you.
	  Block      holds block (tests guard break); drops and re-raises it on a cycle so its parry window shows.
	  Counter    when hit by M1 #3 it bursts out of hitstun and swings back (tests i-frames / perfect dodge).
	  DashSpam   long dashes straight through you (tests En Passant's capture).
	  Repeat     walks up and uses the same move over and over (tests Gotham's passive tell on the 3rd use).
	  Projectile keeps its distance and throws (tests dodge timing at range).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local CombatClock = require(Shared.CombatClock)
local FighterState = require(Shared.Core.FighterState)

local Services = require(script.Parent.Parent.Services)
local CombatFolder = script.Parent.Parent.Combat
local Hooks = require(CombatFolder.Hooks)
local MoveRunner = require(CombatFolder.MoveRunner)

local Brain = {}

local D = Config.Dummy
local FPS = Config.FPS

function Brain.new(fighter: any): any
	return {
		fighter = fighter,
		nextAction = 0,
		blockPhase = "Up",
		blockPhaseUntil = 0,
		counterPending = false,
	}
end

function Brain.reset(b: any)
	b.nextAction = 0
	b.blockPhase = "Up"
	b.blockPhaseUntil = 0
	b.counterPending = false
end

local function face(f: any, target: any)
	local pos = f.root.Position
	local tp = target.root.Position
	local flat = Vector3.new(tp.X, pos.Y, tp.Z)
	if (flat - pos).Magnitude > 0.5 then
		f.root.CFrame = CFrame.lookAt(pos, flat)
	end
end

local function free(f: any, now: number): boolean
	return f.current == nil and (FighterState.canAct(f.state, now))
end

local function walkToRange(f: any, target: any, range: number, tolerance: number)
	local pos = f.root.Position
	local tp = target.root.Position
	local offset = Vector3.new(pos.X - tp.X, 0, pos.Z - tp.Z)
	local dist = offset.Magnitude
	if math.abs(dist - range) <= tolerance then
		f.humanoid:MoveTo(pos)
		return true
	end
	local dir = if dist > 1e-3 then offset.Unit else Vector3.new(0, 0, 1)
	f.humanoid:MoveTo(tp + dir * range)
	return false
end

local function updateWalkSpeed(f: any, now: number)
	local speed = D.WalkSpeed
	if not free(f, now) or f.guard.blocking then
		speed = 0
	end
	f.humanoid.WalkSpeed = speed * CombatClock.scale()
end

function Brain.step(b: any, mode: string, target: any?, now: number, _dt: number)
	local f = b.fighter
	local Combat = Services.Combat
	updateWalkSpeed(f, now)
	if not target or f.state.dead then
		return
	end
	local canAct = free(f, now)

	if mode == "Idle" then
		if canAct then
			face(f, target)
		end
	elseif mode == "Block" then
		if canAct or f.guard.blocking then
			face(f, target)
		end
		if now >= b.blockPhaseUntil then
			if b.blockPhase == "Up" then
				b.blockPhase = "Down"
				b.blockPhaseUntil = now + D.Block.ReleaseSeconds
				Combat.handle(f, { Type = "Block", Down = false })
			else
				b.blockPhase = "Up"
				b.blockPhaseUntil = now + D.Block.RepressIntervalSeconds
				Combat.handle(f, { Type = "Block", Down = true })
			end
		end
	elseif mode == "Counter" then
		if canAct and not b.counterPending then
			face(f, target)
		end
	elseif mode == "DashSpam" then
		if canAct and now >= b.nextAction then
			local dist = (target.root.Position - f.root.Position).Magnitude
			if dist > D.DashSpam.PreferredRange * D.DashSpam.MaxStartRangeMultiplier then
				walkToRange(f, target, D.DashSpam.PreferredRange, D.RangeToleranceStuds)
			else
				f.humanoid:MoveTo(f.root.Position)
				face(f, target)
				local dir = (target.root.Position - f.root.Position) * Vector3.new(1, 0, 1)
				Combat.handle(f, {
					Type = "Dash",
					ForceType = "Front",
					MoveId = "Dash_Spam",
					Dir = if dir.Magnitude > 1e-3 then dir.Unit else f:look(),
				})
				b.nextAction = now + D.DashSpam.IntervalSeconds
			end
		end
	elseif mode == "Repeat" then
		if canAct then
			local inRange = walkToRange(f, target, D.ApproachDistance, D.RangeToleranceStuds)
			if inRange then
				face(f, target)
				if now >= b.nextAction then
					Combat.handle(f, { Type = "Move", MoveId = D.Repeat.MoveId })
					b.nextAction = now + D.Repeat.IntervalSeconds
				end
			end
		end
	elseif mode == "Projectile" then
		if canAct then
			local settled = walkToRange(f, target, D.Projectile.PreferredRange, D.Projectile.RangeToleranceStuds)
			face(f, target)
			if settled and now >= b.nextAction then
				Combat.handle(f, { Type = "Move", MoveId = "Throw" })
				b.nextAction = now + D.Projectile.IntervalSeconds
			end
		end
	end
end

function Brain.init()
	-- Counter mode: taking M1 #3 triggers a burst counter after the hitstop.
	Hooks.on("HitApplied", function(attacker, target, move, result, _now)
		if target.extra.role ~= "Training" or not Services.Dummy or Services.Dummy.mode ~= "Counter" then
			return
		end
		if result.outcome ~= "Hit" or not (move.Params and move.Params.ComboIndex == 3) then
			return
		end
		local b = target.extra.brain
		if not b or b.counterPending then
			return
		end
		b.counterPending = true
		local hitstop = (move.Hit and move.Hit.HitstopFrames or 0) / FPS
		CombatClock.delay(hitstop, function()
			b.counterPending = false
			if not target:alive() or not attacker:alive() then
				return
			end
			-- Burst out of hitstun (the point of this mode).
			FighterState.clearStun(target.state)
			if target.current then
				MoveRunner.cancel(target, "Counter")
			end
			face(target, attacker)
			Services.Combat.handle(target, { Type = "Move", MoveId = "Counter" })
		end)
	end)
end

return Brain

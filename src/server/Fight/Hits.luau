--!strict
--[[
	Hits: what happens when an attack touches somebody. The block, parry and dodge decision itself is
	made in Core/HitResolver.

	Order for one Blow: canHurt, combo cap, the resolver, armour, domain rule, attacker's BeforeHit, victim's
	BeforeHit, damage, stun or ragdoll, push, hitstop, statuses, eval and clock, AfterHit, Events.HitLanded, clients.
]]

local ChessClock = require("@game/ReplicatedStorage/Shared/Core/ChessClock")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Cooldowns = require("@game/ReplicatedStorage/Shared/Core/Cooldowns")
local Cuts = require("./Cuts")
local Events = require("../Events")
local FightTypes = require("./FightTypes")
local FighterState = require("@game/ReplicatedStorage/Shared/Core/FighterState")
local Fighters = require("./Fighters")
local Guard = require("@game/ReplicatedStorage/Shared/Core/Guard")
local Health = require("./Health")
local HitResolver = require("@game/ReplicatedStorage/Shared/Core/HitResolver")
local MoveClass = require("@game/ReplicatedStorage/Shared/Core/MoveClass")
local Push = require("../Body/Push")
local Ragdoll = require("../Body/Ragdoll")
local Rules = require("./Rules")
local Scenes = require("./Scenes")
local SlowMotion = require("../Body/SlowMotion")
local Statuses = require("./Statuses")
local Tell = require("./Tell")
local Types = require("@game/ReplicatedStorage/Shared/Types")

type Fighter = FightTypes.Fighter
type Blow = FightTypes.Blow

export type Options = {
	Cast: FightTypes.Cast?,
	MoveId: string,
	Family: string?,
	From: Vector3?, -- where the blow comes from, for block direction and knockback; default the attacker
}

local Feel = Config.Feel
local FPS = Feel.FPS
local COMBO = Config.Fight.Combo

local Hits = {}

-- The rules of the domain both are in, before the kits. Set by Domains.
Hits.DomainRule = nil :: ((Blow) -> ())?

------------------------------------------------------------------------------------------------
-- Combos: the fifty-point rule and one hit per fall
------------------------------------------------------------------------------------------------

type Combo = { Damage: number, LastHeld: number, Capped: boolean, FloorHits: number }

local combos: { [Fighter]: Combo } = setmetatable({}, { __mode = "k" }) :: any

local function comboOn(victim: Fighter): Combo
	local now, state = Fighters.time(victim), victim.State
	local combo = combos[victim]
	if not combo then
		combo = { Damage = 0, LastHeld = now, Capped = false, FloorHits = 0 }
		combos[victim] = combo
	end
	local freeSince = math.max(state.stunUntil, state.getUpUntil, combo.LastHeld)
	if now >= freeSince + COMBO.FreeFramesToReset / FPS then
		combo.Damage = 0
	end
	if now >= state.getUpUntil then
		combo.FloorHits = 0
		if combo.Capped then
			combo.Capped, combo.Damage = false, 0
		end
	end
	return combo
end

------------------------------------------------------------------------------------------------
-- Before the blow
------------------------------------------------------------------------------------------------

local function openCounter(victim: Fighter): FightTypes.Cast?
	local cast = victim.Cast
	if not (cast and cast.Move.Counter) then
		return nil
	end
	local frame = cast:Frame()
	local open = frame > cast.Move.Startup and frame <= cast.Move.Startup + cast.Move.Active
	return if open and not cast.Caught then cast else nil
end

-- Degrees between where the victim looks and where the blow comes from.
local function angleTo(victim: Fighter, from: Vector3): number
	local look = if victim.Player then victim.Aim.Look else victim.Root.CFrame.LookVector
	local to = from - victim.Root.Position
	local a, b = Vector3.new(look.X, 0, look.Z), Vector3.new(to.X, 0, to.Z)
	return if a.Magnitude < 0.01 or b.Magnitude < 0.01 then 0 else math.deg(a:Angle(b))
end

local function armourTakes(blow: Blow): boolean
	local cast = blow.Victim.Cast
	local armour = cast and cast.Move.Armour
	if not (cast and armour) then
		return false
	end
	local frame = cast:Frame()
	if frame < armour.From or frame > armour.To or armour.Hits <= 0 then
		return false
	end
	-- cast.Move belongs to this cast alone, so counting down in it is safe.
	local left = table.clone(armour)
	left.Hits -= 1
	cast.Move.Armour = left
	blow.Damage *= armour.Damage or 1
	return true
end

-- What a perfect dodge gives: the next hit is stronger.
local sharpened: { [Fighter]: number } = setmetatable({}, { __mode = "k" }) :: any

local function perfectDodge(attacker: Fighter, victim: Fighter)
	local rule = Feel.PerfectDodge
	SlowMotion.give({ attacker, victim }, rule.SlowRate, rule.SlowSeconds)
	sharpened[victim] = Fighters.time(victim) + rule.CounterSeconds
	if rule.RefundsDash then
		Cooldowns.clear(victim.Cooldowns, "Dash")
		Tell.vitals(victim, { Kind = "Cooldown", Move = "Dash", EndsAt = Tell.now(), Seconds = 0 })
	end
end

local function bonusOf(attacker: Fighter, damage: number): number
	local rule, untilTime = Feel.PerfectDodge, sharpened[attacker]
	if not untilTime then
		return 0
	end
	sharpened[attacker] = nil
	if Fighters.time(attacker) > untilTime then
		return 0
	end
	return math.min(damage * (rule.CounterDamage - 1), rule.CounterMaxBonus)
end

------------------------------------------------------------------------------------------------
-- After the decision
------------------------------------------------------------------------------------------------

local function stun(fighter: Fighter, frames: number, kind: FighterState.StunKind, reason: string)
	FighterState.applyStun(fighter.State, Fighters.time(fighter), frames / FPS, kind)
	Tell.body(fighter, { Kind = "Stun", Frames = frames, Reason = reason })
end

local function interrupt(fighter: Fighter)
	if fighter.Cast then
		fighter.Cast:Stop("Hit")
	end
end

-- Away from the blow; punches throw where the attacker looks, so that one can aim them.
local function directionOf(blow: Blow, from: Vector3): Vector3
	local offset = blow.Victim.Root.Position - from
	offset = Vector3.new(offset.X, 0, offset.Z)
	local cast = blow.Cast
	if cast and blow.Family ~= "Area" and blow.Family ~= "Summon" and blow.Family ~= "Projectile" then
		local look = cast:Here().LookVector
		if offset.Magnitude < 1 or look:Angle(offset) < math.rad(70) then
			return look
		end
	end
	return if offset.Magnitude > 0.1 then offset.Unit else blow.Attacker.Root.CFrame.LookVector
end

local function stopFrames(blow: Blow): number
	local rule = Feel.Hitstop
	local frames = if blow.Outcome == "Parried" then Feel.Parry.StopFrames else blow.Hit.Stop or 0
	if blow.Outcome == "Blocked" or blow.Outcome == "Armoured" then
		frames *= rule.BlockedMultiplier
	end
	if #Fighters.near(blow.Victim.Arena, blow.Victim.Root.Position, rule.CrowdRadius) >= 3 then
		frames *= rule.CrowdMultiplier
	end
	return math.min(math.floor(frames + 0.5), rule.MaxFrames)
end

local function guardShown(victim: Fighter)
	Tell.vitals(victim, { Kind = "Guard", Share = Guard.fraction(victim.Guard, Feel.Block) })
end

-- The body's side of a blow. Returns the frames of stun, for the message.
local function react(blow: Blow, direction: Vector3): number
	local victim, hit, outcome = blow.Victim, blow.Hit, blow.Outcome
	if outcome == "Blocked" then
		local frames = if blow.Cast and MoveClass.of(blow.MoveId) == "M1"
			then Feel.Block.M1BlockstunFrames
			else Feel.Block.SkillBlockstunFrames
		FighterState.applyStun(victim.State, Fighters.time(victim), frames / FPS, "Blockstun")
		guardShown(victim)
		return 0
	elseif outcome == "Parried" then
		interrupt(blow.Attacker)
		stun(blow.Attacker, Feel.Parry.AttackerStunFrames, "Parried", "Stagger")
		return 0
	elseif outcome == "GuardBreak" then
		victim.Model:SetAttribute("Blocking", false)
		guardShown(victim)
		interrupt(victim)
		stun(victim, Feel.Block.GuardBreakStunFrames, "GuardBreak", "GuardBreak")
		return Feel.Block.GuardBreakStunFrames
	elseif outcome ~= "Hit" then
		return 0
	end

	interrupt(victim)
	if hit.Launch or hit.Push or hit.Down then
		Push.stop(victim)
	end
	if hit.Down and hit.Down > 0 then
		local falling = FighterState.isRagdolled(victim.State, Fighters.time(victim))
		if not falling or hit.Launch then
			Ragdoll.start(victim, hit.Down, not hit.Unescapable)
			if hit.Launch then
				Push.launch(victim, direction, hit.Launch, hit.Down)
			end
		end
		return hit.Down
	end
	if hit.Stun and hit.Stun > 0 then
		stun(victim, hit.Stun, "Hitstun", "Hit")
	end
	if hit.Push then
		Push.slide(victim, direction, hit.Push.Distance, hit.Push.Frames)
	end
	return hit.Stun or 0
end

-- A move that lands puts half a second back on the clock, once per cast.
local credited: { [FightTypes.Cast]: boolean } = setmetatable({}, { __mode = "k" }) :: any

local function increment(blow: Blow)
	local cast = blow.Cast
	if not cast or credited[cast] then
		return
	end
	credited[cast] = true
	local attacker = blow.Attacker
	local left = ChessClock.increment(attacker.Clock, Feel.Clock, Fighters.time(attacker))
	Tell.vitals(attacker, { Kind = "Clock", Seconds = left, At = Tell.now(), PerSecond = Feel.Clock.RefillPerSecond })
end

local function capCombo(blow: Blow)
	local victim = blow.Victim
	local combo = comboOn(victim)
	combo.Damage += blow.Damage
	combo.LastHeld = Fighters.time(victim)
	if combo.Damage >= COMBO.DamageCap and not combo.Capped and not victim.State.dead then
		combo.Capped = true
		if not FighterState.isRagdolled(victim.State, Fighters.time(victim)) then
			Ragdoll.start(victim, Feel.Ragdoll.DefaultFrames, false)
		end
	end
end

local function badgeOf(blow: Blow): string?
	if blow.Outcome == "Armoured" then
		return "Inaccuracy"
	elseif blow.Outcome ~= "Hit" then
		return nil
	end
	return blow.Hit.Badge
end

local function tell(blow: Blow, direction: Vector3, stop: number, stunned: number, from: Vector3, perfect: boolean)
	local victim = blow.Victim
	local toward = from - victim.Root.Position
	toward = if toward.Magnitude > 0.1 then toward.Unit else -direction
	Tell.near(victim, {
		Kind = "Hit",
		Attacker = blow.Attacker.Id,
		Victim = victim.Id,
		Cast = if blow.Cast then blow.Cast.Id else nil,
		Move = blow.MoveId,
		Outcome = blow.Outcome,
		Damage = blow.Damage,
		At = victim.Root.Position + toward * 0.9 + Vector3.new(0, 0.4, 0),
		Direction = direction,
		Stop = stop,
		Stun = stunned,
		Shake = blow.Hit.Shake,
		Badge = badgeOf(blow),
		Killed = blow.Killed,
		Perfect = if perfect then true else nil,
	})
end

local function run(hook: ((Fighter, Blow) -> ())?, fighter: Fighter, blow: Blow)
	if hook then
		hook(fighter, blow)
	end
end

------------------------------------------------------------------------------------------------
-- The blow
------------------------------------------------------------------------------------------------

-- Everything a decided blow does to both of them and tells everybody.
local function land(blow: Blow, from: Vector3)
	local attacker, victim, numbers = blow.Attacker, blow.Victim, blow.Hit
	local connected = blow.Outcome == "Hit" or blow.Outcome == "GuardBreak"
	local killed = false
	if blow.Damage > 0 and blow.Outcome ~= "Dodged" and blow.Outcome ~= "Countered" then
		blow.Damage, killed = Health.take(victim, blow.Damage, blow.MoveId, not numbers.NonLethal, attacker)
	end
	blow.Killed = killed

	local direction = directionOf(blow, from)
	local stunned = 0
	if not killed then
		stunned = react(blow, direction)
	elseif numbers.Launch then
		Push.launch(victim, direction, numbers.Launch, numbers.Down or 0)
	end
	local stop = if blow.Outcome == "Dodged" then 0 else stopFrames(blow)
	if stop > 0 then
		SlowMotion.freeze({ attacker, victim }, stop)
	end
	if blow.Outcome == "Dodged" and blow.Perfect then
		perfectDodge(attacker, victim)
	end
	if connected and not killed then
		if numbers.Status then
			Statuses.give(victim, numbers.Status.Id, numbers.Status.Seconds, nil, attacker)
		end
		capCombo(blow)
	end
	if connected then
		increment(blow)
	end

	run(attacker.Kit.AfterHit, attacker, blow)
	run(victim.Kit.AfterHit, victim, blow)
	Events.HitLanded:Fire(blow)
	tell(blow, direction, stop, stunned, from, blow.Perfect)
	if killed then
		Health.fall(victim, attacker, blow.MoveId)
	end
end

-- The scene comes first, then the blow with all its force.
local function landAfter(scene: Scenes.Scene, blow: Blow, from: Vector3)
	blow.Cast = nil -- it is over; the scene has ended it
	scene.Ended = function(reason)
		if reason == "Done" and not (blow.Attacker.State.dead or blow.Victim.State.dead) then
			land(blow, from)
		end
	end
end

-- Would this end the fight with a scene? Then the scene runs and the blow lands at its mark. A scene a kit has asked for
-- also plays when the victim gets up again; that blow lands after it.
local function finishWithScene(blow: Blow, from: Vector3): boolean
	local attacker, victim, move = blow.Attacker, blow.Victim, blow.Move
	local kills = not blow.Hit.NonLethal and blow.Damage >= victim.State.hp
	local name = blow.Scene or (if move and move.Finisher and kills then "Finisher" else nil)
	if blow.Outcome ~= "Hit" or attacker.State.dead or not (name and attacker.Character.Scenes[name]) then
		return false
	end
	local feet, other = Fighters.feet(attacker), Fighters.feet(victim)
	local toward = Vector3.new(other.X, feet.Y, other.Z)
	local origin = if (toward - feet.Position).Magnitude > 0.5 then CFrame.lookAt(feet.Position, toward) else feet
	local scene = Scenes.play(attacker.Character.Id, name, { attacker, victim }, origin)
	if not scene then
		return false
	elseif not kills then
		landAfter(scene, blow, from)
		return true
	end
	task.spawn(function()
		scene:Mark("Hit")
		if victim.State.dead or Fighters.get(victim.Id) ~= victim then
			return
		end
		local taken = Health.take(victim, victim.State.hp, blow.MoveId, true, attacker)
		blow.Damage, blow.Killed = taken, true
		tell(blow, origin.LookVector, 0, 0, attacker.Root.Position, false)
		run(attacker.Kit.AfterHit, attacker, blow)
		run(victim.Kit.AfterHit, victim, blow)
		Events.HitLanded:Fire(blow)
		Health.fall(victim, attacker, blow.MoveId)
	end)
	return true
end

-- Some blows are worth a signature cut (Fight/Cuts). It comes before the blow, which then lands with all its force.
local function cutFirst(blow: Blow, from: Vector3): boolean
	local attacker, victim, move = blow.Attacker, blow.Victim, blow.Move
	local name, hero, other = nil :: string?, attacker, victim
	local kills = blow.Outcome == "Hit" and not blow.Hit.NonLethal and blow.Damage >= victim.State.hp
	if kills and Rules.DecidesDuel and Rules.DecidesDuel(victim) then
		name = "LastHit"
	elseif blow.Outcome == "Hit" and not kills then
		if Cuts.clash(attacker, victim, blow.MoveId) then
			return true
		end
		-- A blow that only takes hold of somebody does no damage; the cut belongs to the one that does.
		name = if move and move.Cut and blow.Damage > 0 then "Strike" else nil
	elseif blow.Outcome == "Parried" then
		name, hero, other = "Answer", victim, attacker
	end
	local scene = name and Cuts.play(name, hero, other, attacker == hero)
	if not scene then
		return false
	end
	if attacker ~= hero then
		blow.Cast = nil -- it is over; the scene has ended it
	end
	scene.Returned = function()
		if not (attacker.State.dead or victim.State.dead) then
			land(blow, from)
		end
	end
	return true
end

-- Returns the outcome. Safe to call for anyone at any time: it refuses what the rules forbid.
function Hits.deal(attacker: Fighter, victim: Fighter, hit: any, options: Options): string
	if not Fighters.canHurt(attacker, victim) then
		return "Dodged"
	end
	local now = Fighters.time(victim)
	local combo = comboOn(victim)
	if combo.Capped then
		return "Dodged"
	elseif FighterState.isRagdolled(victim.State, now) then
		if not hit.Grounded or combo.FloorHits >= Feel.Ragdoll.GroundedHitsPerKnockdown then
			return "Dodged"
		end
		combo.FloorHits += 1
	end

	local cast = options.Cast
	local move = if cast then cast.Move else nil
	local family = options.Family or (move and move.Family) or "Melee"
	local from = options.From or attacker.Root.Position
	local numbers: Types.Hit = table.clone(hit)
	local angle = angleTo(victim, from)
	local damage = numbers.Damage * Statuses.damage(attacker)
	local counter = openCounter(victim)

	if counter and family == "Projectile" and counter.Params.ProjectileDodge then
		counter.Caught, counter.CaughtFamily = attacker, family
		return "Dodged"
	end

	local parryRule: any = Feel.Parry
	if victim.Kit.ParryFrames then
		local frames = victim.Kit.ParryFrames(victim, attacker, options.MoveId)
		if frames then
			parryRule = table.clone(parryRule)
			parryRule.WindowFrames = frames
		end
	end
	local parryable = if numbers.Parryable == nil then family ~= "Projectile" else numbers.Parryable
	local verdict = HitResolver.resolve(victim.State, victim.Guard, {
		Damage = damage,
		Guard = numbers.Guard or 0,
		Family = family,
		IsM1 = MoveClass.of(options.MoveId) == "M1",
		Blockable = numbers.Blockable ~= false,
		Parryable = parryable,
		BreaksGuard = numbers.BreaksGuard == true,
	}, {
		now = now,
		angle = angle,
		fps = FPS,
		perfectDodgeFrames = Feel.PerfectDodge.WindowFrames,
		catches = if counter and counter.Move.Counter then counter.Move.Counter.Catches else nil,
	}, Feel.Block, parryRule)

	local blow: Blow = {
		Attacker = attacker,
		Victim = victim,
		Cast = cast,
		Move = move,
		MoveId = options.MoveId,
		Family = family,
		Hit = numbers,
		Damage = verdict.damage,
		Outcome = verdict.outcome,
		FromBehind = angle > 100,
		Perfect = verdict.perfect,
		Killed = false,
	}
	if blow.Outcome == "Hit" and armourTakes(blow) then
		blow.Outcome = "Armoured"
	end
	if Hits.DomainRule then
		Hits.DomainRule(blow)
	end
	run(attacker.Kit.BeforeHit, attacker, blow)
	run(victim.Kit.BeforeHit, victim, blow)
	local connected = blow.Outcome == "Hit" or blow.Outcome == "GuardBreak"
	if connected and blow.Damage > 0 then
		blow.Damage += bonusOf(attacker, blow.Damage)
	end

	if blow.Outcome == "Countered" and counter then
		counter.Caught, counter.CaughtFamily = attacker, family
		interrupt(attacker)
	elseif finishWithScene(blow, from) then
		return "Hit"
	end

	if cutFirst(blow, from) then
		return blow.Outcome
	end
	land(blow, from)
	return blow.Outcome
end

-- Damage that isn't a hit: zugzwang, a clock that ran out, the price of a move. It never kills unless allowed to.
function Hits.hurt(fighter: Fighter, amount: number, source: string, mayKill: boolean?, by: Fighter?)
	local _, killed = Health.take(fighter, amount, source, mayKill == true, by)
	if killed then
		Health.fall(fighter, by, source)
	end
end

function Hits.heal(fighter: Fighter, amount: number)
	Health.heal(fighter, amount)
end

return Hits

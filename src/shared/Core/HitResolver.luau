--!strict
--[[
	HitResolver: what happens when an attack touches a defender.

	Order of checks:
	  1. Invulnerable (i-frames, get-up, scene lock) -> "Dodged", maybe a perfect dodge
	  2. An open counter that catches this family of attack -> "Countered"
	  3. Blocking, attack from the front and blockable:
	       parry window and parryable -> "Parried"
	       the attack breaks guard, or the meter is full -> "GuardBreak"
	       otherwise -> "Blocked"
	  4. Otherwise -> "Hit"
	A parry beats an attack that breaks guard. Nothing but i-frames beats an attack that can't be blocked.
	It only decides, except that a blocked hit fills the guard meter. Owner: CORE_FEEL. Pure module.
]]

local FighterState = require("./FighterState")
local Guard = require("./Guard")

local HitResolver = {}

export type Outcome = "Hit" | "Blocked" | "Parried" | "GuardBreak" | "Dodged" | "Countered"

export type Attack = {
	Damage: number,
	Guard: number, -- how much blocking it fills the guard meter
	Family: string, -- "Melee", "Projectile", "Grab", "Area", "Summon", "Domain"
	IsM1: boolean,
	Blockable: boolean,
	Parryable: boolean,
	BreaksGuard: boolean,
}

export type Context = {
	now: number, -- the defender's time
	angle: number, -- degrees between the defender's facing and the attacker
	fps: number,
	perfectDodgeFrames: number,
	catches: { string }?, -- the families the defender's open counter takes
}

export type Result = { outcome: Outcome, damage: number, perfect: boolean, dodge: string? }

local function result(outcome: Outcome, damage: number): Result
	return { outcome = outcome, damage = damage, perfect = false, dodge = nil }
end

function HitResolver.resolve(
	defender: FighterState.State,
	guard: Guard.State,
	attack: Attack,
	ctx: Context,
	block: Guard.BlockConfig,
	parry: Guard.ParryConfig
): Result
	local now = ctx.now

	if FighterState.isInvulnerable(defender, now) then
		local dodged = result("Dodged", 0)
		local window = FighterState.invulnerableWindow(defender, now)
		if window then
			dodged.dodge = window.Source
			dodged.perfect = window.IsDodge and now - window.ActionStart < ctx.perfectDodgeFrames / ctx.fps - 1e-7
		end
		return dodged
	end

	if ctx.catches and table.find(ctx.catches, attack.Family) then
		return result("Countered", 0)
	end

	if guard.blocking and attack.Blockable and Guard.coversAngle(ctx.angle, block) then
		if attack.Parryable and Guard.isParryWindow(guard, now, parry, ctx.fps) then
			return result("Parried", 0)
		end
		local chip = if attack.IsM1 then 0 else attack.Damage * block.SkillChip
		if attack.BreaksGuard then
			Guard.breakGuard(guard, now)
			return result("GuardBreak", attack.Damage)
		end
		local broke = Guard.absorb(guard, attack.Guard, now, block)
		return result(if broke then "GuardBreak" else "Blocked", chip)
	end

	return result("Hit", attack.Damage)
end

return HitResolver

--!strict
--[[
	HitResolver: what happens when an attack touches a defender.

	Order of checks:
	  1. Invulnerable (i-frames, get-up, cutscene lock) -> "Dodged" (maybe a perfect dodge)
	  2. Blocking and the attack comes from the front:
	       parry window and the attack is parryable -> "Parried"
	       the attack breaks guard (M1 hit 4)        -> "GuardBreak"
	       otherwise the block absorbs it            -> "Blocked" (or "GuardBreak" if the meter fills)
	  3. Otherwise -> "Hit"
	The caller passes the FighterState and Guard modules' data; this module only decides. It does mutate the
	guard meter when the block absorbs a hit, because that is part of the decision.
	Pure module (requires nothing; collaborators are passed in).
]]

local HitResolver = {}

export type Outcome = "Hit" | "Blocked" | "Parried" | "GuardBreak" | "Dodged"

export type Attack = {
	Damage: number,
	GuardDamage: number,
	Parryable: boolean,
	Blockable: boolean,
	BreaksGuard: boolean,
}

export type Context = {
	now: number,
	angleFromFacing: number, -- degrees between the defender's facing and the direction to the attacker
	fps: number,
	perfectDodgeFrames: number,
}

export type Result = {
	outcome: Outcome,
	damage: number,
	perfectDodge: boolean,
	dodgeSource: string?,
	guardBroken: boolean,
}

export type Deps = {
	FighterState: any,
	Guard: any,
	DashRules: any,
}

function HitResolver.resolve(
	deps: Deps,
	fighter: any,
	guard: any,
	attack: Attack,
	ctx: Context,
	blockCfg: any,
	parryCfg: any
): Result
	local FS, G = deps.FighterState, deps.Guard
	local now = ctx.now

	-- 1. Invulnerability.
	if FS.isInvulnerable(fighter, now) then
		local w = FS.invulnerableWindow(fighter, now)
		local perfect = false
		if w and w.IsDodge then
			perfect = deps.DashRules.isPerfectDodge(w.ActionStart, now, ctx.perfectDodgeFrames, ctx.fps)
		end
		return {
			outcome = "Dodged",
			damage = 0,
			perfectDodge = perfect,
			dodgeSource = if w then w.Source else "Locked",
			guardBroken = false,
		}
	end

	-- 2. Block / parry.
	if guard.blocking and attack.Blockable and G.coversAngle(ctx.angleFromFacing, blockCfg) then
		if attack.Parryable and G.isParryWindow(guard, now, parryCfg, ctx.fps) then
			return { outcome = "Parried", damage = 0, perfectDodge = false, dodgeSource = nil, guardBroken = false }
		end
		if attack.BreaksGuard then
			G.breakGuard(guard, now)
			return {
				outcome = "GuardBreak",
				damage = attack.Damage * (1 - blockCfg.DamageReduction),
				perfectDodge = false,
				dodgeSource = nil,
				guardBroken = true,
			}
		end
		local reduced, broke = G.absorb(guard, attack.Damage, attack.GuardDamage, now, blockCfg)
		return {
			outcome = if broke then "GuardBreak" else "Blocked",
			damage = reduced,
			perfectDodge = false,
			dodgeSource = nil,
			guardBroken = broke,
		}
	end

	-- 3. Clean hit.
	return { outcome = "Hit", damage = attack.Damage, perfectDodge = false, dodgeSource = nil, guardBroken = false }
end

return HitResolver

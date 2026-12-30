--!strict
--[[
	Hits: the only place where health goes down. Owner: CORE_KIT; the block, parry and dodge decision itself is
	Core/HitResolver, which belongs to CORE_FEEL.

	Order for one Blow: canHurt, combo cap, the resolver, armour, domain rule, attacker's BeforeHit, victim's
	BeforeHit, damage, stun or ragdoll, push, hitstop, statuses, eval and clock, AfterHit, Events.HitLanded, clients.
]]

local FightTypes = require("./FightTypes")

type Fighter = FightTypes.Fighter

export type Options = {
	Cast: FightTypes.Cast?,
	MoveId: string,
	Family: string?,
	From: Vector3?, -- where the blow comes from, for block direction and knockback; default the attacker
}

local Hits = {}

-- Returns the outcome. Safe to call for anyone at any time: it refuses what the rules forbid.
function Hits.deal(_attacker: Fighter, _victim: Fighter, _hit: any, _options: Options): string
	return "Dodged"
end

-- Damage that isn't a hit: zugzwang, a clock that ran out, the price of a move. It never kills unless allowed to.
function Hits.hurt(_fighter: Fighter, _amount: number, _source: string, _mayKill: boolean?, _by: Fighter?) end

function Hits.heal(_fighter: Fighter, _amount: number) end

return Hits

--!strict
-- Magnus on the server: which behaviour does what, his passive, his armour. Design: docs/v3/characters/magnus.md

local Awakenings = require("../Fight/Awakenings")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local Domains = require("../Fight/Domains")
local Endgame = require("@self/Endgame")
local Events = require("../Events")
local FightTypes = require("../Fight/FightTypes")
local KingWalk = require("@self/KingWalk")
local MoveClass = require("@game/ReplicatedStorage/Shared/Core/MoveClass")
local Principle = require("@self/Principle")
local Shockwave = require("@self/Shockwave")
local Simplify = require("@self/Simplify")
local Tell = require("../Fight/Tell")
local TenThreats = require("@self/TenThreats")
local Trades = require("@self/Trades")

type Fighter = FightTypes.Fighter
type Blow = FightTypes.Blow

local AWAKE: any = Characters.get("Magnus").Awakening.Params

-- A hit that he didn't feel: one point of the armour is gone.
local function shrugOff(fighter: Fighter, blow: Blow)
	local cast = fighter.Cast
	local armour = cast and cast.Move.Armour
	if cast and armour then
		cast:Show("Unmoved", { Left = armour.Hits, From = blow.Attacker.Id })
	end
	Events.Deed:Fire(fighter, "Principle", 1)
end

local function trade(fighter: Fighter, blow: Blow)
	local victim = blow.Victim
	local domain = Domains.of(victim)
	local inside = domain ~= nil and domain.Owner == fighter
	local slot = Trades.after(blow, if domain and inside then Endgame.taken(domain, victim) else {})
	if not slot then
		return
	end
	if domain and inside and domain:Affects(victim) > 0 then
		Endgame.take(domain, victim, slot)
	else
		Trades.lock(victim, { slot }, (blow.Move :: any).Hit.Status.Seconds, fighter)
	end
	if blow.Cast then
		blow.Cast:Show("Traded", { Victim = victim.Id, Slot = slot })
	end
	Tell.near(fighter, { Kind = "Say", Fighter = fighter.Id, Line = "Traded" })
end

local Kit: FightTypes.Kit = {
	Moves = {
		Shockwave = Shockwave,
		KingWalk = KingWalk,
		Principle = Principle.run,
		Simplify = Simplify,
	},
	Starting = function(fighter, cast)
		Principle.strengthen(fighter, cast)
		local move = cast.Move
		if
			Awakenings.isAwake(fighter)
			and MoveClass.of(cast.MoveId) == "Skill"
			and move.Kind ~= "Domain"
			and not move.Armour
		then
			move.Armour = {
				From = 1,
				To = move.Startup + move.Active,
				Hits = AWAKE.ArmourOnSkills,
				Damage = AWAKE.ArmourDamage,
			}
		end
	end,
	Step = function(fighter)
		TenThreats.step(fighter)
		Principle.step(fighter)
	end,
	BeforeHit = function(fighter, blow)
		if fighter ~= blow.Attacker or not blow.Move then
			return
		end
		if blow.Damage > 0 and MoveClass.of(blow.MoveId) == "Skill" then
			blow.Damage += Principle.bonus(fighter, blow.Move)
		end
		Trades.before(blow)
	end,
	AfterHit = function(fighter, blow)
		if fighter == blow.Attacker then
			TenThreats.count(fighter, blow)
			trade(fighter, blow)
		elseif blow.Outcome == "Armoured" then
			shrugOff(fighter, blow)
		end
	end,
	Domain = Endgame.Rules,
}

return Kit

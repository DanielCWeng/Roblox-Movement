--!strict
--[[
	GuessTheRating: the rules inside Gotham's domain. Everybody starts at 2000; mistakes cost points, clean play brings some
	back; a low number makes every hit hurt more. At 300 his next hit is the reveal. Numbers: Domain.Params, Core/GuessRating.
	The number is an attribute of the model, "GuessRating"; clients draw it over the head.
]]

local Events = require("../../Events")
local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local GuessRating = require("@game/ReplicatedStorage/Shared/Core/GuessRating")
local MoveClass = require("@game/ReplicatedStorage/Shared/Core/MoveClass")
local Punches = require("@game/ReplicatedStorage/Shared/Core/Punches")
local Tell = require("../../Fight/Tell")

type Fighter = FightTypes.Fighter
type Domain = FightTypes.Domain
type Swing = { Cast: FightTypes.Cast, Arrived: boolean }
type Guest = { Card: GuessRating.Card, Swing: Swing? }

local ATTRIBUTE = "GuessRating"

local function guests(domain: Domain): { [Fighter]: Guest }
	domain.Memory.Guests = domain.Memory.Guests or {}
	return domain.Memory.Guests
end

local function guestOf(domain: Domain, fighter: Fighter): Guest
	local all = guests(domain)
	local known: Guest? = all[fighter]
	if known then
		return known
	end
	local guest: Guest = { Card = GuessRating.new(domain.Params :: any), Swing = nil }
	all[fighter] = guest
	fighter.Model:SetAttribute(ATTRIBUTE, guest.Card.Rating)
	return guest
end

local function change(domain: Domain, fighter: Fighter, points: number, why: string)
	local card = guestOf(domain, fighter).Card
	local affects = domain:Affects(fighter)
	if points < 0 then
		points *= affects
	end
	local changed = GuessRating.change(card, math.round(points), Fighters.time(fighter), domain.Params :: any)
	if changed == 0 then
		return
	end
	fighter.Model:SetAttribute(ATTRIBUTE, card.Rating)
	domain:Show("Rating", { Fighter = fighter.Id, Rating = card.Rating, Change = changed, Why = why })
	if card.Rating <= domain.Params.Floor and not card.Revealed then
		domain:Show("Bottom", { Fighter = fighter.Id })
		Events.Deed:Fire(domain.Owner, "ThreeHundred", 1)
	end
end

-- Something swung at nobody: noticed when the move is over and had come as far as its active frames.
local function watchSwing(domain: Domain, fighter: Fighter, guest: Guest)
	local swing, cast = guest.Swing, fighter.Cast
	if swing and swing.Cast ~= cast then
		guest.Swing = nil
		if swing.Arrived and next(swing.Cast.Landed) == nil then
			change(domain, fighter, -domain.Params.Drops.Whiff, "Whiff")
		end
	end
	if cast and not guest.Swing and (cast.Move.Hit or cast.Move.Hits) then
		guest.Swing = { Cast = cast, Arrived = false }
	end
	local now = guest.Swing
	if now and now.Cast:Frame() > now.Cast.Move.Startup + now.Cast.Move.Active then
		now.Arrived = true
	end
end

local function dropFor(domain: Domain, blow: FightTypes.Blow): (number, string)
	local drops = domain.Params.Drops
	if blow.Outcome == "GuardBreak" then
		return drops.GuardBreak, "GuardBreak"
	elseif MoveClass.of(blow.MoveId) == "Skill" then
		return drops.Skill, "Skill"
	end
	local move = Punches.get(blow.Attacker.Character, blow.MoveId)
	local isLast = move ~= nil and move.Hit ~= nil and move.Hit.Down ~= nil
	return if isLast then drops.Finisher else drops.M1, "Hit"
end

-- At the bottom: "It's THREE HUNDRED?!" Once for each of them, and it never knocks anybody out.
local function reveal(domain: Domain, blow: FightTypes.Blow, guest: Guest)
	guest.Card.Revealed = true
	blow.Damage = math.max(blow.Damage, domain.Params.FinisherDamage * domain:Affects(blow.Victim))
	blow.Hit.NonLethal = true
	blow.Hit.Badge, blow.Hit.Shake = "Brilliant", "Heavy"
	Tell.near(domain.Owner, { Kind = "Say", Fighter = domain.Owner.Id, Line = "ThreeHundred" })
	domain:Show("Reveal", { Fighter = blow.Victim.Id })
end

local Rules: FightTypes.DomainRules = {
	Opened = function(domain)
		for _, fighter in domain.Inside do
			guestOf(domain, fighter)
			change(domain, fighter, -domain.Params.FirstDrop, "Law")
		end
	end,
	Step = function(domain)
		for _, fighter in domain.Inside do
			watchSwing(domain, fighter, guestOf(domain, fighter))
		end
	end,
	Hit = function(domain, blow)
		local gains, outcome = domain.Params.Gains, blow.Outcome
		if blow.Victim == domain.Owner then
			if outcome == "Hit" or outcome == "GuardBreak" then
				change(domain, blow.Attacker, gains.Hit, "Hit")
			end
			return
		end
		local victim = blow.Victim
		local guest = guestOf(domain, victim)
		if outcome == "Hit" or outcome == "GuardBreak" then
			blow.Damage *= GuessRating.damage(guest.Card, domain:Affects(victim), domain.Params :: any)
			if
				blow.Attacker == domain.Owner
				and guest.Card.Rating <= domain.Params.Floor
				and not guest.Card.Revealed
				and domain:Affects(victim) > 0
			then
				reveal(domain, blow, guest)
			end
			local points, why = dropFor(domain, blow)
			change(domain, victim, -points, why)
		elseif outcome == "Blocked" then
			change(domain, victim, gains.Block, "Block")
		elseif outcome == "Parried" then
			change(domain, victim, gains.Parry, "Parry")
		elseif outcome == "Dodged" and blow.Perfect then
			change(domain, victim, gains.PerfectDodge, "Dodge")
		end
	end,
	Closed = function(domain)
		for fighter in guests(domain) do
			fighter.Model:SetAttribute(ATTRIBUTE, nil)
		end
	end,
}

return Rules

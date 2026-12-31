--!strict
--[[
	GoodGame: her passive. Whoever she has knocked down and who gets up again finds a hand held out. If both stand still for a moment,
	near enough, both heal, and she gets a little meter. She means it. Whether it is wise to stand still in front of a cow is
	another matter, and whoever hits the hand has ended the offer.
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")
local Dashes = require("../../Body/Dashes")
local EvalBar = require("@game/ReplicatedStorage/Shared/Core/EvalBar")
local Events = require("../../Events")
local FightTypes = require("../../Fight/FightTypes")
local FighterState = require("@game/ReplicatedStorage/Shared/Core/FighterState")
local Fighters = require("../../Fight/Fighters")
local Hits = require("../../Fight/Hits")
local Tell = require("../../Fight/Tell")

type Fighter = FightTypes.Fighter
type Blow = FightTypes.Blow
type Offer = {
	Victim: Fighter,
	Opens: number?, -- the moment they were up again
	Still: number, -- seconds so far
	Spots: { Vector3 }?, -- where the two were when they began to stand still
}

local MOST_WAIT = 6 -- seconds on the floor until the hand is taken back

local GoodGame = {}

local function rules(fighter: Fighter): any
	return fighter.Character.Passive.Params
end

local function offersOf(fighter: Fighter): { Offer }
	fighter.Memory.Offers = fighter.Memory.Offers or {}
	return fighter.Memory.Offers
end

local function show(fighter: Fighter, cue: string, victim: Fighter, seconds: number?)
	Tell.near(fighter, {
		Kind = "Show",
		Fighter = fighter.Id,
		Cast = 0,
		Cue = cue,
		Data = { Victim = victim.Id, Seconds = seconds, Range = rules(fighter).Range },
	})
end

local function drop(fighter: Fighter, victim: Fighter)
	local offers = offersOf(fighter)
	for i = #offers, 1, -1 do
		if offers[i].Victim == victim then
			if offers[i].Opens then
				show(fighter, "OfferEnds", victim)
			end
			table.remove(offers, i)
		end
	end
end

-- After every blow between them: a knockdown starts a new offer, anything else ends an open one.
function GoodGame.after(fighter: Fighter, blow: Blow)
	local other = if blow.Attacker == fighter then blow.Victim else blow.Attacker
	if blow.Outcome == "Dodged" then
		return
	end
	drop(fighter, other)
	local met = fighter.Memory.KeepHands or {}
	local again = met[other.Id]
	local down = blow.Hit.Down and blow.Hit.Down > 0
	if
		blow.Attacker == fighter
		and blow.Outcome == "Hit"
		and down
		and not blow.Killed
		and not other.State.dead
		and not (again and Fighters.time(fighter) < again)
	then
		table.insert(offersOf(fighter), { Victim = other, Opens = nil, Still = 0, Spots = nil })
	end
end

local function rests(fighter: Fighter): boolean
	local now = Fighters.time(fighter)
	return fighter.Cast == nil
		and not fighter.Guard.blocking
		and not Dashes.isDashing(fighter)
		and (FighterState.canAct(fighter.State, now))
end

local function shake(fighter: Fighter, victim: Fighter)
	local params = rules(fighter)
	Hits.heal(fighter, params.Heal)
	Hits.heal(victim, params.Heal)
	local eval = fighter.Eval
	if not EvalBar.isAwakened(eval, Fighters.time(fighter)) then
		eval.value = math.min(Config.Fight.Eval.Max, eval.value + params.Meter)
	end
	fighter.Model:SetAttribute("Eval", eval.value)
	Tell.vitals(fighter, { Kind = "Meter", Eval = eval.value, Score = fighter.Score })
	local met = fighter.Memory.KeepHands or {}
	fighter.Memory.KeepHands = met
	met[victim.Id] = Fighters.time(fighter) + params.AgainSeconds
	show(fighter, "HandsMeet", victim)
	Tell.near(fighter, { Kind = "Say", Fighter = fighter.Id, Line = "Taken" })
	Events.Deed:Fire(fighter, "GoodGame", 1)
end

local function moved(offer: Offer, a: Vector3, b: Vector3, studs: number): boolean
	local spots = offer.Spots
	return spots == nil or (a - spots[1]).Magnitude > studs or (b - spots[2]).Magnitude > studs
end

-- True: it is over.
local function consider(fighter: Fighter, offer: Offer, dt: number): boolean
	local params, now, victim = rules(fighter), Fighters.time(fighter), offer.Victim
	if victim.State.dead or Fighters.get(victim.Id) ~= victim or victim.Arena ~= fighter.Arena then
		return true
	elseif not offer.Opens then
		offer.Still += dt
		if FighterState.isRagdolled(victim.State, Fighters.time(victim)) then
			return offer.Still > MOST_WAIT
		end
		offer.Opens, offer.Still = now, 0
		show(fighter, "Offer", victim, params.OfferSeconds)
		return false
	elseif now > (offer.Opens :: number) + params.OfferSeconds and offer.Still == 0 then
		return true
	end
	local a, b = fighter.Root.Position, victim.Root.Position
	local near = (a - b).Magnitude <= params.Range
	if not (near and rests(fighter) and rests(victim)) or moved(offer, a, b, params.StillStuds) then
		if offer.Still > 0 then
			show(fighter, "OfferShy", victim)
		end
		offer.Still = 0
		offer.Spots = { a, b }
		return false
	end
	if offer.Still == 0 then
		show(fighter, "OfferTaken", victim, params.StillSeconds)
	end
	offer.Still += dt
	if offer.Still >= params.StillSeconds then
		shake(fighter, victim)
		return true
	end
	return false
end

function GoodGame.step(fighter: Fighter, dt: number)
	local offers = offersOf(fighter)
	for i = #offers, 1, -1 do
		local offer = offers[i]
		if consider(fighter, offer, dt) then
			table.remove(offers, i)
			if offer.Opens then
				show(fighter, "OfferEnds", offer.Victim)
			end
		end
	end
end

return GoodGame

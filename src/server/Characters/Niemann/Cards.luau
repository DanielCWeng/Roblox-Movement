--!strict
--[[
	Cards: his passive. He draws one when he appears and after every K.O.; all five come up once before any comes back, also
	from one life to the next. Which one it is stands on the model as the attribute "Card": his lanyard shows it to everybody,
	and his own client walks faster with it (client/Characters/Niemann/Card).
]]

local CardBag = require("@game/ReplicatedStorage/Shared/Core/CardBag")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Events = require("../../Events")
local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Hits = require("../../Fight/Hits")
local MoveClass = require("@game/ReplicatedStorage/Shared/Core/MoveClass")
local Tell = require("../../Fight/Tell")

type Fighter = FightTypes.Fighter
type Card = {
	Id: string,
	Name: string,
	Speed: number?,
	Damage: number?,
	CooldownRate: number?,
	Health: number?,
	HealPerHit: number?,
}

local SELF = Characters.get("Niemann")
local WALK = Config.Feel.Walk

local Cards = {}

local byId: { [string]: Card } = {}
local ids: { string } = {}
for _, card in (SELF.Passive.Params :: any).Cards :: { Card } do
	byId[card.Id] = card
	table.insert(ids, card.Id)
end

local random = Random.new()
local bags: { [any]: CardBag.Bag } = setmetatable({}, { __mode = "k" }) :: any -- by player, or by dummy

-- The movement check and the feet of dummies ask the character how fast somebody may be. One quick copy for all of them.
local quick: { [number]: any } = {}
local function paced(share: number): any
	if share == 1 then
		return SELF
	elseif not quick[share] then
		local copy = table.clone(SELF)
		copy.Walk = (SELF.Walk or WALK.Speed) * share
		copy.Sprint = (SELF.Sprint or WALK.SprintSpeed) * share
		quick[share] = copy
	end
	return quick[share]
end

function Cards.of(fighter: Fighter): Card?
	return byId[fighter.Memory.Card]
end

local function setHealth(fighter: Fighter, extra: number)
	local state = fighter.State
	local before = state.maxHp
	state.maxHp += extra - (fighter.Memory.CardHealth or 0)
	state.hp = math.clamp(state.hp + math.max(0, state.maxHp - before), math.min(state.hp, 1), state.maxHp)
	fighter.Memory.CardHealth = extra
	fighter.Model:SetAttribute("MaxHealth", state.maxHp)
	fighter.Model:SetAttribute("Health", state.hp)
end

-- Puts this card into his lanyard. Everything the old one did is over.
function Cards.give(fighter: Fighter, id: string)
	local card = byId[id]
	fighter.Memory.Card = id
	fighter.Character = paced(card.Speed or 1)
	setHealth(fighter, card.Health or 0)
	fighter.Model:SetAttribute("Card", id)
	Tell.vitals(fighter, { Kind = "Passive", Data = { Card = id, Name = card.Name } })
	Tell.near(fighter, { Kind = "Show", Fighter = fighter.Id, Cast = 0, Cue = "Card", Data = { Card = id } })
end

function Cards.draw(fighter: Fighter)
	local who: any = fighter.Player or fighter
	bags[who] = bags[who] or CardBag.new(ids)
	Cards.give(
		fighter,
		CardBag.draw(bags[who], function(n)
			return random:NextInteger(1, n)
		end)
	)
end

function Cards.starting(fighter: Fighter, cast: FightTypes.Cast)
	local card = Cards.of(fighter)
	if card and card.CooldownRate then
		local key = MoveClass.cooldownKey(SELF, cast.MoveId)
		local base = cast.Move.Cooldown or (SELF.Moves[key] and SELF.Moves[key].Cooldown)
		if base then
			cast.Move.Cooldown = base / card.CooldownRate
		end
	end
end

function Cards.beforeHit(fighter: Fighter, blow: FightTypes.Blow)
	local card = Cards.of(fighter)
	if card and card.Damage and blow.Attacker == fighter then
		blow.Damage *= card.Damage
	end
end

function Cards.afterHit(fighter: Fighter, blow: FightTypes.Blow)
	local card = Cards.of(fighter)
	local landed = blow.Outcome == "Hit" or blow.Outcome == "GuardBreak"
	if card and card.HealPerHit and landed and blow.Attacker == fighter and blow.Damage > 0 then
		Hits.heal(fighter, card.HealPerHit)
	end
end

function Cards.knockout(fighter: Fighter)
	local card = Cards.of(fighter)
	if card then
		Events.Deed:Fire(fighter, "WildCard", 1, card.Id)
	end
	if Fighters.get(fighter.Id) == fighter and not fighter.State.dead then
		Cards.draw(fighter)
	end
end

return Cards

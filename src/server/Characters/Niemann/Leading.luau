--!strict
--[[
	Leading: his awakening, Still Leading. He heals faster than one alone can hurt him, until so much has got through in total.
	How much is left stands on the model as the attribute "Bulbs": twelve lamps behind him that everybody sees going out.
]]

local Awakenings = require("../../Fight/Awakenings")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local FightTypes = require("../../Fight/FightTypes")
local Hits = require("../../Fight/Hits")

type Fighter = FightTypes.Fighter
type State = { Heals: number, Taken: number }

local SELF = Characters.get("Niemann")
local RULES: any = SELF.Awakening.Params

local Leading = {}

local function show(fighter: Fighter, state: State?)
	local out = if state then math.floor(state.Taken * RULES.Bulbs / RULES.DamageToEnd) else 0
	fighter.Model:SetAttribute("Bulbs", if state then RULES.Bulbs - out else nil)
end

-- What a show pays: the whole thing, or half the time and half the healing. extra: seconds that a scene still takes.
function Leading.pay(fighter: Fighter, isHalf: boolean, extra: number)
	local full = SELF.Awakening.Seconds :: number
	fighter.Memory.HalfPay = isHalf
	Awakenings.give(fighter, ((if isHalf then RULES.HalfSeconds else full) + extra) / full)
end

function Leading.awakened(fighter: Fighter)
	local isHalf = fighter.Memory.HalfPay == true
	fighter.Memory.HalfPay = nil
	local state: State = { Heals = if isHalf then RULES.HalfHeal else RULES.HealPerSecond, Taken = 0 }
	fighter.Memory.Leading = state
	show(fighter, state)
end

function Leading.calmed(fighter: Fighter)
	fighter.Memory.Leading = nil
	show(fighter, nil)
end

function Leading.step(fighter: Fighter, dt: number)
	local state: State? = fighter.Memory.Leading
	if state then
		Hits.heal(fighter, state.Heals * dt)
	end
end

function Leading.afterHit(fighter: Fighter, blow: FightTypes.Blow)
	local state: State? = fighter.Memory.Leading
	if not state or blow.Victim ~= fighter or blow.Damage <= 0 or blow.Outcome == "Dodged" then
		return
	end
	state.Taken += blow.Damage
	if state.Taken >= RULES.DamageToEnd and not fighter.Training.EndlessAwakening then
		Awakenings.stop(fighter)
	else
		show(fighter, state)
	end
end

return Leading

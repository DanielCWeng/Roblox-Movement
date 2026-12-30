--!strict
--[[
	Leading: his awakening, Still Leading. He heals faster than one alone can hurt him, until so much has got through in total.
	How much is left stands on the model as the attribute "Bulbs": twelve lamps behind him that everybody sees going out.
	While the clock of the awakening stands still, so does this: he neither heals nor loses lamps on his own stage.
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

-- What a show pays: time and better healing, and if he has won it all the lamps again. Losing every round pays too, but less.
function Leading.pay(fighter: Fighter, hasWon: boolean)
	local state: State? = fighter.Memory.Leading
	if state then
		local prize = if hasWon then RULES.Won else RULES.Lost
		state.Heals = math.max(state.Heals, prize.HealPerSecond)
		if hasWon then
			state.Taken = 0
			show(fighter, state)
		end
		Awakenings.lengthen(fighter, prize.Seconds)
	end
end

function Leading.awakened(fighter: Fighter)
	local state: State = { Heals = RULES.HealPerSecond, Taken = 0 }
	fighter.Memory.Leading = state
	show(fighter, state)
end

function Leading.calmed(fighter: Fighter)
	fighter.Memory.Leading = nil
	show(fighter, nil)
end

function Leading.step(fighter: Fighter, dt: number)
	local state: State? = fighter.Memory.Leading
	if state and not Awakenings.isHeld(fighter) then
		Hits.heal(fighter, state.Heals * dt)
	end
end

function Leading.afterHit(fighter: Fighter, blow: FightTypes.Blow)
	local state: State? = fighter.Memory.Leading
	if not state or Awakenings.isHeld(fighter) then
		return
	elseif blow.Victim ~= fighter or blow.Damage <= 0 or blow.Outcome == "Dodged" then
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

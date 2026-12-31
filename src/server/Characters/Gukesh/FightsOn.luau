--!strict
--[[
	FightsOn: his three lamps. The further he is behind whoever he fights, the more of them burn; awakened they all do. A lamp makes
	his parry a little longer and his count a little quicker, and nothing hits harder. The attribute "Lamps" tells every client.
]]

local Awakenings = require("../../Fight/Awakenings")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Lamps = require("@game/ReplicatedStorage/Shared/Core/Lamps")
local Tell = require("../../Fight/Tell")

type Fighter = FightTypes.Fighter
type Blow = FightTypes.Blow

local LAMPS = "Lamps"

local FightsOn = {}

local function rulesOf(fighter: Fighter): any
	return fighter.Character.Passive.Params
end

function FightsOn.lamps(fighter: Fighter): number
	return (fighter.Model:GetAttribute(LAMPS) :: number?) or 0
end

-- Whoever he last exchanged a blow with, if that is still a fight.
local function rivalOf(fighter: Fighter): Fighter?
	local memory = fighter.Memory
	local rival: Fighter? = memory.Rival
	if
		not rival
		or rival.State.dead
		or Fighters.get(rival.Id) ~= rival
		or Fighters.time(fighter) - memory.RivalAt > rulesOf(fighter).ForgetSeconds
	then
		memory.Rival = nil
		return nil
	end
	return rival
end

function FightsOn.remember(fighter: Fighter, blow: Blow)
	local other = if blow.Attacker == fighter then blow.Victim else blow.Attacker
	if other ~= fighter and blow.Outcome ~= "Dodged" then
		fighter.Memory.Rival, fighter.Memory.RivalAt = other, Fighters.time(fighter)
	end
end

function FightsOn.step(fighter: Fighter)
	local rules, rival = rulesOf(fighter), rivalOf(fighter)
	local behind = if rival then rival.State.hp - fighter.State.hp else 0
	local before = FightsOn.lamps(fighter)
	local lit = Lamps.lit(rules, behind, Awakenings.isAwake(fighter))
	if lit == before then
		return
	end
	fighter.Model:SetAttribute(LAMPS, lit)
	-- The last one is said once for each life, and not when an awakening has lit it.
	if lit == #rules.LampsAt and not Awakenings.isAwake(fighter) and not fighter.Memory.SaidLastLamp then
		fighter.Memory.SaidLastLamp = true
		Tell.near(fighter, { Kind = "Say", Fighter = fighter.Id, Line = "LastLamp" })
	end
end

function FightsOn.parryFrames(fighter: Fighter): number
	return Lamps.parry(rulesOf(fighter), Config.Feel.Parry.WindowFrames, FightsOn.lamps(fighter))
end

function FightsOn.countFrames(fighter: Fighter, usual: number): number
	return Lamps.count(rulesOf(fighter), usual, FightsOn.lamps(fighter))
end

return FightsOn

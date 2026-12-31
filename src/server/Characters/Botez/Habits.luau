--!strict
--[[
	Habits: what a sparring partner has to know to play the sisters. The partner's brain knows openers, punches and finishers; it
	knows nothing of clapping or of lying, so without this it would play the little one all its life. These presses are made here.
]]

local Cooldowns = require("@game/ReplicatedStorage/Shared/Core/Cooldowns")
local Driver = require("../../Sparring/Driver")
local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")

type Fighter = FightTypes.Fighter
type Cast = FightTypes.Cast

local INTO_A_STRING = 0.5 -- of the third punches that land
local USED_UP = 2 -- of the three skills that are hers alone: time for the other one, who has all of hers
local USED_UP_PER_SECOND = 1.4
local PER_SECOND = 0.08 -- for no reason, as people do
local LIES = 0.4 -- of the bluffs
local LIES_AT = 14 -- frames into the sign

local Habits = {}

local random = Random.new()

-- One decision for each cast.
local function decides(fighter: Fighter, cast: Cast, chance: number): boolean
	local memory = fighter.Memory
	if memory.ThoughtOf == cast then
		return false
	end
	memory.ThoughtOf = cast
	return random:NextNumber() < chance
end

local function during(fighter: Fighter, cast: Cast)
	if cast.MoveId == "TheBluff" then
		local slot = table.find(fighter.Slots, "TheBluff")
		if slot and cast:Frame() >= LIES_AT and decides(fighter, cast, LIES) then
			Driver.press(fighter, Driver.button(fighter, slot))
		end
	elseif string.sub(cast.MoveId, 1, 4) == "M1_3" and next(cast.Landed) then
		if decides(fighter, cast, INTO_A_STRING) then
			Driver.press(fighter, "Special")
		end
	end
end

local function isUsedUp(fighter: Fighter, now: number): boolean
	local resting = 0
	for slot = 1, 3 do
		if not Cooldowns.isReady(fighter.Cooldowns, fighter.Slots[slot], now) then
			resting += 1
		end
	end
	return resting >= USED_UP
end

function Habits.step(fighter: Fighter, dt: number)
	local now = Fighters.time(fighter)
	if not Driver.opponent(fighter) then
		return
	elseif fighter.Cast then
		during(fighter, fighter.Cast)
		return
	elseif not Driver.isFree(fighter) or not Cooldowns.isReady(fighter.Cooldowns, fighter.Special, now) then
		return
	end
	if random:NextNumber() < (if isUsedUp(fighter, now) then USED_UP_PER_SECOND else PER_SECOND) * dt then
		Driver.press(fighter, "Special")
	end
end

return Habits

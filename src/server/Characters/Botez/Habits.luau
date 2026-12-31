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
local FAR = 13 -- studs: the other one stands behind them, so a clap is the shortest way there
local FAR_PER_SECOND = 0.7
local NEAR_PER_SECOND = 0.12 -- for no reason, as people do
local FOR_THEM = 0.2 -- of the claps from afar: held, so that it takes the opponent
local HELD_SECONDS = 0.4
local LIES = 0.4 -- of the bluffs
local LIES_AT = 16 -- frames into the sign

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

function Habits.step(fighter: Fighter, dt: number)
	local memory, now = fighter.Memory, Fighters.time(fighter)
	if memory.ClapUntil then
		if now >= memory.ClapUntil then
			memory.ClapUntil = nil
			Driver.hold(fighter, "Special", false)
		end
		return
	end
	local target = Driver.opponent(fighter)
	if not target then
		return
	elseif fighter.Cast then
		during(fighter, fighter.Cast)
		return
	elseif not Driver.isFree(fighter) or not Cooldowns.isReady(fighter.Cooldowns, fighter.Special, now) then
		return
	end
	local isFar = (target.Root.Position - fighter.Root.Position).Magnitude > FAR
	if random:NextNumber() < (if isFar then FAR_PER_SECOND else NEAR_PER_SECOND) * dt then
		if isFar and random:NextNumber() < FOR_THEM then
			memory.ClapUntil = now + HELD_SECONDS
			Driver.hold(fighter, "Special", true)
		else
			Driver.press(fighter, "Special")
		end
	end
end

return Habits

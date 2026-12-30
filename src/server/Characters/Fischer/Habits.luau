--!strict
--[[
	Habits: what a sparring partner has to know to play Fischer. The partner's brain knows openers, punches and finishers; it
	knows nothing of changing the piece after a hit, of following the queen, or of doors. So these presses are made here.
]]

local Awakenings = require("../../Fight/Awakenings")
local Cooldowns = require("@game/ReplicatedStorage/Shared/Core/Cooldowns")
local Driver = require("../../Sparring/Driver")
local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Moves = require("../../Fight/Moves")
local Pieces = require("./Pieces")

type Fighter = FightTypes.Fighter

local SWAP_CHANCE = 0.55 -- per hit
local FOLLOW_AFTER = 0.25 -- seconds: long enough to see where she landed
local SNEAK_PER_SECOND = 0.25 -- doors and lamps, while the other one is far away
local SNEAK_FROM = 12 -- studs

local Habits = {}

local random = Random.new()

-- Steered by the server (it uses buttons, but has no player) and busy with somebody.
local function opponent(fighter: Fighter): Fighter?
	local target = fighter.Aim.Target
	if fighter.Player or next(fighter.Held) == nil or not target or not Fighters.canHurt(fighter, target) then
		return nil
	end
	return target
end

local function press(fighter: Fighter, moveId: string): boolean
	local slot = table.find(fighter.Slots, moveId)
	if slot and Cooldowns.isReady(fighter.Cooldowns, moveId, Fighters.time(fighter)) then
		Driver.press(fighter, `Skill{slot}`)
		return true
	end
	return false
end

local function swap(fighter: Fighter)
	local memory = fighter.Memory
	local hitAt = memory.HitAt
	if hitAt and memory.SwapThoughtOf ~= hitAt then -- one decision per hit
		memory.SwapThoughtOf = hitAt
		if Pieces.isSwapFree(fighter) and random:NextNumber() < SWAP_CHANCE then
			Driver.press(fighter, "Special")
		end
	end
end

function Habits.step(fighter: Fighter, dt: number)
	local target = opponent(fighter)
	if not target then
		return
	end
	swap(fighter)
	local now, queen = Fighters.time(fighter), fighter.Memory.Queen
	if queen and queen.Victim == target and fighter.Cast == nil then
		local stays = (fighter.Character.Moves.TheQueen.Params :: any).StaysSeconds
		if queen.Until - now < stays - FOLLOW_AFTER then
			press(fighter, "AfterTheQueen")
		end
		return
	end
	local distance = (target.Root.Position - fighter.Root.Position).Magnitude
	local isFree = fighter.Cast == nil and Moves.canAct(fighter)
	if isFree and distance > SNEAK_FROM and random:NextNumber() < SNEAK_PER_SECOND * dt then
		press(fighter, if Awakenings.isAwake(fighter) then "NoCameras" else "BackRoom")
	end
end

return Habits

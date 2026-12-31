--!strict
--[[
	Habits: what a sparring partner has to know to play Fischer. The partner's brain knows openers, punches and finishers; it
	knows nothing of changing the piece after a hit, of following the queen, or of doors. So these presses are made here.
]]

local Awakenings = require("../../Fight/Awakenings")
local Driver = require("../../Sparring/Driver")
local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Moves = require("../../Fight/Moves")
local Pieces = require("./Pieces")

type Fighter = FightTypes.Fighter

local SWAP_CHANCE = 0.55 -- per hit
local FOLLOW_AFTER = 0.25 -- seconds: long enough to see where she landed
local HOLD_CHANCE = 0.35 -- of a Long Diagonal
local SNEAK_PER_SECOND = 0.25 -- doors and lamps, while the other one is far away
local SNEAK_FROM = 12 -- studs

local Habits = {}

local random = Random.new()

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

-- He keeps the button of Long Diagonal down now and then, more willingly when the other one can't get out of the way.
local function hold(fighter: Fighter, target: Fighter)
	local cast, memory = fighter.Cast, fighter.Memory
	local isDiagonal = cast ~= nil and cast.MoveId == "LongDiagonal"
	if isDiagonal and memory.HoldThoughtOf ~= cast then
		memory.HoldThoughtOf = cast
		local slot = table.find(fighter.Slots, "LongDiagonal")
		local isOpen = target.Cast ~= nil or not Driver.isFree(target)
		if slot and random:NextNumber() < (if isOpen then 2 * HOLD_CHANCE else HOLD_CHANCE) then
			memory.Holds = Driver.button(fighter, slot)
			fighter.Held[memory.Holds] = true
		end
	elseif memory.Holds and not isDiagonal then
		fighter.Held[memory.Holds] = false
		memory.Holds = nil
	end
end

function Habits.step(fighter: Fighter, dt: number)
	local target = Driver.opponent(fighter)
	if not target then
		return
	end
	swap(fighter)
	hold(fighter, target)
	local now, queen = Fighters.time(fighter), fighter.Memory.Queen
	if queen and queen.Victim == target and fighter.Cast == nil then
		local stays = (fighter.Character.Moves.TheQueen.Params :: any).StaysSeconds
		if queen.Until - now < stays - FOLLOW_AFTER then
			Driver.use(fighter, "AfterTheQueen")
		end
		return
	end
	local distance = (target.Root.Position - fighter.Root.Position).Magnitude
	local isFree = fighter.Cast == nil and Moves.canAct(fighter)
	if isFree and distance > SNEAK_FROM and random:NextNumber() < SNEAK_PER_SECOND * dt then
		Driver.use(fighter, if Awakenings.isAwake(fighter) then "NoCameras" else "BackRoom")
	end
end

return Habits

--!strict
--[[
	Habits: what a sparring partner has to know to play him: close the eyes when the other one is about to swing, not when it is
	quiet, and sit down to count while they lie on the floor.
]]

local Awakenings = require("../../Fight/Awakenings")
local Driver = require("../../Sparring/Driver")
local FightTypes = require("../../Fight/FightTypes")
local FighterState = require("@game/ReplicatedStorage/Shared/Core/FighterState")
local Fighters = require("../../Fight/Fighters")
local Moves = require("../../Fight/Moves")

type Fighter = FightTypes.Fighter

local WITHIN = 11 -- studs
local CHANCE = 0.3 -- for each attack it sees
local COUNTS_WITHIN = 24 -- studs
local COUNTS_CHANCE = 0.5 -- for each time they lie there
local NOTICES_AFTER = 0.2 -- seconds: nobody answers what has only just begun

local Habits = {}

local random = Random.new()

local function closesEyes(fighter: Fighter, target: Fighter, now: number)
	local cast, memory = target.Cast, fighter.Memory
	if not cast then
		return
	elseif memory.SeenCast ~= cast.Id then
		memory.SeenCast = cast.Id
		memory.CloseAt = if random:NextNumber() < CHANCE then now + NOTICES_AFTER else nil
	end
	if not memory.CloseAt or now < memory.CloseAt or fighter.Cast or not Moves.canAct(fighter) then
		return
	end
	memory.CloseAt = nil
	if (target.Root.Position - fighter.Root.Position).Magnitude < WITHIN then
		Driver.use(fighter, if Awakenings.isAwake(fighter) then "AlreadySeen" else "EyesClosed")
	end
end

local function counts(fighter: Fighter, target: Fighter, now: number)
	local memory = fighter.Memory
	if not FighterState.isRagdolled(target.State, now) then
		memory.CountsNow = nil
		return
	elseif memory.CountsNow == nil then
		memory.CountsNow = random:NextNumber() < COUNTS_CHANCE
	end
	if not memory.CountsNow or fighter.Cast or not Moves.canAct(fighter) then
		return
	end
	memory.CountsNow = false
	if (target.Root.Position - fighter.Root.Position).Magnitude < COUNTS_WITHIN then
		Driver.use(fighter, if Awakenings.isAwake(fighter) then "ToTheEnd" else "FiveDeep")
	end
end

function Habits.step(fighter: Fighter)
	local target = Driver.opponent(fighter)
	if target then
		local now = Fighters.time(fighter)
		closesEyes(fighter, target, now)
		counts(fighter, target, now)
	end
end

return Habits

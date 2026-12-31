--!strict
-- Habits: what a sparring partner has to know to play him: close the eyes when the other one is about to swing, not when it is quiet.

local Awakenings = require("../../Fight/Awakenings")
local Driver = require("../../Sparring/Driver")
local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Moves = require("../../Fight/Moves")

type Fighter = FightTypes.Fighter

local WITHIN = 11 -- studs
local CHANCE = 0.3 -- for each attack it sees
local NOTICES_AFTER = 0.2 -- seconds: nobody answers what has only just begun

local Habits = {}

local random = Random.new()

function Habits.step(fighter: Fighter)
	local target = Driver.opponent(fighter)
	local cast = target and target.Cast
	if not (target and cast) then
		return
	end
	local memory, now = fighter.Memory, Fighters.time(fighter)
	if memory.SeenCast ~= cast.Id then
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

return Habits

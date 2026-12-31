--!strict
--[[
	Habits: what a sparring partner has to know to play him: call the pieces home when somebody stands in between, change places with
	one that lies behind them, stare when they look, and walk out of the forest when the path is lit.
]]

local Awakenings = require("../../Fight/Awakenings")
local Cooldowns = require("@game/ReplicatedStorage/Shared/Core/Cooldowns")
local Driver = require("../../Sparring/Driver")
local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Gifts = require("./Gifts")
local Moves = require("../../Fight/Moves")

type Fighter = FightTypes.Fighter

local THINKS = { 0.35, 0.8 } -- seconds between two ideas
local STARE = { 9, 26 } -- studs: nobody makes eyes with a fist in the face
local VANISH = { 7, 40 }
local IN_THE_WAY = 4 -- studs from the line between a piece and him
local STARE_CHANCE, VANISH_CHANCE = 0.4, 0.5
local RING = 18 -- studs: well inside the ring

local Habits = {}

local random = Random.new()

local function flat(way: Vector3): Vector3
	return Vector3.new(way.X, 0, way.Z)
end

-- How many pieces would go through them on the way home.
local function through(fighter: Fighter, target: Fighter): number
	local own, theirs, count = fighter.Root.Position, flat(target.Root.Position), 0
	for _, piece in Gifts.lying(fighter) do
		local from, home = flat(Gifts.placeOf(piece)), flat(own)
		local way = home - from
		local t = if way.Magnitude > 1 then math.clamp((theirs - from):Dot(way) / way:Dot(way), 0, 1) else 0
		if (from + way * t - theirs).Magnitude < IN_THE_WAY then
			count += 1
		end
	end
	return count
end

local function callsBack(fighter: Fighter, target: Fighter, now: number, distance: number): boolean
	if not Cooldowns.isReady(fighter.Cooldowns, fighter.Special, now) then
		return false
	end
	local worth = through(fighter, target)
	if Awakenings.isAwake(fighter) then
		worth += if distance < RING then 2 else 0
	end
	if worth >= 2 or (worth == 1 and random:NextNumber() < 0.35) then
		Driver.press(fighter, "Special")
		return true
	end
	return false
end

function Habits.step(fighter: Fighter)
	local target = Driver.opponent(fighter)
	if not target or fighter.Cast or not Moves.canAct(fighter) then
		return
	end
	local memory, now = fighter.Memory, Fighters.time(fighter)
	if now < (memory.IdeaAt or 0) then
		return
	end
	memory.IdeaAt = now + random:NextNumber(THINKS[1], THINKS[2])
	local distance = flat(target.Root.Position - fighter.Root.Position).Magnitude
	if callsBack(fighter, target, now, distance) then
		return
	end
	local awake = Awakenings.isAwake(fighter)
	if distance > STARE[1] and distance < STARE[2] and random:NextNumber() < STARE_CHANCE then
		if Driver.use(fighter, if awake then "EverybodyLook" else "Stare") then
			return
		end
	end
	if distance > VANISH[1] and distance < VANISH[2] and random:NextNumber() < VANISH_CHANCE then
		Driver.use(fighter, if awake then "NobodyThere" else "Vanish")
	end
end

return Habits

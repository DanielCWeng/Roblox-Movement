--!strict
--[[
	Habits: what a sparring partner has to know to play Witty. The partner's brain presses a skill once and is done with it; the
	Loyal Knight wants to be whistled for from a distance and then sent, three times.
]]

local Driver = require("../../Sparring/Driver")
local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local LoyalKnight = require("./LoyalKnight")
local Moves = require("../../Fight/Moves")

type Fighter = FightTypes.Fighter

local ID = "LoyalKnight"
local WHISTLE_FROM = 11 -- studs: nobody whistles with a fist in the face
local ORDER_WITHIN = 30 -- studs
local THINKS = { 0.7, 1.8 } -- seconds between two orders

local Habits = {}

local random = Random.new()

function Habits.step(fighter: Fighter)
	local target = Driver.opponent(fighter)
	if not target or fighter.Cast or not Moves.canAct(fighter) then
		return
	end
	local memory, now = fighter.Memory, Fighters.time(fighter)
	if now < (memory.OrderAt or 0) then
		return
	end
	local distance = (target.Root.Position - fighter.Root.Position).Magnitude
	local isOut = LoyalKnight.of(fighter) ~= nil
	if (if isOut then distance < ORDER_WITHIN else distance > WHISTLE_FROM) and Driver.use(fighter, ID) then
		memory.OrderAt = now + random:NextNumber(THINKS[1], THINKS[2])
	end
end

return Habits

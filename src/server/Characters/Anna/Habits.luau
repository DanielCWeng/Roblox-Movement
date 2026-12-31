--!strict
--[[
	Habits: what a sparring partner has to know to play her: when to get on, that one gets off right in front of somebody, whom to
	moo at, and when there is time for a glass of milk. The partner's brain knows openers, punches and finishers and nothing of this.
]]

local Awakenings = require("../../Fight/Awakenings")
local Cooldowns = require("@game/ReplicatedStorage/Shared/Core/Cooldowns")
local Driver = require("../../Sparring/Driver")
local FightTypes = require("../../Fight/FightTypes")
local FighterState = require("@game/ReplicatedStorage/Shared/Core/FighterState")
local Fighters = require("../../Fight/Fighters")
local Moves = require("../../Fight/Moves")
local Saddle = require("./Saddle")

type Fighter = FightTypes.Fighter

local GETS_ON_FROM = 18 -- studs
local GETS_ON_PER_SECOND = 0.8
local GETS_OFF_WITHIN = 14 -- studs, and with the other one before her
local GETS_OFF_PER_SECOND = 1.6
local BEFORE_HER = 0.8 -- of 1: straight ahead
local MOOS_WITHIN = 9 -- studs
local MOOS_PER_SECOND = 1.5 -- at somebody who hides behind a block
local KNIGHTS_WITHIN = 14 -- studs, of somebody who is about to get up between them
local KNIGHTS_PER_SECOND = 2.5
local DRINKS_UNDER = 0.75 -- of her health
local DRINKS_FROM = 20 -- studs, or while the other one lies there
local DRINKS_PER_SECOND = 1.5

local Habits = {}

local random = Random.new()

function Habits.step(fighter: Fighter, dt: number)
	local target = Driver.opponent(fighter)
	if not target or Awakenings.isAwake(fighter) or fighter.Cast or not Moves.canAct(fighter) then
		return
	end
	local now = Fighters.time(fighter)
	local way = Driver.flat(target.Root.Position - fighter.Root.Position)
	local distance = way.Magnitude
	local function feelsLike(perSecond: number): boolean
		return random:NextNumber() < perSecond * dt
	end
	local lies = FighterState.isRagdolled(target.State, now)
	local hurt = fighter.Humanoid.Health < DRINKS_UNDER * fighter.Humanoid.MaxHealth
	if
		hurt
		and (lies or distance > DRINKS_FROM)
		and feelsLike(DRINKS_PER_SECOND)
		and Driver.use(fighter, "MilkBreak")
	then
		return
	elseif
		lies
		and distance < KNIGHTS_WITHIN
		and feelsLike(KNIGHTS_PER_SECOND)
		and Driver.use(fighter, "TwoKnights")
	then
		return
	elseif
		target.Guard.blocking
		and distance < MOOS_WITHIN
		and feelsLike(MOOS_PER_SECOND)
		and Driver.use(fighter, "Moo")
	then
		return
	elseif not Cooldowns.isReady(fighter.Cooldowns, fighter.Special, now) then
		return
	end
	if Saddle.isUp(fighter) then
		local isAhead = distance > 0.5 and fighter.Root.CFrame.LookVector:Dot(way.Unit) > BEFORE_HER
		if not lies and isAhead and distance < GETS_OFF_WITHIN and feelsLike(GETS_OFF_PER_SECOND) then
			Driver.press(fighter, "Special")
		end
	elseif distance > GETS_ON_FROM and feelsLike(GETS_ON_PER_SECOND) then
		Driver.press(fighter, "Special")
	end
end

return Habits

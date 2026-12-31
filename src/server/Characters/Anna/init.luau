--!strict
-- Anna on the server: which behaviour does what, her passive, the saddle. Design: docs/v3/characters/anna.md

local Events = require("../Events")
local FightTypes = require("../Fight/FightTypes")
local GoodGame = require("@self/GoodGame")
local Habits = require("@self/Habits")
local Herd = require("@self/Herd")
local Meadow = require("@self/Meadow")
local Milk = require("@self/Milk")
local Moon = require("@self/Moon")
local Runs = require("@self/Runs")
local Saddle = require("@self/Saddle")
local Voice = require("@self/Voice")

type Fighter = FightTypes.Fighter
type Blow = FightTypes.Blow

local Kit: FightTypes.Kit = {
	Moves = {
		TheCow = Herd.theCow,
		Headbutt = Herd.headbutt,
		TwoKnights = Herd.knights,
		FourKnights = Herd.knights,
		Stampede = Herd.stampede,
		Moo = Voice.moo,
		HerdMoo = Voice.herd,
		MilkBreak = Milk.breakTime,
		MilkRound = Milk.round,
		HopOn = Saddle.hopOn,
		HopOff = Saddle.hopOff,
		OverTheMoon = Moon,
	},
	Spawned = function(fighter: Fighter)
		Runs.clear(fighter)
		Saddle.leave(fighter, "Spawned")
	end,
	Step = function(fighter: Fighter, dt: number)
		Saddle.step(fighter)
		Runs.step(fighter)
		Milk.step(fighter)
		GoodGame.step(fighter, dt)
		Habits.step(fighter, dt)
	end,
	BeforeHit = function(fighter: Fighter, blow: Blow)
		if fighter == blow.Victim then
			Saddle.bear(fighter, blow)
		end
	end,
	AfterHit = function(fighter: Fighter, blow: Blow)
		if fighter == blow.Victim then
			Saddle.after(fighter, blow)
			if blow.Killed and blow.Attacker.Character.Id == fighter.Character.Id then
				Events.Deed:Fire(fighter, "OwnOpening", 1)
			end
		end
		GoodGame.after(fighter, blow)
	end,
	Awakened = Saddle.mount,
	Calmed = Saddle.calmed,
	Domain = Meadow,
}

return Kit

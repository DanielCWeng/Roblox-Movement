--!strict
-- The sisters on the server: which behaviour does what, who is out, what they do together. Design: docs/v3/characters/botez.md

local EveryCard = require("@self/EveryCard")
local Alone = require("@self/Alone")
local Bluff = require("@self/Bluff")
local Cards = require("@self/Cards")
local Clap = require("@self/Clap")
local Decks = require("@self/Decks")
local FightTypes = require("../Fight/FightTypes")
local Habits = require("@self/Habits")
local Live = require("@self/Live")
local Lives = require("@self/Lives")
local LooseQueens = require("@self/LooseQueens")
local Out = require("@self/Out")
local Queens = require("@self/Queens")
local Rhythm = require("@self/Rhythm")
local Sister = require("@self/Sister")
local Together = require("@self/Together")
local Turns = require("@self/Turns")

type Fighter = FightTypes.Fighter
type Blow = FightTypes.Blow

Sister.Fights = Alone.think
Sister.Hurt = Lives.sisterHurt

local Kit: FightTypes.Kit = {
	Moves = {
		Clap = Clap.run,
		ClapOther = Clap.withThem,
		SoundCheck = Decks.soundCheck,
		TheDrop = Decks.theDrop,
		Remix = Decks.remix,
		CardTrick = Cards.throw,
		TheBluff = Bluff,
		EveryCard = EveryCard.run,
		Gambit = Queens.gambit,
		DoubleGambit = Queens.double,
		BothSides = Together.bothSides,
		CatchHer = Together.catchHer,
	},
	Closed = function(fighter, moveId)
		return if moveId == "YourTurn" then Clap.closed(fighter) else Together.closed(fighter, moveId)
	end,
	Starting = function(fighter, cast)
		cast.Target = Clap.look(fighter) or cast.Target
	end,
	Spawned = function(fighter)
		Out.hold(fighter, Out.First)
		Rhythm.start(fighter)
	end,
	Step = function(fighter, dt)
		Clap.look(fighter)
		Sister.step(fighter)
		Lives.step(fighter)
		Cards.step(fighter)
		Decks.step(fighter)
		LooseQueens.step(fighter)
		Habits.step(fighter, dt)
	end,
	BeforeHit = function(fighter: Fighter, blow: Blow)
		if fighter == blow.Attacker then
			Sister.judge(blow)
			Rhythm.sharpen(fighter, blow)
			Turns.last(fighter, blow)
		else
			Lives.beforeHit(fighter, blow)
		end
	end,
	AfterHit = function(fighter: Fighter, blow: Blow)
		if fighter == blow.Attacker then
			Turns.count(fighter, blow)
		else
			Lives.afterHit(fighter)
		end
	end,
	Awakened = function(fighter)
		Lives.open(fighter)
		Turns.open(fighter)
	end,
	Calmed = function(fighter)
		Lives.close(fighter)
		Turns.close(fighter)
		Out.arrange(fighter)
	end,
	Domain = Live,
}

return Kit

--!strict
-- Polgar on the server: which behaviour does what, her passive, her score sheet. Design: docs/v3/characters/polgar.md

local Blades = require("@self/Blades")
local FightTypes = require("../Fight/FightTypes")
local GiantSlayer = require("@self/GiantSlayer")
local HallOfKings = require("@self/HallOfKings")
local Hook = require("@self/Hook")
local MindGame = require("@self/MindGame")
local Strings = require("@self/Strings")
local Swings = require("@self/Swings")
local ThirteenRounds = require("@self/ThirteenRounds")
local TwelveAndAHalf = require("@self/TwelveAndAHalf")
local WallBreaker = require("@self/WallBreaker")
local WebOfThreats = require("@self/WebOfThreats")

type Fighter = FightTypes.Fighter
type Blow = FightTypes.Blow

local Kit: FightTypes.Kit = {
	Moves = {
		NoQuietMoves = Blades.dive,
		CrownOff = Blades.spin,
		CrownFall = Blades.fall,
		WallBreaker = WallBreaker.run,
		Hook = Hook.run,
		HookZip = Hook.zip,
		HookPull = Hook.pull,
		HookSwing = Swings.run,
		MindGame = MindGame,
		ThirteenRounds = ThirteenRounds,
		WebOfThreats = WebOfThreats,
	},
	Step = function(fighter: Fighter)
		Swings.step(fighter)
		WallBreaker.step(fighter)
	end,
	BeforeHit = function(fighter: Fighter, blow: Blow)
		if fighter == blow.Attacker then
			GiantSlayer.sharpen(fighter, blow)
			Blades.behind(blow)
			TwelveAndAHalf.last(fighter, blow)
		end
	end,
	AfterHit = function(fighter: Fighter, blow: Blow)
		if fighter == blow.Attacker then
			TwelveAndAHalf.count(fighter, blow)
			Strings.count(fighter, blow)
		end
	end,
	Awakened = TwelveAndAHalf.open,
	Calmed = TwelveAndAHalf.close,
	Domain = HallOfKings,
}

return Kit

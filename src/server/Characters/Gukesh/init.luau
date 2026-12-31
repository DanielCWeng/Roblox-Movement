--!strict
-- Gukesh on the server: which behaviour does what, his lamps, tables. Design: docs/v3/characters/gukesh.md

local Deep = require("@self/Deep")
local FightTypes = require("../Fight/FightTypes")
local FightsOn = require("@self/FightsOn")
local FirstBoard = require("@self/FirstBoard")
local Habits = require("@self/Habits")
local KingGoes = require("@self/KingGoes")
local LongLine = require("@self/LongLine")
local Table = require("@self/Table")
local ThreeAhead = require("@self/ThreeAhead")

type Fighter = FightTypes.Fighter
type Blow = FightTypes.Blow

local Kit: FightTypes.Kit = {
	Moves = {
		LongLine = LongLine.run,
		EveryLine = LongLine.every,
		Deep = Deep.count,
		Played = Deep.play,
		KingGoes = KingGoes.run,
		KingHere = KingGoes.go,
		ThreeAhead = ThreeAhead.run,
	},
	ParryFrames = function(fighter: Fighter, _attacker: Fighter, moveId: string): number
		local frames = FightsOn.parryFrames(fighter)
		Table.look(fighter, moveId, frames)
		return frames
	end,
	Step = function(fighter: Fighter)
		FightsOn.step(fighter)
		ThreeAhead.step(fighter)
		Table.step(fighter)
		Habits.step(fighter)
	end,
	BeforeHit = function(fighter: Fighter, blow: Blow)
		if fighter == blow.Victim then
			Table.parry(fighter, blow)
		end
	end,
	AfterHit = function(fighter: Fighter, blow: Blow)
		FightsOn.remember(fighter, blow)
		if fighter == blow.Victim then
			Table.after(fighter, blow)
		end
	end,
	Domain = FirstBoard,
}

return Kit

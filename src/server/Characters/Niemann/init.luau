--!strict
-- Niemann on the server: which behaviour does what, his cards, his show. Design: docs/v3/characters/niemann.md

local Boards = require("@self/Boards")
local Cards = require("@self/Cards")
local Entrances = require("@self/Entrances")
local FightTypes = require("../Fight/FightTypes")
local Leading = require("@self/Leading")
local Pawns = require("@self/Pawns")
local Show = require("@self/Show")
local Swagger = require("@self/Swagger")
local Tap = require("@self/Tap")

local Kit: FightTypes.Kit = {
	Moves = {
		FlickedPawn = Pawns.flick,
		FoldingBoards = Boards.fold,
		SpeaksForItself = Tap.run,
		MicDrop = Entrances.drop,
		GrandEntrance = Entrances.kick,
		CurtainCall = Boards.curtain,
		Rollercoaster = Entrances.ride,
		Swagger = Swagger.run,
	},
	Spawned = Cards.draw,
	Starting = function(fighter, cast)
		Cards.starting(fighter, cast)
		Swagger.starting(fighter, cast)
		Tap.starting(fighter, cast)
	end,
	Step = function(fighter, dt)
		Tap.step(fighter)
		Boards.step(fighter)
		Swagger.step(fighter)
		Leading.step(fighter, dt)
	end,
	BeforeHit = function(fighter, blow)
		Pawns.beforeHit(fighter, blow)
		Cards.beforeHit(fighter, blow)
	end,
	AfterHit = function(fighter, blow)
		Cards.afterHit(fighter, blow)
		Leading.afterHit(fighter, blow)
	end,
	Knockout = Cards.knockout,
	Awakened = Leading.awakened,
	Calmed = Leading.calmed,
	Domain = Show.Rules,
}

return Kit

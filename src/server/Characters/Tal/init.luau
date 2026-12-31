--!strict
-- Tal on the server: which behaviour does what, and his row of pieces. Design: docs/v3/characters/tal.md

local ComeBack = require("@self/ComeBack")
local DarkForest = require("@self/DarkForest")
local Events = require("../Events")
local FightTypes = require("../Fight/FightTypes")
local Gifts = require("@self/Gifts")
local Habits = require("@self/Habits")
local Hippo = require("@self/Hippo")
local Homing = require("@self/Homing")
local Present = require("@self/Present")
local Stare = require("@self/Stare")
local Vanish = require("@self/Vanish")

type Fighter = FightTypes.Fighter
type Blow = FightTypes.Blow

local function allHome(fighter: Fighter)
	Homing.forget(fighter)
	Gifts.allHome(fighter)
end

local Kit: FightTypes.Kit = {
	Moves = {
		Present = Present,
		Hippo = Hippo.run,
		Vanish = Vanish,
		Stare = Stare,
		ComeBack = ComeBack.run,
		WholeBoard = ComeBack.ring,
	},
	Spawned = Gifts.allHome,
	Step = function(fighter: Fighter, dt: number)
		if Gifts.step(fighter) then
			Homing.forget(fighter)
		end
		Homing.step(fighter, dt)
		Habits.step(fighter)
	end,
	BeforeHit = function(fighter: Fighter, blow: Blow)
		if fighter == blow.Attacker then
			Gifts.sharpen(fighter, blow)
			Hippo.pull(blow)
		end
	end,
	Knockout = function(fighter: Fighter)
		if Gifts.isEmpty(fighter) then
			Events.Deed:Fire(fighter, "PleaseTakeIt", 1)
		end
	end,
	Awakened = allHome,
	Domain = DarkForest,
}

return Kit

--!strict
-- Pigeon on the server: which behaviour does what, its passive, its domain. Design: docs/v3/characters/pigeon.md

local Bread = require("@self/Bread")
local Events = require("../Events")
local FightTypes = require("../Fight/FightTypes")
local Flights = require("@self/Flights")
local ItHasWon = require("@self/ItHasWon")
local Mess = require("@self/Mess")
local Strut = require("@self/Strut")
local ThePark = require("@self/ThePark")
local Wings = require("@self/Wings")

type Fighter = FightTypes.Fighter
type Blow = FightTypes.Blow

-- The scene of the finisher is a mate it doesn't notice.
local function countMate(fighter: Fighter, blow: Blow)
	if blow.Killed and blow.Outcome == "Hit" and blow.Move and blow.Move.Finisher then
		Events.Deed:Fire(fighter, "ByAccident", 1)
	end
end

local Kit: FightTypes.Kit = {
	Moves = {
		KnockThemOver = Wings.sweep,
		Mess = Mess.drop,
		TakeOff = Flights.up,
		Swoop = Flights.down,
		Strut = Strut.run,
		Bread = Bread.throw,
	},
	Spawned = ItHasWon.ready,
	Step = function(fighter: Fighter)
		ItHasWon.step(fighter)
		Mess.step(fighter)
		Bread.step(fighter)
	end,
	BeforeHit = function(fighter: Fighter, blow: Blow)
		if fighter == blow.Attacker then
			Wings.once(blow)
			ItHasWon.sharpen(fighter, blow)
		else
			Strut.objected(fighter, blow)
		end
	end,
	AfterHit = function(fighter: Fighter, blow: Blow)
		ItHasWon.landed(fighter, blow)
		if fighter == blow.Attacker then
			countMate(fighter, blow)
		end
	end,
	Domain = ThePark,
}

return Kit

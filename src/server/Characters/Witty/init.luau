--!strict
-- Knight Visitor on the server: which behaviour does what, and his passive. Design: docs/v3/characters/witty.md

local Beam = require("@self/Beam")
local BigKing = require("@self/BigKing")
local Blasts = require("@self/Blasts")
local Bonjour = require("@self/Bonjour")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local FightTypes = require("../Fight/FightTypes")
local Gambits = require("@self/Gambits")
local Habits = require("@self/Habits")
local KingOrders = require("@self/KingOrders")
local LoyalKnight = require("@self/LoyalKnight")
local Mothership = require("@self/Mothership")
local PawnStorm = require("@self/PawnStorm")
local PieceDown = require("@game/ReplicatedStorage/Shared/Core/PieceDown")
local Summons = require("@self/Summons")

type Fighter = FightTypes.Fighter
type Blow = FightTypes.Blow

local PASSIVE: any = Characters.get("Witty").Passive.Params

local Kit: FightTypes.Kit = {
	Moves = {
		PawnStorm = PawnStorm,
		StormSurf = Bonjour.surfOrSink,
		AlienGambit = Gambits.alien,
		TractorBeam = Beam.run,
		MartianGambit = Gambits.martian,
		LoyalKnight = LoyalKnight.run,
		Bonjour = Bonjour.run,
		BigKingOrder = KingOrders.order,
		ThrowMe = KingOrders.throwMe,
		Castling = KingOrders.castling,
	},
	CanStart = function(fighter, moveId)
		local why = KingOrders.refusal(fighter, moveId)
		return why == nil, why
	end,
	Starting = LoyalKnight.starting,
	Step = function(fighter)
		Blasts.step(fighter)
		LoyalKnight.step(fighter)
		BigKing.step(fighter)
		Habits.step(fighter)
	end,
	BeforeHit = function(fighter: Fighter, blow: Blow)
		if fighter == blow.Victim then
			Bonjour.slipAway(fighter, blow)
			return
		end
		Summons.judge(blow)
		if blow.Damage > 0 then
			blow.Damage *= PieceDown.damage(fighter.State.hp, fighter.State.maxHp, PASSIVE)
		end
		Gambits.sharpen(blow)
	end,
	Awakened = BigKing.awakened,
	Calmed = BigKing.calmed,
	Domain = Mothership.Rules,
}

return Kit

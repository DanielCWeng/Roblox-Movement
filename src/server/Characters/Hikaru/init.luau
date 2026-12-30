--!strict
-- Hikaru on the server: which behaviour does what, his passive, his awakening. Design: docs/v3/characters/hikaru.md

local ArrowStorm = require("@self/ArrowStorm")
local Awakenings = require("../Fight/Awakenings")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local FightTypes = require("../Fight/FightTypes")
local Hyperbullet = require("@self/Hyperbullet")
local KingLaunch = require("@self/KingLaunch")
local KingToss = require("@self/KingToss")
local KingWalk = require("@self/KingWalk")
local MouseSlip = require("@self/MouseSlip")
local OnePlusZero = require("@self/OnePlusZero")
local Pace = require("../Body/Pace")
local Premove = require("@self/Premove")
local Takes = require("@self/Takes")
local TimeEdge = require("@self/TimeEdge")
local Tallies = require("@self/Tallies")

type Fighter = FightTypes.Fighter
type Blow = FightTypes.Blow

local AWAKE: any = Characters.get("Hikaru").Awakening.Params

local Kit: FightTypes.Kit = {
	Moves = {
		Takes = Takes.run,
		TakesBehind = Takes.behind,
		KingToss = KingToss.run,
		Premove = Premove,
		HikaruKingWalk = KingWalk,
		ArrowStorm = ArrowStorm,
		KingLaunch = KingLaunch,
		Hyperbullet = Hyperbullet,
		MouseSlip = MouseSlip,
	},
	Starting = function(fighter: Fighter, cast: FightTypes.Cast)
		local move = cast.Move
		if move.Kind == "Premove" and Awakenings.isAwake(fighter) then
			move.Cooldown = AWAKE.PremoveCooldown
		elseif move.Kind == "Barrage" then
			cast:Say(cast.MoveId)
		end
		OnePlusZero.hurry(fighter, move)
	end,
	Spawned = TimeEdge.ready,
	Step = function(fighter: Fighter)
		TimeEdge.step(fighter)
		KingToss.step(fighter)
	end,
	BeforeHit = function(fighter: Fighter, blow: Blow)
		if fighter == blow.Victim then
			TimeEdge.dodge(fighter, blow)
		end
	end,
	AfterHit = function(fighter: Fighter, blow: Blow)
		if fighter == blow.Attacker then
			Tallies.count(fighter, blow)
		end
	end,
	Awakened = function(fighter: Fighter)
		Pace.set(fighter, "Awakened", AWAKE.SpeedMultiplier)
	end,
	Calmed = function(fighter: Fighter)
		Pace.set(fighter, "Awakened", 1)
	end,
	Domain = OnePlusZero.rules,
}

return Kit

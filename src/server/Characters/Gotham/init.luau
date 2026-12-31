--!strict
-- Gotham on the server: which behaviour does what, his passive, his longer punches. Design: docs/v3/characters/gotham.md

local Awakenings = require("../Fight/Awakenings")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local DiscoveredAttack = require("@self/DiscoveredAttack")
local EnPassant = require("@self/EnPassant")
local Events = require("../Events")
local FightTypes = require("../Fight/FightTypes")
local GuessTheRating = require("@self/GuessTheRating")
local Rooks = require("@self/Rooks")
local SeenItBefore = require("@self/SeenItBefore")
local Takeback = require("@self/Takeback")

type Fighter = FightTypes.Fighter
type Blow = FightTypes.Blow

local AWAKE: any = Characters.get("Gotham").Awakening.Params

local Kit: FightTypes.Kit = {
	Moves = {
		RookSlam = Rooks.slam,
		DoubleRook = Rooks.double,
		EnPassant = EnPassant.run,
		DiscoveredAttack = DiscoveredAttack,
		Takeback = Takeback.run,
	},
	CanStart = function(fighter, moveId)
		if moveId == "Takeback" then
			return Takeback.canStart(fighter)
		end
		return true, nil
	end,
	Starting = function(fighter, cast)
		if not Awakenings.isAwake(fighter) then
			return
		end
		local move = cast.Move
		if move.Kind == "Takeback" then
			move.Cooldown = AWAKE.TakebackCooldown
		elseif move.Kind == "M1" and move.Hit and move.Hit.Shape and move.Hit.Shape.Kind == "Box" then
			-- The chat reaches further than his arms do.
			local hit = table.clone(move.Hit)
			local shape = table.clone(hit.Shape :: any)
			local size: any, offset: any = shape.Size, shape.Offset or { 0, 0, 0 }
			shape.Size = { size[1], size[2], size[3] + AWAKE.M1Reach }
			shape.Offset = { offset[1], offset[2], offset[3] - AWAKE.M1Reach / 2 }
			hit.Shape = shape
			move.Hit = hit
		end
	end,
	ParryFrames = SeenItBefore.parryFrames,
	BeforeHit = function(fighter: Fighter, blow: Blow)
		if fighter == blow.Victim then
			SeenItBefore.weaken(fighter, blow)
		end
	end,
	AfterHit = function(fighter: Fighter, blow: Blow)
		if fighter == blow.Victim then
			SeenItBefore.remember(fighter, blow)
			if blow.Outcome == "Countered" then
				Events.Deed:Fire(fighter, "OtherCoach", 1)
			end
		end
	end,
	Domain = GuessTheRating,
}

return Kit

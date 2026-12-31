--!strict
-- Fischer on the server: which behaviour does what, his two pieces, his score. Design: docs/v3/characters/fischer.md

local BackRank = require("@self/BackRank")
local BackRoom = require("@self/BackRoom")
local Diagonal = require("@self/Diagonal")
local EmptyChair = require("@self/EmptyChair")
local Events = require("../Events")
local FightTypes = require("../Fight/FightTypes")
local Habits = require("@self/Habits")
local Lunges = require("@self/Lunges")
local Pieces = require("@self/Pieces")
local Queen = require("@self/Queen")
local Run = require("@self/Run")
local Score = require("@self/Score")
local Unseen = require("@self/Unseen")
local Visitor = require("@self/Visitor")

type Fighter = FightTypes.Fighter
type Blow = FightTypes.Blow

local Kit: FightTypes.Kit = {
	Moves = {
		SwapPiece = Pieces.swap,
		LongDiagonal = Diagonal.long,
		PoisonedPawn = Diagonal.deep,
		LockedIn = Diagonal.lockedIn,
		BackRank = BackRank,
		TheQueen = Queen.throw,
		AfterTheQueen = Queen.follow,
		BackRoom = BackRoom,
		BestAndBest = Lunges,
		NoCameras = Unseen.noCameras,
		EmptyChair = EmptyChair.run,
	},
	CanStart = function(fighter, moveId)
		if moveId == "AfterTheQueen" then
			return Queen.canFollow(fighter)
		end
		return true, nil
	end,
	Starting = function(fighter, cast)
		if cast.MoveId == "SwapPiece" then
			Pieces.prepare(fighter, cast)
		elseif cast.MoveId == "AfterTheQueen" then
			Queen.prepare(fighter, cast)
		end
	end,
	Spawned = function(fighter)
		Pieces.hold(fighter)
	end,
	Step = function(fighter, dt)
		Queen.step(fighter)
		Unseen.step(fighter)
		Visitor.step(fighter)
		Run.step(fighter)
		Habits.step(fighter, dt)
	end,
	BeforeHit = function(fighter: Fighter, blow: Blow)
		if fighter == blow.Attacker then
			Score.sharpen(fighter, blow)
			Run.sharpen(fighter, blow)
			Unseen.spend(fighter, blow)
		end
	end,
	AfterHit = function(fighter: Fighter, blow: Blow)
		Unseen.touched(fighter, blow)
		if fighter == blow.Attacker and (blow.Outcome == "Hit" or blow.Outcome == "GuardBreak") then
			Pieces.remember(fighter)
			Score.count(fighter, blow)
			Run.count(fighter, blow)
			if blow.MoveId == "BestByTest" and blow.Outcome == "Hit" then
				Events.Deed:Fire(fighter, "BestByTest", 1)
			end
		end
	end,
	Knockout = Score.knockout,
	Awakened = function(fighter)
		Queen.pickUp(fighter)
	end,
	Calmed = function(fighter)
		Pieces.arrange(fighter)
	end,
}

return Kit

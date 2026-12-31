--!strict
-- The sisters' scenes, by scene and by the name of the shot in Scenes.luau.

local Cuts = require("@self/Cuts")

return {
	Domain = require("@self/Domain"),
	Awakening = require("@self/Awakening"),
	Finisher = require("@self/Finisher"),
	InTurns = require("@self/InTurns"),
	Strike = Cuts.Strike,
	Answer = Cuts.Answer,
	LastHit = Cuts.LastHit,
	Entrance = Cuts.Entrance,
	Victory = Cuts.Victory,
	Defeat = Cuts.Defeat,
}

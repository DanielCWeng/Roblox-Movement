--!strict
-- Fischer's scenes, by scene and by the name of the shot in Scenes.luau.

local Cuts = require("@self/Cuts")

return {
	Ultimate = require("@self/Ultimate"),
	Awakening = require("@self/Awakening"),
	BreakIn = require("@self/BreakIn"),
	Finisher = require("@self/Finisher"),
	Strike = Cuts.Strike,
	Answer = Cuts.Answer,
	LastHit = Cuts.LastHit,
	Entrance = Cuts.Entrance,
	Victory = Cuts.Victory,
	VictoryOther = Cuts.VictoryOther,
}

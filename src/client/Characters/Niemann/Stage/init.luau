--!strict
-- Wild Card's scenes, by scene and by the name of the shot in Scenes.luau.

local Awakening = require("@self/Awakening")
local Cuts = require("@self/Cuts")
local Round = require("@self/Round")

return {
	Domain = require("@self/Domain"),
	Round = Round.Won,
	RoundLost = Round.Lost,
	Awakening = Awakening,
	AwakeningEarly = Awakening,
	Finisher = require("@self/Finisher"),
	Strike = Cuts.Strike,
	Answer = Cuts.Answer,
	LastHit = Cuts.LastHit,
	Entrance = Cuts.Entrance,
	Victory = Cuts.Victory,
}

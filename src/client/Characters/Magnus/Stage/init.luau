--!strict
-- Magnus's scenes, by scene and by the name of the shot in Scenes.luau.

local Cuts = require("@self/Cuts")
local Duel = require("@self/Duel")

return {
	Domain = require("@self/Domain"),
	Awakening = require("@self/Awakening"),
	Finisher = require("@self/Finisher"),
	Strike = Cuts.Strike,
	Answer = Cuts.Answer,
	LastHit = Cuts.LastHit,
	Entrance = require("@self/Late"),
	Victory = Duel.Victory,
	Defeat = Duel.Defeat,
}

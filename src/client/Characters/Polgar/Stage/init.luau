--!strict
-- Polgar's scenes, by scene and by the name of the shot in Scenes.luau.

local Awakening = require("@self/Awakening")
local Cuts = require("@self/Cuts")

return {
	Domain = require("@self/Domain"),
	Awakening = Awakening.Shots,
	Finisher = require("@self/Finisher"),
	Twelve = require("@self/Twelve"),
	Strike = Cuts.Strike,
	Answer = Cuts.Answer,
	LastHit = Cuts.LastHit,
	Entrance = Cuts.Entrance,
	Victory = Cuts.Victory,
	Ahead = { Awakening = Awakening.Ahead },
}

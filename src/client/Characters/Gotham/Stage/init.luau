--!strict
-- Gotham's scenes, by scene and by the name of the shot in Scenes.luau.

local Cuts = require("@self/Cuts")
local Domain = require("@self/Domain")

return {
	Domain = Domain.Shots,
	Awakening = require("@self/Awakening"),
	Finisher = require("@self/Finisher"),
	Strike = Cuts.Strike,
	Answer = Cuts.Answer,
	LastHit = Cuts.LastHit,
	Entrance = Cuts.Entrance,
	Victory = Cuts.Victory,
	Ahead = { Domain = Domain.Ahead },
}

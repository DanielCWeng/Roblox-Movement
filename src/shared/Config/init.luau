--!strict
--[[
	Config: every number and colour somebody may want to tune, by topic. Each file has one owner, see docs/v3/PLAN.md.
	What belongs to one character is in shared/Characters/<Id>.luau instead.
]]

return {
	Feel = require("@self/Feel"), -- movement, dashes, M1s, block, camera, network
	Fight = require("@self/Fight"), -- health, eval, awakenings, domains, scenes, K.O.s
	Practice = require("@self/Practice"), -- dummies and the sparring partner
	Game = require("@self/Game"), -- streaks, duels, levels, prices, saved data
	Goods = require("@self/Goods"), -- what the Pawn Shop sells
	Place = require("@self/Place"), -- where things are on the map
	Art = require("@self/Art"), -- colours, fonts, badges
	Meshes = require("@self/Meshes"), -- outfits from Blender: their asset ids
	Settings = require("@self/Settings"), -- what a player can change
}

--!strict
-- What happens in the scenes that belong to nobody, by scene and by the name of the shot. Notes: docs/v3/scenes/shared.md

local Clash = require("@self/Clash")
local Collide = require("@self/Collide")
local KingWalk = require("@self/KingWalk")

return {
	ClashOpen = Clash.Open,
	ClashEnd = Clash.End,
	Collide = Collide,
	DoubleKingWalk = KingWalk,
}

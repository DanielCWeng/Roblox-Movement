--!strict
--[[
	SparringSystem: the dummies and the sparring partner. Owner: CORE_KIT. Decisions: Core/SparringBrain; numbers:
	Config.Practice; places: Config.Place.Training. Everything a dummy does goes through Body/InputIntake, like a player.
]]

return {
	Needs = { "PlaceSystem", "FightSystem" },
	start = function() end,
}

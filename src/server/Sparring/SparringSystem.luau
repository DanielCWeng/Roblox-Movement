--!strict
--[[
	SparringSystem: puts the dummies and the partner in their places and lets them act. Owner: CORE_KIT. Decisions:
	Core/SparringBrain; numbers: Config.Practice; places: Config.Place.Training and BoardDummy.
]]

local RunService = game:GetService("RunService")

local Sparring = require("./Sparring")

return {
	Needs = { "PlaceSystem", "FightSystem", "MeleeSystem" },
	start = function()
		Sparring.open()
		RunService.Heartbeat:Connect(Sparring.step)
	end,
}

--!strict
-- RescueSystem: whoever falls off the table after all is put back on it, without a K.O. Owner: MAP.

local Config = require("@game/ReplicatedStorage/Shared/Config")
local Fighters = require("../Fight/Fighters")
local Place = require("./Place")

return {
	Needs = { "PlaceSystem" },
	start = function()
		while true do
			task.wait(Config.Place.Rescue.EverySeconds)
			for _, fighter in Fighters.all() do
				local at = fighter.Root.Position
				if fighter.Arena == "Town" and at.Y < Config.Place.Table.FallY then
					Fighters.place(fighter, Place.freeSpot(CFrame.new(at.X, 0, at.Z)))
				end
			end
		end
	end,
}

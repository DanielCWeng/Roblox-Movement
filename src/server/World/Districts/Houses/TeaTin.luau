--!strict
-- The Tea Tin: for games that go on until the evening.

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local House = require("@game/ReplicatedStorage/Shared/MapKit/House")

local PLAN: House.Plan = {
	Wide = 54,
	Deep = 60,
	High = 56,
	Paint = "Felt",
	Lid = "Felt-",
	Look = "Metal",
	Material = Enum.Material.SmoothPlastic,
	Doors = {},
	Eaves = 1,
}
local FACE, BACK = PLAN.Deep / 2, -PLAN.Deep / 2 - 7

return function(folder: Instance, at: CFrame)
	local bench = Bench.new(folder, at, Config.Place.Seed):at(0, 0, 7)
	local walls = House.solid(bench, PLAN)
	House.band(walls, PLAN, 48, 2, "Brass-")
	House.band(walls, PLAN, 6, 2, "Brass-")
	House.label(walls, 40, 16, 0, 24, FACE, "ENDGAME TEA\nserved cold", { Text = { Lines = 2 } })
	House.stairs(bench:at(0, 0, BACK), 54, PLAN.High, 14, { "Ivory--", "Brass--" }, "Ivory-") -- boxes of tea bags
end

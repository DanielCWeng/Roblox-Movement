--!strict
-- The Tissue Box: for lost games.

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local House = require("@game/ReplicatedStorage/Shared/MapKit/House")

local DRAWN: Bench.Options = { Drawn = true, Shadow = false }
local PLAN: House.Plan = {
	Wide = 54,
	Deep = 60,
	High = 24,
	Paint = "Sky",
	Lid = "Sky+",
	Look = "Paper",
	Material = Enum.Material.SmoothPlastic,
	Doors = {},
}
local FACE, BACK = PLAN.Deep / 2, -PLAN.Deep / 2 - 7

return function(folder: Instance, at: CFrame)
	local bench = Bench.new(folder, at, Config.Place.Seed):at(0, 0, 7)
	local walls, lid = House.solid(bench, PLAN)
	House.label(walls, 40, 13, 0, 5.4, FACE, "FOR LOST\nGAMES", { Text = { Lines = 2, Color = "Sky--" } })
	-- The next one looks out of its slit. One runs through it.
	lid:stand(34, 0.1, 8, 0, PLAN.High, 0, "Sky--", DRAWN)
	for i = -1, 1 do
		lid:block(
			Vector3.new(12, 19 - math.abs(i) * 5, 0.8),
			CFrame.new(i * 9, PLAN.High + 7, i * 1.4)
				* CFrame.Angles(math.rad(i * 12), math.rad(i * 24), math.rad(i * -14)),
			"Ivory-",
			{ Drawn = true, Material = Enum.Material.Fabric }
		)
	end
	House.ramp(bench:at(0, 0, BACK), 54, PLAN.High, 14, "Sky-", "Ivory-")
end

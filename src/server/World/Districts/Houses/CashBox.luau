--!strict
-- The Prize Fund: a steel cash box, larger than what is in it.

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local House = require("@game/ReplicatedStorage/Shared/MapKit/House")

local DRAWN: Bench.Options = { Drawn = true, Shadow = false }
local PLAN: House.Plan = {
	Wide = 54,
	Deep = 60,
	High = 40,
	Paint = "Felt-",
	Lid = "Felt",
	Look = "Metal",
	Material = Enum.Material.SmoothPlastic,
	Doors = {},
	Eaves = 1,
}
local FACE, BACK = PLAN.Deep / 2, -PLAN.Deep / 2 - 7

return function(folder: Instance, at: CFrame)
	local bench = Bench.new(folder, at, Config.Place.Seed):at(0, 0, 7)
	local walls = House.solid(bench, PLAN)
	House.label(walls, 40, 9, 0, 24, FACE, "PRIZE FUND", { Paper = "Brass-" })
	local face = CFrame.Angles(math.rad(90), 0, 0)
	walls:disc(9, 0.5, CFrame.new(0, 13, FACE + 0.1) * face, "Brass-", DRAWN)
	walls:stand(1.6, 5, 0.3, 0, 10.4, FACE + 0.4, "Ebony", DRAWN)
	House.stairs(bench:at(0, 0, BACK), 54, PLAN.High, 14, { "Brass-", "Brass--" }, "Brass-") -- all of it, in coins
end

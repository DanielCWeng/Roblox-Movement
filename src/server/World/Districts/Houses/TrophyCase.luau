--!strict
-- The Second Place Case: a cabinet for the cups nobody asks about.

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local House = require("@game/ReplicatedStorage/Shared/MapKit/House")

local DRAWN: Bench.Options = { Drawn = true, Shadow = false }
local PLAN: House.Plan = {
	Wide = 54,
	Deep = 60,
	High = 40,
	Paint = "Walnut",
	Lid = "Walnut-",
	Look = "Wood",
	Material = Enum.Material.SmoothPlastic,
	Doors = {},
}
local FACE, BACK = PLAN.Deep / 2, -PLAN.Deep / 2 - 7

return function(folder: Instance, at: CFrame)
	local bench = Bench.new(folder, at, Config.Place.Seed):at(0, 0, 7)
	local walls, lid = House.solid(bench, PLAN)
	-- Two shelves behind glass, on the three sides one sees.
	for turn = -90, 90, 90 do
		local own = walls:at(0, 0, 0, turn)
		local out = if turn == 0 then FACE else PLAN.Wide / 2
		for shelf = 0, 1 do
			local y = 5 + shelf * 15
			own:stand(
				44,
				13,
				0.3,
				0,
				y,
				out + 0.1,
				"Sky-",
				{ Drawn = true, Shadow = false, Material = Enum.Material.Glass }
			)
			for i = -1, 1 do
				local x, tall = i * 13, 9 - math.abs(i) * 1.6 - shelf
				own:stand(tall * 0.7, 1, 0.3, x, y, out + 0.3, "Walnut--", DRAWN)
				own:stand(tall * 0.16, tall * 0.5, 0.3, x, y + 1, out + 0.3, "Ivory--", DRAWN)
				own:stand(tall * 0.62, tall * 0.5, 0.3, x, y + 1 + tall * 0.5, out + 0.3, "Ivory--", DRAWN)
			end
		end
	end
	House.label(lid, 40, 4, 0, 34, FACE + 0.6, "ALSO PLAYED", { Paper = "Walnut--", Text = { Color = "Ivory-" } })
	House.stairs(bench:at(0, 0, BACK), 54, PLAN.High, 14, { "Ivory--", "Walnut-" }, "Walnut--") -- boxes of medals
end

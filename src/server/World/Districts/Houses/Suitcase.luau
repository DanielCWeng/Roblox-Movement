--!strict
-- The Suitcase: has been to more tournaments than its owner has won games.

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local House = require("@game/ReplicatedStorage/Shared/MapKit/House")

local DRAWN: Bench.Options = { Drawn = true, Shadow = false }
local PLAN: House.Plan = {
	Wide = 78,
	Deep = 60,
	High = 40,
	Paint = "Walnut++",
	Lid = "Walnut",
	Look = "Wood",
	Material = Enum.Material.SmoothPlastic,
	Doors = { { Side = "Front" }, { Side = "Left" }, { Side = "Right" } },
	Hatch = true,
}
local FACE, BACK = PLAN.Deep / 2, -PLAN.Deep / 2 - 7
local INNER = -PLAN.Deep / 2 + House.Wall -- the face of the back wall, in the room

return function(folder: Instance, at: CFrame)
	local bench = Bench.new(folder, at, Config.Place.Seed):at(0, 0, 7)
	local walls, lid = House.shell(bench, PLAN)
	local x = PLAN.Wide / 2
	for side = -1, 1, 2 do
		-- Belts, and the corners.
		walls:stand(5, 39, 0.4, side * 22, 0, FACE + 0.1, "Maple-", DRAWN)
		walls:stand(7, 7, 0.6, side * (x - 3.2), 32.4, FACE + 0.1, "Brass-", DRAWN)
		walls:stand(7, 7, 0.6, side * (x - 3.2), 0, FACE + 0.1, "Brass-", DRAWN)
		lid:stand(5, 0.1, PLAN.Deep, side * 22, PLAN.High, 0, "Maple-", DRAWN)
	end
	House.label(
		walls,
		14,
		9,
		-31.4,
		20,
		FACE,
		"HOTEL\nZUGZWANG",
		{ Paper = "Sky-", Text = { Lines = 2, Color = "Ivory" } }
	)
	House.label(walls, 14, 7, 31.4, 14, FACE, "Not a Bye", { Paper = "Ivory-" })
	House.label(walls, 22, 9, 0, 22, FACE, "FRAGILE\n(ego)", { Paper = "Flag-", Text = { Lines = 2, Color = "Ivory" } })
	-- Packed for eleven rounds.
	for i, paint in { "Sky-", "Ivory-", "Felt+", "Flag" } do
		walls:stand(15, 5, 5, i * 17 - 42.5, 22, INNER + 2.6, paint, DRAWN)
	end
	walls:stand(72, 1, 6, 0, 21, INNER + 3, "Walnut-", DRAWN)
	House.ramp(bench:at(0, 0, BACK), 78, PLAN.High, 14, "Walnut-", "Maple-")
end

--!strict
-- The Shoebox: all scoresheets of a long life, in no order.

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local House = require("@game/ReplicatedStorage/Shared/MapKit/House")

local DRAWN: Bench.Options = { Drawn = true, Shadow = false }
local PLAN: House.Plan = {
	Wide = 54,
	Deep = 60,
	High = 32,
	Paint = "Maple+",
	Lid = "Maple++",
	Look = "Paper",
	Material = Enum.Material.SmoothPlastic,
	Doors = {},
	Eaves = 1.4,
}
local FACE, BACK = PLAN.Deep / 2, -PLAN.Deep / 2 - 7

return function(folder: Instance, at: CFrame)
	local bench = Bench.new(folder, at, Config.Place.Seed):at(0, 0, 7)
	local walls, lid = House.solid(bench, PLAN)
	House.band(walls, PLAN, 25, 5.6, "Maple++")
	House.label(walls, 40, 13, 0, 7, FACE, "GAMES I WAS\nWINNING", { Text = { Lines = 2 } })
	-- One sheet looks out.
	lid:block(
		Vector3.new(20, 0.2, 14),
		CFrame.new(14, PLAN.High + 0.1, 12) * CFrame.Angles(0, math.rad(20), 0),
		"Ivory-",
		DRAWN
	)
	House.stairs(bench:at(0, 0, BACK), 54, PLAN.High, 14, { "Ebony+", "Brass--" }, "Ivory--") -- shoe polish
end

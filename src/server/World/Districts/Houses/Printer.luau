--!strict
-- The Pairings Printer. The pairings will be up in five minutes.

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local House = require("@game/ReplicatedStorage/Shared/MapKit/House")

local DRAWN: Bench.Options = { Drawn = true, Shadow = false }
local PLAN: House.Plan = {
	Wide = 78,
	Deep = 60,
	High = 40,
	Paint = "Ivory--",
	Lid = "Ivory-",
	Look = "Metal",
	Material = Enum.Material.SmoothPlastic,
	Doors = { { Side = "Front" }, { Side = "Left" }, { Side = "Right" } },
	Floors = { 24 },
}
local FACE, BACK = PLAN.Deep / 2, -PLAN.Deep / 2 - 7
local INNER = -PLAN.Deep / 2 + House.Wall -- the face of the back wall, in the room

return function(folder: Instance, at: CFrame)
	local bench = Bench.new(folder, at, Config.Place.Seed):at(0, 0, 7)
	local walls, lid = House.shell(bench, PLAN)
	House.label(walls, 30, 7, 18, 28, FACE, "PAPER JAM", {
		Paper = "Felt--",
		Text = { Font = "Clock", Color = "Felt++", Glow = true },
	})
	-- What everybody waits for hangs out of its slit.
	walls:stand(34, 1.6, 0.4, -18, 36, FACE + 0.1, "Ebony+", DRAWN)
	House.label(walls, 30, 18, -18, 18, FACE + 0.2, "ROUND 1\nBYE - BYE", { Text = { Lines = 2 } })
	lid:slab(56, 2, 0, 14, PLAN.High + 0.04, "Ebony+", DRAWN)
	-- The roll. Enough for nine rounds or one appeal.
	walls:rod(10, Vector3.new(-30, 31, INNER + 6), Vector3.new(30, 31, INNER + 6), "Ivory-", DRAWN)
	House.label(walls, 52, 9, 0, 8, INNER, "PAIRINGS IN 5 MINUTES\nPAIRINGS IN 5 MINUTES", { Text = { Lines = 2 } })
	House.ramp(bench:at(0, 0, BACK), 78, PLAN.High, 14, "Ivory-", "Sky-")
end

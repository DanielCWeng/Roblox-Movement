--!strict
-- The Digital Clock: both sides have lost on time.

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local House = require("@game/ReplicatedStorage/Shared/MapKit/House")

local DRAWN: Bench.Options = { Drawn = true, Shadow = false }
local PLAN: House.Plan = {
	Wide = 78,
	Deep = 60,
	High = 40,
	Paint = "Ink++",
	Lid = "Ink+",
	Look = "Metal",
	Material = Enum.Material.SmoothPlastic,
	Doors = { { Side = "Front" }, { Side = "Left" }, { Side = "Right" } },
}
local FACE, BACK = PLAN.Deep / 2, -PLAN.Deep / 2 - 7
local INNER = -PLAN.Deep / 2 + House.Wall -- the face of the back wall, in the room

return function(folder: Instance, at: CFrame)
	local bench = Bench.new(folder, at, Config.Place.Seed):at(0, 0, 7)
	local walls, lid = House.shell(bench, PLAN)
	for side = -1, 1, 2 do
		House.label(walls, 34, 14, side * 19, 20, FACE, if side < 0 then "0:00" else "-0:00", {
			Paper = "Felt++",
			Text = { Font = "Clock", Color = "Ebony", Fill = 0.8 },
		})
		-- The lever: one runs over it.
		lid:slab(34, 12, side * 18, 0, PLAN.High + 0.05, if side < 0 then "Ivory--" else "Ivory-", DRAWN)
	end
	-- Its batteries. One is the wrong way round; that explains a lot.
	for side = -1, 1, 2 do
		local x = side * 17
		walls:rod(9, Vector3.new(x - 14, 24, INNER + 5), Vector3.new(x + 9, 24, INNER + 5), "Brass-", DRAWN)
		walls:rod(9, Vector3.new(x + 9, 24, INNER + 5), Vector3.new(x + 14, 24, INNER + 5), "Ebony", DRAWN)
	end
	House.ramp(bench:at(0, 0, BACK), 78, PLAN.High, 14, "Ink+", "Ivory--")
end

--!strict
-- The Radio: it has played the same endgame study since 1974. Loudspeaker, dial, two knobs, an aerial.

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local House = require("@game/ReplicatedStorage/Shared/MapKit/House")

local DRAWN: Bench.Options = { Drawn = true, Shadow = false }
local PLAN: House.Plan = {
	Wide = 78,
	Deep = 60,
	High = 40,
	Paint = "Flag-",
	Lid = "Walnut",
	Look = "Wood",
	Material = Enum.Material.SmoothPlastic,
	Doors = { { Side = "Front" }, { Side = "Left" }, { Side = "Right" } },
}
local FACE, BACK = PLAN.Deep / 2, -PLAN.Deep / 2 - 7
local INNER = -PLAN.Deep / 2 + House.Wall -- the face of the back wall, in the room

return function(folder: Instance, at: CFrame)
	local bench = Bench.new(folder, at, Config.Place.Seed):at(0, 0, 7)
	local walls, lid = House.shell(bench, PLAN)
	local face = CFrame.Angles(math.rad(90), 0, 0)
	for i = 0, 3 do
		walls:disc(
			22 - i * 5,
			0.5,
			CFrame.new(-25, 22, FACE + 0.1 + i * 0.12) * face,
			if i % 2 == 0 then "Walnut--" else "Walnut-",
			DRAWN
		)
	end
	House.label(
		walls,
		40,
		9,
		14,
		24,
		FACE,
		"88 · 92 · 96 · 100\nDRAW",
		{ Text = { Lines = 2, Font = "Clock", Fill = 0.8 } }
	)
	walls:stand(0.8, 8, 0.2, 20, 24.5, FACE + 0.4, "Flag", DRAWN)
	for side = -1, 1, 2 do
		walls:disc(7, 2, CFrame.new(26 + side * 6, 12, FACE + 1) * face, "Brass-", DRAWN)
	end
	lid:rod(1, Vector3.new(34, 40, -22), Vector3.new(-10, 82, -22), "Ivory--", DRAWN)
	lid:ball(2.4, CFrame.new(-10, 82, -22), "Brass-", DRAWN)
	-- Its valves, warm since 1974.
	for i = -2, 2 do
		walls:disc(5, 9, CFrame.new(i * 13, 27, INNER + 3), "Lamp", {
			Drawn = true,
			Shadow = false,
			Material = Enum.Material.Neon,
		})
		walls:disc(6, 3, CFrame.new(i * 13, 21, INNER + 3), "Ebony+", DRAWN)
	end
	House.ramp(bench:at(0, 0, BACK), 78, PLAN.High, 14, "Walnut-", "Maple-")
end

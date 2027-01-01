--!strict
-- The Pencil Pot: the landmark in the west. One fights in it, between the pencils.

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local House = require("@game/ReplicatedStorage/Shared/MapKit/House")
local Stationery = require("@game/ReplicatedStorage/Shared/MapKit/Stationery")

local DRAWN: Bench.Options = { Drawn = true, Shadow = false }
local SIDES = 8
local OUT = 27 -- from the middle to a side
local HIGH, FLOOR = 48, 40
local PENCILS: { { any } } =
	{ { 30, 78, "Sky-" }, { 100, 88, "Flag-" }, { 170, 74, "Felt+" }, { 240, 90, "Brass-" }, { 310, 80, "Ink+" } }

return function(folder: Instance, at: CFrame)
	local bench = Bench.new(folder, at, Config.Place.Seed):at(0, 0, 10)
	local walls = bench:brittle({ Look = "Metal", Backed = true })
	local plain: Bench.Options = { Material = Enum.Material.SmoothPlastic }
	local wide = 2 * OUT * math.tan(math.pi / SIDES)
	for i = 0, SIDES - 1 do
		local own = walls:on(CFrame.Angles(0, i / SIDES * math.pi * 2, 0) * CFrame.new(0, 0, OUT))
		-- Behind, where the steps end, the rim is lower.
		local top = if i == SIDES / 2 then FLOOR + 1 else HIGH
		own:stand(wide, top / 2, 1.2, 0, 0, -0.6, "Brass-", plain)
		own:stand(wide, top / 2, 1.2, 0, top / 2, -0.6, "Brass-", plain)
		own:stand(wide + 0.4, 2, 0.3, 0, 30, 0.1, "Ivory-", DRAWN)
	end
	House.label(walls, 20, 7, 0, 18, OUT, "PENS: 0", nil)
	-- The floor reaches into every corner: four blocks across each other are an octagon.
	for i = 0, SIDES / 2 - 1 do
		bench:block(
			Vector3.new(wide, FLOOR - i * 0.01, OUT * 2 - 0.1),
			CFrame.Angles(0, i / SIDES * math.pi * 2, 0) * CFrame.new(0, FLOOR / 2 - i * 0.005, 0),
			"Street-",
			{ Shadow = false, Material = Enum.Material.SmoothPlastic }
		)
	end
	for _, plan in PENCILS do
		local turn = CFrame.Angles(0, math.rad(plan[1]), 0)
		-- Between a leaning pencil and the rim nobody falls in.
		bench:block(
			Vector3.new(5.6, HIGH - FLOOR, 4.4),
			CFrame.Angles(0, math.rad(plan[1]), 0) * CFrame.new(0, (HIGH + FLOOR) / 2, -23.8),
			"Brass-",
			{ Hidden = true, Name = "Filling" }
		)
		Stationery.pencil(bench, 6, turn * Vector3.new(0, FLOOR - 1, -21), turn * Vector3.new(0, plan[2], -29), plan[3])
	end
	House.stairs(bench:at(0, 0, -OUT - 7), 54, FLOOR + 8, 14, { "Ivory--", "Sky-" }, "Ivory-") -- erasers
end

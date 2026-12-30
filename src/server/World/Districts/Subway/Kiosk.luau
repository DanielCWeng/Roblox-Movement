--!strict
-- The kiosk on the main platform: papers, sugar, bad news. It breaks like everything made of matchwood. Owner: MAP.

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Signs = require("@game/ReplicatedStorage/Shared/MapKit/Signs")

local DRAWN: Bench.Options = { Drawn = true, Shadow = false }
local WIDE, DEEP = 11, 5

return function(bench: Bench.Bench, id: string)
	local own = bench:breakable({ Id = id, Strength = 1, Look = "Wood" })
	own:stand(WIDE, 3.4, DEEP - 1, 0, 0, -0.3, "Felt-", { Shadow = false })
	own:stand(WIDE + 0.6, 0.4, DEEP - 0.2, 0, 3.4, -0.5, "Maple", { Shadow = false })
	own:stand(WIDE, 9, 0.5, 0, 0, DEEP / 2 - 0.4, "Walnut")
	for side = -1, 1, 2 do
		own:stand(0.5, 9.4, 0.5, side * (WIDE / 2 - 0.3), 0, -2.2, "Walnut-", DRAWN)
	end
	-- An awning like the one of the café, and the name of the paper on it.
	for i = 0, 5 do
		own:block(
			Vector3.new(WIDE / 6 + 0.1, 0.3, 4.4),
			CFrame.new((i - 2.5) * WIDE / 6, 10, -1.6) * CFrame.Angles(math.rad(-16), 0, 0),
			if i % 2 == 0 then "Ivory" else "Felt",
			DRAWN
		)
	end
	local name = own:stand(WIDE + 0.4, 1.9, 0.4, 0, 10.6, 0.4, "Ebony", DRAWN)
	Signs.write(name, Enum.NormalId.Front, "THE DAILY BLUNDER", { Color = "Lamp", Glow = true, Fill = 0.8 })
	-- Papers on the counter, magazines on the wall.
	local sheet = own:block(
		Vector3.new(3.4, 2.6, 0.2),
		CFrame.new(-2.4, 5, -2) * CFrame.Angles(math.rad(-18), 0, 0),
		"Ivory",
		DRAWN
	)
	Signs.write(sheet, Enum.NormalId.Front, "KING MOVES\nONE SQUARE", { Lines = 2, Fill = 0.8 })
	own:stand(2.4, 0.7, 2, 1.2, 3.8, -0.8, "Ivory-", DRAWN)
	own:stand(2.3, 0.5, 1.9, 1.3, 4.5, -0.8, "Ivory+", DRAWN)
	for i = -2, 2 do
		own:stand(1.5, 2, 0.15, i * 1.9, 5.6, 1.7, ({ "Sky-", "Brass", "Flag--", "Felt+", "Ink+" })[i + 3], DRAWN)
	end
	-- A lamp over the counter and a jar.
	own:stand(4, 0.3, 0.5, 0, 9, -1, "Lamp", { Drawn = true, Shadow = false, Material = Enum.Material.Neon })
	own:disc(
		1.1,
		1.4,
		CFrame.new(3.9, 4.5, -1),
		"Sky",
		{ Drawn = true, Transparency = 0.4, Material = Enum.Material.Glass }
	)
end

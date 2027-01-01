--!strict
-- A sock. There are two of them on this map, far apart. Stands on the floor of its bench, 6 studs high at size 1.
-- Nobody bumps into it.

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")

local CLOTH = Enum.Material.Fabric

return function(bench: Bench.Bench, size: number): Part
	local function piece(wide: number, high: number, deep: number, y: number, z: number, paint: string): Part
		return bench:stand(
			wide * size,
			high * size,
			deep * size,
			0,
			y * size,
			z * size,
			paint,
			{ Drawn = true, Material = CLOTH, Shadow = size >= 1 }
		)
	end
	local leg = piece(3, 6, 2.2, 0, 1, "Flag-")
	piece(3, 2.4, 6, 0, -1.4, "Flag-")
	piece(3.1, 1.2, 2.3, 4.6, 1, "Ivory")
	piece(3.1, 2.44, 1.6, 0, -3.8, "Ivory")
	return leg
end

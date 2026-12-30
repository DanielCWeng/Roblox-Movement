--!strict
-- A sock. There are two of them on this map, far apart. Owner: MAP. Stands on the floor of its bench, 6 studs high at size 1.

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")

local CLOTH = Enum.Material.Fabric

return function(bench: Bench.Bench, size: number): Part
	local solid = size >= 1
	local function piece(
		wide: number,
		high: number,
		deep: number,
		y: number,
		z: number,
		paint: string,
		drawn: boolean
	): Part
		return bench:stand(
			wide * size,
			high * size,
			deep * size,
			0,
			y * size,
			z * size,
			paint,
			{ Drawn = drawn, Material = CLOTH, Shadow = solid }
		)
	end
	local leg = piece(3, 6, 2.2, 0, 1, "Flag-", not solid)
	piece(3, 2.4, 6, 0, -1.4, "Flag-", not solid)
	piece(3.1, 1.2, 2.3, 4.6, 1, "Ivory", true)
	piece(3.1, 2.44, 1.6, 0, -3.8, "Ivory", true)
	return leg
end

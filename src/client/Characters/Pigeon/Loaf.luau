--!strict
-- Loaf: the bread. A crust with three cuts in it, and the lighter inside where somebody has already been.

local Build = require("../../Model/Build")
local Look = require("./Look")

local Loaf = {}

-- long: studs. Its pivot is its middle, its length lies along x.
function Loaf.build(long: number): Model
	local s = long / 2.6
	local parts = {
		Build.part("Ball", Vector3.new(2.6, 1.16, 1.2) * s, CFrame.identity, Look.Crust, { Name = "Crust" }),
		Build.part(
			"Ball",
			Vector3.new(1.5, 1, 1.06) * s,
			CFrame.new(0.52 * s, -0.04 * s, 0),
			Look.Crust,
			{ Name = "Heel" }
		),
		Build.part(
			"Cylinder",
			Vector3.new(0.12, 0.86, 0.9) * s,
			CFrame.new(-1.02 * s, 0, 0),
			Look.Crumb,
			{ Name = "Inside" }
		),
	}
	for i = -1, 1 do
		local place = CFrame.new(i * 0.56 * s, 0.5 * s, 0) * Build.turn(0, 32, 0)
		table.insert(parts, Build.part("Block", Vector3.new(0.17, 0.2, 0.92) * s, place, Look.Crumb, { Name = "Cut" }))
	end
	return Build.model("Loaf", parts)
end

return Loaf

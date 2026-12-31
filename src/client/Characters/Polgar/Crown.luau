--!strict
--[[
	Crown: a crown folded out of paper, five points and a band. She takes them off kings, spins them on a finger, and one flies
	off whoever is hit from behind. Its middle is the pivot, the points are up.
]]

local Build = require("../../Model/Build")
local Look = require("./Look")

local POINTS = 5
local GOLD = Look.Brass

local Crown = {}

-- width: across, in studs. open: without the bottom, to look or fly through.
function Crown.model(width: number, color: Color3?, open: boolean?): Model
	local parts: { BasePart } = {}
	local radius, band = width / 2, width * 0.24
	local side = 2 * radius * math.tan(math.pi / POINTS) * 1.02
	local main = color or GOLD
	for i = 1, POINTS do
		local out = CFrame.Angles(0, i / POINTS * math.pi * 2, 0) * CFrame.new(0, 0, -radius)
		local options = { Shadow = width > 1.5 }
		table.insert(parts, Build.part("Block", Vector3.new(side, band, width * 0.05), out, main, options))
		-- A point: a square standing on its corner, half of it behind the band.
		local corner = side * 0.6
		table.insert(
			parts,
			Build.part(
				"Block",
				Vector3.new(corner, corner, width * 0.045),
				out * CFrame.new(0, band * 0.55, 0) * CFrame.Angles(0, 0, math.pi / 4),
				Build.lighter(main, 0.12),
				options
			)
		)
		table.insert(
			parts,
			Build.part(
				"Block",
				Vector3.one * width * 0.09,
				out * CFrame.new(0, 0, -width * 0.02) * CFrame.Angles(0, 0, math.pi / 4),
				Look.Red,
				{ Shadow = false }
			)
		)
	end
	if not open then
		local bottom = CFrame.new(0, -band * 0.4, 0)
		table.insert(parts, Build.disc(width * 0.98, band * 0.3, bottom, Build.darker(main, 0.18)))
	end
	return Build.model("Crown", parts)
end

return Crown

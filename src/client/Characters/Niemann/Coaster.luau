--!strict
--[[
	Coaster: the car from his show. It has a face like a marquee, a bar over the lap and room for one. The same car climbs the hill
	in the domain and comes down a street in the city.
]]

local Build = require("../../Model/Build")
local Glitter = require("./Glitter")
local Marquee = require("./Marquee")
local Pool = require("../../Fx/Pool")
local Sign = require("./Sign")

local GOLD, RASPBERRY, IVORY, NIGHT = Glitter.Gold, Glitter.Raspberry, Glitter.Ivory, Glitter.Night
local METAL = Enum.Material.Metal

local at = CFrame.new

local Coaster = {}

Coaster.Seat = 1.15 -- studs from the rail to the middle of somebody who sits in it, minus their legs

-- Its root is between the rails under the middle of the car; it runs towards -z.
function Coaster.car(parent: Instance?): Model
	local parts: { BasePart } = {}
	local function add(
		shape: Build.Shape,
		size: Vector3,
		where: CFrame,
		color: Color3,
		options: Build.Options?
	): BasePart
		local part = Build.part(shape, size, where, color, options)
		table.insert(parts, part)
		return part
	end
	add("Block", Vector3.new(3.4, 0.4, 5), at(0, 0.6, 0), NIGHT)
	for side = -1, 1, 2 do
		add("Block", Vector3.new(0.3, 1.5, 4.8), at(1.65 * side, 1.45, 0), RASPBERRY)
		add("Block", Vector3.new(0.36, 0.2, 5), at(1.65 * side, 2.25, 0), GOLD, { Material = METAL })
		for _, z in { -1.7, 1.7 } do
			add("Cylinder", Vector3.new(0.4, 0.9, 0.9), at(1.5 * side, 0.35, z), GOLD, { Material = METAL })
		end
		for i = 0, 3 do
			add(
				"Ball",
				Vector3.one * 0.3,
				at(1.86 * side, 1.5, -1.8 + i * 1.2),
				Marquee.Lit,
				{ Material = Enum.Material.Neon, Name = "Light" }
			)
		end
	end
	add("Block", Vector3.new(3.3, 2.6, 0.4), at(0, 2, 2.3), RASPBERRY)
	add("Block", Vector3.new(3.5, 0.24, 0.5), at(0, 3.35, 2.3), GOLD, { Material = METAL })
	-- The nose: a wedge with his sign on it.
	add("Block", Vector3.new(3.4, 1.5, 0.5), at(0, 1.45, -2.6), RASPBERRY)
	add("Wedge", Vector3.new(3.4, 1.1, 1.3), at(0, 1.25, -3.4), RASPBERRY)
	local face =
		add("Block", Vector3.new(2.7, 0.9, 0.12), at(0, 2.3, -3) * Build.turn(-24, 0, 0), NIGHT, { Name = "Face" })
	Sign.write(face, "WILD", Marquee.Lit, { Glow = 1.6 })
	for side = -1, 1, 2 do
		add("Ball", Vector3.one * 0.55, at(1.15 * side, 1.3, -3.95), IVORY, { Material = Enum.Material.Neon })
	end
	-- The bar over his lap.
	add("Cylinder", Vector3.new(3, 0.24, 0.24), at(0, 2.35, -1.1), GOLD, { Material = METAL })
	local model = Build.model("Car", parts)
	model:PivotTo(Pool.Away)
	model.Parent = parent or workspace:FindFirstChild("Effects")
	return model
end

-- One sleeper with two pieces of rail, `long` studs; its root is where the wheels touch.
function Coaster.track(long: number, parent: Instance?): Model
	local parts = { Build.part("Block", Vector3.new(4.4, 0.3, 0.6), at(0, -0.35, 0), NIGHT, { Shadow = false }) }
	for side = -1, 1, 2 do
		table.insert(
			parts,
			Build.part(
				"Block",
				Vector3.new(0.3, 0.3, long),
				at(1.5 * side, -0.1, 0),
				GOLD,
				{ Material = METAL, Shadow = false }
			)
		)
	end
	local model = Build.model("Track", parts)
	model:PivotTo(Pool.Away)
	model.Parent = parent or workspace:FindFirstChild("Effects")
	return model
end

return Coaster

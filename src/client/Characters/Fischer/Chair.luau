--!strict
--[[
	The good chair: black leather on a steel foot, buttons in its back, and it turns. He had it flown in. Wide enough for him,
	seat 1.25 studs high; it sits towards -z.
		local chair = Chair.new(parent, maid)
		chair.Place(floor, angle)      -- the foot stands still, everything above it turns by `angle`
]]

local Build = require("../../Model/Build")
local ClientTypes = require("../../ClientTypes")
local Pool = require("../../Fx/Pool")

local LEATHER = Color3.fromRGB(74, 49, 38)
local STEEL = Color3.fromRGB(168, 176, 184)
local RUBBER = Color3.fromRGB(34, 30, 32)
local METAL = Enum.Material.Metal

local at, turn = CFrame.new, Build.turn

export type Chair = { Model: Model, Place: (floor: CFrame, angle: number) -> () }

local Chair = {}

Chair.Seat = 1.25 -- studs from the floor

local function top(): { BasePart }
	local parts: { BasePart } = {}
	local soft, dark = Build.lighter(LEATHER, 0.14), Build.darker(LEATHER, 0.3)
	local function add(size: Vector3, where: CFrame, color: Color3, shape: Build.Shape?, material: Enum.Material?)
		table.insert(
			parts,
			Build.part(shape or "Block", size, where, color, {
				Material = material,
				Reflectance = if material == METAL then 0.12 else 0.04,
			})
		)
	end
	add(Vector3.new(2.5, 0.32, 2.3), at(0, 1, 0), LEATHER)
	add(Vector3.new(2.16, 0.16, 2), at(0, 1.18, -0.06), soft)
	add(Vector3.new(0.32, 2.5, 0.32), at(0, 1, -1.12) * turn(0, 0, 90), LEATHER, "Cylinder")
	local back = at(0, 2.75, 1.16) * turn(-9, 0, 0)
	add(Vector3.new(2.5, 2.9, 0.34), back, LEATHER)
	for x = -1, 1 do
		add(Vector3.new(0.72, 2.5, 0.16), back * at(0.75 * x, 0, -0.18), soft)
		for y = -1, 1 do
			add(Vector3.one * 0.13, back * at(0.75 * x, 0.75 * y, -0.27), dark, "Ball")
		end
	end
	add(Vector3.new(2.5, 0.4, 0.4), back * at(0, 1.45, -0.02), LEATHER, "Cylinder")
	for side = -1, 1, 2 do
		add(Vector3.new(0.3, 0.2, 1.9), at(1.42 * side, 2.12, 0.05), dark)
		add(Vector3.new(0.1, 1, 0.14), at(1.42 * side, 1.6, -0.62), STEEL, nil, METAL)
		add(Vector3.new(0.1, 1, 0.14), at(1.42 * side, 1.6, 0.66), STEEL, nil, METAL)
	end
	add(Vector3.new(0.7, 0.34, 0.34), at(0, 0.68, 0) * turn(0, 0, 90), STEEL, "Cylinder", METAL)
	return parts
end

local function foot(): { BasePart }
	local parts: { BasePart } = {}
	for i = 1, 5 do
		local arm = CFrame.Angles(0, i / 5 * math.pi * 2, 0)
		table.insert(
			parts,
			Build.part("Block", Vector3.new(0.2, 0.14, 1.25), arm * at(0, 0.3, -0.62) * turn(-6, 0, 0), STEEL, {
				Material = METAL,
				Reflectance = 0.12,
			})
		)
		table.insert(parts, Build.part("Ball", Vector3.one * 0.26, arm * at(0, 0.13, -1.2), RUBBER))
	end
	return parts
end

function Chair.new(parent: Instance, maid: ClientTypes.Maid): Chair
	local model = Instance.new("Model")
	model.Name = "GoodChair"
	local over, under = top(), foot()
	local home: { [BasePart]: CFrame } = {}
	for _, list in { over, under } do
		for _, part in list do
			home[part] = part.CFrame
			part.Anchored = true
			part.CFrame = Pool.Away
			part.Parent = model
		end
	end
	model.Parent = parent
	maid:Add(model)
	return {
		Model = model,
		Place = function(floor, angle)
			local turned = floor * CFrame.Angles(0, angle, 0)
			for _, part in over do
				part.CFrame = turned * home[part]
			end
			for _, part in under do
				part.CFrame = floor * home[part]
			end
		end,
	}
end

return Chair

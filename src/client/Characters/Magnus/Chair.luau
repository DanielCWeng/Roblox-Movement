--!strict
-- The chair that is there when he sits down: low, wide, lacquered, one thin line of gold. Made to his measure, so that he
-- sits in it and not through it. The pivot is on the floor under the seat; it looks towards -z.

local Build = require("../../Model/Build")
local Marble = require("./Marble")

local LEATHER = Color3.fromRGB(62, 48, 42)
local BACK = 2.5 -- studs: as high as his shoulders. His camera is behind him and has to see him, and past him
local BEHIND = 0.9 -- studs from where he stands to the middle of the seat

local Chair = {}

-- Where the chair goes for somebody who stands at `feet`.
function Chair.at(feet: CFrame): CFrame
	return feet * CFrame.new(0, 0, BEHIND)
end

function Chair.new(parent: Instance?): Model
	local parts: { BasePart } = {}
	local function add(size: Vector3, at: CFrame, color: Color3)
		table.insert(parts, Build.part("Block", size, at, color, { Anchored = true }))
	end
	add(Vector3.new(2.5, 0.22, 2.1), CFrame.new(0, 0.36, 0), Marble.Lacquer)
	add(Vector3.new(2.3, 0.34, 2), CFrame.new(0, 0.62, -0.04), LEATHER)
	local back = CFrame.new(0, 0.6, 0.86) * Build.turn(-12, 0, 0)
	add(Vector3.new(3.1, BACK, 0.24), back * CFrame.new(0, BACK / 2 - 0.05, 0.16), Marble.Lacquer)
	add(Vector3.new(2.5, BACK - 0.6, 0.2), back * CFrame.new(0, BACK / 2 - 0.05, -0.02), LEATHER)
	add(Vector3.new(3.1, 0.07, 0.28), back * CFrame.new(0, BACK - 0.04, 0.16), Marble.Gold)
	for side = -1, 1, 2 do
		add(Vector3.new(0.4, 0.2, 2.1), CFrame.new(1.44 * side, 1.92, -0.12), Marble.Lacquer)
		add(Vector3.new(0.41, 0.07, 0.07), CFrame.new(1.44 * side, 1.92, -1.18), Marble.Gold)
		add(Vector3.new(0.26, 1.9, 0.26), CFrame.new(1.44 * side, 0.92, -0.95), Marble.Lacquer)
		add(Vector3.new(0.26, 0.4, 0.26), CFrame.new(1.2 * side, 0.2, 0.85), Marble.Lacquer)
	end
	local model = Build.model("Chair", parts)
	model.WorldPivot = CFrame.new()
	model.Parent = parent
	return model
end

return Chair

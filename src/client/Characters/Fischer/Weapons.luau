--!strict
--[[
	Weapons: the two pieces he fights with. The Bishop is a long thin blade with a brass edge and the slit of a bishop's hat near
	its end; the Rook a short square hammer with battlements on both faces. Their pivot is where the fist closes, and they
	point along -y, as if the arm simply went on.
]]

local Build = require("../../Model/Build")

local BLADE = Color3.fromRGB(186, 194, 202)
local BRASS = Color3.fromRGB(196, 150, 70)
local STONE = Color3.fromRGB(222, 214, 198)
local GRIP = Color3.fromRGB(46, 40, 42)
local WALNUT = Color3.fromRGB(96, 62, 44)
local METAL = Enum.Material.Metal

local at, turn = CFrame.new, Build.turn

local Weapons = {}

-- How the pivot sits in a hand: from a hanging arm the piece points ahead and a little down. Poses/Hold reckons with it.
Weapons.Grip = CFrame.new(0, -0.08, -0.05) * turn(62, 0, 0)

Weapons.BladeLength = 3.7 -- from the fist to the tip, for the trails
Weapons.HammerLength = 1.75

function Weapons.bishop(): Model
	local parts: { BasePart } = {}
	local function add(shape: Build.Shape, size: Vector3, where: CFrame, color: Color3, material: Enum.Material?)
		local options = { Material = material, Reflectance = if material == METAL then 0.12 else 0 }
		table.insert(parts, Build.part(shape, size, where, color, options))
	end
	local function disc(width: number, height: number, y: number, color: Color3)
		table.insert(parts, Build.disc(width, height, at(0, y, 0), color, { Material = METAL, Reflectance = 0.12 }))
	end
	disc(0.24, 0.95, 0.02, GRIP)
	disc(0.42, 0.1, -0.5, BRASS)
	disc(0.32, 0.1, -0.62, BRASS)
	add("Ball", Vector3.one * 0.3, at(0, 0.58, 0), BRASS, METAL)
	add("Block", Vector3.new(0.12, 2, 0.34), at(0, -1.62, 0.03), BLADE)
	add("Block", Vector3.new(0.07, 2, 0.14), at(0, -1.62, -0.19), BRASS, METAL) -- the edge
	add("Ball", Vector3.new(0.17, 1.35, 0.54), at(0, -2.88, 0), BLADE)
	add("Block", Vector3.new(0.2, 0.46, 0.08), at(0, -2.95, -0.13) * turn(38, 0, 0), GRIP) -- the slit
	add("Ball", Vector3.one * 0.18, at(0, -3.62, 0), BRASS, METAL)
	return Build.model("Bishop", parts)
end

function Weapons.rook(): Model
	local parts: { BasePart } = {}
	local function block(size: Vector3, where: CFrame, color: Color3, material: Enum.Material?)
		local options = { Material = material, Reflectance = if material == METAL then 0.12 else 0 }
		table.insert(parts, Build.part("Block", size, where, color, options))
	end
	table.insert(parts, Build.disc(0.24, 1.9, at(0, -0.4, 0), WALNUT))
	table.insert(parts, Build.disc(0.34, 0.12, at(0, 0.56, 0), BRASS, { Material = METAL }))
	local head = at(0, -1.62, 0)
	block(Vector3.new(0.92, 0.92, 1.3), head, STONE)
	block(Vector3.new(1, 1, 0.16), head, BRASS, METAL)
	for face = -1, 1, 2 do
		block(Vector3.new(1.08, 1.08, 0.2), head * at(0, 0, 0.72 * face), STONE)
		for x = -1, 1, 2 do
			for y = -1, 1, 2 do
				block(Vector3.new(0.36, 0.36, 0.24), head * at(0.36 * x, 0.36 * y, 0.92 * face), STONE)
			end
		end
	end
	return Build.model("Rook", parts)
end

return Weapons

--!strict
--[[
	The Training Dummy: a jointed artist's figure of maple with the head of a pawn and a painted target. The one on the Board
	wears a king's crown instead, a little too big for it. Owner: CORE_KIT.
]]

local Build = require("../../Model/Build")
local ClientTypes = require("../../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")

local MAPLE, PALE = Color3.fromRGB(205, 160, 108), Color3.fromRGB(230, 196, 150)
local BRASS = Color3.fromRGB(217, 164, 65)
local RED, IVORY = Color3.fromRGB(190, 78, 62), Color3.fromRGB(244, 236, 220)
local WOOD = Enum.Material.Wood

local at, turn = CFrame.new, Build.turn

local Costume = {}

Costume.Skin = { 205, 160, 108 }
Costume.Piece = "Pawn"

function Costume.Dress(model: Model, _maid: ClientTypes.Maid, colors: ClientTypes.CostumeColors): { [string]: Instance }
	local limbs = model :: any
	local walnut, felt = colors.Ink, colors.Accent

	local function add(
		limb: string,
		shape: Build.Shape,
		size: Vector3,
		where: CFrame,
		color: Color3,
		material: Enum.Material?
	)
		local to = limbs[limb] :: BasePart
		local part = Build.part(shape, size, to.CFrame * where, color, { Material = material or WOOD })
		part.Parent = model
		Build.weld(to, part)
	end
	-- A flat turned disc round the limb.
	local function ring(limb: string, width: number, height: number, y: number, color: Color3, material: Enum.Material?)
		add(limb, "Cylinder", Vector3.new(height, width, width), at(0, y, 0) * turn(0, 0, 90), color, material)
	end
	-- One on the chest or the back, looking out.
	local function plate(limb: string, width: number, z: number, color: Color3)
		add(
			limb,
			"Cylinder",
			Vector3.new(0.06, width, width),
			at(0, 0.08, z) * turn(0, 90, 0),
			color,
			Enum.Material.SmoothPlastic
		)
	end

	for _, part in model:GetChildren() do
		if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
			part.Material, part.Color = WOOD, MAPLE
		end
	end
	limbs.Head.Transparency = 1

	-- The body: a turned waist, felt at the hips, the target in front.
	ring("LowerTorso", 1.5, 0.22, 0.3, walnut)
	add("LowerTorso", "Block", Vector3.new(2.08, 0.2, 1.1), at(0, -0.06, 0), felt, Enum.Material.Fabric)
	add("UpperTorso", "Block", Vector3.new(2.12, 0.16, 1.12), at(0, 0.74, 0), walnut)
	add("UpperTorso", "Block", Vector3.new(2.12, 0.12, 1.12), at(0, -0.72, 0), walnut)
	for i, size in { 1.3, 0.96, 0.62, 0.28 } do
		plate("UpperTorso", size, -0.5 - i * 0.03, if i % 2 == 1 then RED else IVORY)
	end

	-- Joints: a dark ball in every one, as on a figure for drawing.
	for _, side in { "Left", "Right" } do
		add(`{side}UpperArm`, "Ball", Vector3.one * 1.12, at(0, 0.42, 0), walnut)
		add(`{side}LowerArm`, "Ball", Vector3.one * 1.06, at(0, 0.5, 0), walnut)
		add(`{side}UpperLeg`, "Ball", Vector3.one * 1.06, at(0, 0.56, 0), walnut)
		add(`{side}LowerLeg`, "Ball", Vector3.one * 1.06, at(0, 0.52, 0), walnut)
		add(`{side}LowerArm`, "Block", Vector3.new(1.05, 0.12, 1.05), at(0, -0.42, 0), BRASS, Enum.Material.Metal)
		add(`{side}Hand`, "Block", Vector3.new(1.04, 0.34, 1.04), at(0, -0.04, 0), PALE)
		add(`{side}Foot`, "Block", Vector3.new(1.04, 0.16, 1.24), at(0, -0.1, -0.08), felt, Enum.Material.Fabric)
	end

	ring("Head", 0.9, 0.24, -0.62, walnut)
	ring("Head", 1.24, 0.16, -0.46, BRASS, Enum.Material.Metal)
	if model.Name == Config.Practice.KingName then
		ring("Head", 1.02, 0.3, -0.24, PALE)
		ring("Head", 1.2, 0.34, 0.06, PALE)
		ring("Head", 1.42, 0.3, 0.36, PALE)
		ring("Head", 1.56, 0.14, 0.58, BRASS, Enum.Material.Metal)
		add("Head", "Ball", Vector3.new(1.3, 0.66, 1.3), at(0, 0.66, 0), PALE)
		add("Head", "Block", Vector3.new(0.18, 0.72, 0.18), at(0, 1.24, 0), BRASS, Enum.Material.Metal)
		add("Head", "Block", Vector3.new(0.52, 0.18, 0.18), at(0, 1.32, 0), BRASS, Enum.Material.Metal)
	else
		add("Head", "Ball", Vector3.one * 1.42, at(0, 0.14, 0), PALE)
	end
	return {}
end

return Costume

--!strict
--[[
	Knight Visitor's clothes: a space tracksuit with too many pockets, moon boots, pawns on springs, and the face of an alien
	pushed up over dark hair that has never seen a comb. docs/v3/characters/witty.md
]]

local Antennae = require("./Antennae")
local Build = require("../../Model/Build")
local ClientTypes = require("../../ClientTypes")
local Face = require("../../Model/Face")
local Pieces = require("../../Model/Pieces")

local SUIT = Color3.fromRGB(158, 176, 206)
local SUIT_DARK = Color3.fromRGB(96, 110, 152)
local BOOT = Color3.fromRGB(222, 228, 236)
local PAPER = Color3.fromRGB(250, 243, 228)
local HAIR = Color3.fromRGB(66, 46, 38)
local HAIR_LIGHT = Color3.fromRGB(94, 66, 50)
local IRIS = Color3.fromRGB(58, 122, 190)
local MASK_EYE = Color3.fromRGB(24, 26, 34)
local WHITE = Color3.fromRGB(246, 242, 232)
local FABRIC = Enum.Material.Fabric
local NEON = Enum.Material.Neon
local LEGACY = 3 -- wreaths on the lanyard

local at, turn = CFrame.new, Build.turn

local Costume = {}

Costume.Skin = { 238, 194, 160 }
Costume.Piece = "Knight"

-- The knight he carries stands on his left palm: upright while the forearm points ahead.
Costume.KnightHeight = 2.1
Costume.KnightAt = at(0, -0.12, -0.16) * turn(-90, 0, 0)

function Costume.Dress(model: Model, maid: ClientTypes.Maid, colors: ClientTypes.CostumeColors): { [string]: Instance }
	local limbs = model :: any
	local pieces: { [string]: Instance } = {}

	local function add(
		limb: string,
		shape: Build.Shape,
		size: Vector3,
		where: CFrame,
		color: Color3,
		name: string?,
		material: Enum.Material?
	): BasePart
		local to = limbs[limb] :: BasePart
		local part = Build.part(shape, size, to.CFrame * where, color, { Material = material, Name = name })
		part.Parent = model
		Build.weld(to, part)
		if name then
			pieces[name] = part
		end
		return part
	end
	local function disc(limb: string, width: number, height: number, where: CFrame, color: Color3, name: string?)
		return add(limb, "Cylinder", Vector3.new(height, width, width), where * turn(0, 0, 90), color, name)
	end
	local function paint(color: Color3, ...: string)
		for _, limb in { ... } do
			limbs[limb].Color = color
		end
	end

	local green, night = colors.Main, colors.Accent
	paint(SUIT, "UpperTorso", "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm")
	paint(SUIT_DARK, "LowerTorso", "LeftUpperLeg", "RightUpperLeg")
	paint(BOOT, "LeftLowerLeg", "RightLowerLeg", "LeftFoot", "RightFoot")

	-- The top: puffy, zipped up to the chin, a green chest band, pockets wherever there was room.
	add("UpperTorso", "Block", Vector3.new(2.12, 0.62, 1.14), at(0, 0.44, 0), SUIT, nil, FABRIC)
	add("UpperTorso", "Block", Vector3.new(2.08, 0.62, 1.1), at(0, -0.4, 0), SUIT_DARK, nil, FABRIC)
	add("UpperTorso", "Block", Vector3.new(2.16, 0.13, 1.18), at(0, 0.06, 0), green)
	add("UpperTorso", "Block", Vector3.new(0.1, 1.42, 0.06), at(0, 0, -0.58), green)
	disc("UpperTorso", 1.3, 0.16, at(0, 0.8, 0), night)
	disc("UpperTorso", 1.34, 0.05, at(0, 0.85, 0), green)
	for _, pocket in { { -0.62, -0.42, 0.62 }, { 0.62, -0.42, 0.62 }, { 0.66, 0.42, 0.42 } } do
		add("UpperTorso", "Block", Vector3.new(pocket[3], 0.4, 0.1), at(pocket[1], pocket[2], -0.59), SUIT)
		add(
			"UpperTorso",
			"Block",
			Vector3.new(pocket[3] + 0.04, 0.1, 0.13),
			at(pocket[1], pocket[2] + 0.2, -0.6),
			night
		)
	end
	add("LowerTorso", "Block", Vector3.new(2.1, 0.2, 1.12), at(0, 0.14, 0), night)

	-- VISITOR: a paper card on a green string. The wreaths of his knights are pinned under it.
	for side = -1, 1, 2 do
		add(
			"UpperTorso",
			"Block",
			Vector3.new(0.06, 0.74, 0.05),
			at(-0.36 + 0.17 * side, 0.52, -0.62) * turn(0, 0, 22 * side),
			green
		)
	end
	add("UpperTorso", "Block", Vector3.new(0.62, 0.44, 0.05), at(-0.36, 0.06, -0.67) * turn(-4, 0, 3), PAPER, "Card")
	add("UpperTorso", "Block", Vector3.new(0.62, 0.13, 0.06), at(-0.36, 0.21, -0.668) * turn(-4, 0, 3), night)
	add("UpperTorso", "Block", Vector3.new(0.42, 0.06, 0.06), at(-0.36, 0.02, -0.672) * turn(-4, 0, 3), night)
	for i = 1, LEGACY do
		local wreath =
			disc("UpperTorso", 0.2, 0.06, at(-0.62 + 0.26 * (i - 1), -0.24, -0.68) * turn(90, 0, 0), green, `Wreath{i}`)
		wreath.Material, wreath.Transparency = NEON, 1
	end

	-- Sleeves with a green stripe, a patch on the right shoulder, mittens with the fingers cut off.
	for _, sideName in { "Left", "Right" } do
		local side = if sideName == "Left" then -1 else 1
		add(`{sideName}UpperArm`, "Block", Vector3.new(1.12, 0.5, 1.12), at(0.03 * side, 0.36, 0), SUIT, nil, FABRIC)
		add(`{sideName}UpperArm`, "Block", Vector3.new(0.08, 1.1, 0.3), at(0.53 * side, 0, 0), green)
		add(`{sideName}LowerArm`, "Block", Vector3.new(1.1, 0.22, 1.1), at(0, -0.32, 0), night)
		add(`{sideName}UpperLeg`, "Block", Vector3.new(0.08, 1.2, 0.3), at(0.52 * side, 0, 0), green)
		-- Moon boots: three soft rolls, a big toe, a thick sole.
		disc(`{sideName}LowerLeg`, 1.44, 0.34, at(0, 0.2, 0), BOOT)
		disc(`{sideName}LowerLeg`, 1.34, 0.1, at(0, 0.41, 0), green)
		disc(`{sideName}LowerLeg`, 1.36, 0.36, at(0, -0.16, 0), Build.darker(BOOT, 0.1))
		disc(`{sideName}LowerLeg`, 1.42, 0.3, at(0, -0.46, 0), BOOT)
		add(`{sideName}Foot`, "Ball", Vector3.new(1.32, 0.86, 1.86), at(0, 0.16, -0.24), BOOT)
		add(`{sideName}Foot`, "Block", Vector3.new(1.04, 0.2, 1.6), at(0, -0.1, -0.18), night)
	end
	add("RightUpperLeg", "Block", Vector3.new(0.16, 0.52, 0.66), at(0.55, -0.1, 0), SUIT)
	add("RightUpperLeg", "Block", Vector3.new(0.2, 0.12, 0.7), at(0.56, 0.17, 0), night)

	-- Head: dark hair in all directions, over his forehead too.
	disc("Head", 1.24, 0.24, at(0, 0.6, 0.03), HAIR)
	add("Head", "Block", Vector3.new(1.12, 0.84, 0.4), at(0, 0.1, 0.42), HAIR)
	for _, tuft in
		{
			{ -0.44, 0.42, -0.42, -10, 34, 22, 0.42 },
			{ -0.12, 0.46, -0.56, -14, 8, -18, 0.4 },
			{ 0.2, 0.43, -0.55, -12, -14, 16, 0.4 },
			{ 0.48, 0.4, -0.36, -8, -46, -20, 0.4 },
			{ -0.6, 0.5, -0.04, 6, 30, 48, 0.42 },
			{ 0.6, 0.5, -0.04, 8, -40, -46, 0.42 },
			{ -0.26, 0.76, 0.34, -24, 20, 26, 0.5 },
			{ 0.3, 0.74, 0.34, -22, -14, -24, 0.48 },
			{ -0.6, 0.18, 0.34, 0, 10, 42, 0.36 },
			{ 0.6, 0.18, 0.34, 0, -10, -42, 0.36 },
			{ 0.04, 0.02, 0.64, -38, 0, 8, 0.52 },
		}
	do
		add(
			"Head",
			"Block",
			Vector3.new(tuft[7], 0.3, tuft[7] * 0.7),
			at(tuft[1], tuft[2], tuft[3]) * turn(tuft[4], tuft[5], tuft[6]),
			if tuft[4] < -9 then HAIR_LIGHT else HAIR
		)
	end
	for side = -1, 1, 2 do
		add("Head", "Ball", Vector3.new(0.14, 0.26, 0.2), at(0.62 * side, 0, 0.06), Build.rgb(Costume.Skin)) -- ears
	end

	-- The mask, pushed up: a green egg with two big black eyes that look where he can't.
	local mask = at(0, 0.88, -0.32) * turn(34, 0, 0)
	local parts = {
		Build.part("Ball", Vector3.new(1.04, 0.86, 0.52), mask, green),
		Build.part("Ball", Vector3.new(0.52, 0.42, 0.4), mask * at(0, -0.34, -0.02), green), -- its small chin
		Build.disc(1.3, 0.1, at(0, 0.62, 0.02) * turn(-6, 0, 0), night), -- the strap
	}
	for side = -1, 1, 2 do
		local eye = mask * at(0.22 * side, -0.02, -0.2) * turn(0, -16 * side, -34 * side)
		table.insert(parts, Build.part("Ball", Vector3.new(0.4, 0.25, 0.16), eye, MASK_EYE))
		table.insert(parts, Build.part("Ball", Vector3.new(0.1, 0.07, 0.06), eye * at(-0.08, 0.04, -0.07), WHITE))
	end
	pieces.Mask = Build.model("Mask", parts)
	Build.attach(pieces.Mask :: Model, limbs.Head, CFrame.identity)

	for name, part in
		Face.build(
			model,
			{ Brow = HAIR, BrowWidth = 0.95, BrowHeight = 1.15, EyeWidth = 1.28, MouthWidth = 1.3, Iris = IRIS }
		)
	do
		pieces[name] = part
	end
	for i, antenna in Antennae.wear(model, maid, green) do
		pieces[`Antenna{i}`] = antenna
	end

	local knight = Pieces.piece("Knight", Costume.KnightHeight, { Color = WHITE, Trim = green, Detail = 0.5 })
	Build.attach(knight, limbs.LeftHand, Costume.KnightAt)
	knight.Name, pieces.Knight = "Knight", knight

	local function legacy()
		local count = model:GetAttribute("Legacy")
		for i = 1, LEGACY do
			(pieces[`Wreath{i}`] :: BasePart).Transparency = if type(count) == "number" and count >= i then 0 else 1
		end
	end
	legacy()
	maid:Add(model:GetAttributeChangedSignal("Legacy"):Connect(legacy))
	return pieces
end

local EYES = { "FacePupilL", "FacePupilR" }

local function eyes(body: ClientTypes.Body, awake: boolean)
	for _, name in EYES do
		local pupil = body.Costume[name] :: any
		if pupil then
			pupil.Material = if awake then NEON else Enum.Material.SmoothPlastic
			pupil.Color = if awake then Build.rgb(body.Character.Colors.Main) else IRIS
		end
	end
end

function Costume.Awaken(body: ClientTypes.Body)
	eyes(body, true)
end

function Costume.Calm(body: ClientTypes.Body)
	eyes(body, false)
end

return Costume

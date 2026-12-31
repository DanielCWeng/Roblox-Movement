--!strict
-- Bored King's clothes: a dark blazer over an open shirt, jeans that are clearly jeans, a watch he looks at too often, and a
-- captured black king that never leaves his right hand. docs/v3/characters/magnus.md

local Build = require("../../Model/Build")
local ClientTypes = require("../../ClientTypes")
local Face = require("../../Model/Face")
local HairBack = require("../../Model/HairBack")
local Pieces = require("../../Model/Pieces")

local HAIR = Color3.fromRGB(122, 84, 54)
local HAIR_LIGHT = Color3.fromRGB(158, 114, 74)
local HAIR_DARK = Color3.fromRGB(92, 62, 42)
local BROW = Color3.fromRGB(74, 50, 36)
local DENIM = Color3.fromRGB(66, 98, 146)
local DENIM_WORN = Color3.fromRGB(86, 118, 164)
local DENIM_CUFF = Color3.fromRGB(158, 180, 206)
local STITCH = Color3.fromRGB(208, 160, 92)
local LEATHER = Color3.fromRGB(112, 70, 46)
local SOLE = Color3.fromRGB(62, 40, 32)
local FABRIC = Enum.Material.Fabric

-- The wave: locks that rise from a parting on his right, lean over to his left and back, and never lie quite flat.
-- Middle, turn and size of each, seen from the head.
local LOCKS: { { At: { number }, Turn: { number }, Size: { number }, Color: Color3 } } = {
	{ At = { -0.36, 0.72, -0.42 }, Turn = { -24, 14, 22 }, Size = { 0.36, 0.5, 0.34 }, Color = HAIR },
	{ At = { -0.08, 0.83, -0.46 }, Turn = { -22, 0, 4 }, Size = { 0.38, 0.62, 0.36 }, Color = HAIR_LIGHT },
	{ At = { 0.24, 0.8, -0.43 }, Turn = { -20, -10, -20 }, Size = { 0.4, 0.58, 0.36 }, Color = HAIR },
	{ At = { 0.5, 0.64, -0.3 }, Turn = { -14, -24, -46 }, Size = { 0.34, 0.5, 0.36 }, Color = HAIR_LIGHT },
	{ At = { -0.24, 0.86, -0.08 }, Turn = { -40, 10, 16 }, Size = { 0.46, 0.46, 0.4 }, Color = HAIR_LIGHT },
	{ At = { 0.16, 0.88, -0.04 }, Turn = { -44, -8, -14 }, Size = { 0.5, 0.5, 0.42 }, Color = HAIR },
	{ At = { -0.06, 0.78, 0.32 }, Turn = { -64, 6, 8 }, Size = { 0.72, 0.42, 0.36 }, Color = HAIR_LIGHT },
}

-- The king on his back, a drawing in single lines: x, y, width, height, turn.
local KING = {
	{ 0, 0.3, 0.05, 0.22, 0 },
	{ 0, 0.32, 0.18, 0.05, 0 },
	{ 0, 0.17, 0.44, 0.05, 0 },
	{ -0.16, -0.02, 0.05, 0.36, 18 },
	{ 0.16, -0.02, 0.05, 0.36, -18 },
	{ 0, -0.2, 0.3, 0.05, 0 },
	{ -0.17, -0.34, 0.05, 0.26, -16 },
	{ 0.17, -0.34, 0.05, 0.26, 16 },
	{ 0, -0.48, 0.56, 0.06, 0 },
}

local at, turn = CFrame.new, Build.turn

local Costume = {}

Costume.Skin = { 236, 198, 170 }
Costume.Piece = "King"

-- He is bigger than the body everything here is measured on. His own size; 1 in a menu.
local function sizeOf(model: Model): number
	local root = model:FindFirstChild("HumanoidRootPart") :: BasePart?
	return if root then root.Size.Y / 2 else 1
end

local function grown(where: CFrame, size: number): CFrame
	return CFrame.new(where.Position * size) * where.Rotation
end

-- The two halves of the blazer, open and buttoned, by side.
local function front(side: number, buttoned: boolean): CFrame
	return if buttoned then at(0.52 * side, -0.04, -0.555) else at(0.75 * side, -0.04, -0.53) * turn(0, -7 * side, 0)
end

function Costume.Dress(model: Model, _maid: ClientTypes.Maid, colors: ClientTypes.CostumeColors): { [string]: Instance }
	local limbs = model :: any
	local pieces: { [string]: Instance } = {}
	local grows = sizeOf(model)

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
		local part = Build.part(
			shape,
			size * grows,
			to.CFrame * grown(where, grows),
			color,
			{ Material = material, Name = name }
		)
		part.Parent = model
		Build.weld(to, part)
		if name then
			pieces[name] = part
		end
		return part
	end
	local function disc(limb: string, width: number, height: number, where: CFrame, color: Color3)
		return add(limb, "Cylinder", Vector3.new(height, width, width), where * turn(0, 0, 90), color)
	end
	local function paint(color: Color3, ...: string)
		for _, limb in { ... } do
			limbs[limb].Color = color
		end
	end

	local blazer, shirt, gold = colors.Ink, colors.Main, colors.Accent
	local lapel = Build.lighter(blazer, 0.13)
	local skin = Build.rgb(Costume.Skin)
	paint(blazer, "UpperTorso", "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm")
	paint(DENIM, "LowerTorso", "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg")
	paint(LEATHER, "LeftFoot", "RightFoot")

	-- Shirt: two buttons open.
	add("UpperTorso", "Block", Vector3.new(0.96, 1.56, 0.06), at(0, 0, -0.5), shirt)
	add("UpperTorso", "Block", Vector3.new(0.34, 0.34, 0.05), at(0, 0.66, -0.515) * turn(0, 0, 45), skin)
	add("UpperTorso", "Block", Vector3.new(0.05, 1.0, 0.03), at(0, -0.25, -0.54), Build.darker(shirt, 0.22))
	for side = -1, 1, 2 do
		add(
			"UpperTorso",
			"Block",
			Vector3.new(0.2, 0.42, 0.1),
			at(0.24 * side, 0.72, -0.54) * turn(0, 0, -34 * side),
			Build.lighter(shirt, 0.6)
		)
	end
	-- Blazer: the fronts, a long lapel on each, the back a hand longer than the front.
	for side = -1, 1, 2 do
		local letter = if side < 0 then "L" else "R"
		add("UpperTorso", "Block", Vector3.new(0.68, 1.74, 0.14), front(side, false), blazer, "Front" .. letter, FABRIC)
		add(
			"UpperTorso",
			"Block",
			Vector3.new(0.24, 1.16, 0.07),
			at(0.47 * side, 0.32, -0.62) * turn(0, 0, -13 * side),
			lapel,
			"Lapel" .. letter
		)
		add("LowerTorso", "Block", Vector3.new(0.5, 0.42, 0.13), at(0.79 * side, 0.02, -0.53), blazer, nil, FABRIC)
		add("LowerTorso", "Block", Vector3.new(0.13, 0.5, 1.12), at(1.04 * side, -0.02, 0), blazer, nil, FABRIC)
	end
	add("UpperTorso", "Block", Vector3.new(2.1, 1.66, 0.12), at(0, 0, 0.5), blazer, nil, FABRIC)
	add("LowerTorso", "Block", Vector3.new(2.14, 0.62, 0.13), at(0, -0.06, 0.52), blazer, nil, FABRIC)
	add("UpperTorso", "Block", Vector3.new(1.26, 0.2, 0.34), at(0, 0.84, 0.36), lapel)
	-- From behind: a lighter yoke, the seam, two vents, and a king in gold thread so thin that it could be a mistake.
	add("UpperTorso", "Block", Vector3.new(1.98, 0.34, 0.05), at(0, 0.62, 0.565), lapel, nil, FABRIC)
	add("UpperTorso", "Block", Vector3.new(0.04, 1.16, 0.03), at(0, -0.24, 0.565), Build.darker(blazer, 0.5))
	for side = -1, 1, 2 do
		add(
			"LowerTorso",
			"Block",
			Vector3.new(0.05, 0.56, 0.05),
			at(0.56 * side, -0.1, 0.58),
			Build.darker(blazer, 0.5)
		)
	end
	for _, bar in KING do
		add(
			"UpperTorso",
			"Block",
			Vector3.new(bar[3], bar[4], 0.03),
			at(bar[1], bar[2], 0.585) * turn(0, 0, bar[5]),
			gold
		)
	end
	add("UpperTorso", "Block", Vector3.new(0.3, 0.14, 0.05), at(-0.76, 0.34, -0.635) * turn(0, 0, 5), shirt) -- pocket square
	for row = 0, 1 do
		disc("UpperTorso", 0.13, 0.05, at(0.44, -0.3 - 0.32 * row, -0.62) * turn(90, 0, 0), gold).Name = "Button"
	end

	-- Jeans: belt, pockets with their seams, turned-up legs, worn knees.
	add("LowerTorso", "Block", Vector3.new(2.05, 0.13, 1.06), at(0, 0.14, 0), LEATHER)
	add("LowerTorso", "Block", Vector3.new(0.24, 0.2, 0.06), at(0, 0.14, -0.55), gold, nil, Enum.Material.Metal)
	for _, sideName in { "Left", "Right" } do
		local side = if sideName == "Left" then -1 else 1
		add(`{sideName}UpperArm`, "Block", Vector3.new(1.08, 0.34, 1.1), at(0.02 * side, 0.42, 0), blazer, nil, FABRIC)
		add(`{sideName}LowerArm`, "Block", Vector3.new(1.05, 0.13, 1.05), at(0, -0.4, 0), shirt)
		add(`{sideName}UpperLeg`, "Block", Vector3.new(0.05, 1.16, 0.06), at(0.51 * side, 0, 0), STITCH)
		add(`{sideName}LowerLeg`, "Block", Vector3.new(0.62, 0.42, 0.05), at(0, 0.4, -0.5), DENIM_WORN, nil, FABRIC)
		add(`{sideName}LowerLeg`, "Block", Vector3.new(0.05, 1.1, 0.06), at(0.51 * side, 0, 0), STITCH)
		add(`{sideName}LowerLeg`, "Block", Vector3.new(1.12, 0.26, 1.12), at(0, -0.46, 0), DENIM_CUFF, nil, FABRIC)
		add(`{sideName}Foot`, "Block", Vector3.new(0.94, 0.28, 1.3), at(0, 0.02, -0.14), LEATHER)
		add(`{sideName}Foot`, "Block", Vector3.new(0.97, 0.1, 1.36), at(0, -0.12, -0.14), SOLE)
	end
	add("LeftLowerArm", "Block", Vector3.new(1.09, 0.16, 1.09), at(0, -0.27, 0), LEATHER)
	add("LeftLowerArm", "Block", Vector3.new(0.09, 0.3, 0.34), at(-0.55, -0.27, 0), gold, "Watch", Enum.Material.Metal)

	-- Hair: dark and close at the sides, a wave on top. Under it a square jaw.
	disc("Head", 1.27, 0.24, at(0, 0.54, 0.03), HAIR_DARK)
	disc("Head", 1.16, 0.16, at(0, 0.7, 0.04), HAIR)
	add("Head", "Block", Vector3.new(1.14, 0.8, 0.34), at(0, 0.2, 0.46), HAIR_DARK)
	for _, lock in LOCKS do
		add(
			"Head",
			"Block",
			Vector3.new(lock.Size[1], lock.Size[2], lock.Size[3]),
			at(lock.At[1], lock.At[2], lock.At[3]) * turn(lock.Turn[1], lock.Turn[2], lock.Turn[3]),
			lock.Color
		)
	end
	HairBack.lay({ Head = limbs.Head, Into = model, Dark = HAIR_DARK, Light = HAIR, Size = grows, Wild = 11 })
	for side = -1, 1, 2 do
		add("Head", "Block", Vector3.new(0.11, 0.42, 0.34), at(0.575 * side, 0.24, 0.06), HAIR_DARK)
		add("Head", "Ball", Vector3.new(0.14, 0.26, 0.2), at(0.62 * side, 0, 0.14), skin)
	end
	add("Head", "Block", Vector3.new(0.64, 0.2, 0.34), at(0, -0.55, -0.35), skin)
	-- An expression is painted on a head of the usual size. This holds it as far out as his head is.
	local front = Build.part("Block", Vector3.one * 0.1, limbs.Head.CFrame * at(0, 0, -0.6 * (grows - 1)), skin, {
		Name = "FaceFront",
		Transparency = 1,
	})
	front.Parent = limbs.Head
	Build.weld(limbs.Head, front)
	for name, part in
		Face.build(
			model,
			{ Brow = BROW, BrowWidth = 1.16, BrowHeight = 1.3, BrowTilt = 3, Lid = skin, LidShare = 0.46 }
		)
	do
		pieces[name] = part
		local weld = part:FindFirstChildOfClass("Weld")
		if weld then
			weld.Part0 = front
		end
	end

	-- The king he took from somebody once.
	local king = Pieces.piece("King", 1.25 * grows, { Color = Color3.fromRGB(34, 31, 38), Trim = gold })
	Build.attach(king, limbs.RightHand, grown(at(0, -0.1, -0.35), grows) * turn(-90, 0, 0))
	king.Name, pieces.King = "King", king
	return pieces
end

-- Half-closed eyes are not an expression, they are how he looks at everybody. Awake, they are open.
local function eyes(body: ClientTypes.Body, awake: boolean)
	local head = body.Model:FindFirstChild("Head") :: BasePart?
	if head then
		local face = head:GetAttribute("Face")
		head:SetAttribute("LidShare", if awake then 0.24 else 0.46)
		head:SetAttribute("Face", nil)
		Face.show(body.Model, if type(face) == "string" then face else "Calm")
	end
end

-- He buttons the blazer and opens his eyes. That is all.
local function change(body: ClientTypes.Body, awake: boolean)
	local size = sizeOf(body.Model)
	for _, side in { -1, 1 } do
		local letter = if side < 0 then "L" else "R"
		local half, lapel = body.Costume["Front" .. letter] :: any, body.Costume["Lapel" .. letter] :: any
		if half and lapel then
			Build.move(half, grown(front(side, awake), size))
			Build.move(
				lapel,
				grown(
					if awake
						then at(0.33 * side, 0.36, -0.65) * turn(0, 0, -19 * side)
						else at(0.47 * side, 0.32, -0.62) * turn(0, 0, -13 * side),
					size
				)
			)
		end
	end
	eyes(body, awake)
end

function Costume.Awaken(body: ClientTypes.Body)
	change(body, true)
end

function Costume.Calm(body: ClientTypes.Body)
	change(body, false)
end

return Costume

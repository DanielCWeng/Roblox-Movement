--!strict
--[[
	Quiet Prodigy's clothes: a long navy suit jacket, buttoned, over a white shirt without a tie. All that is loud about it is on
	the inside: a woven border of steps and squares, marigold and sandstone, that shows on the cuffs, behind the lapels, in the
	hem of the pocket and as a thin line in the skirts. Thick short black hair, a full trimmed beard. Awake, the border is lit from within.
	The three small lamps at his feet are in Lamps. docs/v3/characters/gukesh.md
]]

local Build = require("../../Model/Build")
local ClientTypes = require("../../ClientTypes")
local Face = require("../../Model/Face")
local HairBack = require("../../Model/HairBack")
local Lamps = require("./Lamps")

local SHIRT = Color3.fromRGB(244, 242, 238)
local HAIR = Color3.fromRGB(32, 27, 32)
local HAIR_LIGHT = Color3.fromRGB(58, 48, 54)
local BEARD = Color3.fromRGB(72, 51, 43)
local SANDSTONE = Color3.fromRGB(206, 112, 78)
local SHOE = Color3.fromRGB(92, 52, 40)
local SOLE = Color3.fromRGB(42, 28, 28)
local FABRIC = Enum.Material.Fabric
local CLOTH = Enum.Material.SmoothPlastic
local NEON = Enum.Material.Neon

-- The hair over his forehead, from his right to his left: x, y, z, yaw, roll.
local TUFTS = {
	{ -0.41, 0.55, -0.4, 36, 8 },
	{ -0.14, 0.56, -0.53, 8, -7 },
	{ 0.15, 0.6, -0.53, -8, 5 },
	{ 0.42, 0.57, -0.4, -36, -9 },
	{ 0.02, 0.76, -0.4, 0, -4 },
}

-- 18, his age when he won it and his place in the row of champions: x to the right, y, width, height.
local EIGHTEEN = {
	{ -0.13, 0, 0.06, 0.28 },
	{ 0.03, 0, 0.055, 0.28 },
	{ 0.17, 0, 0.055, 0.28 },
	{ 0.1, 0.115, 0.14, 0.05 },
	{ 0.1, 0, 0.14, 0.05 },
	{ 0.1, -0.115, 0.14, 0.05 },
}

local NAVY = 0.7 -- the cloth is so much darker than the colour of his effects

local at, turn = CFrame.new, Build.turn

local Costume = {}

Costume.Skin = { 198, 146, 108 }
Costume.Piece = "Knight"

function Costume.Dress(model: Model, maid: ClientTypes.Maid, colors: ClientTypes.CostumeColors): { [string]: Instance }
	local limbs = model :: any
	local pieces: { [string]: Instance } = {}
	local navy = colors.Main:Lerp(colors.Ink, NAVY)
	local light, dark = Build.lighter(navy, 0.12), Build.darker(navy, 0.3)
	local gold = colors.Accent
	-- Beside the limbs, not among them: an afterimage copies whatever is a direct part of the body.
	local clothes = Instance.new("Folder")
	clothes.Name = "Clothes"
	clothes.Parent = model

	local function add(
		limb: string,
		shape: Build.Shape,
		size: Vector3,
		where: CFrame,
		color: Color3,
		material: Enum.Material?
	): BasePart
		local to = limbs[limb] :: BasePart
		local part = Build.part(shape, size, to.CFrame * where, color, { Material = material })
		part.Parent = clothes
		Build.weld(to, part)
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

	-- The woven border. Marigold is what lights up when he awakens; the diamonds on it stay as they are.
	local woven = 0
	local function border(limb: string, size: Vector3, where: CFrame)
		woven += 1
		local band = add(limb, "Block", size, where, gold, CLOTH)
		pieces["Woven" .. woven] = band
	end
	local function diamond(limb: string, where: CFrame, size: number, color: Color3)
		add(limb, "Block", Vector3.new(size, size, 0.04), where * turn(0, 0, 45), color, CLOTH)
	end

	paint(navy, "UpperTorso", "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm")
	paint(dark, "LowerTorso", "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg")
	paint(SOLE, "LeftFoot", "RightFoot")

	-- The shirt, closed up to the collar.
	add("UpperTorso", "Block", Vector3.new(0.7, 1.5, 0.06), at(0, 0.04, -0.5), SHIRT)
	disc("UpperTorso", 0.98, 0.2, at(0, 0.84, 0), SHIRT)
	for side = -1, 1, 2 do
		add(
			"UpperTorso",
			"Block",
			Vector3.new(0.22, 0.24, 0.1),
			at(0.15 * side, 0.72, -0.545) * turn(0, 0, 32 * side),
			SHIRT
		)
	end
	for i = 0, 1 do
		add("UpperTorso", "Block", Vector3.one * 0.06, at(0, 0.46 - 0.26 * i, -0.54), Build.darker(SHIRT, 0.35))
	end

	-- The jacket: fronts that meet over the belt, the border turned back on their edges as a lapel.
	for side = -1, 1, 2 do
		add("UpperTorso", "Block", Vector3.new(0.72, 1.66, 0.13), at(0.68 * side, 0, -0.525), navy, FABRIC)
		add("UpperTorso", "Block", Vector3.new(0.4, 0.62, 0.13), at(0.2 * side, -0.52, -0.53), navy, FABRIC)
		-- The lapel is cloth; what is woven looks out from behind it, along the edge.
		local lapel = at(0.4 * side, 0.26, -0.6) * turn(0, 0, 15 * side)
		add("UpperTorso", "Block", Vector3.new(0.3, 1.14, 0.09), lapel, light, FABRIC)
		add(
			"UpperTorso",
			"Block",
			Vector3.new(0.2, 0.2, 0.09),
			lapel * at(0.13 * side, 0.2, 0) * turn(0, 0, 45),
			light,
			FABRIC
		)
		border("UpperTorso", Vector3.new(0.07, 1.08, 0.05), lapel * at(-0.17 * side, -0.02, 0))
		add("LowerTorso", "Block", Vector3.new(1.03, 0.5, 0.13), at(0.53 * side, 0, -0.51), navy, FABRIC)
		add("LowerTorso", "Block", Vector3.new(0.13, 0.5, 1.1), at(1.02 * side, 0, 0), navy, FABRIC)
	end
	add("UpperTorso", "Block", Vector3.new(2.08, 1.66, 0.13), at(0, 0, 0.5), navy, FABRIC)
	add("LowerTorso", "Block", Vector3.new(2.1, 0.5, 0.13), at(0, 0, 0.52), navy, FABRIC)
	add("UpperTorso", "Block", Vector3.new(1.2, 0.2, 0.32), at(0, 0.84, 0.36), light)
	-- His back is what one sees of him most: the border runs over the shoulders and hangs as a square on its corner below.
	border("UpperTorso", Vector3.new(2.1, 0.17, 0.06), at(0, 0.44, 0.56))
	for i = -2, 2 do
		diamond("UpperTorso", at(0.4 * i, 0.44, 0.595), 0.12, if i % 2 == 0 then colors.Ink else SANDSTONE)
	end
	local square = at(0, -0.24, 0.575) * turn(0, 0, 45)
	for side = -1, 1, 2 do
		border("UpperTorso", Vector3.new(0.07, 0.62, 0.05), square * at(0.28 * side, 0, 0))
		border("UpperTorso", Vector3.new(0.62, 0.07, 0.05), square * at(0, 0.28 * side, 0))
	end
	diamond("UpperTorso", at(0, -0.24, 0.57), 0.26, SANDSTONE)
	disc("UpperTorso", 0.12, 0.05, at(0.02, -0.42, -0.61) * turn(90, 0, 0), Build.lighter(navy, 0.4))
	-- In the breast pocket, over a hem of the same border, the card of his chair: 18. Made of blocks, as writing would hang in the air.
	local card = at(-0.84, 0.3, -0.6) * turn(0, 0, -4)
	add("UpperTorso", "Block", Vector3.new(0.48, 0.42, 0.05), card, SHIRT)
	for _, bar in EIGHTEEN do
		add(
			"UpperTorso",
			"Block",
			Vector3.new(bar[3], bar[4], 0.03),
			card * at(-bar[1], bar[2] + 0.02, -0.025),
			colors.Ink
		)
	end
	border("UpperTorso", Vector3.new(0.56, 0.1, 0.08), at(-0.83, 0.06, -0.6))

	for _, name in { "Left", "Right" } do
		local side = if name == "Left" then -1 else 1
		local thigh, arm = `{name}UpperLeg`, `{name}LowerArm`
		add(`{name}UpperArm`, "Block", Vector3.new(1.06, 0.3, 1.08), at(-0.01 * side, 0.43, 0), navy, FABRIC)
		-- The skirts of the jacket go with the thighs, so that he can sit, run and kick in it. The border is a thin line in their hem.
		add(thigh, "Block", Vector3.new(1.08, 0.56, 1.14), at(0.02 * side, 0.32, 0), navy, FABRIC)
		border(thigh, Vector3.new(1.1, 0.07, 1.16), at(0.02 * side, 0.05, 0))
		-- Cuffs: a line of shirt, then the border turned back over the sleeve.
		add(arm, "Block", Vector3.new(1.03, 0.1, 1.03), at(0, -0.5, 0), SHIRT)
		border(arm, Vector3.new(1.1, 0.26, 1.1), at(0, -0.32, 0))
		diamond(arm, at(0, -0.32, -0.55), 0.17, colors.Ink)
		diamond(arm, at(0, -0.32, 0.55), 0.17, colors.Ink)
		diamond(arm, at(0.55 * side, -0.32, 0) * turn(0, 90, 0), 0.17, SANDSTONE)
		-- Shoes, brown and clean.
		add(`{name}Foot`, "Block", Vector3.new(0.92, 0.28, 1.3), at(0, 0.02, -0.14), SHOE)
		add(`{name}Foot`, "Block", Vector3.new(0.95, 0.09, 1.34), at(0, -0.13, -0.14), SOLE)
	end

	-- Head: thick short hair that falls a little over the forehead, close at the sides; a full beard, no longer than the jaw.
	local skin = Build.rgb(Costume.Skin)
	disc("Head", 1.26, 0.24, at(0, 0.52, 0.03), HAIR)
	disc("Head", 1.18, 0.2, at(0, 0.7, 0.03), HAIR)
	add("Head", "Block", Vector3.new(1.1, 0.74, 0.32), at(0, 0.2, 0.45), HAIR)
	add("Head", "Block", Vector3.new(0.86, 0.18, 0.78), at(0.03, 0.82, 0) * turn(5, 0, -4), HAIR)
	for i, tuft in TUFTS do
		local x, y, z, yaw, roll = table.unpack(tuft)
		local color = if i % 2 == 0 then HAIR_LIGHT else HAIR
		add("Head", "Block", Vector3.new(0.34, 0.36, 0.24), at(x, y, z) * turn(-14, yaw, roll), color)
	end
	HairBack.lay({ Head = limbs.Head, Into = clothes, Dark = HAIR, Light = HAIR_LIGHT, Wild = 5 })
	for side = -1, 1, 2 do
		add("Head", "Block", Vector3.new(0.11, 0.62, 0.36), at(0.57 * side, 0.12, 0.08), HAIR)
		add("Head", "Ball", Vector3.new(0.15, 0.28, 0.2), at(0.63 * side, 0, 0.16), skin)
		add("Head", "Block", Vector3.new(0.1, 0.56, 0.46), at(0.55 * side, -0.24, -0.12), BEARD)
		add("Head", "Block", Vector3.new(0.2, 0.2, 0.1), at(0.43 * side, -0.28, -0.41) * turn(0, -42 * side, 0), BEARD)
		add("Head", "Block", Vector3.new(0.09, 0.24, 0.1), at(0.25 * side, -0.27, -0.57), BEARD)
	end
	disc("Head", 1.16, 0.28, at(0, -0.46, -0.05), BEARD)
	disc("Head", 1, 0.08, at(0, -0.61, -0.09), BEARD)
	add("Head", "Block", Vector3.new(0.86, 0.34, 0.12), at(0, -0.36, 0.52), skin)
	add("Head", "Block", Vector3.new(0.44, 0.075, 0.1), at(0, -0.17, -0.585), BEARD)
	for name, part in
		Face.build(model, {
			Brow = HAIR,
			BrowWidth = 1.12,
			BrowHeight = 1.25,
			BrowTilt = -3,
			Iris = Color3.fromRGB(48, 30, 24),
			Lid = Build.darker(skin, 0.1),
			LidShare = 0.16,
			MouthWidth = 0.92,
			Radius = 0.61,
		})
	do
		pieces[name] = part
	end
	Lamps.follow(model, maid, colors)
	return pieces
end

-- The jacket stays shut and his face stays as it is. Only what was woven into it begins to shine.
local function light(body: ClientTypes.Body, awake: boolean)
	for name, part in body.Costume :: { [string]: any } do
		if string.sub(name, 1, 5) == "Woven" then
			part.Material = if awake then NEON else CLOTH
		end
	end
end

function Costume.Awaken(body: ClientTypes.Body)
	light(body, true)
end

function Costume.Calm(body: ClientTypes.Body)
	light(body, false)
end

return Costume

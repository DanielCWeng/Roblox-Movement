--!strict
--[[
	Night Magician's clothes: a dark checked suit of the late fifties, its tie pulled loose, a watch chain with four chess pieces on it, and a
	cape: dark fir outside, a chessboard inside, with a tall collar lined in ember. Wild dark hair, heavy straight brows, deep eyes.
	docs/v3/characters/tal.md
]]

local Build = require("../../Model/Build")
local Cape = require("./Cape")
local ClientTypes = require("../../ClientTypes")
local Face = require("../../Model/Face")
local Row = require("./Row")

local SUIT = Color3.fromRGB(88, 74, 82)
local CHECK = Color3.fromRGB(122, 104, 108)
local WAISTCOAT = Color3.fromRGB(58, 48, 58)
local SHIRT = Color3.fromRGB(246, 242, 232)
local HAIR = Color3.fromRGB(34, 27, 28)
local HAIR_LIGHT = Color3.fromRGB(66, 50, 46)
local BRASS = Color3.fromRGB(217, 164, 65)
local SHOE = Color3.fromRGB(38, 30, 32)
local IRIS = Color3.fromRGB(52, 26, 18)
local FABRIC, NEON = Enum.Material.Fabric, Enum.Material.Neon

-- Long and thin, so that the cape is what is wide about him.
local SLIM = { UpperArm = 0.8, LowerArm = 0.74, Hand = 0.72, UpperLeg = 0.84, LowerLeg = 0.78, Foot = 0.84 }

-- Every way but down: x, y, z, pitch, yaw, roll, and how long. From above his forehead backwards.
local TUFTS = {
	{ -0.4, 0.62, -0.42, -38, 30, 34, 0.52 },
	{ -0.1, 0.72, -0.5, -44, 6, 12, 0.6 },
	{ 0.22, 0.68, -0.5, -40, -14, -26, 0.62 },
	{ 0.48, 0.56, -0.34, -26, -40, -48, 0.5 },
	{ -0.58, 0.5, -0.06, 0, 0, 56, 0.56 },
	{ 0.6, 0.5, -0.02, 0, 0, -52, 0.6 },
	{ -0.3, 0.86, -0.08, -10, 0, 24, 0.58 },
	{ 0.2, 0.9, -0.1, -14, 0, -14, 0.62 },
	{ -0.52, 0.42, 0.34, 34, 0, 50, 0.54 },
	{ 0.54, 0.4, 0.34, 34, 0, -54, 0.54 },
	{ 0, 0.78, 0.36, 38, 0, 6, 0.6 },
	{ -0.24, 0.46, 0.6, 62, 0, 16, 0.5 },
	{ 0.26, 0.42, 0.6, 64, 0, -18, 0.5 },
}
-- One lock that always falls into his forehead.
local LOCK = { { 0.14, 0.42, -0.58, 14, -10, -24, 0.32 }, { 0.2, 0.26, -0.64, 6, -14, 10, 0.2 } }

local at, turn = CFrame.new, Build.turn

local Costume = {}

Costume.Skin = { 232, 194, 164 }
Costume.Piece = "Knight"

function Costume.Dress(model: Model, maid: ClientTypes.Maid, colors: ClientTypes.CostumeColors): { [string]: Instance }
	local limbs = model :: any
	-- His ink is a letter's black. Cloth of it would be a hole in the picture wherever no light falls.
	local h, sat, value = colors.Ink:ToHSV()
	local ember, cloth = colors.Main, Color3.fromHSV(h, sat, math.min(1, value * 1.75))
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

	for _, side in { "Left", "Right" } do
		for name, share in SLIM :: { [string]: number } do
			local limb = limbs[side .. name] :: BasePart
			limb.Size = Vector3.new(limb.Size.X * share, limb.Size.Y, limb.Size.Z * share)
		end
	end
	paint(SUIT, "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm")
	paint(WAISTCOAT, "UpperTorso")
	paint(SUIT, "LowerTorso", "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg")
	paint(SHOE, "LeftFoot", "RightFoot")

	-- Shirt with its top button open; the tie hangs from a knot that has slid down and to one side.
	add("UpperTorso", "Block", Vector3.new(0.86, 0.9, 0.06), at(0, 0.36, -0.5), SHIRT)
	disc("UpperTorso", 0.94, 0.18, at(0, 0.82, 0), SHIRT)
	for side = -1, 1, 2 do
		add(
			"UpperTorso",
			"Block",
			Vector3.new(0.3, 0.24, 0.08),
			at(0.24 * side, 0.7, -0.55) * turn(0, 0, 40 * side),
			SHIRT
		)
	end
	add("UpperTorso", "Block", Vector3.new(0.24, 0.2, 0.14), at(0.06, 0.42, -0.58) * turn(0, 0, -8), ember, FABRIC)
	add("UpperTorso", "Block", Vector3.new(0.27, 0.5, 0.07), at(0.1, 0.12, -0.56) * turn(0, 0, 7), ember, FABRIC)
	add("UpperTorso", "Block", Vector3.new(0.27, 0.09, 0.08), at(0.1, 0.16, -0.565) * turn(0, 0, 32), cloth)

	-- The jacket hangs open: two fronts with wide lapels, a check of thin lines on them.
	for side = -1, 1, 2 do
		add("UpperTorso", "Block", Vector3.new(0.42, 1.62, 0.12), at(0.82 * side, 0, -0.53), SUIT, FABRIC)
		add("UpperTorso", "Block", Vector3.new(0.12, 1.62, 1.06), at(1 * side, 0, 0), SUIT, FABRIC)
		add(
			"UpperTorso",
			"Block",
			Vector3.new(0.28, 0.86, 0.1),
			at(0.6 * side, 0.36, -0.6) * turn(0, 0, 13 * side),
			CHECK,
			FABRIC
		)
		add(
			"LowerTorso",
			"Block",
			Vector3.new(0.46, 0.44, 0.13),
			at(0.82 * side, 0, -0.51) * turn(0, 0, 5 * side),
			SUIT,
			FABRIC
		)
		add("UpperTorso", "Block", Vector3.new(0.035, 1.6, 0.02), at(0.86 * side, 0, -0.595), CHECK)
		for i = 0, 1 do
			add("UpperTorso", "Block", Vector3.new(0.42, 0.035, 0.02), at(0.82 * side, -0.2 - 0.42 * i, -0.594), CHECK)
		end
	end
	add("UpperTorso", "Block", Vector3.new(2.06, 1.62, 0.1), at(0, 0, 0.5), SUIT, FABRIC)
	for _, name in { "Left", "Right" } do
		local arm, foot = `{name}LowerArm`, `{name}Foot`
		add(arm, "Block", Vector3.new(0.8, 0.12, 0.8), at(0, -0.46, 0), SHIRT)
		add(arm, "Block", Vector3.new(0.86, 0.2, 0.86), at(0, -0.3, 0), SUIT, FABRIC)
		add(`{name}LowerLeg`, "Block", Vector3.new(0.88, 0.2, 0.88), at(0, -0.4, 0), Build.darker(SUIT, 0.3), FABRIC)
		add(foot, "Block", Vector3.new(0.8, 0.28, 1.26), at(0, 0.02, -0.14), SHOE)
	end

	-- The cape: a yoke on his shoulders, the collar behind his head, a clasp of two brass pawns' heads and a cord between them.
	local yoke = Build.lighter(cloth, 0.06)
	for side = -1, 1, 2 do
		add(
			"UpperTorso",
			"Block",
			Vector3.new(0.78, 0.16, 1.22),
			at(0.78 * side, 0.8, 0.06) * turn(0, 0, -9 * side),
			yoke,
			FABRIC
		)
		add(
			"UpperTorso",
			"Block",
			Vector3.new(0.34, 0.5, 0.1),
			at(1.02 * side, 0.52, -0.6) * turn(0, 0, -6 * side),
			yoke,
			FABRIC
		)
		-- Collar: the sides stand up beside his jaw and lean out.
		local wing = at(0.72 * side, 1.08, 0.22) * turn(0, 24 * side, -16 * side)
		add("UpperTorso", "Block", Vector3.new(0.09, 0.8, 0.78), wing, cloth, FABRIC)
		add("UpperTorso", "Block", Vector3.new(0.05, 0.74, 0.7), wing * at(-0.065 * side, 0, 0), ember, FABRIC)
		add("UpperTorso", "Wedge", Vector3.new(0.09, 0.34, 0.5), wing * at(0, 0.56, 0.14), cloth, FABRIC)
		add("UpperTorso", "Ball", Vector3.one * 0.2, at(0.52 * side, 0.72, -0.64), BRASS, Enum.Material.Metal)
	end
	add("UpperTorso", "Block", Vector3.new(1.24, 0.92, 0.09), at(0, 1.16, 0.66) * turn(12, 0, 0), cloth, FABRIC)
	add("UpperTorso", "Block", Vector3.new(1.18, 0.84, 0.05), at(0, 1.16, 0.59) * turn(12, 0, 0), ember, FABRIC)
	add("UpperTorso", "Block", Vector3.new(1, 0.06, 0.06), at(0, 0.68, -0.64), BRASS, Enum.Material.Metal)

	local pieces = Cape.make(model, clothes, cloth, colors.Accent, Build.lighter(cloth, 0.1), ember)
	Row.wear(model, clothes, colors, BRASS, maid)

	-- Hair.
	disc("Head", 1.24, 0.3, at(0, 0.48, 0.05), HAIR)
	add("Head", "Block", Vector3.new(1.08, 0.86, 0.36), at(0, 0.14, 0.45), HAIR)
	local function lock(place: { number }, thick: number, color: Color3)
		local x, y, z, pitch, yaw, roll, long = table.unpack(place)
		add("Head", "Block", Vector3.new(thick, long, thick * 0.8), at(x, y, z) * turn(pitch, yaw, roll), color)
	end
	for i, tuft in TUFTS do
		lock(tuft, 0.34, if i % 3 == 0 then HAIR_LIGHT else HAIR)
	end
	lock(LOCK[1], 0.17, HAIR)
	lock(LOCK[2], 0.12, HAIR_LIGHT)
	local skin = Build.rgb(Costume.Skin)
	for side = -1, 1, 2 do
		add("Head", "Block", Vector3.new(0.11, 0.6, 0.36), at(0.58 * side, 0.12, 0.04), HAIR)
		add("Head", "Ball", Vector3.new(0.15, 0.28, 0.2), at(0.63 * side, -0.02, 0.14), skin)
	end
	-- The hawk's nose: long and thin.
	add("Head", "Wedge", Vector3.new(0.13, 0.3, 0.17), at(0, -0.03, -0.66), Build.darker(skin, 0.06))
	for name, part in
		Face.build(model, {
			Brow = HAIR,
			BrowWidth = 1.2,
			BrowHeight = 1.75,
			BrowTilt = 2,
			Iris = IRIS,
			EyeWidth = 1.06,
			Lid = Build.darker(skin, 0.3),
			LidShare = 0.24,
			Mouth = Color3.fromRGB(96, 40, 40),
			MouthWidth = 1,
			Calm = "Thin",
		})
	do
		pieces[name] = part
	end
	Cape.lay(model, Vector3.zero, 0)
	Cape.wear(model, maid)
	return pieces
end

-- Awakened, the hem of the cape and the light squares of its lining burn like the last inch of a candle.
local function burn(body: ClientTypes.Body, isAwake: boolean)
	for s = 1, Cape.Strips do
		for row = Cape.Rows - 1, Cape.Rows do
			local lining = body.Costume[`Lining{s}x{row}`] :: any
			if lining and (s + row) % 2 == 0 then
				lining.Material = if isAwake then NEON else Enum.Material.SmoothPlastic
				if isAwake then
					lining:SetAttribute("Calm", lining:GetAttribute("Calm") or lining.Color)
					lining.Color = Color3.fromRGB(255, 150, 58)
				else
					lining.Color = lining:GetAttribute("Calm") :: Color3? or lining.Color
				end
			end
		end
		local seam = body.Costume["Hem" .. s] :: any
		if seam then
			seam.Material = if isAwake then NEON else Enum.Material.SmoothPlastic
		end
		local hem = body.Costume[`Cape{s}x{Cape.Rows}`] :: any
		if hem then
			if not hem:GetAttribute("Calm") then
				hem:SetAttribute("Calm", hem.Color)
			end
			hem.Material = if isAwake then NEON else FABRIC
			hem.Color = if isAwake then Color3.fromRGB(226, 84, 24) else hem:GetAttribute("Calm") :: Color3
		end
	end
end

function Costume.Awaken(body: ClientTypes.Body)
	burn(body, true)
end

function Costume.Calm(body: ClientTypes.Body)
	burn(body, false)
end

return Costume

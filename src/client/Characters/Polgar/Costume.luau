--!strict
--[[
	Crown Taker's clothes: a short brown leather jacket over a white shirt, dark trousers, boots, two reels of red thread at
	the belt, two slim blades cut like bishops, auburn hair down her back and a red scarf. docs/v3/characters/polgar.md
	As meshes from Blender once those are uploaded (Config.Meshes), until then built from parts (Clothes).
]]

local Build = require("../../Model/Build")
local ClientTypes = require("../../ClientTypes")
local Cloth = require("./Cloth")
local Clothes = require("./Clothes")
local Face = require("../../Model/Face")
local MeshOutfit = require("../../Model/MeshOutfit")
local Meshes = require("./Meshes")
local Sights = require("./Sights")

local LEATHER = Color3.fromRGB(110, 74, 48)
local SHIRT = Color3.fromRGB(246, 242, 232)
local TROUSERS = Color3.fromRGB(58, 52, 62)
local BOOTS = Color3.fromRGB(74, 45, 33)
local HAIR = Color3.fromRGB(142, 56, 32)
local STEEL = Color3.fromRGB(214, 218, 226)
local IRIS = Color3.fromRGB(96, 58, 28)
-- Slender and long in the leg; the body behind the clothes stays the one everybody has.
local SLIM = { UpperArm = 0.8, LowerArm = 0.72, Hand = 0.68, UpperLeg = 0.8, LowerLeg = 0.74, Foot = 0.72 }
local LONGER = 1.5 -- the scarf, awakened
local MOUTH = Color3.fromRGB(150, 74, 70)
local EYE_Y, OPEN = 0.06, 0.1 -- on the head; the height from which on an eye is open, as in Model/Face

local at, turn = CFrame.new, Build.turn

local Costume = {}

Costume.Skin = { 240, 202, 174 }
Costume.Piece = "Queen"

function Costume.Dress(model: Model, maid: ClientTypes.Maid, colors: ClientTypes.CostumeColors): { [string]: Instance }
	local limbs = model :: any
	local dark = Build.darker(LEATHER, 0.35)
	local paint = {
		Leather = LEATHER,
		Dark = dark,
		Shirt = SHIRT,
		Boots = BOOTS,
		BootCuff = Build.lighter(BOOTS, 0.14),
		Sole = Build.darker(BOOTS, 0.45),
		Hair = HAIR,
		HairLight = Build.lighter(HAIR, 0.1),
		Scarf = colors.Main,
		ScarfDark = Build.darker(colors.Main, 0.14),
		Brass = colors.Accent,
		Steel = STEEL,
		Ink = colors.Ink,
	}

	for _, side in { "Left", "Right" } do
		for name, share in SLIM :: { [string]: number } do
			local limb = limbs[side .. name] :: BasePart
			limb.Size = Vector3.new(limb.Size.X * share, limb.Size.Y, limb.Size.Z * share)
		end
		limbs[side .. "UpperArm"].Color, limbs[side .. "LowerArm"].Color = LEATHER, LEATHER
		limbs[side .. "UpperLeg"].Color, limbs[side .. "LowerLeg"].Color = TROUSERS, BOOTS
		limbs[side .. "Foot"].Color, limbs[side .. "Hand"].Color = BOOTS, dark
	end
	local waist = limbs.LowerTorso :: BasePart
	waist.Size = Vector3.new(waist.Size.X * 0.86, waist.Size.Y, waist.Size.Z * 0.92)
	limbs.UpperTorso.Color, limbs.LowerTorso.Color = SHIRT, TROUSERS

	local meshes = MeshOutfit.of("Polgar", Meshes)
	local worn: { [string]: BasePart }
	if meshes then
		worn = MeshOutfit.wear(model, meshes, Meshes, paint)
	else
		worn = Clothes.wear(model, paint)
	end
	local pieces: { [string]: Instance } = {}
	for name, piece in worn do
		pieces[name] = piece
	end
	for name, part in
		Face.build(model, {
			Brow = Build.darker(HAIR, 0.25),
			BrowWidth = 0.92,
			BrowHeight = 0.72,
			Iris = IRIS,
			EyeWidth = 1.08,
			Mouth = MOUTH,
			MouthWidth = 0.78,
		})
	do
		pieces[name] = part
	end
	-- A line over each open eye, a little longer than the eye itself, and the corners of a smile while her face is calm.
	local head = limbs.Head :: BasePart
	local function mark(size: Vector3, where: CFrame, color: Color3): BasePart
		local part = Build.part("Block", size, head.CFrame * where, color)
		part.Parent = model
		Build.weld(head, part)
		return part
	end
	local lines, corners = {}, {}
	for side = -1, 1, 2 do
		lines[side] = mark(Vector3.new(0.27, 0.05, 0.06), CFrame.identity, colors.Ink)
		corners[side] = mark(
			Vector3.new(0.07, 0.035, 0.05),
			CFrame.Angles(0, -0.19 * side, 0) * at(0, -0.258, -0.63) * turn(0, 0, 30 * side),
			MOUTH
		)
	end
	local function draw()
		for side = -1, 1, 2 do
			local eye = pieces[if side < 0 then "FaceEyeL" else "FaceEyeR"] :: BasePart
			local high = eye.Size.Y
			local line = lines[side]
			Build.move(
				line,
				CFrame.Angles(0, -0.42 * side, 0) * at(0, EYE_Y + high / 2 - 0.01, -0.61) * turn(0, 0, 7 * side)
			)
			line.Transparency = if high > OPEN then 0 else 1
			corners[side].Transparency = if head:GetAttribute("Face") == "Calm" then 0 else 1
		end
	end
	draw()
	maid:Connect(head:GetAttributeChangedSignal("Face"), draw)

	for _, strip in Cloth.Strips do
		local i = 1
		while worn[strip.Name .. i] do
			local plate = worn[strip.Name .. i]
			plate:SetAttribute("Long", plate.Size.Y)
			plate.CastShadow = strip.Limb ~= "Head"
			i += 1
		end
	end
	Cloth.lay(model, Vector3.zero, 0)
	Cloth.wear(model, maid)
	Sights.wear(model, colors, maid)
	return pieces
end

-- Awakened, the scarf is half as long again, and the thread on her reels shines.
local function change(body: ClientTypes.Body, awake: boolean)
	for name, piece in body.Costume do
		if not piece:IsA("BasePart") then
			continue
		end
		local long = piece:GetAttribute("Long") :: number?
		if long and string.sub(name, 1, 5) == "Scarf" then
			piece.Size = Vector3.new(piece.Size.X, if awake then long * LONGER else long, piece.Size.Z)
		elseif string.sub(name, 1, 4) == "Reel" then
			piece.Material = if awake then Enum.Material.Neon else Enum.Material.SmoothPlastic
		end
	end
	Cloth.lay(body.Model, Vector3.zero, 0)
end

-- Away with something she wears, or back with it.
function Costume.show(thing: Instance?, on: boolean)
	if thing and thing:IsA("BasePart") then
		thing.LocalTransparencyModifier = if on then 0 else 1
	end
end

-- Both hands free: emotes, and scenes with something else in them.
function Costume.blades(body: ClientTypes.Body, on: boolean)
	for name, piece in body.Costume do
		if string.sub(name, 1, 5) == "Blade" then
			Costume.show(piece, on)
		end
	end
end

function Costume.Awaken(body: ClientTypes.Body)
	change(body, true)
end

function Costume.Calm(body: ClientTypes.Body)
	change(body, false)
end

return Costume

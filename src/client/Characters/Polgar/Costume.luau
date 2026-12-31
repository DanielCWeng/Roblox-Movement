--!strict
--[[
	Crown Taker's clothes: a short brown leather jacket over a white shirt, dark trousers, boots, two reels of red thread at
	the belt, two slim blades cut like bishops, auburn hair down her back and a red scarf. docs/v3/characters/polgar.md
]]

local Build = require("../../Model/Build")
local ClientTypes = require("../../ClientTypes")
local Cloth = require("./Cloth")
local Face = require("../../Model/Face")
local HairBack = require("../../Model/HairBack")
local Sights = require("./Sights")

local LEATHER = Color3.fromRGB(110, 74, 48)
local SHIRT = Color3.fromRGB(246, 242, 232)
local TROUSERS = Color3.fromRGB(58, 52, 62)
local BOOTS = Color3.fromRGB(74, 45, 33)
local HAIR = Color3.fromRGB(142, 56, 32)
local STEEL = Color3.fromRGB(214, 218, 226)
local IRIS = Color3.fromRGB(96, 58, 28)
local METAL, HIDE, FABRIC = Enum.Material.Metal, Enum.Material.Leather, Enum.Material.Fabric
-- Slender and long in the leg; the body behind the clothes stays the one everybody has.
local SLIM = { UpperArm = 0.8, LowerArm = 0.72, Hand = 0.68, UpperLeg = 0.8, LowerLeg = 0.74, Foot = 0.72 }
local PLATES = { ScarfLeft = 6, ScarfRight = 5, Hair = 4 }
local LONGER = 1.5 -- the scarf, awakened
local MOUTH = Color3.fromRGB(150, 74, 70)
local EYE_Y, OPEN = 0.06, 0.1 -- on the head; the height from which on an eye is open, as in Model/Face

local at, turn = CFrame.new, Build.turn

local Costume = {}

Costume.Skin = { 240, 202, 174 }
Costume.Piece = "Queen"

function Costume.Dress(model: Model, maid: ClientTypes.Maid, colors: ClientTypes.CostumeColors): { [string]: Instance }
	local limbs = model :: any
	local pieces: { [string]: Instance } = {}
	local scarf, brass = colors.Main, colors.Accent
	local dark = Build.darker(LEATHER, 0.35)

	local function add(
		limb: string,
		size: Vector3,
		where: CFrame,
		color: Color3,
		material: Enum.Material?,
		name: string?,
		shape: Build.Shape?
	): BasePart
		local to = limbs[limb] :: BasePart
		local part = Build.part(shape or "Block", size, to.CFrame * where, color, {
			Name = name,
			Material = material,
			Reflectance = if material == METAL then 0.1 else 0,
		})
		part.Parent = model
		Build.weld(to, part)
		if name then
			pieces[name] = part
		end
		return part
	end
	local function disc(limb: string, width: number, height: number, where: CFrame, color: Color3, name: string?)
		return add(limb, Vector3.new(height, width, width), where * turn(0, 0, 90), color, nil, name, "Cylinder")
	end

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

	-- The jacket ends above the belt, so that the shirt shows under it as well as between its two sides.
	for side = -1, 1, 2 do
		add(
			"UpperTorso",
			Vector3.new(0.58, 1.26, 0.12),
			at(0.72 * side, 0.16, -0.52) * turn(0, 0, -3 * side),
			LEATHER,
			HIDE
		)
		add("UpperTorso", Vector3.new(0.12, 1.26, 1.08), at(0.98 * side, 0.16, 0) * turn(0, 0, 2 * side), LEATHER, HIDE)
		add("UpperTorso", Vector3.new(0.3, 0.8, 0.1), at(0.44 * side, 0.3, -0.6) * turn(0, 0, 17 * side), dark, HIDE)
	end
	add("UpperTorso", Vector3.new(2.04, 1.26, 0.12), at(0, 0.16, 0.52), LEATHER, HIDE)
	add("UpperTorso", Vector3.new(1.98, 0.13, 1.14), at(0, -0.46, 0.02), dark, HIDE, "Hem")
	add("UpperTorso", Vector3.new(0.46, 0.3, 0.05), at(0, -0.44, -0.6), SHIRT, FABRIC)
	add("LowerTorso", Vector3.new(1.76, 0.24, 1.0), at(0, 0.14, 0), SHIRT, FABRIC)

	-- Belt, and a reel on each side: a rook of ivory lying on its side, wound with red thread.
	add("LowerTorso", Vector3.new(1.84, 0.15, 1.04), at(0, -0.04, 0), dark, HIDE)
	add("LowerTorso", Vector3.new(0.26, 0.2, 0.06), at(0, -0.04, -0.54), brass, METAL)
	for side = -1, 1, 2 do
		local where = at(1.08 * side, -0.16, 0.08)
		local function ring(out: number, width: number, height: number, color: Color3, name: string?)
			local size = Vector3.new(height, width, width)
			add("LowerTorso", size, where * at(out * side, 0, 0), color, nil, name, "Cylinder")
		end
		ring(-0.12, 0.54, 0.07, SHIRT)
		ring(0, 0.42, 0.18, scarf, if side < 0 then "ReelLeft" else "ReelRight")
		ring(0.12, 0.54, 0.07, SHIRT)
		ring(0.17, 0.18, 0.07, brass)
	end

	for _, sideName in { "Left", "Right" } do
		-- A turned-up sleeve with the shirt under it, gloves, and boots up to the knee with one cuff.
		add(`{sideName}LowerArm`, Vector3.new(0.82, 0.2, 0.82), at(0, -0.24, 0), dark, HIDE)
		add(`{sideName}LowerArm`, Vector3.new(0.74, 0.12, 0.74), at(0, -0.4, 0), SHIRT, FABRIC)
		add(`{sideName}LowerLeg`, Vector3.new(0.86, 0.22, 0.86), at(0, 0.34, 0), Build.lighter(BOOTS, 0.14), HIDE)
		add(`{sideName}Foot`, Vector3.new(0.76, 0.28, 1.2), at(0, 0.02, -0.12), BOOTS, HIDE)
		add(`{sideName}Foot`, Vector3.new(0.8, 0.08, 1.26), at(0, -0.13, -0.12), Build.darker(BOOTS, 0.45))

		-- The blade: long and thin out of the front of the fist, with the collar and the slit of a bishop.
		local hand = `{sideName}Hand`
		add(hand, Vector3.new(0.13, 0.13, 0.62), at(0, -0.06, 0.16), dark, HIDE, `Blade{sideName}Grip`)
		add(hand, Vector3.new(0.3, 0.3, 0.09), at(0, -0.06, -0.2), brass, METAL, `Blade{sideName}Guard`)
		add(hand, Vector3.new(0.055, 0.22, 2.3), at(0, -0.06, -1.36), STEEL, METAL, "Blade" .. sideName)
		add(
			hand,
			Vector3.new(0.05, 0.156, 0.156),
			at(0, -0.06, -2.5) * turn(45, 0, 0),
			STEEL,
			METAL,
			`Blade{sideName}Tip`
		)
		add(
			hand,
			Vector3.new(0.065, 0.05, 0.3),
			at(0, 0, -2.05) * turn(38, 0, 0),
			colors.Ink,
			nil,
			`Blade{sideName}Slit`
		)
	end

	-- Hair: parted on one side, round the face and down her back, where Cloth goes on with it.
	local light = Build.lighter(HAIR, 0.1)
	add("Head", Vector3.new(1.36, 0.98, 1.36), at(0, 0.26, 0.1), HAIR, nil, nil, "Ball")
	add("Head", Vector3.new(1.14, 0.22, 1.04), at(0, 0.56, 0), HAIR)
	add("Head", Vector3.new(1.2, 0.98, 0.54), at(0, -0.02, 0.46), HAIR)
	add("Head", Vector3.new(0.78, 0.24, 0.26), at(0.24, 0.47, -0.5) * turn(12, 0, -24), HAIR)
	add("Head", Vector3.new(0.46, 0.22, 0.24), at(-0.36, 0.45, -0.48) * turn(12, 0, 38), light)
	for side = -1, 1, 2 do
		add("Head", Vector3.new(0.2, 1.1, 0.62), at(0.58 * side, -0.06, 0.12) * turn(0, 0, 2 * side), HAIR)
		-- The lock in front of the ear: two pieces, the lower one thinner and turned in.
		add("Head", Vector3.new(0.17, 0.66, 0.2), at(0.57 * side, 0.02, -0.34) * turn(6, 0, 5 * side), light)
		add("Head", Vector3.new(0.12, 0.5, 0.15), at(0.58 * side, -0.5, -0.36) * turn(-4, 0, -9 * side), light)
	end
	HairBack.lay({ Head = limbs.Head, Into = model, Dark = HAIR, Light = light, Size = 1.12, Wild = 4 })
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
	local lines, corners = {}, {}
	for side = -1, 1, 2 do
		lines[side] = add("Head", Vector3.new(0.27, 0.05, 0.06), CFrame.identity, colors.Ink)
		corners[side] = add(
			"Head",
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

	-- The scarf: twice round, one fold hanging over the shirt, a knot behind, two ends. Low enough to leave the mouth free.
	disc("UpperTorso", 1.66, 0.3, at(0, 0.54, -0.04) * turn(5, 0, -5), scarf, "ScarfRing")
	disc("UpperTorso", 1.36, 0.18, at(0, 0.68, -0.02) * turn(-3, 0, 6), Build.darker(scarf, 0.14))
	add(
		"UpperTorso",
		Vector3.new(0.62, 0.52, 0.16),
		at(-0.16, 0.32, -0.68) * turn(6, 0, 45),
		scarf,
		FABRIC,
		"ScarfFold"
	)
	add(
		"UpperTorso",
		Vector3.new(0.4, 0.34, 0.24),
		at(-0.06, 0.64, 0.76) * turn(0, 0, 14),
		Build.darker(scarf, 0.14),
		FABRIC
	)
	for _, strip in Cloth.Strips do
		local isHair = strip.Name == "Hair"
		local limb = limbs[strip.Limb] :: BasePart
		for i = 1, PLATES[strip.Name] do
			local wide = if isHair then 1.34 - i * 0.17 else 0.5 + i * 0.03
			local long = if isHair then 0.5 else 0.52
			local color = if isHair
				then (if i == 2 then Build.lighter(HAIR, 0.06) else HAIR)
				elseif i == PLATES[strip.Name] then Build.darker(scarf, 0.18)
				else scarf
			local plate = add(
				strip.Limb,
				Vector3.new(wide, long, if isHair then 0.36 - i * 0.06 else 0.08),
				at(strip.At - Vector3.new(0, long * (i - 0.5), 0)),
				color,
				if isHair then nil else FABRIC,
				strip.Name .. i
			)
			plate:SetAttribute("Long", long)
			if limb.Name == "Head" then
				plate.CastShadow = false
			end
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

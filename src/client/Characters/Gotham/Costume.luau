--!strict
--[[
	Rookie Coach's clothes: round dark glasses, a tuft of curls over shaved sides, a full short beard; a varsity jacket over a
	lavender hoodie, headset round the neck, whistle, a rolled lesson sheet. The outfit "Evil" is his other half: everything
	black with red under it, the hair combed flat, dark lenses, a thin smile. docs/v3/characters/gotham.md
]]

local Build = require("../../Model/Build")
local ClientTypes = require("../../ClientTypes")
local Face = require("../../Model/Face")
local Glasses = require("../../Model/Glasses")
local Pieces = require("../../Model/Pieces")

local IVORY = Color3.fromRGB(242, 232, 213)
local TROUSERS = Color3.fromRGB(44, 42, 58)
local HAIR = Color3.fromRGB(38, 29, 29)
local HAIR_LIGHT = Color3.fromRGB(62, 47, 44)
local SHAVED = Color3.fromRGB(98, 76, 66) -- the sides: more skin than hair
local BEARD = Color3.fromRGB(50, 37, 34)
local FRAMES = Color3.fromRGB(30, 26, 34)
local LENS = Color3.fromRGB(240, 214, 190)
local HEADSET = Color3.fromRGB(34, 30, 44)
local METAL = Enum.Material.Metal
local FABRIC = Enum.Material.Fabric

-- The tuft: middle of each curl, seen from the head, and its width. Highest at the front, over the crown behind, nothing at the sides.
local CURLS: { { number } } = {
	{ -0.34, 0.74, -0.36, 0.38 },
	{ -0.06, 0.8, -0.44, 0.42 },
	{ 0.24, 0.79, -0.4, 0.4 },
	{ 0.42, 0.7, -0.22, 0.34 },
	{ -0.42, 0.7, -0.04, 0.4 },
	{ -0.02, 0.88, -0.1, 0.56 },
	{ 0.38, 0.73, 0.1, 0.44 },
	{ -0.06, 0.74, 0.26, 0.58 },
	{ -0.36, 0.56, 0.42, 0.4 },
	{ 0.02, 0.52, 0.52, 0.44 },
	{ 0.36, 0.58, 0.42, 0.38 },
	{ -0.17, 0.3, 0.54, 0.32 },
	{ 0.19, 0.28, 0.54, 0.34 },
}

-- The other coach's hair, combed back with too much of whatever that is: middle and size of each strand.
local SLICK: { { number } } = {
	{ -0.36, 0.63, -0.02, 0.34, 0.26, 1.06 },
	{ -0.12, 0.7, -0.02, 0.32, 0.28, 1.14 },
	{ 0.12, 0.7, -0.02, 0.32, 0.28, 1.14 },
	{ 0.36, 0.63, -0.02, 0.34, 0.26, 1.06 },
	{ 0, 0.44, 0.52, 0.9, 0.44, 0.34 },
}
local GLOSS = Color3.fromRGB(74, 70, 80)
local NIGHT = Color3.fromRGB(26, 24, 29) -- his sleeves and shoes
local DARK_LENS = Color3.fromRGB(120, 40, 44)

local at, turn = CFrame.new, Build.turn

local Costume = {}

Costume.Skin = { 224, 176, 138 }
Costume.Piece = "Rook"

function Costume.Dress(model: Model, _maid: ClientTypes.Maid, colors: ClientTypes.CostumeColors): { [string]: Instance }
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

	local isEvil = colors.Outfit == "Evil"
	local jacket, knit = colors.Ink, colors.Main
	local sleeves = if isEvil then NIGHT else IVORY
	paint(jacket, "UpperTorso")
	paint(TROUSERS, "LowerTorso", "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg")
	paint(sleeves, "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm", "LeftFoot", "RightFoot")

	-- The hoodie, and the jacket open over it. The two fronts are named because they fly when he awakens.
	local hoodie = if isEvil then colors.Accent else Build.lighter(colors.Accent, 0.34)
	local strings = Build.lighter(colors.Accent, 0.8)
	add("UpperTorso", "Block", Vector3.new(0.62, 1.5, 0.06), at(0, 0.02, -0.5), hoodie, nil, FABRIC)
	for side = -1, 1, 2 do
		local front = if side < 0 then "FrontL" else "FrontR"
		add("UpperTorso", "Block", Vector3.new(0.74, 1.62, 0.14), at(0.69 * side, 0, -0.52), jacket, front, FABRIC)
		add("UpperTorso", "Block", Vector3.new(0.07, 1.62, 0.16), at(0.34 * side, 0, -0.525), knit)
	end
	add("UpperTorso", "Block", Vector3.new(2.1, 1.62, 0.12), at(0, 0, 0.5), jacket, "Back", FABRIC)
	add("LowerTorso", "Block", Vector3.new(2.14, 0.26, 1.16), at(0, 0.16, 0), knit)
	add("UpperTorso", "Block", Vector3.new(1.3, 0.24, 0.3), at(0, 0.84, 0.38), knit) -- collar
	-- The rook on his chest and the big one on his back.
	for where, size in { [at(-0.68, 0.24, -0.61)] = 0.34, [at(0, -0.02, 0.575)] = 1 } :: { [CFrame]: number } do
		add("UpperTorso", "Block", Vector3.new(0.74, 0.16, 0.05) * size, where * at(0, -0.4 * size, 0), knit)
		add("UpperTorso", "Block", Vector3.new(0.42, 0.5, 0.05) * size, where * at(0, -0.1 * size, 0), knit)
		add("UpperTorso", "Block", Vector3.new(0.7, 0.18, 0.05) * size, where * at(0, 0.23 * size, 0), knit)
		for i = -1, 1 do
			add(
				"UpperTorso",
				"Block",
				Vector3.new(0.16, 0.16, 0.05) * size,
				where * at(0.27 * i * size, 0.39 * size, 0),
				knit
			)
		end
	end

	-- Square shoulders, cuffs, stripes, trainers.
	for _, sideName in { "Left", "Right" } do
		local side = if sideName == "Left" then -1 else 1
		add(`{sideName}UpperArm`, "Block", Vector3.new(1.14, 0.42, 1.16), at(0.03 * side, 0.42, 0), jacket)
		add(`{sideName}UpperArm`, "Block", Vector3.new(1.05, 0.1, 1.06), at(0, 0.02, 0), knit)
		add(`{sideName}LowerArm`, "Block", Vector3.new(1.08, 0.24, 1.08), at(0, -0.34, 0), knit)
		add(`{sideName}Foot`, "Block", Vector3.new(0.94, 0.3, 1.34), at(0, 0.01, -0.14), sleeves)
		add(`{sideName}Foot`, "Block", Vector3.new(0.97, 0.1, 1.4), at(0, -0.12, -0.14), knit)
	end

	-- Head: a high forehead, shaved sides, all the hair on top; the beard goes all the way round.
	local skin = Build.rgb(Costume.Skin)
	disc("Head", 1.24, 0.2, at(0, 0.54, 0.03), SHAVED)
	disc("Head", 1.12, 0.14, at(0, 0.66, 0.02), HAIR)
	add("Head", "Block", Vector3.new(1.06, 0.66, 0.3), at(0, 0.14, 0.46), SHAVED)
	if isEvil then
		for i, strand in SLICK do
			local size = Vector3.new(strand[4], strand[5], strand[6])
			add("Head", "Ball", size, at(strand[1], strand[2], strand[3]) * turn(7, 0, 0), HAIR)
			if i <= 4 then -- a line of light on each
				local shine = at(strand[1], strand[2] + 0.115, strand[3] - 0.08) * turn(7, 0, 0)
				add("Head", "Ball", Vector3.new(0.06, 0.06, 0.66), shine, GLOSS)
			end
		end
	else
		for i, curl in CURLS do
			local color = if i % 3 == 2 then HAIR_LIGHT else HAIR
			add("Head", "Ball", Vector3.one * curl[4], at(curl[1], curl[2], curl[3]), color)
		end
	end
	for side = -1, 1, 2 do
		add("Head", "Block", Vector3.new(0.1, 0.5, 0.44), at(0.575 * side, 0.26, 0.14), SHAVED) -- sideburns
		add("Head", "Ball", Vector3.new(0.14, 0.26, 0.2), at(0.63 * side, 0, 0.18), skin) -- ears
	end
	disc("Head", 1.25, 0.32, at(0, -0.42, 0), BEARD)
	disc("Head", 1.14, 0.1, at(0, -0.61, 0), BEARD)
	add("Head", "Block", Vector3.new(0.5, 0.16, 0.16), at(0, -0.62, -0.5), BEARD) -- fuller at the chin
	add("Head", "Block", Vector3.new(0.5, 0.09, 0.12), at(0, -0.17, -0.595), BEARD) -- moustache
	add("Head", "Ball", Vector3.new(0.4, 0.15, 0.1), at(0, -0.29, -0.6), skin) -- the beard leaves the lips free
	for name, part in
		Face.build(model, {
			Brow = HAIR,
			BrowWidth = 1.05,
			BrowHeight = 1.35,
			BrowUp = Glasses.BrowUp,
			EyeOut = Glasses.EyeOut,
			MouthWidth = 0.96,
			BrowTilt = if isEvil then 6 else nil,
			Calm = if isEvil then "Thin" else nil,
			Radius = 0.64,
		})
	do
		pieces[name] = part
	end
	local glasses = Glasses.make({ Frame = FRAMES, Lens = if isEvil then DARK_LENS else LENS })
	Build.attach(glasses, limbs.Head, CFrame.identity)
	pieces.Glasses = glasses

	-- The headset: round his neck, and a second one on his ears that shows when he awakens.
	local worn = Pieces.prop("Headphones", 1.62, { Color = HEADSET, Trim = colors.Main, Detail = 0.4 })
	Build.attach(worn, limbs.UpperTorso, at(0, 0.86, 0.02) * turn(-100, 0, 0))
	worn.Name, pieces.HeadsetNeck = "HeadsetNeck", worn
	local on = Pieces.prop("Headphones", 1.56, { Color = HEADSET, Trim = colors.Main, Detail = 0.4 })
	Build.attach(on, limbs.Head, at(0, 0.08, 0.06))
	on.Name, pieces.HeadsetHead = "HeadsetHead", on
	for _, part in on:GetDescendants() do
		if part:IsA("BasePart") then
			part.Transparency = 1
		end
	end

	-- Whistle on the string of the hoodie.
	for side = -1, 1, 2 do
		add(
			"UpperTorso",
			"Block",
			Vector3.new(0.05, 0.72, 0.05),
			at(0.17 * side, 0.36, -0.6) * turn(0, 0, 24 * side),
			strings
		)
	end
	local whistle = Pieces.prop("Whistle", 0.34, { Color = colors.Main, Trim = IVORY })
	Build.attach(whistle, limbs.UpperTorso, at(0, -0.06, -0.66) * turn(0, 70, 0))
	whistle.Name, pieces.Whistle = "Whistle", whistle

	-- The lesson, rolled up. In his back pocket, or in his right fist while a move wants it there.
	local pocket = add(
		"LowerTorso",
		"Cylinder",
		Vector3.new(1.15, 0.3, 0.3),
		at(0.58, 0.42, 0.68) * turn(0, 0, 66),
		IVORY,
		"Sheet"
	)
	local band = add(
		"LowerTorso",
		"Cylinder",
		Vector3.new(0.12, 0.33, 0.33),
		at(0.58, 0.42, 0.68) * turn(0, 0, 66),
		colors.Main,
		"SheetBand"
	)
	pocket.Material, band.Material = Enum.Material.SmoothPlastic, METAL
	return pieces
end

local function show(model: Instance?, on: boolean)
	if not model then
		return
	end
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") and part.Name ~= "Root" then
			part.Transparency = if on then 0 else 1
		end
	end
end

-- Headset on. The jacket's fronts fold back like in wind.
local function change(body: ClientTypes.Body, awake: boolean)
	show(body.Costume.HeadsetNeck, not awake)
	show(body.Costume.HeadsetHead, awake)
	for _, side in { -1, 1 } do
		local front = body.Costume[if side < 0 then "FrontL" else "FrontR"] :: any
		if front then
			local closed = at(0.69 * side, 0, -0.52)
			local open = at(1.06 * side, 0, -0.55) * turn(0, -52 * side, 0) * at(0.34 * side, 0, 0)
			Build.move(front, if awake then open else closed)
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

--!strict
-- Rookie Coach's clothes: varsity jacket, headset round the neck, whistle, a rolled lesson sheet. docs/v3/characters/gotham.md

local Build = require("../../Model/Build")
local ClientTypes = require("../../ClientTypes")
local Face = require("../../Model/Face")
local Pieces = require("../../Model/Pieces")

local IVORY = Color3.fromRGB(242, 232, 213)
local TROUSERS = Color3.fromRGB(44, 42, 58)
local HAIR = Color3.fromRGB(46, 32, 28)
local BEARD = Color3.fromRGB(62, 43, 36)
local HEADSET = Color3.fromRGB(34, 30, 44)
local METAL = Enum.Material.Metal
local FABRIC = Enum.Material.Fabric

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

	local jacket, knit = colors.Ink, colors.Main
	paint(jacket, "UpperTorso")
	paint(TROUSERS, "LowerTorso", "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg")
	paint(IVORY, "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm", "LeftFoot", "RightFoot")

	-- Jacket: open in front, so that the shirt shows. The two fronts are named because they fly when he awakens.
	add("UpperTorso", "Block", Vector3.new(0.62, 1.5, 0.06), at(0, 0.02, -0.5), IVORY)
	add("UpperTorso", "Block", Vector3.new(0.14, 0.62, 0.05), at(0, 0.32, -0.54), colors.Accent) -- lanyard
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
		add(`{sideName}LowerLeg`, "Block", Vector3.new(1.06, 0.16, 1.06), at(0, -0.5, 0), Build.lighter(TROUSERS, 0.12))
		add(`{sideName}Foot`, "Block", Vector3.new(0.94, 0.3, 1.34), at(0, 0.01, -0.14), IVORY)
		add(`{sideName}Foot`, "Block", Vector3.new(0.97, 0.1, 1.4), at(0, -0.12, -0.14), knit)
	end

	-- Head: short hair with a wave at the front, strong brows, a beard like one brush stroke.
	disc("Head", 1.27, 0.34, at(0, 0.5, 0.02), HAIR)
	disc("Head", 1.14, 0.12, at(0, 0.7, 0.03), HAIR)
	add("Head", "Block", Vector3.new(1.1, 0.7, 0.34), at(0, 0.14, 0.46), HAIR)
	-- The wave, combed over to one side.
	add("Head", "Block", Vector3.new(0.94, 0.24, 0.5), at(0, 0.6, -0.38) * turn(14, 0, 6), HAIR)
	add("Head", "Block", Vector3.new(0.6, 0.2, 0.5), at(0.16, 0.78, -0.26) * turn(16, 0, 11), HAIR)
	for side = -1, 1, 2 do
		add("Head", "Block", Vector3.new(0.12, 0.5, 0.3), at(0.57 * side, 0.12, 0.04), BEARD) -- sideburns
		add("Head", "Ball", Vector3.new(0.14, 0.26, 0.2), at(0.62 * side, 0, 0.14), Build.rgb(Costume.Skin)) -- ears
	end
	disc("Head", 1.25, 0.34, at(0, -0.4, 0), BEARD)
	disc("Head", 1.16, 0.08, at(0, -0.61, 0), BEARD)
	add("Head", "Ball", Vector3.new(0.5, 0.2, 0.1), at(0, -0.28, -0.6), Build.rgb(Costume.Skin)) -- the beard leaves the lips free
	for name, part in Face.build(model, { Brow = HAIR, BrowWidth = 1.12, BrowHeight = 1.5, Radius = 0.64 }) do
		pieces[name] = part
	end

	-- The headset: round his neck, and a second one on his ears that shows when he awakens.
	local worn = Pieces.prop("Headphones", 1.62, { Color = HEADSET, Trim = colors.Main })
	Build.attach(worn, limbs.UpperTorso, at(0, 0.86, 0.02) * turn(-100, 0, 0))
	worn.Name, pieces.HeadsetNeck = "HeadsetNeck", worn
	local on = Pieces.prop("Headphones", 1.56, { Color = HEADSET, Trim = colors.Main })
	Build.attach(on, limbs.Head, at(0, 0.08, 0.06))
	on.Name, pieces.HeadsetHead = "HeadsetHead", on
	for _, part in on:GetDescendants() do
		if part:IsA("BasePart") then
			part.Transparency = 1
		end
	end

	-- Whistle on a string.
	for side = -1, 1, 2 do
		add(
			"UpperTorso",
			"Block",
			Vector3.new(0.05, 0.72, 0.05),
			at(0.17 * side, 0.36, -0.6) * turn(0, 0, 24 * side),
			colors.Accent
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

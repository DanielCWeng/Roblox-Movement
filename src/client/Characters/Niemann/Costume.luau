--!strict
-- Wild Card's clothes: a dark velvet blazer, open white collar, a mop of curls that falls into a sullen face.
-- docs/v3/characters/niemann.md

local Build = require("../../Model/Build")
local Card = require("./Card")
local ClientTypes = require("../../ClientTypes")
local Face = require("../../Model/Face")
local Habits = require("./Habits")
local Marquee = require("./Marquee")

local IVORY = Color3.fromRGB(246, 238, 222)
local TROUSERS = Color3.fromRGB(58, 52, 74)
local BOOTS = Color3.fromRGB(34, 28, 42)
local HAIR = Color3.fromRGB(68, 44, 34)
local HAIR_LIGHT = Color3.fromRGB(102, 68, 48)
local CARD = Color3.fromRGB(26, 20, 40)
local METAL = Enum.Material.Metal
local VELVET = 1.3 -- how much brighter than his Ink the cloth is

-- Curls: middle of each, seen from the head, and its width. No two sides alike: high on top, over the ears, into his face.
local CURLS: { { number } } = {
	{ -0.5, 0.44, -0.4, 0.4 },
	{ -0.26, 0.5, -0.54, 0.42 },
	{ 0.04, 0.47, -0.6, 0.38 },
	{ 0.3, 0.54, -0.52, 0.44 },
	{ 0.54, 0.46, -0.34, 0.42 },
	{ -0.36, 0.8, -0.34, 0.54 },
	{ 0.08, 0.86, -0.42, 0.54 },
	{ 0.44, 0.78, -0.24, 0.52 },
	{ -0.14, 1.0, -0.08, 0.6 },
	{ 0.26, 0.96, 0.06, 0.58 },
	{ -0.56, 0.68, 0.0, 0.56 },
	{ 0.62, 0.6, 0.08, 0.5 },
	{ -0.36, 0.86, 0.32, 0.58 },
	{ 0.18, 0.84, 0.4, 0.6 },
	{ -0.68, 0.36, 0.16, 0.44 },
	{ 0.68, 0.3, 0.2, 0.44 },
	{ -0.46, 0.4, 0.52, 0.56 },
	{ 0.46, 0.42, 0.52, 0.56 },
	{ 0, 0.5, 0.64, 0.54 },
	{ -0.3, 0.04, 0.58, 0.48 },
	{ 0.28, 0.02, 0.58, 0.5 },
}

local at, turn = CFrame.new, Build.turn

local Costume = {}

Costume.Skin = { 236, 196, 166 }
Costume.Piece = "Queen"

function Costume.Dress(model: Model, maid: ClientTypes.Maid, colors: ClientTypes.CostumeColors): { [string]: Instance }
	local limbs = model :: any
	local pieces: { [string]: Instance } = {}
	local hue, strength, light = colors.Ink:ToHSV()
	local velvet = Color3.fromHSV(hue, strength * 0.7, math.min(1, light * VELVET))
	local gold, silk = colors.Main, colors.Accent
	local lapel = Build.lighter(velvet, 0.1)
	local skin = Build.rgb(Costume.Skin)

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

	paint(TROUSERS, "LowerTorso", "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg")
	paint(velvet, "UpperTorso", "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm")
	paint(BOOTS, "LeftFoot", "RightFoot")

	-- The shirt stands open: skin as far as the third button, then a gold buckle.
	add("UpperTorso", "Block", Vector3.new(1.1, 1.6, 0.06), at(0, 0, -0.5), IVORY)
	add("UpperTorso", "Wedge", Vector3.new(0.05, 0.8, 0.26), at(-0.13, 0.4, -0.52) * turn(0, 90, 180), skin)
	add("UpperTorso", "Wedge", Vector3.new(0.05, 0.8, 0.26), at(0.13, 0.4, -0.52) * turn(0, -90, 180), skin)
	add("LowerTorso", "Block", Vector3.new(2.06, 0.2, 1.06), at(0, 0.12, 0), BOOTS)
	add("LowerTorso", "Block", Vector3.new(0.4, 0.26, 0.08), at(0, 0.12, -0.55), gold, nil, METAL)

	-- The blazer: two fronts with satin lapels, a back with two tails. The fronts and tails fly.
	for side = -1, 1, 2 do
		local letter = if side < 0 then "L" else "R"
		add(
			"UpperTorso",
			"Block",
			Vector3.new(0.6, 1.72, 0.14),
			at(0.76 * side, -0.05, -0.52),
			velvet,
			"Front" .. letter
		)
		-- The lapel leans outwards towards the shoulder and has a gold edge.
		add(
			"UpperTorso",
			"Block",
			Vector3.new(0.3, 1.25, 0.07),
			at(0.55 * side, 0.17, -0.615) * turn(0, 0, -11 * side),
			lapel
		)
		add(
			"UpperTorso",
			"Block",
			Vector3.new(0.06, 1.25, 0.09),
			at(0.39 * side, 0.14, -0.62) * turn(0, 0, -11 * side),
			gold
		)
		add(
			"UpperTorso",
			"Block",
			Vector3.new(0.34, 0.2, 0.08),
			at(0.8 * side, 0.5, -0.62) * turn(0, 0, 24 * side),
			lapel
		)
		-- Tails, a little apart.
		add(
			"LowerTorso",
			"Block",
			Vector3.new(0.98, 1.25, 0.12),
			at(0.54 * side, -0.42, 0.58) * turn(-10, 0, 5 * side),
			velvet,
			"Tail" .. letter
		)
		-- The collar: wings over the lapels, a band round his neck.
		add(
			"UpperTorso",
			"Block",
			Vector3.new(0.5, 0.25, 0.08),
			at(0.42 * side, 0.64, -0.66) * turn(0, 0, -36 * side),
			IVORY
		)
		add(
			"UpperTorso",
			"Block",
			Vector3.new(0.12, 0.26, 0.9),
			at(0.64 * side, 0.86, -0.04) * turn(0, 0, -16 * side),
			IVORY
		)
	end
	add("UpperTorso", "Block", Vector3.new(2.1, 1.72, 0.12), at(0, -0.04, 0.5), velvet, "Back")
	add("UpperTorso", "Block", Vector3.new(1.24, 0.3, 0.2), at(0, 0.9, 0.36) * turn(-14, 0, 0), IVORY)
	add("UpperTorso", "Block", Vector3.new(0.3, 0.18, 0.05), at(0.76, 0.28, -0.61) * turn(0, 0, 8), gold) -- the silk in his pocket

	-- Padded shoulders, turned back cuffs with a gold button, a stripe down the trousers, boots with a brass tip.
	for _, sideName in { "Left", "Right" } do
		local side = if sideName == "Left" then -1 else 1
		add(
			`{sideName}UpperArm`,
			"Block",
			Vector3.new(1.16, 0.34, 1.14),
			at(0.05 * side, 0.46, 0) * turn(0, 0, 7 * side),
			velvet,
			"Pad" .. sideName
		)
		add(`{sideName}LowerArm`, "Block", Vector3.new(1.07, 0.1, 1.07), at(0, -0.36, 0), silk, "Cuff" .. sideName)
		add(`{sideName}LowerArm`, "Block", Vector3.new(1.04, 0.08, 1.04), at(0, -0.46, 0), IVORY)
		add(
			`{sideName}LowerArm`,
			"Ball",
			Vector3.one * 0.16,
			at(0.53 * side, -0.2, -0.24),
			gold,
			"Button" .. sideName,
			METAL
		)
		add(`{sideName}UpperLeg`, "Block", Vector3.new(0.05, 1.2, 0.18), at(0.5 * side, 0, 0), gold)
		add(`{sideName}LowerLeg`, "Block", Vector3.new(0.05, 0.8, 0.18), at(0.5 * side, 0.22, 0), gold)
		add(`{sideName}LowerLeg`, "Block", Vector3.new(1.06, 0.5, 1.06), at(0, -0.36, 0), BOOTS)
		add(`{sideName}LowerLeg`, "Block", Vector3.new(1.09, 0.08, 1.09), at(0, -0.12, 0), gold, nil, METAL)
		add(`{sideName}Foot`, "Block", Vector3.new(0.94, 0.28, 0.98), at(0, 0.02, -0.06), BOOTS)
		add(`{sideName}Foot`, "Wedge", Vector3.new(0.9, 0.24, 0.34), at(0, 0, -0.7), gold, nil, METAL)
		add(`{sideName}Foot`, "Block", Vector3.new(0.8, 0.12, 0.3), at(0, -0.13, 0.34), gold, nil, METAL)
	end

	-- Curls: a lot of them.
	disc("Head", 1.2, 0.3, at(0, 0.54, 0.06), HAIR)
	add("Head", "Block", Vector3.new(1.06, 0.7, 0.3), at(0, 0.12, 0.44), HAIR)
	for i, curl in CURLS do
		add(
			"Head",
			"Ball",
			Vector3.new(curl[4], curl[4] * 0.92, curl[4]),
			at(curl[1], curl[2], curl[3]),
			if i % 3 == 0 then HAIR_LIGHT else HAIR
		)
	end
	-- One of them always hangs lower than the rest.
	add("Head", "Ball", Vector3.new(0.24, 0.4, 0.2), at(-0.12, 0.34, -0.62) * turn(0, 0, 24), HAIR_LIGHT)
	for side = -1, 1, 2 do
		add("Head", "Ball", Vector3.new(0.14, 0.26, 0.2), at(0.62 * side, -0.04, 0.02), skin)
	end
	disc("Head", 1.215, 0.26, at(0, -0.47, 0), skin:Lerp(HAIR, 0.2)) -- a day without a razor
	-- Heavy brows, half a stare: that is his friendly face.
	for name, part in
		Face.build(model, {
			Brow = HAIR,
			BrowWidth = 1.12,
			BrowHeight = 1.35,
			BrowTilt = 7,
			Lid = skin,
			LidShare = 0.26,
			MouthWidth = 0.84,
		})
	do
		pieces[name] = part
	end

	-- The lanyard.
	for side = -1, 1, 2 do
		add(
			"UpperTorso",
			"Block",
			Vector3.new(0.07, 1.02, 0.05),
			at(0.2 * side, 0.36, -0.68) * turn(0, 0, 21 * side),
			gold
		)
	end
	add("UpperTorso", "Block", Vector3.new(0.7, 0.88, 0.05), at(0, -0.52, -0.69), gold, "CardFrame", METAL)
	local card = add("UpperTorso", "Block", Vector3.new(0.62, 0.8, 0.07), at(0, -0.52, -0.7), CARD, "Card")
	Card.keep(model, card, maid)
	Habits.keep(model, card, maid)
	return pieces
end

-- Awakened: the blazer hangs over his shoulders like a cape, sleeves empty, and the bulbs come on behind him.
local WORN: { [string]: { Offset: CFrame, Limb: string } } = {
	FrontL = { Offset = at(-1.3, -0.1, -0.44) * turn(0, 34, -7), Limb = "UpperTorso" },
	FrontR = { Offset = at(1.3, -0.1, -0.44) * turn(0, -34, 7), Limb = "UpperTorso" },
	TailL = { Offset = at(-0.72, -0.5, 0.98) * turn(-20, 0, -9), Limb = "LowerTorso" },
	TailR = { Offset = at(0.72, -0.5, 0.98) * turn(-20, 0, 9), Limb = "LowerTorso" },
	PadLeft = { Offset = at(-0.05, 0.52, 0.02) * turn(0, 0, -10), Limb = "LeftUpperArm" },
	PadRight = { Offset = at(0.05, 0.52, 0.02) * turn(0, 0, 10), Limb = "RightUpperArm" },
}

local function sleeves(body: ClientTypes.Body, color: Color3)
	for _, name in { "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm" } do
		local limb = body.Model:FindFirstChild(name) :: BasePart?
		if limb then
			limb.Color = color
		end
	end
end

function Costume.Awaken(body: ClientTypes.Body)
	if body.Costume.Cape then
		return
	end
	local velvet = (body.Costume.Back :: BasePart).Color
	local lining = (body.Costume.CuffLeft :: BasePart).Color
	sleeves(body, IVORY)
	local parts: { BasePart } = {}
	for side = -1, 1, 2 do
		-- Half of the back, wider than he is, lining towards him; and an empty sleeve with its cuff.
		local half = at(0.72 * side, -0.35, 0.74) * turn(-9, 16 * side, 4 * side)
		table.insert(parts, Build.part("Block", Vector3.new(1.5, 2.5, 0.12), half, velvet))
		table.insert(parts, Build.part("Block", Vector3.new(1.44, 2.44, 0.06), half * at(0, 0, -0.08), lining))
		local sleeve = at(1.86 * side, -0.35, 0.3) * turn(6, 0, 12 * side)
		table.insert(parts, Build.part("Block", Vector3.new(0.42, 1.7, 0.62), sleeve, velvet))
		table.insert(parts, Build.part("Block", Vector3.new(0.46, 0.2, 0.66), sleeve * at(0, -0.8, 0), lining))
	end
	local cape = Build.model("Cape", parts)
	Build.attach(cape, body.Model:FindFirstChild("UpperTorso") :: BasePart, CFrame.identity)
	body.Costume.Cape = cape
	body.Maid:Add(cape)
	for name, worn in WORN do
		local part = body.Costume[name]
		if part then
			part:SetAttribute("Closed", (part:FindFirstChildOfClass("Weld") :: Weld).C0)
			Build.move(part :: BasePart, worn.Offset)
		end
	end
	body.Costume.Marquee = Marquee.behind(body)
end

function Costume.Calm(body: ClientTypes.Body)
	if not body.Costume.Cape then
		return
	end
	sleeves(body, (body.Costume.Back :: BasePart).Color)
	for name in WORN do
		local part = body.Costume[name]
		local closed = part and part:GetAttribute("Closed")
		if part and typeof(closed) == "CFrame" then
			Build.move(part :: BasePart, closed)
		end
	end
	for _, name in { "Cape", "Marquee" } do
		local piece = body.Costume[name]
		if piece then
			piece:Destroy()
			body.Costume[name] = nil
		end
	end
end

return Costume

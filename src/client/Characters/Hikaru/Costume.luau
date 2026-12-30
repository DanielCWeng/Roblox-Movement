--!strict
--[[
	Quick Draw's clothes: a loud printed shirt with short sleeves whose mint piping glows while Time Edge is ready, grey
	joggers, white high-tops, a big dark headset over a black fringe, a can of TEMPO in the pocket.
	docs/v3/characters/hikaru.md
]]

local Build = require("../../Model/Build")
local ClientTypes = require("../../ClientTypes")
local Face = require("../../Model/Face")
local Haste = require("./Haste")
local Pieces = require("../../Model/Pieces")

local IVORY = Color3.fromRGB(240, 240, 245)
local JOGGERS = Color3.fromRGB(112, 118, 130)
local HAIR = Color3.fromRGB(24, 23, 30)
local HAIR_LIGHT = Color3.fromRGB(44, 42, 54)
local PHONES = Color3.fromRGB(58, 62, 76)
local DARK_SEAM = Color3.fromRGB(38, 74, 78)
local CLOTH = 0.2 -- how much of his mint is in the blue of the shirt
local NEON, PLASTIC = Enum.Material.Neon, Enum.Material.SmoothPlastic

-- The print: big leaves in pairs, like a holiday shirt. Where each sprig is on the flat of the cloth, and how it is turned.
local FRONT_PRINT = { { -0.82, 0.2, -16 }, { -0.5, -0.66, 26 }, { 0.62, 0.22, -20 }, { 0.8, -0.7, 24 } }
local BACK_PRINT = { { -0.62, 0.1, 24 }, { 0.62, -0.7, -24 } }

local at, turn = CFrame.new, Build.turn

local Costume = {}

Costume.Skin = { 236, 196, 160 }
Costume.Piece = "Knight"

-- The seams show whether the next first punch would miss him. Everybody can read it.
local function followTimeEdge(model: Model, seams: { BasePart }, glow: Color3, maid: ClientTypes.Maid)
	local function paint()
		local ready = model:GetAttribute("TimeEdge") ~= false
		for _, seam in seams do
			seam.Material = if ready then NEON else PLASTIC
			seam.Color = if ready then glow else DARK_SEAM
		end
	end
	maid:Connect(model:GetAttributeChangedSignal("TimeEdge"), paint)
	paint()
end

function Costume.Dress(model: Model, maid: ClientTypes.Maid, colors: ClientTypes.CostumeColors): { [string]: Instance }
	local limbs = model :: any
	local pieces: { [string]: Instance } = {}
	local seams: { BasePart } = {}
	local glow = colors.Main
	local cloth = colors.Ink:Lerp(glow, CLOTH)

	local function add(
		limb: string,
		size: Vector3,
		where: CFrame,
		color: Color3,
		name: string?,
		shape: Build.Shape?
	): BasePart
		local to = limbs[limb] :: BasePart
		local part = Build.part(shape or "Block", size, to.CFrame * where, color, { Name = name })
		part.Parent = model
		Build.weld(to, part)
		if name then
			pieces[name] = part
		end
		return part
	end
	local function seam(limb: string, size: Vector3, where: CFrame)
		table.insert(seams, add(limb, size, where, glow, "Seam"))
	end
	local function paint(color: Color3, ...: string)
		for _, limb in { ... } do
			limbs[limb].Color = color
		end
	end

	paint(cloth, "UpperTorso", "LeftUpperArm", "RightUpperArm")
	paint(JOGGERS, "LowerTorso", "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg")
	paint(IVORY, "LeftFoot", "RightFoot")

	-- The shirt: open over a dark tee, a wide collar, piping down both edges, a breast pocket.
	local tee, leaf, petal = Build.darker(colors.Ink, 0.1), glow:Lerp(cloth, 0.3), Build.lighter(cloth, 0.9)
	local function sprig(limb: string, where: CFrame)
		add(limb, Vector3.new(0.24, 0.68, 0.06), where * turn(0, 0, 42) * at(0, 0.3, 0), petal, nil, "Ball")
		add(limb, Vector3.new(0.24, 0.68, 0.06), where * turn(0, 0, -42) * at(0, 0.3, 0), leaf, nil, "Ball")
		add(limb, Vector3.new(0.3, 0.3, 0.1), where, colors.Accent, nil, "Ball")
	end
	add("UpperTorso", Vector3.new(0.6, 1.56, 0.06), at(0, 0, -0.49), tee)
	for side = -1, 1, 2 do
		add("UpperTorso", Vector3.new(0.78, 1.62, 0.12), at(0.66 * side, 0, -0.51), cloth)
		seam("UpperTorso", Vector3.new(0.06, 1.44, 0.06), at(0.3 * side, -0.08, -0.56))
		add("UpperTorso", Vector3.new(0.26, 0.42, 0.07), at(0.36 * side, 0.64, -0.59) * turn(0, 0, -24 * side), petal)
		seam("UpperTorso", Vector3.new(0.05, 1.5, 0.05), at(0.62 * side, 0, 0.55))
	end
	for _, spot in FRONT_PRINT do
		sprig("UpperTorso", at(spot[1], spot[2] - 0.08, -0.585) * turn(0, 0, spot[3]))
	end
	add("UpperTorso", Vector3.new(2.06, 1.64, 0.1), at(0, 0, 0.5), cloth)
	for _, spot in BACK_PRINT do
		sprig("UpperTorso", at(spot[1], spot[2] - 0.08, 0.565) * turn(0, 0, spot[3]))
	end
	add("UpperTorso", Vector3.new(1.2, 0.2, 0.26), at(0, 0.84, 0.36), petal) -- collar
	add("UpperTorso", Vector3.new(0.5, 0.44, 0.1), at(0.6, -0.12, -0.61), Build.lighter(cloth, 0.12)) -- pocket
	add("LowerTorso", Vector3.new(2.12, 0.3, 1.12), at(0, 0.16, 0), cloth) -- worn over the trousers
	-- A move arrow over his back, the only thing written on him.
	seam("UpperTorso", Vector3.new(0.12, 0.7, 0.05), at(0, -0.22, 0.56))
	for side = -1, 1, 2 do
		seam("UpperTorso", Vector3.new(0.12, 0.34, 0.05), at(0.11 * side, 0.12, 0.565) * turn(0, 0, 42 * side))
	end

	for _, sideName in { "Left", "Right" } do
		local side = if sideName == "Left" then -1 else 1
		-- Short, wide sleeves.
		add(`{sideName}UpperArm`, Vector3.new(1.12, 0.96, 1.12), at(0.02 * side, 0.06, 0), cloth)
		seam(`{sideName}UpperArm`, Vector3.new(1.14, 0.05, 1.14), at(0.02 * side, -0.4, 0))
		sprig(`{sideName}UpperArm`, at(0.59 * side, -0.28, 0) * turn(0, 90, 0) * turn(0, 0, 20 * side))
		seam(`{sideName}UpperLeg`, Vector3.new(0.05, 1.05, 0.07), at(0.51 * side, 0, 0))
		add(`{sideName}LowerLeg`, Vector3.new(1.05, 0.16, 1.05), at(0, -0.18, 0), Build.darker(JOGGERS, 0.15))
		-- High-tops: the shaft belongs to the shin, so that the ankle can bend.
		add(`{sideName}LowerLeg`, Vector3.new(1.08, 0.34, 1.1), at(0, -0.44, 0), IVORY)
		add(`{sideName}LowerLeg`, Vector3.new(0.5, 0.36, 0.08), at(0, -0.42, -0.55), Build.darker(IVORY, 0.14))
		add(`{sideName}Foot`, Vector3.new(0.96, 0.3, 1.36), at(0, 0.02, -0.15), IVORY)
		add(`{sideName}Foot`, Vector3.new(1, 0.1, 1.44), at(0, -0.12, -0.16), glow)
		add(`{sideName}Foot`, Vector3.new(0.98, 0.18, 0.3), at(0, 0.02, -0.72), Build.darker(IVORY, 0.14))
	end

	-- Hair: thick, black, swept across the forehead in strands; a second front stands up when he awakens.
	add("Head", Vector3.new(0.34, 1.27, 1.27), at(0, 0.52, 0.04) * turn(0, 0, 90), HAIR, nil, "Cylinder")
	add("Head", Vector3.new(0.16, 1.1, 1.1), at(0, 0.71, 0.04) * turn(0, 0, 90), HAIR, nil, "Cylinder")
	add("Head", Vector3.new(1.14, 0.84, 0.34), at(0, 0.12, 0.47), HAIR)
	for side = -1, 1, 2 do
		add("Head", Vector3.new(0.12, 0.44, 0.44), at(0.58 * side, 0.2, 0.06), HAIR)
	end
	-- x, y, z, slant, width, height of each strand
	local fringe = {
		{ -0.42, 0.5, -0.42, -14, 0.32, 0.5 },
		{ -0.14, 0.53, -0.55, 24, 0.34, 0.46 },
		{ 0.16, 0.5, -0.56, 30, 0.34, 0.5 },
		{ 0.43, 0.46, -0.43, 24, 0.3, 0.54 },
	}
	for i, one in fringe do
		local lock = Vector3.new(one[5], one[6], 0.2)
		local fall = CFrame.new(one[1], one[2], one[3]) * turn(8, -one[1] * 60, one[4])
		add("Head", lock, fall, if i % 2 == 0 then HAIR_LIGHT else HAIR, `Fringe{i}`)
		local up = add(
			"Head",
			Vector3.new(one[5] * 0.95, 0.62, 0.22),
			at(one[1] * 1.05, 0.92, -0.22 + math.abs(one[1]) * 0.3) * turn(-16, 0, -one[1] * 42),
			if i % 2 == 0 then HAIR_LIGHT else HAIR,
			`Lifted{i}`
		)
		up.Transparency = 1
	end
	-- A thin moustache and a beard on the chin; the jaw is only a shadow.
	local skin = Build.rgb(Costume.Skin)
	local beard, shadow = skin:Lerp(HAIR, 0.82), skin:Lerp(HAIR, 0.24)
	add("Head", Vector3.new(0.24, 1.215, 1.215), at(0, -0.48, 0) * turn(0, 0, 90), shadow, nil, "Cylinder")
	add("Head", Vector3.new(0.46, 0.08, 0.07), at(0, -0.175, -0.595), beard)
	add("Head", Vector3.new(0.4, 0.2, 0.12), at(0, -0.49, -0.57), beard)
	for name, part in
		Face.build(model, {
			Brow = HAIR,
			BrowWidth = 1.1,
			BrowHeight = 1.4,
			Iris = Build.darker(glow, 0.72),
			Lid = skin,
			LidShare = 0.28,
			MouthWidth = 0.85,
		})
	do
		pieces[name] = part
	end
	-- Awakened, his pupils are clocks: a hand in each eye.
	for side = -1, 1, 2 do
		local hand = add(
			"Head",
			Vector3.new(0.035, 0.17, 0.03),
			CFrame.Angles(0, -0.4 * side, 0) * at(0, 0.09, -0.64) * turn(0, 0, -24),
			colors.Accent,
			if side < 0 then "EyeHandL" else "EyeHandR"
		)
		hand.Material, hand.Transparency = NEON, 1
	end

	-- Headphones: on his ears, and a second pair round his neck that shows when he awakens.
	local on = Pieces.prop("Headphones", 1.86, { Color = PHONES, Trim = glow })
	Build.attach(on, limbs.Head, at(0, 0.06, 0.05))
	on.Name, pieces.PhonesHead = "PhonesHead", on
	local neck = Pieces.prop("Headphones", 1.62, { Color = PHONES, Trim = glow })
	Build.attach(neck, limbs.UpperTorso, at(0, 0.86, 0.02) * turn(-100, 0, 0))
	neck.Name, pieces.PhonesNeck = "PhonesNeck", neck
	Costume.show(neck, false)

	-- TEMPO, in the breast pocket.
	local can = Pieces.prop("Can", 0.5, { Color = colors.Accent, Trim = IVORY })
	Build.attach(can, limbs.UpperTorso, at(0.6, -0.02, -0.66) * turn(4, 0, -8))
	can.Name, pieces.Can = "Can", can

	followTimeEdge(model, seams, glow, maid)
	Haste.wear(model, glow, maid)
	return pieces
end

-- Shows or hides a prop or a part.
function Costume.show(thing: Instance?, on: boolean)
	if not thing then
		return
	end
	local parts = thing:GetDescendants()
	table.insert(parts, thing)
	for _, part in parts do
		if part:IsA("BasePart") and part.Name ~= "Root" then
			part.Transparency = if on then 0 else 1
		end
	end
end

-- Headphones down, hair up, a clock hand in each eye.
local function change(body: ClientTypes.Body, awake: boolean)
	local costume = body.Costume
	Costume.show(costume.PhonesHead, not awake)
	Costume.show(costume.PhonesNeck, awake)
	for i = 1, 4 do
		Costume.show(costume[`Lifted{i}`], awake)
		Costume.show(costume[`Fringe{i}`], not awake)
	end
	Costume.show(costume.EyeHandL, awake)
	Costume.show(costume.EyeHandR, awake)
end

function Costume.Awaken(body: ClientTypes.Body)
	change(body, true)
end

function Costume.Calm(body: ClientTypes.Body)
	change(body, false)
end

return Costume

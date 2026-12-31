--!strict
--[[
	Cold Warrior's clothes: a grey suit whose sleeves are a little too short, the broad patterned tie and the long collar of 1972,
	polished shoes, a briefcase, and the piece he fights with. A long face under a neat side parting. Awake: jacket off, sleeves rolled up, both pieces out. docs/v3/characters/fischer.md
	The attribute Style of the model says which piece he holds.
]]

local Build = require("../../Model/Build")
local ClientTypes = require("../../ClientTypes")
local Face = require("../../Model/Face")
local Pieces = require("../../Model/Pieces")
local Presence = require("./Presence")
local Weapons = require("./Weapons")

local SHIRT = Color3.fromRGB(236, 236, 232)
local HAIR = Color3.fromRGB(88, 62, 44)
local HAIR_LIGHT = Color3.fromRGB(110, 79, 56)
local BRASS = Color3.fromRGB(196, 150, 70)
local SOLE = Color3.fromRGB(34, 26, 24)
local FABRIC = Enum.Material.Fabric
local METAL = Enum.Material.Metal

local WOOL = 0.32 -- the cloth is darker than the colour of his effects

local SLIM = { UpperArm = 0.84, LowerArm = 0.78, Hand = 0.74, UpperLeg = 0.88, LowerLeg = 0.8, Foot = 0.8 }
local CASE = CFrame.new(0, -0.2, 0) * Build.turn(0, 90, 0)

-- The strokes of a 7 and a 2: middle, width and height, as one reads them.
local BADGE = {
	{ -0.11, 0.12, 0.16, 0.05 },
	{ -0.055, -0.03, 0.05, 0.27 },
	{ 0.11, 0.12, 0.16, 0.05 },
	{ 0.165, 0.055, 0.05, 0.1 },
	{ 0.11, 0, 0.16, 0.05 },
	{ 0.055, -0.07, 0.05, 0.1 },
	{ 0.11, -0.14, 0.16, 0.05 },
}

local at, turn = CFrame.new, Build.turn

local Costume = {}

Costume.Skin = { 226, 188, 160 }
Costume.Piece = "King"

type Paint = (limb: string, color: Color3) -> ()

local function show(group: Instance?, on: boolean)
	if not group then
		return
	end
	for _, part in group:GetDescendants() do
		if part:IsA("BasePart") and part.Name ~= "Root" then
			part.Transparency = if on then 0 else 1
		end
	end
end

-- Calm: the case in his left hand, one piece in the right. Awake: a piece in each, and the right one is the one that counts.
local function arrange(pieces: { [string]: Instance }, model: Model)
	local awake, style = model:GetAttribute("Awake") == true, model:GetAttribute("Style") or "Bishop"
	show(pieces.RightBishop, style == "Bishop")
	show(pieces.RightRook, style == "Rook")
	show(pieces.LeftBishop, awake and style == "Rook")
	show(pieces.LeftRook, awake and style == "Bishop")
	show(pieces.Case, not awake)
	show(pieces.Jacket, not awake)
	show(pieces.Shirt, awake)
end

local function paintSleeves(model: Model, cloth: Color3, awake: boolean)
	local limbs = model :: any
	limbs.UpperTorso.Color = if awake then SHIRT else cloth
	for _, side in { "Left", "Right" } do
		limbs[side .. "UpperArm"].Color = if awake then SHIRT else cloth
		limbs[side .. "LowerArm"].Color = if awake then Build.rgb(Costume.Skin) else cloth
	end
end

function Costume.Dress(model: Model, maid: ClientTypes.Maid, colors: ClientTypes.CostumeColors): { [string]: Instance }
	local limbs = model :: any
	local pieces: { [string]: Instance } = {}
	local cloth, leather = Build.darker(colors.Main, WOOL), colors.Accent
	local tie = colors.Ink:Lerp(leather, 0.4)
	local trousers = Build.darker(cloth, 0.2)
	local remembered = Instance.new("Color3Value") -- for when the jacket comes back on
	remembered.Value, remembered.Parent = cloth, model
	pieces.Cloth = remembered
	local groups: { [string]: Folder } = {}
	for _, name in { "Jacket", "Shirt" } do
		local folder = Instance.new("Folder")
		folder.Parent = model
		groups[name], pieces[name] = folder, folder
	end

	-- group: "Jacket" and "Shirt" are shown in turns, nil stays.
	local function add(
		group: string?,
		limb: string,
		shape: Build.Shape,
		size: Vector3,
		where: CFrame,
		color: Color3,
		material: Enum.Material?
	): BasePart
		local to = limbs[limb] :: BasePart
		local part = Build.part(shape, size, to.CFrame * where, color, {
			Material = material,
			Reflectance = if material == METAL then 0.12 else 0,
		})
		part.Parent = if group then groups[group] else model
		Build.weld(to, part)
		return part
	end
	local function disc(limb: string, width: number, height: number, where: CFrame, color: Color3, group: string?)
		return add(group, limb, "Cylinder", Vector3.new(height, width, width), where * turn(0, 0, 90), color)
	end

	-- Narrow limbs make him look the tallest of them all; the body behind them stays the one everybody shares.
	for _, side in { "Left", "Right" } do
		for name, share in SLIM :: { [string]: number } do
			local limb = limbs[side .. name] :: BasePart
			limb.Size = Vector3.new(limb.Size.X * share, limb.Size.Y, limb.Size.Z * share)
		end
		limbs[side .. "UpperLeg"].Color, limbs[side .. "LowerLeg"].Color = trousers, trousers
		limbs[side .. "Foot"].Color = SOLE
	end
	limbs.LowerTorso.Color = trousers
	paintSleeves(model, cloth, false)

	-- Shirt front, tie, long collar: seen with and without the jacket.
	add(nil, "UpperTorso", "Block", Vector3.new(0.86, 1.52, 0.06), at(0, 0.03, -0.5), SHIRT)
	for side = -1, 1, 2 do
		add(
			nil,
			"UpperTorso",
			"Block",
			Vector3.new(0.2, 0.46, 0.1),
			at(0.27 * side, 0.62, -0.565) * turn(0, 0, 24 * side),
			Build.lighter(SHIRT, 0.4)
		)
	end
	disc("UpperTorso", 1.0, 0.2, at(0, 0.84, 0), SHIRT)
	pieces.Knot = add(nil, "UpperTorso", "Block", Vector3.new(0.27, 0.2, 0.12), at(0, 0.62, -0.57), tie)
	local long = add(nil, "UpperTorso", "Block", Vector3.new(0.32, 1.14, 0.06), at(0, 0, -0.565), tie)
	pieces.Tie = long
	for i = 0, 3 do
		-- They hang on the tie, not on him: it swings when it is loosened.
		local diamond = Build.part(
			"Block",
			Vector3.new(0.16, 0.16, 0.03),
			long.CFrame * at(0, 0.39 - 0.26 * i, -0.03) * turn(0, 0, 45),
			if i % 2 == 0 then Build.lighter(leather, 0.35) else colors.Ink
		)
		diamond.Parent = model
		Build.weld(long, diamond)
	end

	-- The jacket: two fronts with lapels that cross over the shirt, a back, square shoulders, a skirt over the hips.
	for side = -1, 1, 2 do
		add("Jacket", "UpperTorso", "Block", Vector3.new(0.62, 1.64, 0.13), at(0.74 * side, 0, -0.52), cloth, FABRIC)
		add(
			"Jacket",
			"UpperTorso",
			"Block",
			Vector3.new(0.62, 0.72, 0.13),
			at(0.31 * side, -0.46, -0.545),
			cloth,
			FABRIC
		)
		local lapel = at(0.36 * side, 0.3, -0.6) * turn(0, 0, 20 * side)
		add("Jacket", "UpperTorso", "Block", Vector3.new(0.36, 1.02, 0.07), lapel, Build.lighter(cloth, 0.22), FABRIC)
		add("Jacket", "LowerTorso", "Block", Vector3.new(1.02, 0.6, 0.13), at(0.54 * side, -0.04, -0.5), cloth, FABRIC)
		add("Jacket", "LowerTorso", "Block", Vector3.new(0.13, 0.6, 1.1), at(1.02 * side, -0.04, 0), cloth, FABRIC)
	end
	add("Jacket", "UpperTorso", "Block", Vector3.new(2.08, 1.64, 0.13), at(0, 0, 0.5), cloth, FABRIC)
	add("Jacket", "LowerTorso", "Block", Vector3.new(2.08, 0.6, 0.13), at(0, -0.04, 0.52), cloth, FABRIC)
	add("Jacket", "LowerTorso", "Block", Vector3.new(0.05, 0.5, 0.15), at(0, -0.1, 0.53), Build.darker(cloth, 0.4))
	add(
		"Jacket",
		"UpperTorso",
		"Block",
		Vector3.new(0.12, 0.12, 0.06),
		at(0.06, -0.36, -0.63),
		Build.darker(cloth, 0.55)
	)
	-- The player's badge on his pocket: 72, made of blocks. Writing would hang in the air when he vanishes.
	local badge = at(-0.79, -0.12, -0.61) * turn(0, 0, 3)
	add("Jacket", "UpperTorso", "Block", Vector3.new(0.5, 0.42, 0.05), badge, SHIRT)
	for _, bar in BADGE do
		add(
			"Jacket",
			"UpperTorso",
			"Block",
			Vector3.new(bar[3], bar[4], 0.03),
			badge * at(-bar[1], bar[2], -0.025),
			colors.Ink
		)
	end

	-- Without it: braces, and sleeves rolled up above the elbow.
	for side = -1, 1, 2 do
		add("Shirt", "UpperTorso", "Block", Vector3.new(0.16, 1.64, 0.06), at(0.6 * side, 0, -0.53), leather)
		add(
			"Shirt",
			"UpperTorso",
			"Block",
			Vector3.new(0.16, 1.7, 0.06),
			at(0.46 * side, 0, 0.53) * turn(0, 0, 14 * side),
			leather
		)
		-- The loose loop of the tie, from the collar down to its knot.
		add(
			"Shirt",
			"UpperTorso",
			"Block",
			Vector3.new(0.09, 0.36, 0.06),
			at(0.11 * side, 0.64, -0.56) * turn(0, 0, -32 * side),
			tie
		)
	end
	add("Shirt", "LowerTorso", "Block", Vector3.new(2.04, 0.18, 1.06), at(0, 0.16, 0), leather)
	add("Shirt", "LowerTorso", "Block", Vector3.new(0.26, 0.2, 0.06), at(0, 0.16, -0.55), BRASS, METAL)

	for _, name in { "Left", "Right" } do
		local side = if name == "Left" then -1 else 1
		add(
			"Jacket",
			`{name}UpperArm`,
			"Block",
			Vector3.new(0.98, 0.34, 1.02),
			at(-0.04 * side, 0.43, 0) * turn(0, 0, -7 * side),
			cloth,
			FABRIC
		)
		-- Too short: cloth, a stripe of cuff, and then a good piece of wrist.
		add("Jacket", `{name}LowerArm`, "Block", Vector3.new(0.86, 0.14, 0.86), at(0, -0.1, 0), cloth, FABRIC)
		add("Jacket", `{name}LowerArm`, "Block", Vector3.new(0.82, 0.16, 0.82), at(0, -0.24, 0), SHIRT)
		add("Jacket", `{name}LowerArm`, "Block", Vector3.new(0.8, 0.22, 0.8), at(0, -0.43, 0), Build.rgb(Costume.Skin))
		add("Shirt", `{name}LowerArm`, "Block", Vector3.new(0.94, 0.3, 0.94), at(0, 0.34, 0), SHIRT)
		-- Shoes: long, narrow, polished, with a heel one can hear.
		local shoe = add(nil, `{name}Foot`, "Block", Vector3.new(0.78, 0.28, 1.3), at(0, 0.03, -0.18), leather)
		shoe.Reflectance = 0.06
		local cap = add(
			nil,
			`{name}Foot`,
			"Cylinder",
			Vector3.new(0.28, 0.78, 0.78),
			at(0, 0.03, -0.83) * turn(0, 0, 90),
			leather
		)
		cap.Reflectance = 0.06
		add(nil, `{name}Foot`, "Block", Vector3.new(0.8, 0.08, 1.34), at(0, -0.13, -0.18), SOLE)
	end
	-- The watch he looks at.
	add(nil, "LeftLowerArm", "Block", Vector3.new(0.84, 0.1, 0.84), at(0, -0.42, 0), leather)
	disc("LeftLowerArm", 0.3, 0.06, at(-0.42, -0.42, 0) * turn(0, 0, 90), SHIRT)

	-- Head: a long face with big ears. The hair is parted on his left and lies across the forehead to his right.
	local skin = Build.rgb(Costume.Skin)
	disc("Head", 1.27, 0.26, at(0, 0.54, 0.03), HAIR)
	disc("Head", 1.14, 0.16, at(0, 0.7, 0.03), HAIR)
	add(nil, "Head", "Block", Vector3.new(1.12, 0.8, 0.34), at(0, 0.18, 0.46), HAIR)
	for _, lock in
		{
			{ -0.12, 0.64, -0.46, 10, 6, 12, 0.86, 0.3, 0.34, 1 },
			{ -0.42, 0.5, -0.36, 6, 36, 34, 0.42, 0.26, 0.3, 0 },
			{ 0.44, 0.62, -0.34, 10, -34, -22, 0.34, 0.26, 0.34, 0 },
			{ -0.06, 0.8, -0.1, 0, 0, 6, 0.92, 0.16, 0.74, 1 },
		}
	do
		add(
			nil,
			"Head",
			"Block",
			Vector3.new(lock[7], lock[8], lock[9]),
			at(lock[1], lock[2], lock[3]) * turn(lock[4], lock[5], lock[6]),
			if lock[10] == 1 then HAIR_LIGHT else HAIR
		)
	end
	for side = -1, 1, 2 do
		add(nil, "Head", "Block", Vector3.new(0.12, 0.5, 0.42), at(0.575 * side, 0.24, 0.08), HAIR)
		add(
			nil,
			"Head",
			"Ball",
			Vector3.new(0.2, 0.36, 0.24),
			at(0.66 * side, -0.02, 0.16) * turn(0, 24 * side, 0),
			skin
		)
	end
	add(
		nil,
		"Head",
		"Block",
		Vector3.new(0.13, 0.34, 0.18),
		at(0, -0.06, -0.65) * turn(-8, 0, 0),
		Build.darker(skin, 0.06)
	)
	add(nil, "Head", "Block", Vector3.new(0.6, 0.26, 0.34), at(0, -0.62, -0.34), skin) -- the long chin
	for name, part in
		Face.build(model, {
			Brow = Build.darker(HAIR, 0.25),
			BrowWidth = 1.08,
			BrowHeight = 1.15,
			Lid = Build.darker(skin, 0.22), -- the shadow under his brows
			LidShare = 0.3,
		})
	do
		pieces[name] = part
	end

	for hand, limb in { Right = limbs.RightHand, Left = limbs.LeftHand } :: { [string]: BasePart } do
		for kind, make in { Bishop = Weapons.bishop, Rook = Weapons.rook } :: { [string]: () -> Model } do
			local piece = make()
			Build.attach(piece, limb, Weapons.Grip)
			pieces[hand .. kind] = piece
		end
	end
	local case = Pieces.prop("Briefcase", 2, { Color = leather, Trim = BRASS })
	pieces.Case = case
	Build.attach(case, limbs.LeftHand, CASE)

	-- The copies in scenes find their pieces by name.
	for name, piece in pieces do
		piece.Name = name
	end

	Presence.begin(model, maid)
	arrange(pieces, model)
	maid:Connect(model:GetAttributeChangedSignal("Style"), function()
		arrange(pieces, model)
	end)
	return pieces
end

local function change(body: ClientTypes.Body, awake: boolean)
	local pieces = body.Costume :: any
	paintSleeves(body.Model, pieces.Cloth.Value, awake)
	arrange(pieces, body.Model)
	if pieces.Tie then
		-- Loosened, it hangs a little lower and a little crooked from its knot.
		local knot = at(0, if awake then 0.5 else 0.62, -0.555)
		local slant = if awake then 5 else 0
		Build.move(pieces.Knot, knot * turn(0, 0, slant * 2))
		Build.move(pieces.Tie, knot * turn(0, 0, slant) * at(0, -0.6, 0))
	end
end

function Costume.Awaken(body: ClientTypes.Body)
	change(body, true)
end

function Costume.Calm(body: ClientTypes.Body)
	change(body, false)
end

return Costume

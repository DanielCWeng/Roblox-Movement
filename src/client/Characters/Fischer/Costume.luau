--!strict
--[[
	Cold Warrior's clothes: a grey suit whose sleeves are a little too short, the broad patterned tie and the long collar of 1972,
	polished shoes, a briefcase, and the piece he fights with. A long face under a neat side parting. Awake: no jacket and no tie,
	a pale shirt open at the collar, both pieces out. Under his blackboard he sits like that too. docs/v3/characters/fischer.md
	The attribute Style of the model says which piece he holds, InShirt that he has taken his jacket off for something other than a fight.
]]

local Build = require("../../Model/Build")
local ClientTypes = require("../../ClientTypes")
local Face = require("../../Model/Face")
local HairBack = require("../../Model/HairBack")
local Pieces = require("../../Model/Pieces")
local Presence = require("./Presence")
local Weapons = require("./Weapons")

local SHIRT = Color3.fromRGB(236, 236, 232)
local HAIR = Color3.fromRGB(88, 62, 44)
local HAIR_LIGHT = Color3.fromRGB(110, 79, 56)
local BRASS = Color3.fromRGB(196, 150, 70)
local SOLE = Color3.fromRGB(34, 26, 24)
local PAPER = Color3.fromRGB(224, 214, 190)
local INK = Color3.fromRGB(38, 36, 40)
local PRINT = Color3.fromRGB(150, 142, 126)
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
end

local function isInShirt(model: Model): boolean
	return model:GetAttribute("Awake") == true or model:GetAttribute("InShirt") == true
end

local function wear(pieces: { [string]: Instance }, model: Model, cloth: Color3)
	local inShirt = isInShirt(model)
	show(pieces.Jacket, not inShirt)
	show(pieces.Shirt, inShirt)
	local limbs = model :: any
	for _, limb in { "UpperTorso", "LeftUpperArm", "LeftLowerArm", "RightUpperArm", "RightLowerArm" } do
		limbs[limb].Color = if inShirt then SHIRT else cloth
	end
end

-- The jacket from behind: a yoke, two pleats, a half belt, and today's paper stuck under it.
local function back(add: (...any) -> BasePart, cloth: Color3)
	local seam, belt = Build.darker(cloth, 0.38), Build.darker(cloth, 0.16)
	add(
		"Jacket",
		"UpperTorso",
		"Block",
		Vector3.new(1.96, 0.5, 0.05),
		at(0, 0.56, 0.575),
		Build.lighter(cloth, 0.12),
		FABRIC
	)
	for side = -1, 1, 2 do
		add("Jacket", "UpperTorso", "Block", Vector3.new(0.05, 0.98, 0.03), at(0.52 * side, -0.18, 0.57), seam)
	end
	add("Jacket", "UpperTorso", "Block", Vector3.new(1.56, 0.24, 0.06), at(0, -0.62, 0.6), belt, FABRIC)
	local paper = at(0.3, -0.34, 0.62) * turn(6, 0, -24)
	add("Jacket", "UpperTorso", "Block", Vector3.new(0.46, 1.04, 0.09), paper, PAPER)
	add("Jacket", "UpperTorso", "Block", Vector3.new(0.36, 0.09, 0.03), paper * at(0, 0.38, 0.05), INK)
	for line = 0, 1 do
		local where = paper * at(0, 0.2 - 0.14 * line, 0.05)
		add("Jacket", "UpperTorso", "Block", Vector3.new(0.34, 0.03, 0.02), where, PRINT)
	end
end

function Costume.Dress(model: Model, maid: ClientTypes.Maid, colors: ClientTypes.CostumeColors): { [string]: Instance }
	local limbs = model :: any
	local pieces: { [string]: Instance } = {}
	local cloth, leather = Build.darker(colors.Main, WOOL), colors.Accent
	local tie = colors.Ink:Lerp(leather, 0.4)
	local trousers = Build.darker(cloth, 0.2)
	local skin = Build.rgb(Costume.Skin)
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

	-- The shirt front is there with and without the jacket; the closed collar and the tie go with it.
	add(nil, "UpperTorso", "Block", Vector3.new(0.86, 1.52, 0.06), at(0, 0.03, -0.5), SHIRT)
	for side = -1, 1, 2 do
		add(
			"Jacket",
			"UpperTorso",
			"Block",
			Vector3.new(0.2, 0.46, 0.1),
			at(0.27 * side, 0.62, -0.565) * turn(0, 0, 24 * side),
			Build.lighter(SHIRT, 0.4)
		)
	end
	disc("UpperTorso", 1.0, 0.2, at(0, 0.84, 0), SHIRT)
	add("Jacket", "UpperTorso", "Block", Vector3.new(0.27, 0.2, 0.12), at(0, 0.62, -0.57), tie)
	add("Jacket", "UpperTorso", "Block", Vector3.new(0.32, 1.14, 0.06), at(0, 0, -0.565), tie)
	for i = 0, 3 do
		add(
			"Jacket",
			"UpperTorso",
			"Block",
			Vector3.new(0.16, 0.16, 0.03),
			at(0, 0.39 - 0.26 * i, -0.595) * turn(0, 0, 45),
			if i % 2 == 0 then Build.lighter(leather, 0.35) else colors.Ink
		)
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
	back(add, cloth)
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

	-- Without it: the collar open and lying wide, the buttons down the front, a pocket with nothing in it, a belt.
	local fold = Build.darker(SHIRT, 0.13)
	add("Shirt", "UpperTorso", "Block", Vector3.new(0.3, 0.3, 0.04), at(0, 0.67, -0.515) * turn(0, 0, 45), skin)
	add("Shirt", "UpperTorso", "Block", Vector3.new(0.36, 0.2, 0.05), at(0, 0.76, -0.52), skin)
	for side = -1, 1, 2 do
		add(
			"Shirt",
			"UpperTorso",
			"Block",
			Vector3.new(0.24, 0.56, 0.1),
			at(0.33 * side, 0.6, -0.56) * turn(0, 0, 40 * side),
			Build.lighter(SHIRT, 0.4)
		)
	end
	add("Shirt", "UpperTorso", "Block", Vector3.new(0.2, 1.24, 0.04), at(0, -0.16, -0.535), SHIRT)
	for i = 0, 3 do
		add("Shirt", "UpperTorso", "Block", Vector3.new(0.07, 0.07, 0.03), at(0, 0.3 - 0.3 * i, -0.56), fold)
	end
	add("Shirt", "UpperTorso", "Block", Vector3.new(0.5, 0.52, 0.05), at(-0.6, 0.12, -0.515), SHIRT)
	add("Shirt", "UpperTorso", "Block", Vector3.new(0.5, 0.05, 0.06), at(-0.6, 0.36, -0.52), fold)
	-- It has been worn all day: it blouses over the belt, and there are creases.
	add("Shirt", "UpperTorso", "Block", Vector3.new(2.1, 0.22, 1.12), at(0, -0.72, 0), SHIRT)
	for side = -1, 1, 2 do
		local crease = at(0.62 * side, -0.4, -0.51) * turn(0, 0, 34 * side)
		add("Shirt", "UpperTorso", "Block", Vector3.new(0.5, 0.04, 0.03), crease, fold)
	end
	add("Shirt", "LowerTorso", "Block", Vector3.new(2.04, 0.18, 1.06), at(0, 0.1, 0), leather)
	add("Shirt", "LowerTorso", "Block", Vector3.new(0.26, 0.2, 0.06), at(0, 0.1, -0.55), BRASS, METAL)

	for _, name in { "Left", "Right" } do
		local side = if name == "Left" then -1 else 1
		add(
			"Jacket",
			`{name}UpperArm`,
			"Block",
			Vector3.new(0.9, 0.24, 0.94),
			at(-0.02 * side, 0.47, 0) * turn(0, 0, -4 * side),
			cloth,
			FABRIC
		)
		-- Too short: cloth, a stripe of cuff, and then a good piece of wrist.
		add("Jacket", `{name}LowerArm`, "Block", Vector3.new(0.86, 0.14, 0.86), at(0, -0.1, 0), cloth, FABRIC)
		add("Jacket", `{name}LowerArm`, "Block", Vector3.new(0.82, 0.16, 0.82), at(0, -0.24, 0), SHIRT)
		add("Jacket", `{name}LowerArm`, "Block", Vector3.new(0.8, 0.22, 0.8), at(0, -0.43, 0), skin)
		-- The shirt's own cuff, buttoned, and just as short.
		add(
			"Shirt",
			`{name}LowerArm`,
			"Block",
			Vector3.new(0.88, 0.24, 0.88),
			at(0, -0.24, 0),
			Build.lighter(SHIRT, 0.4)
		)
		add("Shirt", `{name}LowerArm`, "Block", Vector3.new(0.8, 0.18, 0.8), at(0, -0.44, 0), skin)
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
	HairBack.lay({ Head = limbs.Head, Into = model, Dark = HAIR, Light = HAIR_LIGHT, Wild = 3 })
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
	wear(pieces, model, cloth)
	maid:Connect(model:GetAttributeChangedSignal("Style"), function()
		arrange(pieces, model)
	end)
	return pieces
end

local function change(body: ClientTypes.Body)
	arrange(body.Costume, body.Model)
	wear(body.Costume, body.Model, (body.Costume :: any).Cloth.Value)
end

Costume.Awaken = change
Costume.Calm = change

-- Jacket and tie off, or on again, for as long as something else than a fight asks for it.
function Costume.inShirt(body: ClientTypes.Body, on: boolean)
	body.Model:SetAttribute("InShirt", if on then true else nil)
	change(body)
end

return Costume

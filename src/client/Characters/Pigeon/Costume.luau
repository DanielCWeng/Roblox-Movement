--!strict
--[[
	The Pigeon: a ball of a breast, a neck that shines green and purple, wings for arms, thin coral legs under feathered
	trousers, a crown that belongs to somebody else and a scrap of a score sheet stuck to one foot. docs/v3/characters/pigeon.md
]]

local Bird = require("./Bird")
local Build = require("../../Model/Build")
local ClientTypes = require("../../ClientTypes")
local Face = require("../../Model/Face")
local Habits = require("./Habits")
local Party = require("./Party")
local Tail = require("./Tail")

Face.Own.Pigeon = Bird.show

local CORAL = Color3.fromRGB(226, 106, 92)
local GREEN = Color3.fromRGB(58, 158, 122)
local PURPLE = Color3.fromRGB(142, 84, 168)
local BRASS = Color3.fromRGB(232, 182, 74)
local PAPER = Color3.fromRGB(250, 244, 230)
local BEAK = Color3.fromRGB(70, 66, 74)
local CLOTH, METAL = Enum.Material.Fabric, Enum.Material.Metal

local LIMBS =
	{ -- shares of the standard limbs, across and along: thin arms inside the wings, thin legs under the trousers
		UpperArm = { 0.42, 0.52 },
		LowerArm = { 0.32, 0.44 },
		Hand = { 0.26, 0.4 },
		UpperLeg = { 0.62, 0.7 },
		LowerLeg = { 0.27, 0.27 },
		Foot = { 0.34, 0.42 },
	}
local CROWN = CFrame.new(0.13, 0.72, 0.06) * CFrame.Angles(math.rad(8), 0, math.rad(-15))
local CROWN_AWAKE = 1.35 -- bigger: it has been a good day

local at, turn = CFrame.new, Build.turn

local Costume = {}

Costume.Skin = { 112, 128, 160 }
Costume.Piece = "Pawn"

type Add = (
	limb: string,
	shape: Build.Shape,
	size: Vector3,
	where: CFrame,
	color: Color3,
	name: string?,
	material: Enum.Material?
) -> BasePart

local function body(add: Add, colors: ClientTypes.CostumeColors)
	local main = colors.Main
	local light = Build.lighter(main, 0.3)
	-- Breast and rump: two eggs that run into each other. Nobody has ever seen its waist.
	add("UpperTorso", "Ball", Vector3.new(2.4, 2.45, 2.4), at(0, -0.42, -0.32) * turn(-16, 0, 0), light, "Breast")
	add("LowerTorso", "Ball", Vector3.new(2.16, 1.9, 2.75), at(0, 0.12, 0.42) * turn(12, 0, 0), main, "Rump")
	add("UpperTorso", "Ball", Vector3.new(2.1, 1.9, 1.7), at(0, 0.1, 0.36), main, "Back")
	-- The neck shines. Three rings on the breast, one on the head, and they overlap enough for every way it can look.
	add("UpperTorso", "Ball", Vector3.new(1.96, 1.3, 1.96), at(0, 0.44, -0.24) * turn(-12, 0, 0), PURPLE, "NeckLow")
	add("UpperTorso", "Ball", Vector3.new(1.62, 1.0, 1.62), at(0, 0.74, -0.16) * turn(-8, 0, 0), GREEN, "NeckMiddle")
	add("Head", "Ball", Vector3.new(1.36, 0.9, 1.34), at(0, -0.44, 0.03), Build.darker(GREEN, 0.22), "NeckHigh")
	for i = 1, 11 do -- scales that catch the light, on the lower ring
		local round, up = (i - 6) * 25, ((i * 2) % 3 - 1) * 0.2
		local out = 0.98 * math.sqrt(1 - (up / 0.65) ^ 2)
		local place = at(0, 0.44, -0.24)
			* turn(-12, 0, 0)
			* CFrame.Angles(0, math.rad(round), 0)
			* at(0, up, -out)
			* turn(math.deg(up * 1.4), 0, 0)
		local scale = add(
			"UpperTorso",
			"Ball",
			Vector3.new(0.3, 0.2, 0.1),
			place,
			if i % 2 == 0 then Build.lighter(GREEN, 0.35) else Build.lighter(PURPLE, 0.34),
			"Shine" .. i,
			Enum.Material.Glass
		)
		scale.Reflectance = 0.18
	end
end

local function wing(add: Add, side: string, sign: number, colors: ClientTypes.CostumeColors)
	local main = colors.Main
	local light = Build.lighter(main, 0.42)
	local pale = Build.lighter(main, 0.56)
	add(side .. "UpperArm", "Ball", Vector3.new(0.78, 1.64, 1.62), at(-0.06 * sign, 0, 0.26), light, `Wing{side}Upper`)
	add(
		side .. "LowerArm",
		"Ball",
		Vector3.new(0.62, 1.66, 1.85),
		at(-0.02 * sign, -0.02, 0.38),
		pale,
		`Wing{side}Lower`
	)
	-- The two dark bars every town pigeon has.
	for i, z in { 0.62, 1.02 } do
		add(
			side .. "LowerArm",
			"Ball",
			Vector3.new(0.5 - i * 0.05, 1.3 - i * 0.18, 0.2),
			at(0.03 * sign, -0.04, z),
			colors.Ink,
			`Wing{side}Bar{i}`
		)
	end
	for i = 1, 4 do
		local back = (i - 1) * 17 - 4
		local long = 1.5 - (i - 1) * 0.13
		local where = at(0, 0.05, 0.05 + i * 0.05) * turn(-back, 0, 0) * at((i - 2.5) * 0.035, -long / 2, 0)
		add(
			side .. "Hand",
			"Block",
			Vector3.new(0.07, long, 0.34),
			where,
			if i == 1 then colors.Ink else Build.darker(main, 0.08 + i * 0.05),
			`Quill{side}{i}`
		)
		add(
			side .. "Hand",
			"Ball",
			Vector3.new(0.075, 0.36, 0.34),
			where * at(0, -long / 2, 0),
			if i == 1 then colors.Ink else Build.darker(main, 0.3),
			`QuillEnd{side}{i}`
		)
	end
end

local function leg(add: Add, side: string, sign: number, colors: ClientTypes.CostumeColors)
	add(side .. "UpperLeg", "Ball", Vector3.new(1.02, 1.35, 1.16), at(0, 0.02, 0), colors.Main, `Trouser{side}`)
	add(side .. "LowerLeg", "Ball", Vector3.new(0.62, 0.62, 0.68), at(0, 0.42, 0.02), Build.lighter(colors.Main, 0.18))
	add(side .. "LowerLeg", "Block", Vector3.new(0.31, 0.07, 0.31), at(0, 0.02, 0), Build.darker(CORAL, 0.16))
	add(side .. "LowerLeg", "Block", Vector3.new(0.31, 0.07, 0.31), at(0, -0.24, 0), Build.darker(CORAL, 0.16))
	-- Three toes ahead, one behind, a claw on each.
	for i, round in { -30, 0, 30, 180 } do
		local long = if i == 4 then 0.42 else 0.72
		local toe = CFrame.Angles(0, math.rad(-round), 0) * at(0, -0.07, -0.12 - long / 2)
		add(side .. "Foot", "Block", Vector3.new(0.19, 0.16, long), toe, CORAL)
		add(side .. "Foot", "Block", Vector3.new(0.12, 0.12, 0.15), toe * at(0, -0.01, -long / 2 - 0.05), colors.Ink)
	end
	if sign > 0 then
		-- Move 14 of somebody else's game.
		local scrap = at(0.12, 0.05, -0.28) * turn(8, 24, 6)
		add("RightFoot", "Block", Vector3.new(0.62, 0.035, 0.86), scrap, PAPER, "Scrap", CLOTH)
		add("RightFoot", "Block", Vector3.new(0.44, 0.045, 0.05), scrap * at(0, 0.005, -0.2), colors.Ink, "ScrapLine1")
		add(
			"RightFoot",
			"Block",
			Vector3.new(0.34, 0.045, 0.05),
			scrap * at(-0.05, 0.005, -0.02),
			colors.Ink,
			"ScrapLine2"
		)
		add("RightFoot", "Block", Vector3.new(0.4, 0.045, 0.05), scrap * at(-0.02, 0.005, 0.16), CORAL, "ScrapLine3")
	end
end

local function crown(add: Add)
	local function on(shape: Build.Shape, size: Vector3, where: CFrame, color: Color3, name: string, material: any)
		add("Head", shape, size, CROWN * where, color, name, material)
	end
	on("Cylinder", Vector3.new(0.16, 0.7, 0.7), turn(0, 0, 90), BRASS, "CrownRing", METAL)
	on(
		"Cylinder",
		Vector3.new(0.17, 0.56, 0.56),
		at(0, 0.02, 0) * turn(0, 0, 90),
		Build.darker(BRASS, 0.5),
		"CrownInside"
	)
	for i = 1, 5 do
		local round = CFrame.Angles(0, math.rad(i * 72), 0)
		local tip = i == 3 -- one point is bent. It has been dropped
		on(
			"Wedge",
			Vector3.new(0.1, 0.3, 0.2),
			round * at(0, 0.2, -0.29) * turn(if tip then -26 else -4, 0, 0),
			BRASS,
			"CrownPoint" .. i,
			METAL
		)
		on(
			"Ball",
			Vector3.one * 0.12,
			round * at(0, if tip then 0.34 else 0.37, if tip then -0.44 else -0.33),
			PAPER,
			"CrownPearl" .. i,
			nil
		)
	end
end

function Costume.Dress(model: Model, maid: ClientTypes.Maid, colors: ClientTypes.CostumeColors): { [string]: Instance }
	local limbs = model :: any
	local pieces: { [string]: Instance } = {}
	local function add(limb, shape, size, where, color, name, material): BasePart
		local to = limbs[limb] :: BasePart
		local part = Build.part(shape, size, to.CFrame * where, color, {
			Name = name,
			Material = material,
			Reflectance = if material == METAL then 0.12 else 0,
		})
		part.Parent = model
		Build.weld(to, part)
		if name then
			pieces[name] = part
		end
		return part
	end

	for _, side in { "Left", "Right" } do
		for name, share in LIMBS :: { [string]: { number } } do
			local limb = limbs[side .. name] :: BasePart
			limb.Size = Vector3.new(limb.Size.X * share[1], limb.Size.Y, limb.Size.Z * share[2])
			limb.Color = if string.find(name, "Lower") and string.find(name, "Leg") or name == "Foot"
				then CORAL
				else colors.Main
		end
	end
	-- What is left of the person inside stays inside.
	local chest, waist = limbs.UpperTorso :: BasePart, limbs.LowerTorso :: BasePart
	chest.Size = Vector3.new(chest.Size.X * 0.8, chest.Size.Y, chest.Size.Z)
	waist.Size = Vector3.new(waist.Size.X * 0.7, waist.Size.Y, waist.Size.Z)
	chest.Color, waist.Color = colors.Main, colors.Main
	local skin = Build.darker(colors.Main, 0.26)
	limbs.Head.Transparency = 1 -- a person's head is flat on top
	add("Head", "Ball", Vector3.new(1.3, 1.5, 1.34), at(0, 0.03, 0.02), skin, "Skull")

	body(add, colors)
	for side, sign in { Left = -1, Right = 1 } :: { [string]: number } do
		wing(add, side, sign, colors)
		leg(add, side, sign, colors)
	end
	for _, name in { "Skull", "Breast", "Rump" } do
		pieces[name]:SetAttribute("Outline", true) -- the shape of its afterimages: Fx/Ghosts
	end
	for i = 1, Tail.Feathers do
		local function on(name: string): CFrame
			return Tail.place(name, i, Tail.Rest[1], Tail.Rest[2])
		end
		local middle = i == (Tail.Feathers + 1) / 2
		local color = if middle
			then Build.lighter(colors.Main, 0.1)
			else Build.darker(colors.Main, 0.06 + 0.05 * (i % 2))
		add("LowerTorso", "Block", Vector3.new(0.62, 0.09, 1.9), on("Tail"), color, "Tail" .. i)
		add("LowerTorso", "Block", Vector3.new(0.63, 0.095, 0.34), on("TailBand"), colors.Ink, "TailBand" .. i)
		add(
			"LowerTorso",
			"Ball",
			Vector3.new(0.62, 0.09, 0.42),
			on("TailEnd"),
			Build.lighter(colors.Main, 0.3),
			"TailEnd" .. i
		)
	end
	Tail.wear(model, maid)
	Party.wear(model, maid)
	Habits.keep(model, maid)
	crown(add)
	for name, part in
		Bird.build(model, {
			Skin = Build.darker(skin, 0.18),
			Ring = Build.lighter(colors.Main, 0.6),
			Iris = colors.Accent,
			Pupil = Color3.fromRGB(24, 20, 26),
			Beak = BEAK,
			Cere = PAPER,
			Tongue = CORAL,
		})
	do
		pieces[name] = part
	end
	return pieces
end

-- Awakened, the crown is bigger than it was and the neck shines by itself.
local function change(who: ClientTypes.Body, awake: boolean)
	local head = who.Model:FindFirstChild("Head") :: BasePart?
	if not head or (who.Model:GetAttribute("GrownCrown") == true) == awake then
		return
	end
	who.Model:SetAttribute("GrownCrown", if awake then true else nil)
	local share = if awake then CROWN_AWAKE else 1 / CROWN_AWAKE
	for name, piece in who.Costume do
		if not piece:IsA("BasePart") then
			continue
		elseif string.sub(name, 1, 5) == "Crown" then
			local weld = piece:FindFirstChildOfClass("Weld")
			if weld then
				local seen = CROWN:ToObjectSpace(weld.C0)
				piece.Size *= share
				weld.C0 = CROWN * CFrame.new(seen.Position * share) * seen.Rotation
			end
		elseif string.sub(name, 1, 5) == "Shine" then
			piece.Material = if awake then Enum.Material.Neon else Enum.Material.Glass
		end
	end
end

-- Away with something it wears, or back with it.
function Costume.show(who: ClientTypes.Body, prefix: string, on: boolean)
	for name, piece in who.Costume do
		if string.sub(name, 1, #prefix) == prefix and piece:IsA("BasePart") then
			piece.LocalTransparencyModifier = if on then 0 else 1
		end
	end
end

function Costume.Awaken(who: ClientTypes.Body)
	change(who, true)
end

function Costume.Calm(who: ClientTypes.Body)
	change(who, false)
end

return Costume

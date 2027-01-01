--!strict
--[[
	Crown Taker's clothes built from parts: what she wears until the outfit from Blender is there (Model/MeshOutfit). Pieces with a name
	are there in both, because moves and scenes ask for them.
]]

local Build = require("../../Model/Build")
local Cloth = require("./Cloth")
local HairBack = require("../../Model/HairBack")
local MeshOutfit = require("../../Model/MeshOutfit")

local METAL, HIDE, FABRIC = Enum.Material.Metal, Enum.Material.Leather, Enum.Material.Fabric
local PLATES = { ScarfLeft = 6, ScarfRight = 5, Hair = 4 }

local at, turn = CFrame.new, Build.turn

local Clothes = {}

function Clothes.wear(model: Model, paint: MeshOutfit.Paint): { [string]: BasePart }
	local limbs = model :: any
	local pieces: { [string]: BasePart } = {}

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

	-- The jacket ends above the belt, so that the shirt shows under it as well as between its two sides.
	for side = -1, 1, 2 do
		add(
			"UpperTorso",
			Vector3.new(0.58, 1.26, 0.12),
			at(0.72 * side, 0.16, -0.52) * turn(0, 0, -3 * side),
			paint.Leather,
			HIDE
		)
		add(
			"UpperTorso",
			Vector3.new(0.12, 1.26, 1.08),
			at(0.98 * side, 0.16, 0) * turn(0, 0, 2 * side),
			paint.Leather,
			HIDE
		)
		add(
			"UpperTorso",
			Vector3.new(0.3, 0.8, 0.1),
			at(0.44 * side, 0.3, -0.6) * turn(0, 0, 17 * side),
			paint.Dark,
			HIDE
		)
	end
	add("UpperTorso", Vector3.new(2.04, 1.26, 0.12), at(0, 0.16, 0.52), paint.Leather, HIDE)
	add("UpperTorso", Vector3.new(1.98, 0.13, 1.14), at(0, -0.46, 0.02), paint.Dark, HIDE, "Hem")
	add("UpperTorso", Vector3.new(0.46, 0.3, 0.05), at(0, -0.44, -0.6), paint.Shirt, FABRIC)
	add("LowerTorso", Vector3.new(1.76, 0.24, 1.0), at(0, 0.14, 0), paint.Shirt, FABRIC)

	-- Belt, and a reel on each side: a rook of ivory lying on its side, wound with red thread.
	add("LowerTorso", Vector3.new(1.84, 0.15, 1.04), at(0, -0.04, 0), paint.Dark, HIDE)
	add("LowerTorso", Vector3.new(0.26, 0.2, 0.06), at(0, -0.04, -0.54), paint.Brass, METAL)
	for side = -1, 1, 2 do
		local where = at(1.08 * side, -0.16, 0.08)
		local function ring(out: number, width: number, height: number, color: Color3, name: string?)
			local size = Vector3.new(height, width, width)
			add("LowerTorso", size, where * at(out * side, 0, 0), color, nil, name, "Cylinder")
		end
		ring(-0.12, 0.54, 0.07, paint.Shirt)
		ring(0, 0.42, 0.18, paint.Scarf, if side < 0 then "ReelLeft" else "ReelRight")
		ring(0.12, 0.54, 0.07, paint.Shirt)
		ring(0.17, 0.18, 0.07, paint.Brass)
	end

	for _, sideName in { "Left", "Right" } do
		-- A turned-up sleeve with the shirt under it, gloves, and boots up to the knee with one cuff.
		add(`{sideName}LowerArm`, Vector3.new(0.82, 0.2, 0.82), at(0, -0.24, 0), paint.Dark, HIDE)
		add(`{sideName}LowerArm`, Vector3.new(0.74, 0.12, 0.74), at(0, -0.4, 0), paint.Shirt, FABRIC)
		add(`{sideName}LowerLeg`, Vector3.new(0.86, 0.22, 0.86), at(0, 0.34, 0), paint.BootCuff, HIDE)
		add(`{sideName}Foot`, Vector3.new(0.76, 0.28, 1.2), at(0, 0.02, -0.12), paint.Boots, HIDE)
		add(`{sideName}Foot`, Vector3.new(0.8, 0.08, 1.26), at(0, -0.13, -0.12), paint.Sole)

		-- The blade: long and thin out of the front of the fist, with the collar and the slit of a bishop.
		local hand = `{sideName}Hand`
		add(hand, Vector3.new(0.13, 0.13, 0.62), at(0, -0.06, 0.16), paint.Dark, HIDE, `Blade{sideName}Grip`)
		add(hand, Vector3.new(0.3, 0.3, 0.09), at(0, -0.06, -0.2), paint.Brass, METAL, `Blade{sideName}Guard`)
		add(hand, Vector3.new(0.055, 0.22, 2.3), at(0, -0.06, -1.36), paint.Steel, METAL, "Blade" .. sideName)
		add(
			hand,
			Vector3.new(0.05, 0.156, 0.156),
			at(0, -0.06, -2.5) * turn(45, 0, 0),
			paint.Steel,
			METAL,
			`Blade{sideName}Tip`
		)
		add(
			hand,
			Vector3.new(0.065, 0.05, 0.3),
			at(0, 0, -2.05) * turn(38, 0, 0),
			paint.Ink,
			nil,
			`Blade{sideName}Slit`
		)
	end

	-- Hair: parted on one side, round the face and down her back, where Cloth goes on with it.
	add("Head", Vector3.new(1.36, 0.98, 1.36), at(0, 0.26, 0.1), paint.Hair, nil, nil, "Ball")
	add("Head", Vector3.new(1.14, 0.22, 1.04), at(0, 0.56, 0), paint.Hair)
	add("Head", Vector3.new(1.2, 0.98, 0.54), at(0, -0.02, 0.46), paint.Hair)
	add("Head", Vector3.new(0.78, 0.24, 0.26), at(0.24, 0.47, -0.5) * turn(12, 0, -24), paint.Hair)
	add("Head", Vector3.new(0.46, 0.22, 0.24), at(-0.36, 0.45, -0.48) * turn(12, 0, 38), paint.HairLight)
	for side = -1, 1, 2 do
		add("Head", Vector3.new(0.2, 1.1, 0.62), at(0.58 * side, -0.06, 0.12) * turn(0, 0, 2 * side), paint.Hair)
		-- The lock in front of the ear: two pieces, the lower one thinner and turned in.
		add("Head", Vector3.new(0.17, 0.66, 0.2), at(0.57 * side, 0.02, -0.34) * turn(6, 0, 5 * side), paint.HairLight)
		add(
			"Head",
			Vector3.new(0.12, 0.5, 0.15),
			at(0.58 * side, -0.5, -0.36) * turn(-4, 0, -9 * side),
			paint.HairLight
		)
	end
	HairBack.lay({ Head = limbs.Head, Into = model, Dark = paint.Hair, Light = paint.HairLight, Size = 1.12, Wild = 4 })

	-- The scarf: twice round, one fold hanging over the shirt, a knot behind, two ends. Low enough to leave the mouth free.
	disc("UpperTorso", 1.66, 0.3, at(0, 0.54, -0.04) * turn(5, 0, -5), paint.Scarf, "ScarfRing")
	disc("UpperTorso", 1.36, 0.18, at(0, 0.68, -0.02) * turn(-3, 0, 6), paint.ScarfDark)
	add(
		"UpperTorso",
		Vector3.new(0.62, 0.52, 0.16),
		at(-0.16, 0.32, -0.68) * turn(6, 0, 45),
		paint.Scarf,
		FABRIC,
		"ScarfFold"
	)
	add("UpperTorso", Vector3.new(0.4, 0.34, 0.24), at(-0.06, 0.64, 0.76) * turn(0, 0, 14), paint.ScarfDark, FABRIC)
	for _, strip in Cloth.Strips do
		local isHair = strip.Name == "Hair"
		for i = 1, PLATES[strip.Name] do
			local wide = if isHair then 1.34 - i * 0.17 else 0.5 + i * 0.03
			local long = if isHair then 0.5 else 0.52
			local color = if isHair
				then (if i == 2 then Build.lighter(paint.Hair, 0.06) else paint.Hair)
				elseif i == PLATES[strip.Name] then Build.darker(paint.Scarf, 0.18)
				else paint.Scarf
			add(
				strip.Limb,
				Vector3.new(wide, long, if isHair then 0.36 - i * 0.06 else 0.08),
				at(strip.At - Vector3.new(0, long * (i - 0.5), 0)),
				color,
				if isHair then nil else FABRIC,
				strip.Name .. i
			)
		end
	end
	return pieces
end

return Clothes

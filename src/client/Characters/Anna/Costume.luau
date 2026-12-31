--!strict
--[[
	What she wears: a light summer jacket, open, over a bright hoodie; jeans, white trainers, long blond hair with a parting in the
	middle, and a small cow on the jacket. In her right hand, on its strap, the biggest of the bells. The cow herself is no part of
	it: Company puts her beside or under whoever wears this. docs/v3/characters/anna.md
]]

local Build = require("../../Model/Build")
local ClientTypes = require("../../ClientTypes")
local Company = require("./Company")
local Face = require("../../Model/Face")
local Hair = require("./Hair")

type Look = {
	Jacket: Color3,
	Shirt: Color3?, -- nil: the colour one can buy
	Trousers: Color3,
	Shoes: Color3,
	Hair: Color3,
	Long: number, -- pieces of each strand of hair
	Fringe: boolean?,
	Plain: boolean?, -- no cow on the jacket, no bell
}

local OWN: Look = {
	Jacket = Color3.fromRGB(240, 226, 200),
	Trousers = Color3.fromRGB(74, 100, 148),
	Shoes = Color3.fromRGB(250, 248, 242),
	Hair = Color3.fromRGB(238, 204, 128),
	Long = 4,
}
-- Her mother: a black cardigan over something light, darker blond hair down to the chin, and a fringe.
local MOTHER: Look = {
	Jacket = Color3.fromRGB(52, 46, 58),
	Shirt = Color3.fromRGB(236, 226, 210),
	Trousers = Color3.fromRGB(84, 76, 92),
	Shoes = Color3.fromRGB(98, 66, 54),
	Hair = Color3.fromRGB(206, 170, 112),
	Long = 1,
	Fringe = true,
	Plain = true,
}
local WHITE = Color3.fromRGB(250, 248, 242)
local BRASS = Color3.fromRGB(248, 196, 88)
local STRAP = Color3.fromRGB(140, 60, 50)
local BLACK = Color3.fromRGB(42, 38, 48)
local PINK = Color3.fromRGB(246, 176, 178)
local MOUTH = Color3.fromRGB(196, 96, 98)
local IRIS = Color3.fromRGB(66, 112, 150)
local METAL, FABRIC = Enum.Material.Metal, Enum.Material.Fabric
local SLIM = { UpperArm = 0.86, LowerArm = 0.84, Hand = 0.72, UpperLeg = 0.86, LowerLeg = 0.82, Foot = 0.8 }

local at, turn = CFrame.new, Build.turn

local Costume = {}

Costume.Skin = { 246, 210, 184 }
Costume.Piece = "Knight"

local function dress(model: Model, maid: ClientTypes.Maid, main: Color3, look: Look): { [string]: Instance }
	local limbs = model :: any
	local pieces: { [string]: Instance } = {}
	local JACKET, JEANS, TRAINERS, HAIR = look.Jacket, look.Trousers, look.Shoes, look.Hair
	local hoodie = look.Shirt or main
	local shade, seam = Build.darker(hoodie, 0.18), Build.darker(JACKET, 0.16)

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
			Reflectance = if material == METAL then 0.12 else 0,
		})
		part.Parent = model
		Build.weld(to, part)
		if name then
			pieces[name] = part
		end
		return part
	end
	local v = Vector3.new

	for _, side in { "Left", "Right" } do
		for name, share in SLIM :: { [string]: number } do
			local limb = limbs[side .. name] :: BasePart
			limb.Size = v(limb.Size.X * share, limb.Size.Y, limb.Size.Z * share)
		end
		limbs[side .. "UpperArm"].Color, limbs[side .. "LowerArm"].Color = JACKET, JACKET
		limbs[side .. "UpperLeg"].Color, limbs[side .. "LowerLeg"].Color = JEANS, JEANS
		limbs[side .. "Foot"].Color = TRAINERS
	end
	local waist = limbs.LowerTorso :: BasePart
	waist.Size = v(waist.Size.X * 0.88, waist.Size.Y, waist.Size.Z * 0.94)
	limbs.UpperTorso.Color, limbs.LowerTorso.Color = hoodie, JEANS

	-- The hoodie: a pocket, two cords, the hem under the jacket and the hood on her back.
	add("UpperTorso", v(0.96, 0.44, 0.08), at(0, -0.42, -0.54), shade, FABRIC)
	add("UpperTorso", v(1.9, 0.24, 1.08), at(0, -0.72, 0), shade, FABRIC)
	add("UpperTorso", v(1.1, 0.24, 0.9), at(0, 0.76, -0.06) * turn(8, 0, 0), hoodie, FABRIC, "Collar")
	add("UpperTorso", v(1.62, 0.56, 0.36), at(0, 0.5, 0.64) * turn(-14, 0, 0), hoodie, FABRIC, "Hood")
	for side = -1, 1, 2 do
		add("UpperTorso", v(0.06, 0.52, 0.06), at(0.2 * side, 0.34, -0.57) * turn(0, 0, 3 * side), TRAINERS)
		add("UpperTorso", v(0.09, 0.09, 0.09), at(0.215 * side, 0.06, -0.57), BRASS, METAL)
	end

	-- The jacket is shorter than the hoodie and open: two fronts, two sides, a back, a turned-down collar.
	for side = -1, 1, 2 do
		add("UpperTorso", v(0.5, 1.28, 0.12), at(0.74 * side, 0.12, -0.54) * turn(0, 0, -3 * side), JACKET, FABRIC)
		add("UpperTorso", v(0.12, 1.28, 1.12), at(1.0 * side, 0.12, 0), JACKET, FABRIC)
		add("UpperTorso", v(0.36, 0.46, 0.1), at(0.5 * side, 0.58, -0.62) * turn(0, 0, 24 * side), seam, FABRIC)
		add("UpperTorso", v(0.05, 1.2, 0.05), at(0.5 * side, 0.02, -0.6) * turn(0, 0, -3 * side), BRASS, METAL)
		add("UpperTorso", v(0.34, 0.08, 0.05), at(0.78 * side, -0.16, -0.61), seam, FABRIC)
	end
	add("UpperTorso", v(2.06, 1.28, 0.12), at(0, 0.12, 0.54), JACKET, FABRIC)
	add("UpperTorso", v(2.12, 0.14, 1.2), at(0, -0.5, 0.02), seam, FABRIC, "Hem")
	add("UpperTorso", v(0.92, 0.3, 0.05), at(0, -0.5, -0.62), hoodie, FABRIC) -- the hem is open in front, too

	if not look.Plain then
		-- The cow on her jacket: a face as big as a coin.
		local badge = at(-0.74, 0.26, -0.63)
		add("UpperTorso", v(0.36, 0.34, 0.05), badge, WHITE, nil, "Badge")
		add("UpperTorso", v(0.13, 0.2, 0.06), badge * at(-0.115, 0.06, 0), BLACK)
		add("UpperTorso", v(0.24, 0.13, 0.07), badge * at(0, -0.12, 0), PINK)
		for side = -1, 1, 2 do
			add("UpperTorso", v(0.14, 0.08, 0.05), badge * at(0.23 * side, 0.1, 0), BLACK)
			add("UpperTorso", v(0.05, 0.05, 0.07), badge * at(0.07 * side, 0.05, 0), if side < 0 then WHITE else BLACK)
		end
	end

	add("LowerTorso", v(1.8, 0.14, 1.02), at(0, 0.06, 0), Build.darker(STRAP, 0.2), Enum.Material.Leather)
	add("LowerTorso", v(0.24, 0.2, 0.06), at(0, 0.06, -0.53), BRASS, METAL)

	for _, sideName in { "Left", "Right" } do
		-- Sleeves pushed up with the hoodie showing; jeans turned up over the trainers.
		add(`{sideName}LowerArm`, v(0.92, 0.2, 0.92), at(0, -0.12, 0), seam, FABRIC)
		add(`{sideName}LowerArm`, v(0.86, 0.24, 0.86), at(0, -0.34, 0), hoodie, FABRIC)
		add(`{sideName}LowerLeg`, v(0.9, 0.2, 0.9), at(0, -0.5, 0), Build.lighter(JEANS, 0.4), FABRIC)
		add(`{sideName}Foot`, v(0.84, 0.34, 1.24), at(0, 0.04, -0.12), TRAINERS)
		add(`{sideName}Foot`, v(0.9, 0.12, 1.32), at(0, -0.14, -0.12), hoodie)
		add(`{sideName}Foot`, v(0.5, 0.06, 0.34), at(0, 0.23, -0.34) * turn(-12, 0, 0), Build.darker(TRAINERS, 0.2))
	end

	if not look.Plain then
		-- The bell: a loop of leather out of her fist, and a kilo of brass at the end of it.
		add("RightHand", v(0.42, 0.18, 0.5), at(0, -0.06, 0), STRAP, Enum.Material.Leather, "BellGrip")
		add("RightHand", v(0.12, 0.72, 0.34), at(0, -0.52, 0), STRAP, Enum.Material.Leather, "BellStrap")
		add("RightHand", v(0.66, 0.24, 0.6), at(0, -0.94, 0), BRASS, METAL, "BellTop")
		add("RightHand", v(0.86, 0.6, 0.78), at(0, -1.3, 0), BRASS, METAL, "Bell")
		add("RightHand", v(1.08, 0.2, 0.98), at(0, -1.66, 0), BRASS, METAL, "BellRim")
		add("RightHand", v(0.9, 0.12, 0.82), at(0, -1.06, 0), hoodie, FABRIC, "BellBand")
		add("RightHand", v(0.26, 0.26, 0.26), at(0, -1.82, 0), BLACK, METAL, "BellClapper", "Ball")
	end

	-- Hair: a cap with a parting, two halves that fall to the sides, and Hair for all that hangs.
	local light = Build.lighter(HAIR, 0.16)
	add("Head", v(1.36, 0.94, 1.16), at(0, 0.27, 0.16), HAIR, nil, nil, "Ball")
	add("Head", v(1.2, 0.24, 1.16), at(0, 0.56, 0.04), HAIR)
	add("Head", v(1.22, 0.9, 0.5), at(0, 0.02, 0.44), HAIR)
	for side = -1, 1, 2 do
		add("Head", v(0.6, 0.24, 0.24), at(0.31 * side, 0.5, -0.5) * turn(14, 0, -30 * side), HAIR)
		add("Head", v(0.32, 0.4, 0.2), at(0.53 * side, 0.26, -0.44) * turn(6, 0, -14 * side), light)
		add("Head", v(0.22, 0.72, 0.72), at(0.59 * side, 0.12, 0.06), HAIR)
	end
	add("Head", v(0.05, 0.05, 0.9), at(0, 0.69, -0.02), Build.darker(HAIR, 0.22)) -- the parting
	if look.Fringe then
		add("Head", v(1.16, 0.26, 0.16), at(0, 0.36, -0.6) * turn(-8, 0, 0), HAIR)
		add("Head", v(0.5, 0.2, 0.1), at(-0.26, 0.3, -0.68) * turn(-8, 0, 5), light)
	end
	Hair.grow(model, HAIR, look.Long)

	for name, part in
		Face.build(model, {
			Brow = Build.darker(HAIR, 0.3),
			BrowWidth = 0.88,
			BrowHeight = 0.7,
			BrowTilt = -4,
			Iris = IRIS,
			EyeWidth = 1.1,
			Mouth = MOUTH,
			MouthWidth = 1.12,
			Calm = nil,
		})
	do
		pieces[name] = part
	end
	-- A line over each open eye, and while her face is calm the corners of a smile: she is never quite without one.
	local head = limbs.Head :: BasePart
	local corners = {}
	for side = -1, 1, 2 do
		corners[side] = add(
			"Head",
			v(0.09, 0.04, 0.05),
			CFrame.Angles(0, -0.27 * side, 0) * at(0, -0.245, -0.63) * turn(0, 0, 34 * side),
			MOUTH
		)
		add("Head", v(0.12, 0.05, 0.05), CFrame.Angles(0, -0.62 * side, 0) * at(0, -0.12, -0.61), PINK)
	end
	local function draw()
		for _, corner in corners do
			corner.Transparency = if head:GetAttribute("Face") == "Calm" then 0 else 1
		end
	end
	draw()
	maid:Connect(head:GetAttributeChangedSignal("Face"), draw)

	Hair.wear(model, maid)
	return pieces
end

function Costume.Dress(model: Model, maid: ClientTypes.Maid, colors: ClientTypes.CostumeColors): { [string]: Instance }
	local pieces = dress(model, maid, colors.Main, OWN)
	Company.wear(model, maid, colors.Main)
	return pieces
end

-- A limb hangs on a joint, of the old kind or of the new one (Anim/Rig); what is worn is welded.
local function isLimb(part: Instance): boolean
	return part:FindFirstChildWhichIsA("Motor6D") ~= nil or part:FindFirstChildWhichIsA("AnimationConstraint") ~= nil
end

-- Her mother out of a mannequin of herself: off with everything that isn't body, and on with other things.
function Costume.mother(model: Model, maid: ClientTypes.Maid)
	model:SetAttribute("Alone", true)
	for _, item in model:GetChildren() do
		if item:IsA("BasePart") and item.Name ~= "HumanoidRootPart" and not isLimb(item) then
			item:Destroy()
		end
	end
	dress(model, maid, WHITE, MOTHER)
end

-- Away with something she carries, or back with it.
function Costume.bell(body: ClientTypes.Body, on: boolean)
	for name, piece in body.Costume do
		if string.sub(name, 1, 4) == "Bell" and piece:IsA("BasePart") then
			piece.LocalTransparencyModifier = if on then 0 else 1
		end
	end
end

-- In other people's scenes she stands on her own feet: their stage has no cow, and nobody sits on nothing.
function Costume.Double(double: ClientTypes.Body)
	double.Model:SetAttribute("Style", nil)
end

return Costume

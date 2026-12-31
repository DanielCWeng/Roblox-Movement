--!strict
-- Props: what Anna and the cow use: the bucket, the churn, the knights that are half cow, the open hand, the things for a picnic.

local Build = require("../../Model/Build")
local Look = require("./Look")
local Pieces = require("../../Model/Pieces")

local WOOD, HOOP = Color3.fromRGB(196, 146, 92), Color3.fromRGB(124, 128, 142)
local TIN, TIN_DARK = Color3.fromRGB(206, 214, 224), Color3.fromRGB(150, 160, 176)
local IVORY = Color3.fromRGB(246, 238, 222)
local METAL, WOODEN = Enum.Material.Metal, Enum.Material.Wood

local at, turn = CFrame.new, Build.turn

local Props = {}

Props.BucketHeight = 1.7
Props.ChurnHeight = 5.2
Props.KnightHeight = 5.4

--[[
	A wooden bucket with two hoops and a handle, full. The piece called Milk is what is left in it: Props.fill lowers it.
]]
function Props.bucket(): Model
	local parts: { BasePart } = {}
	local function add(part: BasePart)
		table.insert(parts, part)
	end
	add(Build.disc(1.9, 0.5, at(0, 0.25, 0), WOOD, { Material = WOODEN }))
	add(Build.disc(2.1, 0.6, at(0, 0.8, 0), WOOD, { Material = WOODEN }))
	add(Build.disc(2.3, 0.6, at(0, 1.36, 0), WOOD, { Material = WOODEN }))
	add(Build.disc(2.06, 0.14, at(0, 0.42, 0), HOOP, { Material = METAL }))
	add(Build.disc(2.36, 0.14, at(0, 1.2, 0), HOOP, { Material = METAL }))
	add(Build.disc(2.0, 0.1, at(0, 1.7, 0), Look.Milk, { Name = "Milk" }))
	for side = -1, 1, 2 do
		add(Build.part("Block", Vector3.new(0.14, 1.1, 0.2), at(1.1 * side, 2.0, 0) * turn(0, 0, 14 * side), HOOP))
	end
	add(Build.part("Block", Vector3.new(1.9, 0.18, 0.24), at(0, 2.56, 0), WOOD, { Material = WOODEN }))
	-- A cow's face on the front, as on her jacket.
	add(Build.part("Block", Vector3.new(0.7, 0.66, 0.1), at(0, 0.84, -1.08), Look.Milk))
	add(Build.part("Block", Vector3.new(0.26, 0.4, 0.12), at(-0.22, 0.96, -1.09), Look.Spot))
	add(Build.part("Block", Vector3.new(0.48, 0.24, 0.14), at(0, 0.62, -1.1), Look.Pink))
	return Build.model("Bucket", parts)
end

-- share: 1 full, 0 empty.
function Props.fill(bucket: Model, share: number)
	local milk = bucket:FindFirstChild("Milk") :: BasePart?
	if milk then
		Build.move(milk, at(0, 0.5 + 1.2 * share, 0) * turn(0, 0, 90))
		milk.Transparency = if share <= 0 then 1 else 0
	end
end

-- A milk churn as tall as she is.
function Props.churn(): Model
	local parts: { BasePart } = {}
	local function ring(width: number, height: number, y: number, color: Color3)
		table.insert(parts, Build.disc(width, height, at(0, y, 0), color, { Material = METAL, Reflectance = 0.1 }))
	end
	ring(3.2, 0.3, 0.15, TIN_DARK)
	ring(3.0, 2.9, 1.6, TIN)
	ring(3.1, 0.24, 2.9, TIN_DARK)
	ring(2.6, 0.5, 3.25, TIN)
	ring(2.0, 0.7, 3.8, TIN)
	ring(2.4, 0.3, 4.2, TIN_DARK)
	ring(2.5, 0.4, 4.55, Look.Sky)
	ring(1.1, 0.4, 4.95, TIN_DARK)
	for side = -1, 1, 2 do
		table.insert(
			parts,
			Build.part("Block", Vector3.new(0.3, 1.0, 0.36), at(1.5 * side, 3.5, 0) * turn(0, 0, 24 * side), TIN_DARK)
		)
	end
	table.insert(parts, Build.part("Block", Vector3.new(1.5, 1.1, 0.12), at(0, 1.8, -1.5), Look.Sky))
	table.insert(parts, Build.part("Block", Vector3.new(1.1, 0.2, 0.14), at(0, 1.8, -1.52), Look.Milk))
	return Build.model("Churn", parts)
end

-- A knight of the set, with spots, a bell and a tail: somebody has been standing in the wrong field.
function Props.knight(color: Color3?): Model
	local model = Pieces.piece("Knight", Props.KnightHeight, { Color = IVORY })
	local limb = model.PrimaryPart :: BasePart
	local h = Props.KnightHeight
	local function add(size: Vector3, where: CFrame, paint: Color3, material: Enum.Material?)
		local part = Build.part("Block", size, limb.CFrame * where, paint, { Material = material })
		part.Parent = model
		Build.weld(limb, part)
	end
	local v = Vector3.new
	add(v(1.3, 0.8, 0.9), at(-0.2, h * 0.52, 0.3) * turn(20, 0, 8), Look.Spot)
	add(v(1.24, 0.7, 0.7), at(0.2, h * 0.36, -0.3) * turn(-14, 0, -6), Look.Spot)
	add(v(1.1, 0.6, 0.7), at(0.1, h * 0.8, 0.2) * turn(12, 0, 4), Look.Spot)
	add(v(1.5, 0.2, 1.5), at(0, h * 0.44, -0.1) * turn(16, 0, 0), color or Look.Sky)
	add(v(0.5, 0.5, 0.44), at(0, h * 0.36, -1.0), Look.Brass, METAL)
	add(v(0.62, 0.14, 0.56), at(0, h * 0.31, -1.0), Look.Brass, METAL)
	return model
end

-- An open hand, palm to the front, as big as a face. For whoever has just been knocked down.
function Props.hand(): Model
	local parts: { BasePart } = {}
	local skin = Color3.fromRGB(250, 218, 192)
	local v = Vector3.new
	table.insert(parts, Build.part("Block", v(1.0, 0.95, 0.3), at(0, 0, 0), skin))
	for i = 0, 3 do
		local x = -0.375 + i * 0.25
		local tall = ({ 0.68, 0.82, 0.78, 0.58 })[i + 1]
		table.insert(
			parts,
			Build.part("Block", v(0.21, tall, 0.26), at(x, 0.46 + tall / 2, 0) * turn(0, 0, (1.5 - i) * 4), skin)
		)
	end
	table.insert(parts, Build.part("Block", v(0.24, 0.7, 0.26), at(0.66, 0.14, -0.04) * turn(0, 0, -42), skin))
	table.insert(parts, Build.part("Block", v(1.06, 0.4, 0.4), at(0, -0.62, 0), Look.Sky))
	table.insert(parts, Build.part("Block", v(1.14, 0.18, 0.46), at(0, -0.84, 0), Color3.fromRGB(240, 226, 200)))
	return Build.model("Hand", parts)
end

function Props.heart(color: Color3): Model
	local v = Vector3.new
	return Build.model("Heart", {
		Build.part("Block", v(0.62, 0.62, 0.3), turn(0, 0, 45), color),
		Build.part("Block", v(0.62, 0.62, 0.3), at(-0.24, 0.24, 0) * turn(0, 0, 45), color),
		Build.part("Block", v(0.62, 0.62, 0.3), at(0.24, 0.24, 0) * turn(0, 0, 45), color),
	})
end

-- A brush for a cow, with a handle.
function Props.brush(): Model
	local v = Vector3.new
	return Build.model("Brush", {
		Build.part("Block", v(0.44, 0.24, 1.1), at(0, 0, 0), WOOD, { Material = WOODEN }),
		Build.part("Block", v(0.38, 0.26, 0.96), at(0, -0.24, 0), Color3.fromRGB(240, 226, 180)),
		Build.part("Block", v(0.2, 0.2, 0.9), at(0, 0.04, 0.9), WOOD, { Material = WOODEN }),
	})
end

-- A bun with sugar on it, rolled up the way they do it at home.
function Props.bun(): Model
	local dough, dark = Color3.fromRGB(222, 164, 96), Color3.fromRGB(146, 90, 54)
	local parts = {
		Build.disc(1.0, 0.44, at(0, 0.22, 0), dough),
		Build.disc(0.72, 0.5, at(0, 0.25, 0), dark),
		Build.disc(0.56, 0.54, at(0, 0.27, 0), dough),
		Build.disc(0.24, 0.58, at(0, 0.29, 0), dark),
	}
	for i = 1, 6 do
		local a = i / 6 * math.pi * 2
		table.insert(
			parts,
			Build.part("Block", Vector3.one * 0.1, at(math.cos(a) * 0.32, 0.54, math.sin(a) * 0.32), Look.Milk)
		)
	end
	return Build.model("Bun", parts)
end

-- A chequered blanket. width: studs along each side.
function Props.blanket(width: number): Model
	local parts = {
		Build.part(
			"Block",
			Vector3.new(width, 0.08, width),
			at(0, 0.04, 0),
			Look.Milk,
			{ Material = Enum.Material.Fabric }
		),
	}
	local square = width / 6
	for i = 0, 5 do
		for j = 0, 5 do
			if (i + j) % 2 == 0 then
				table.insert(
					parts,
					Build.part(
						"Block",
						Vector3.new(square, 0.04, square),
						at((i - 2.5) * square, 0.08, (j - 2.5) * square),
						Look.Sky,
						{ Material = Enum.Material.Fabric }
					)
				)
			end
		end
	end
	return Build.model("Blanket", parts)
end

return Props

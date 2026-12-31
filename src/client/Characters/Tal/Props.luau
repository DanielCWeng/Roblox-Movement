--!strict
--[[
	Props: what Tal brings along: the box with a bow, the hippopotamus, a cape with nobody in it, and glasses that are too big. Used by his
	moves, his scenes and his emotes. Every model's pivot is at its feet or its middle, as said at each of them, and looks to -z.
]]

local Build = require("../../Model/Build")
local Look = require("./Look")

local at, turn = CFrame.new, Build.turn
local BOARD_GREEN = Color3.fromRGB(30, 74, 64)

local HIDE = Color3.fromRGB(146, 118, 134)
local HIDE_DARK = Color3.fromRGB(112, 86, 104)
local MUZZLE = Color3.fromRGB(176, 142, 152)
local GUMS = Color3.fromRGB(208, 104, 116)
local TOOTH = Color3.fromRGB(248, 242, 222)
local INK = Color3.fromRGB(26, 20, 26)

export type Hippo = {
	Model: Model,
	-- where: the middle of its neck at the height of the mud, looking where it looks. gape: 0 shut to 1 as wide as it goes.
	Place: (where: CFrame, gape: number) -> (),
}

local Props = {}

-- A chessboard-paper box with an ember bow. Pivot in its middle.
function Props.present(side: number): Model
	local parts = {}
	local function add(size: Vector3, where: CFrame, color: Color3, isLit: boolean?)
		table.insert(
			parts,
			Build.part("Block", size * side, where.Rotation + where.Position * side, color, {
				Material = if isLit then Enum.Material.Neon else nil,
				Shadow = false,
			})
		)
	end
	add(Vector3.new(1, 0.8, 1), CFrame.identity, Look.Paper)
	add(Vector3.new(1.1, 0.24, 1.1), at(0, 0.44, 0), BOARD_GREEN)
	add(Vector3.new(0.22, 1.02, 1.14), at(0, 0.02, 0), Look.Ember, true)
	add(Vector3.new(1.14, 1.02, 0.22), at(0, 0.02, 0), Look.Ember, true)
	for way = -1, 1, 2 do
		add(Vector3.new(0.5, 0.3, 0.16), at(0.26 * way, 0.74, 0) * turn(0, 0, 28 * way), Look.Ember, true)
		add(Vector3.new(0.4, 0.4, 0.05), at(0.52 * way, 0.02, 0.52 * way) * turn(0, 0, 0), BOARD_GREEN)
	end
	return Build.model("Present", parts)
end

--[[
	The hippopotamus. Head, neck and two small ears; the rest of it is under the mud and nobody asks. About 5 studs from the mud to
	the ears at scale 1. It looks bored, whatever happens.
]]
function Props.hippo(scale: number): Hippo
	local skull, jaw = {}, {}
	local function add(
		list: { BasePart },
		shape: Build.Shape,
		size: Vector3,
		where: CFrame,
		color: Color3,
		isShaded: boolean?
	)
		table.insert(
			list,
			Build.part(
				shape,
				size * scale,
				where.Rotation + where.Position * scale,
				color,
				{ Shadow = isShaded == true }
			)
		)
	end
	-- The upper half, seen from the joint of the jaws.
	add(skull, "Ball", Vector3.new(4.2, 3.6, 4), at(0, 0.9, 1.1), HIDE, true)
	add(skull, "Block", Vector3.new(2.9, 1.5, 3), at(0, 1.1, -1.2), HIDE, true)
	add(skull, "Ball", Vector3.new(4, 2.3, 2.6), at(0, 1.15, -3), MUZZLE, true)
	add(skull, "Block", Vector3.new(2.7, 0.14, 3), at(0, 0.36, -1.7), GUMS)
	for side = -1, 1, 2 do
		add(skull, "Ball", Vector3.new(0.5, 0.34, 0.5), at(0.85 * side, 2.18, -3.3), INK)
		add(skull, "Ball", Vector3.new(1.15, 1.15, 1.1), at(1.15 * side, 2.35, 0), HIDE)
		add(skull, "Ball", Vector3.new(0.86, 0.86, 0.6), at(1.3 * side, 2.45, -0.36), TOOTH)
		add(skull, "Ball", Vector3.new(0.36, 0.42, 0.3), at(1.34 * side, 2.38, -0.58), INK)
		add(
			skull,
			"Block",
			Vector3.new(1.02, 0.5, 0.7),
			at(1.3 * side, 2.78, -0.34) * turn(-12, 0, -6 * side),
			HIDE_DARK
		)
		add(skull, "Ball", Vector3.new(0.75, 0.95, 0.45), at(1.55 * side, 2.9, 1.2) * turn(0, 0, -30 * side), HIDE_DARK)
		add(skull, "Block", Vector3.new(0.42, 0.5, 0.42), at(0.8 * side, 0.2, -3.5), TOOTH)
	end
	add(jaw, "Block", Vector3.new(2.8, 0.8, 3.2), at(0, -0.4, -1.4), HIDE, true)
	add(jaw, "Ball", Vector3.new(3.4, 1.5, 2.3), at(0, -0.4, -2.9), MUZZLE, true)
	add(jaw, "Block", Vector3.new(2.3, 0.16, 3), at(0, 0.06, -1.6), GUMS)
	for side = -1, 1, 2 do
		add(jaw, "Block", Vector3.new(0.5, 1, 0.5), at(1.05 * side, 0.5, -3.1) * turn(0, 0, -6 * side), TOOTH)
		add(jaw, "Block", Vector3.new(0.34, 0.5, 0.34), at(0.36 * side, 0.3, -3.4), TOOTH)
	end
	-- The neck stays where it is while the head goes back.
	local neck = {}
	add(neck, "Ball", Vector3.new(4.6, 6.4, 4.4), at(0, -2.2, 1.6), HIDE_DARK, true)

	local model = Instance.new("Model")
	model.Name = "Hippo"
	local upper, lower, body = Build.model("Skull", skull), Build.model("Jaw", jaw), Build.model("Neck", neck)
	upper.Parent, lower.Parent, body.Parent = model, model, model
	return {
		Model = model,
		Place = function(where, gape)
			local joint = where * CFrame.new(0, 2.4 * scale, 0)
			body:PivotTo(joint)
			upper:PivotTo(joint * CFrame.new(0, 0, 0.6 * scale) * CFrame.Angles(math.rad(62 * gape - 4), 0, 0))
			lower:PivotTo(joint * CFrame.new(0, 0, 0.6 * scale) * CFrame.Angles(math.rad(-26 * gape - 4), 0, 0))
		end,
	}
end

export type Empty = {
	Model: Model,
	-- feet: where he stood. fall: 0 as if he were in it, 1 flat on the floor. open: how far its sides stand out.
	Place: (feet: CFrame, fall: number, open: number, t: number) -> (),
}

local ROUND, ROWS = 8, 4
local TALL = 4.3

-- His cape, standing up with nobody in it.
function Props.emptyCape(isHot: boolean?): Empty
	local plates: { { Part: BasePart, Column: number, Row: number } } = {}
	local model = Instance.new("Model")
	model.Name = "EmptyCape"
	local high = TALL / ROWS
	for column = 1, ROUND do
		for row = 1, ROWS do
			local isLight = (column + row) % 2 == 0
			local part = Build.part(
				"Block",
				Vector3.new(0.6 + row * 0.24, high * 1.04, 0.09),
				CFrame.identity,
				if row == ROWS and isHot then Look.Ember elseif isLight then Look.Paper else Look.Ink,
				{ Anchored = true, Material = if row == ROWS and isHot then Enum.Material.Neon else nil }
			)
			part.Parent = model
			table.insert(plates, { Part = part, Column = column, Row = row })
		end
	end
	local collar = {}
	for side = -1, 1, 2 do
		for i, color in { Look.Ink, Look.Ember } do
			local part = Build.part("Block", Vector3.new(0.09, 0.85, 0.85), CFrame.identity, color, { Anchored = true })
			part.Parent = model
			table.insert(collar, { Part = part, Side = side, In = (i - 1) * 0.08 })
		end
	end
	return {
		Model = model,
		Place = function(feet, fall, open, t)
			local stands = 1 - fall
			for _, plate in plates do
				local share = (plate.Row - 0.5) / ROWS -- from the shoulders down
				local round = (plate.Column - 0.5) / ROUND * math.pi * 2
				local breath = math.sin(t * 4 + plate.Column * 1.7) * 0.05
				local out = 0.55 + share * (0.75 + open * 1.5) + breath + fall * share * 2
				local up = (1 - share) * TALL * stands + 0.12 + 0.05 * plate.Row
				plate.Part.CFrame = feet
					* CFrame.Angles(0, round, 0)
					* CFrame.new(0, up, -out)
					* CFrame.Angles(math.rad((9 + open * 22) * stands + 84 * fall), 0, 0)
			end
			for _, wing in collar do
				wing.Part.CFrame = feet
					* CFrame.new((0.5 - wing.In) * wing.Side, TALL * stands + 0.55, 0.1)
					* CFrame.Angles(math.rad(80 * fall), 0, math.rad(-16 * wing.Side))
			end
		end,
	}
end

-- What champions have on their heads, in stories. Pivot in the middle of its rim.
function Props.crown(): Model
	local parts =
		{ Build.disc(1.02, 0.24, CFrame.identity, Look.Brass), Build.disc(0.9, 0.26, at(0, 0.01, 0), Look.Fir) }
	for i = 0, 5 do
		local turned = turn(0, i * 60, 0)
		local size = Vector3.new(0.3, if i % 2 == 0 then 0.5 else 0.36, 0.1)
		table.insert(parts, Build.part("Block", size, turned * at(0, 0.28, -0.47), Look.Brass))
		local stone = turned * at(0, 0.3 + size.Y / 2, -0.47)
		table.insert(
			parts,
			Build.part("Ball", Vector3.one * 0.17, stone, Look.Ember, { Material = Enum.Material.Neon })
		)
	end
	return Build.model("Crown", parts)
end

-- Dark glasses. Pivot between the lenses, which look to -z. wide: from hinge to hinge.
function Props.glasses(wide: number): Model
	local parts = {}
	local function add(size: Vector3, where: CFrame, color: Color3, glows: number?)
		table.insert(
			parts,
			Build.part("Block", size * wide, where.Rotation + where.Position * wide, color, {
				Reflectance = glows or 0,
				Shadow = false,
			})
		)
	end
	for side = -1, 1, 2 do
		add(
			Vector3.new(0.42, 0.3, 0.05),
			at(0.25 * side, -0.02, 0) * turn(0, 0, -4 * side),
			Color3.fromRGB(24, 22, 30),
			0.12
		)
		add(Vector3.new(0.05, 0.05, 0.62), at(0.49 * side, 0.08, 0.32), INK)
		add(
			Vector3.new(0.13, 0.03, 0.06),
			at(0.32 * side, 0.06, -0.005) * turn(0, 0, 40),
			Color3.fromRGB(236, 240, 248)
		)
	end
	add(Vector3.new(1.02, 0.07, 0.07), at(0, 0.12, 0), INK)
	return Build.model("Glasses", parts)
end

return Props

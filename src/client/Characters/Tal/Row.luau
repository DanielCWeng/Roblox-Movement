--!strict
--[[
	Row: the watch chain across his waistcoat with the four small pieces on it. What he has given away isn't on it: the attribute
	`Row` of his model says which ones ("0" at home, "1" lies somewhere, "2" somebody took it), Core/GiftRow writes it.
]]

local Build = require("../../Model/Build")
local ClientTypes = require("../../ClientTypes")

type Block = { Shape: Build.Shape, Size: Vector3, At: CFrame, IsDark: boolean? }

local at, turn = CFrame.new, Build.turn

-- Small ones, a head and a foot each: on the chain nobody could see more.
local FOOT: Block = { Shape = "Cylinder", Size = Vector3.new(0.09, 0.3, 0.3), At = at(0, -0.2, 0) * turn(0, 0, 90) }
local SHAPES: { { Block } } = {
	{
		FOOT,
		{ Shape = "Cylinder", Size = Vector3.new(0.18, 0.14, 0.14), At = at(0, -0.08, 0) * turn(0, 0, 90) },
		{ Shape = "Ball", Size = Vector3.one * 0.22, At = at(0, 0.07, 0) },
	},
	{
		FOOT,
		{ Shape = "Block", Size = Vector3.new(0.17, 0.34, 0.16), At = at(0.02, -0.02, 0) * turn(0, 0, 14) },
		{ Shape = "Block", Size = Vector3.new(0.28, 0.14, 0.16), At = at(-0.09, 0.13, 0) * turn(0, 0, 18) },
	},
	{
		FOOT,
		{ Shape = "Ball", Size = Vector3.new(0.2, 0.38, 0.2), At = at(0, 0.02, 0) },
		{
			Shape = "Block",
			Size = Vector3.new(0.05, 0.16, 0.08),
			At = at(0.03, 0.07, -0.07) * turn(0, 0, -35),
			IsDark = true,
		},
	},
	{
		FOOT,
		{ Shape = "Cylinder", Size = Vector3.new(0.24, 0.19, 0.19), At = at(0, -0.05, 0) * turn(0, 0, 90) },
		{ Shape = "Block", Size = Vector3.new(0.28, 0.13, 0.22), At = at(0, 0.12, 0) },
	},
}
local PLACES = { -0.63, -0.22, 0.22, 0.63 }
local HEIGHT, SAGS, OUT = -0.42, 0.16, -0.72 -- on the upper body

local Row = {}

local function draw(model: Model, pieces: { { BasePart } })
	local row = model:GetAttribute("Row")
	local text = if type(row) == "string" then row else ""
	for i, blocks in pieces do
		local isHome = string.sub(text, i, i) ~= "1" and string.sub(text, i, i) ~= "2"
		for _, block in blocks do
			block.LocalTransparencyModifier = if isHome then 0 else 1
		end
	end
end

function Row.wear(
	model: Model,
	parent: Instance,
	colors: ClientTypes.CostumeColors,
	brass: Color3,
	maid: ClientTypes.Maid
)
	local torso = (model :: any).UpperTorso :: BasePart
	local function add(block: Block, where: CFrame, color: Color3, material: Enum.Material?): BasePart
		local part =
			Build.part(block.Shape, block.Size, torso.CFrame * where * block.At, color, { Material = material })
		part.Parent = parent
		Build.weld(torso, part)
		return part
	end
	local function high(x: number): number
		return HEIGHT + 0.3 - SAGS * (1 - (x / 0.85) ^ 2)
	end
	local ends = { -0.85, -0.42, 0, 0.42, 0.85 }
	for i = 1, #ends - 1 do
		local a, b = ends[i], ends[i + 1]
		local rise = high(b) - high(a)
		add(
			{
				Shape = "Block",
				Size = Vector3.new(math.sqrt((b - a) ^ 2 + rise ^ 2) + 0.03, 0.055, 0.055),
				At = CFrame.identity,
			},
			at((a + b) / 2, (high(a) + high(b)) / 2, OUT) * CFrame.Angles(0, 0, math.atan2(rise, b - a)),
			brass,
			Enum.Material.Metal
		)
	end
	local pieces: { { BasePart } } = {}
	for i, shape in SHAPES do
		pieces[i] = {}
		for _, block in shape do
			local where = at(PLACES[i], high(PLACES[i]) - 0.25, OUT)
			table.insert(pieces[i], add(block, where, if block.IsDark then colors.Ink else colors.Accent))
		end
	end
	draw(model, pieces)
	maid:Connect(model:GetAttributeChangedSignal("Row"), function()
		draw(model, pieces)
	end)
end

return Row

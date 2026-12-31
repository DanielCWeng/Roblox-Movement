--!strict
--[[
	TablePieces: chess pieces as large as a hand, for boards one walks past. Four or five parts each instead of the twenty of
	Model/Pieces, because there are sixty of them in one room; what tells them apart is the head.
]]

local Build = require("./Build")

type Head = { Shape: string, Size: Vector3, At: number, Lean: number?, Trim: boolean? }

local FOOT, COLLAR = { Wide = 0.56, Tall = 0.12 }, { Wide = 0.4, Tall = 0.05 }
-- Everything as a share of the height. Trunk: how high and how wide. At: the middle of the part over the board.
local KINDS: { [string]: { Trunk: { number }, Heads: { Head } } } = {
	King = {
		Trunk = { 0.66, 0.26 },
		Heads = {
			{ Shape = "Disc", Size = Vector3.new(0.34, 0.16, 0.34), At = 0.78 },
			{ Shape = "Block", Size = Vector3.new(0.07, 0.16, 0.07), At = 0.93, Trim = true },
			{ Shape = "Block", Size = Vector3.new(0.18, 0.06, 0.07), At = 0.94, Trim = true },
		},
	},
	Queen = {
		Trunk = { 0.68, 0.24 },
		Heads = {
			{ Shape = "Disc", Size = Vector3.new(0.4, 0.14, 0.4), At = 0.79 },
			{ Shape = "Ball", Size = Vector3.one * 0.2, At = 0.92, Trim = true },
		},
	},
	Bishop = {
		Trunk = { 0.6, 0.24 },
		Heads = {
			{ Shape = "Ball", Size = Vector3.one * 0.34, At = 0.79 },
			{ Shape = "Ball", Size = Vector3.one * 0.12, At = 0.97, Trim = true },
		},
	},
	Knight = {
		Trunk = { 0.42, 0.34 },
		Heads = {
			{ Shape = "Block", Size = Vector3.new(0.24, 0.5, 0.28), At = 0.68 },
			{ Shape = "Block", Size = Vector3.new(0.22, 0.2, 0.46), At = 0.82, Lean = -24 },
		},
	},
	Rook = { Trunk = { 0.62, 0.36 }, Heads = { { Shape = "Disc", Size = Vector3.new(0.5, 0.28, 0.5), At = 0.85 } } },
	Pawn = { Trunk = { 0.56, 0.24 }, Heads = { { Shape = "Ball", Size = Vector3.one * 0.42, At = 0.78 } } },
}

local LOOK = { Shadow = false, Material = Enum.Material.SmoothPlastic }

local TablePieces = {}

local function disc(wide: number, tall: number, middle: number, color: Color3): BasePart
	return Build.part(
		"Cylinder",
		Vector3.new(tall, wide, wide),
		CFrame.new(0, middle, 0) * Build.turn(0, 0, 90),
		color,
		LOOK
	)
end

-- Its foot is the pivot; a knight looks along -z.
function TablePieces.new(kind: string, height: number, color: Color3, trim: Color3): Model
	local plan = KINDS[kind]
	local high, wide = plan.Trunk[1], plan.Trunk[2]
	local parts = {
		disc(FOOT.Wide * height, FOOT.Tall * height, FOOT.Tall / 2 * height, color),
		disc(wide * height, (high - FOOT.Tall) * height, (high + FOOT.Tall) / 2 * height, color),
	}
	if kind ~= "Knight" then
		table.insert(parts, disc(COLLAR.Wide * height, COLLAR.Tall * height, high * height, trim))
	end
	for _, head in plan.Heads do
		local own = if head.Trim then trim else color
		if head.Shape == "Disc" then
			table.insert(parts, disc(head.Size.X * height, head.Size.Y * height, head.At * height, own))
		else
			local forward = if head.Lean then -0.08 * height else 0
			local at = CFrame.new(0, head.At * height, forward) * Build.turn(head.Lean or 0, 0, 0)
			table.insert(parts, Build.part(head.Shape :: any, head.Size * height, at, own, LOOK))
		end
	end
	return Build.model(kind, parts)
end

return TablePieces

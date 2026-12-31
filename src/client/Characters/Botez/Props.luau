--!strict
--[[
	Props: what the sisters use. The decks, the cards, the two signs, and the queen. No card of ours has a suit or a number:
	they show a tower, a horse or a crown, and nobody can win anything with them.
]]

local Build = require("../../Model/Build")
local Look = require("./Look")
local Pieces = require("../../Model/Pieces")

export type Mark = "Tower" | "Horse" | "Crown"

local CASE, METAL = Color3.fromRGB(46, 42, 60), Color3.fromRGB(186, 190, 204)
local IVORY = Color3.fromRGB(252, 240, 246)
local NEON = Enum.Material.Neon

local at, turn = CFrame.new, Build.turn

local Props = {}

-- The queen is this much taller than they are.
Props.QueenHeight = 9
Props.DeckTop = 2.4

local function draw(
	parts: { BasePart },
	size: Vector3,
	where: CFrame,
	color: Color3,
	material: Enum.Material?,
	name: string?
)
	table.insert(parts, Build.part("Block", size, where, color, { Material = material, Name = name, Shadow = false }))
end

-- A chess piece out of a few strokes, flat on a sheet: middle, scale, and how far out it sits.
local function mark(parts: { BasePart }, kind: Mark, at_: CFrame, s: number, color: Color3)
	local function stroke(x: number, y: number, wide: number, high: number, roll: number?)
		draw(parts, Vector3.new(wide * s, high * s, 0.03), at_ * at(x * s, y * s, 0) * turn(0, 0, roll or 0), color)
	end
	stroke(0, -0.42, 0.72, 0.14) -- the foot, the same for all three
	if kind == "Tower" then
		stroke(0, -0.08, 0.4, 0.56)
		stroke(0, 0.24, 0.62, 0.14)
		for i = -1, 1 do
			stroke(i * 0.235, 0.38, 0.14, 0.18)
		end
	elseif kind == "Horse" then
		stroke(0.1, -0.12, 0.34, 0.54, 10)
		stroke(0.0, 0.18, 0.32, 0.36, 32)
		stroke(-0.2, 0.12, 0.42, 0.2, 24)
		stroke(0.14, 0.42, 0.1, 0.18, -16)
	else
		stroke(0, -0.2, 0.56, 0.24)
		for i = -1, 1 do
			stroke(i * 0.26, 0.12, 0.13, if i == 0 then 0.52 else 0.42, -14 * i)
			stroke(i * 0.33, if i == 0 then 0.42 else 0.34, 0.16, 0.16, 45)
		end
	end
end

-- A card, upright, its face to -z, the pivot in its middle. height in studs.
function Props.card(kind: Mark, height: number, color: Color3?, bothSides: boolean?): Model
	local parts: { BasePart } = {}
	local h, tint = height, color or Look.Pink
	draw(parts, Vector3.new(0.68 * h, h, 0.05), CFrame.identity, Look.Paper)
	draw(parts, Vector3.new(0.6 * h, 0.92 * h, 0.058), at(0, 0, 0), tint)
	draw(parts, Vector3.new(0.55 * h, 0.87 * h, 0.066), at(0, 0, 0), Look.Paper)
	mark(parts, kind, at(0, 0, -0.045), 0.62 * h, Look.Ink)
	if bothSides then
		mark(parts, kind, at(0, 0, 0.045) * turn(0, 180, 0), 0.62 * h, Look.Ink)
	else
		-- The back: four fields of a board. Never a square on its corner, that would be a suit.
		for side = -1, 1, 2 do
			draw(parts, Vector3.new(0.2 * h, 0.2 * h, 0.03), at(0.1 * h * side, 0.1 * h * side, 0.045), tint)
		end
	end
	return Build.model("Card", parts)
end

-- A plain one for when there are many: a sheet and a stripe. Only the stripe glows, or a handful of them is a white blot.
function Props.slip(height: number, color: Color3): Model
	local parts: { BasePart } = {}
	draw(parts, Vector3.new(0.68 * height, height, 0.05), CFrame.identity, Look.Paper)
	draw(parts, Vector3.new(0.46 * height, 0.2 * height, 0.08), CFrame.identity, color, NEON)
	return Build.model("Slip", parts)
end

--[[
	The decks: a case on two legs, two records, a slider, and a row of lights along the front. The pivot is on the floor under
	the middle; whoever plays stands on the +z side. The records are called RecordL and RecordR, the lights Level1 to Level8.
]]
function Props.decks(scale: number?): Model
	local s = scale or 1
	local parts: { BasePart } = {}
	local function block(size: Vector3, where: CFrame, color: Color3, material: Enum.Material?, name: string?)
		draw(parts, size * s, CFrame.new(where.Position * s) * where.Rotation, color, material, name)
	end
	local top = Props.DeckTop
	block(Vector3.new(4, 0.5, 1.7), at(0, top - 0.25, 0), CASE)
	block(Vector3.new(4.1, 0.1, 1.8), at(0, top - 0.5, 0), Look.Pink, NEON)
	for side = -1, 1, 2 do
		block(Vector3.new(0.16, top - 0.4, 0.16), at(1.5 * side, (top - 0.4) / 2, 0) * turn(0, 0, 9 * side), METAL)
		block(Vector3.new(0.9, 0.08, 1.2), at(1.62 * side, 0.05, 0), CASE)
		local record = Build.disc(1.36 * s, 0.09 * s, CFrame.new(1.16 * side * s, (top + 0.05) * s, 0), Look.Ink, {
			Name = if side < 0 then "RecordL" else "RecordR",
			Shadow = false,
		})
		table.insert(parts, record)
		table.insert(
			parts,
			Build.disc(
				0.5 * s,
				0.12 * s,
				CFrame.new(1.16 * side * s, (top + 0.05) * s, 0),
				if side < 0 then Look.Pink else Look.Teal,
				{ Shadow = false }
			)
		)
		-- A mark, so that one sees it turn.
		block(
			Vector3.new(0.1, 0.12, 0.46),
			at(1.16 * side, top + 0.05, -0.4),
			Look.Paper,
			nil,
			if side < 0 then "MarkL" else "MarkR"
		)
	end
	block(Vector3.new(0.1, 0.08, 1), at(0, top + 0.02, 0.1), METAL)
	block(Vector3.new(0.34, 0.16, 0.2), at(0, top + 0.06, 0.2), Look.Paper, nil, "Slider")
	for i = 1, 8 do
		block(
			Vector3.new(0.34, 0.3, 0.06),
			at(-1.62 + (i - 1) * 0.463, top - 0.22, -0.87),
			if i <= 4 then Look.Pink else Look.Teal,
			NEON,
			`Level{i}`
		)
	end
	return Build.model("Decks", parts)
end

function Props.queen(height: number?): Model
	local queen = Pieces.piece("Queen", height or Props.QueenHeight, { Color = IVORY, Trim = Look.Pink })
	return queen
end

return Props

--!strict
--[[
	Props: clocks, boards, chairs and the other things chess players own. Owner: CORE_KIT. Used through Pieces.prop.
	Every prop is drawn at size 1 (its longest side) and scaled. The pivot is where one would hold it or set it down.
]]

local Build = require("./Build")

export type Look = { Color: Color3, Trim: Color3?, Material: Enum.Material?, Detail: number? }

type Draw = (
	shape: Build.Shape | "Disc",
	size: { number },
	at: CFrame,
	color: Color3,
	material: Enum.Material?,
	name: string?
) -> BasePart

local turn = Build.turn
local at = CFrame.new

local IVORY = Color3.fromRGB(242, 232, 213)
local EBONY = Color3.fromRGB(30, 27, 34)
local BRASS = Color3.fromRGB(217, 164, 65)
local WALNUT = Color3.fromRGB(107, 68, 48)
local WARM = Color3.fromRGB(255, 226, 170)
local METAL = Enum.Material.Metal
local NEON = Enum.Material.Neon
local WOOD = Enum.Material.Wood

local MAKERS: { [string]: (Draw, main: Color3, trim: Color3, simple: boolean) -> () } = {}

-- Chess squares of alternating colour on a flat plate of width 1, top at y.
local function squares(draw: Draw, count: number, width: number, y: number, light: Color3, dark: Color3)
	local side = width / count
	draw("Block", { width, 0.02, width }, at(0, y - 0.012, 0), light)
	for i = 0, count - 1 do
		for j = i % 2, count - 1, 2 do
			draw(
				"Block",
				{ side, 0.02, side },
				at((i + 0.5) * side - width / 2, y - 0.008, (j + 0.5) * side - width / 2),
				dark
			)
		end
	end
end

-- The logo of the game: a long box, two faces at 10:08 and 1:52, two buttons, one of them pressed. Faces look along -z.
function MAKERS.Clock(draw, main, trim)
	draw("Block", { 1, 0.42, 0.24 }, at(0, 0.25, 0), main)
	draw("Block", { 1.06, 0.05, 0.3 }, at(0, 0.025, 0), Build.darker(main, 0.35))
	draw("Block", { 1.02, 0.03, 0.26 }, at(0, 0.465, 0), Build.darker(main, 0.2))
	for side = -1, 1, 2 do
		local face = at(0.25 * side, 0.25, -0.125)
		draw("Disc", { 0.37, 0.03, 0.37 }, face * turn(90, 0, 0), trim, METAL)
		draw("Disc", { 0.32, 0.034, 0.32 }, face * turn(90, 0, 0), IVORY)
		draw("Block", { 0.02, 0.1, 0.01 }, face * turn(0, 0, 62 * side) * at(0, 0.05, -0.022), EBONY, nil, `Hour{side}`)
		draw(
			"Block",
			{ 0.014, 0.14, 0.01 },
			face * turn(0, 0, -48 * side) * at(0, 0.07, -0.026),
			EBONY,
			nil,
			`Hand{side}`
		)
		draw("Ball", { 0.03, 0.03, 0.03 }, face * at(0, 0, -0.022), trim, METAL)
		local down = if side == 1 then 0.035 else 0
		draw("Disc", { 0.07, 0.09, 0.07 }, at(0.25 * side, 0.51 - down, 0), trim, METAL, `Button{side}`)
	end
	draw("Block", { 0.05, 0.05, 0.01 }, at(0, 0.36, -0.124) * turn(0, 0, 45), Color3.fromRGB(217, 72, 59))
end

-- A folding set, open flat. Its halves are the parts whose names begin with A and B, so that somebody can shut it.
function MAKERS.FoldingBoard(draw, main, trim)
	for side = -1, 1, 2 do
		draw("Block", { 0.49, 0.06, 1 }, at(0.25 * side, 0.03, 0), main, WOOD, if side < 0 then "A" else "B")
	end
	squares(draw, 8, 0.88, 0.075, IVORY, WALNUT)
	for side = -1, 1, 2 do
		draw("Block", { 0.05, 0.03, 0.08 }, at(0, 0.03, 0.42 * side), trim, METAL)
	end
end

function MAKERS.Board(draw, main, trim)
	draw("Block", { 1, 0.05, 1 }, at(0, 0.025, 0), main, WOOD)
	squares(draw, 8, 0.86, 0.062, IVORY, WALNUT)
	for x = -1, 1, 2 do
		for z = -1, 1, 2 do
			draw("Block", { 0.05, 0.02, 0.05 }, at(0.47 * x, 0.052, 0.47 * z), trim, METAL)
		end
	end
end

-- The good leather swivel chair. Sits towards -z.
function MAKERS.Chair(draw, main, trim, simple)
	local edge = Build.lighter(main, 0.15)
	draw("Block", { 0.46, 0.1, 0.46 }, at(0, 0.42, 0), main)
	draw("Block", { 0.4, 0.04, 0.4 }, at(0, 0.485, -0.01), edge)
	local back = at(0, 0.75, 0.22) * turn(8, 0, 0)
	draw("Block", { 0.44, 0.5, 0.08 }, back, main)
	draw("Block", { 0.36, 0.42, 0.04 }, back * at(0, 0, -0.045), edge)
	for side = -1, 1, 2 do
		draw("Block", { 0.06, 0.05, 0.34 }, at(0.26 * side, 0.62, 0), main)
		draw("Block", { 0.035, 0.2, 0.035 }, at(0.26 * side, 0.51, -0.08), trim, METAL)
	end
	draw("Disc", { 0.07, 0.28, 0.07 }, at(0, 0.24, 0), trim, METAL)
	for i = 1, if simple then 3 else 5 do
		local arm = CFrame.Angles(0, i / (if simple then 3 else 5) * math.pi * 2, 0)
		draw("Block", { 0.05, 0.04, 0.26 }, arm * at(0, 0.09, -0.13), trim, METAL)
		draw("Ball", { 0.07, 0.07, 0.07 }, arm * at(0, 0.035, -0.25), EBONY)
	end
end

-- Held by the grip: the pivot is in the hand.
function MAKERS.Briefcase(draw, main, trim)
	draw("Block", { 0.86, 0.6, 0.22 }, at(0, -0.4, 0), main)
	draw("Block", { 0.88, 0.02, 0.23 }, at(0, -0.33, 0), Build.darker(main, 0.4))
	draw("Block", { 0.3, 0.05, 0.05 }, at(0, 0, 0), Build.darker(main, 0.3))
	for side = -1, 1, 2 do
		draw("Block", { 0.04, 0.12, 0.05 }, at(0.14 * side, -0.05, 0), trim, METAL)
		draw("Block", { 0.09, 0.07, 0.24 }, at(0.27 * side, -0.31, 0), trim, METAL)
		draw("Block", { 0.06, 0.06, 0.24 }, at(0.41 * side, -0.68, 0), trim, METAL)
	end
end

-- Worn on a head of width 0.62; the pivot is the middle of the head.
function MAKERS.Headphones(draw, main, trim, simple)
	local pieces = if simple then 5 else 9
	for i = 0, pieces - 1 do
		local a = math.rad(-86 + i / (pieces - 1) * 172)
		local length = 0.42 * math.rad(172) / (pieces - 1) * 1.12
		draw(
			"Block",
			{ length, 0.05, 0.11 },
			at(math.sin(a) * 0.42, math.cos(a) * 0.42, 0) * CFrame.Angles(0, 0, -a),
			main
		)
	end
	for side = -1, 1, 2 do
		local cup = at(0.42 * side, -0.05, 0) * turn(0, 0, 90)
		draw("Disc", { 0.34, 0.12, 0.34 }, cup, main)
		draw("Disc", { 0.28, 0.08, 0.28 }, cup * at(0, 0.07 * side, 0), EBONY)
		draw("Disc", { 0.2, 0.03, 0.2 }, cup * at(0, -0.07 * side, 0), trim, METAL)
	end
end

function MAKERS.Microphone(draw, main, trim)
	draw("Disc", { 0.12, 0.62, 0.12 }, at(0, 0.05, 0), main)
	draw("Disc", { 0.16, 0.06, 0.16 }, at(0, 0.38, 0), trim, METAL)
	draw("Ball", { 0.28, 0.28, 0.28 }, at(0, 0.53, 0), Build.lighter(EBONY, 0.3), METAL)
	draw("Disc", { 0.285, 0.03, 0.285 }, at(0, 0.53, 0), trim, METAL)
end

-- The study lamp: shade down, light under it.
function MAKERS.Lamp(draw, main, trim)
	draw("Disc", { 0.34, 0.05, 0.34 }, at(0, 0.025, 0), trim, METAL)
	draw("Block", { 0.04, 0.42, 0.04 }, at(0, 0.24, 0.05) * turn(14, 0, 0), trim, METAL)
	draw("Block", { 0.04, 0.4, 0.04 }, at(0, 0.6, -0.04) * turn(-40, 0, 0), trim, METAL)
	draw("Ball", { 0.07, 0.07, 0.07 }, at(0, 0.445, 0.1), trim, METAL)
	local head = at(0, 0.76, -0.2) * turn(-24, 0, 0)
	for i, width in { 0.14, 0.2, 0.26, 0.32, 0.37 } do
		draw("Disc", { width, 0.045, width }, head * at(0, 0.115 - i * 0.04, 0), main)
	end
	draw("Disc", { 0.29, 0.02, 0.29 }, head * at(0, -0.092, 0), WARM, NEON, "Bulb")
end

-- Hangs from its ring; blown towards -z.
function MAKERS.Whistle(draw, main, trim)
	draw("Disc", { 0.5, 0.3, 0.5 }, at(0, 0, 0.12) * turn(0, 0, 90), main, METAL)
	draw("Block", { 0.3, 0.2, 0.6 }, at(0, 0.15, -0.2), main, METAL)
	draw("Block", { 0.22, 0.06, 0.12 }, at(0, 0.24, -0.1), EBONY)
	draw("Disc", { 0.52, 0.04, 0.52 }, at(0, 0, 0.12) * turn(0, 0, 90), trim, METAL)
	draw("Ball", { 0.12, 0.12, 0.12 }, at(0, 0.28, 0.24), trim, METAL)
end

function MAKERS.Can(draw, main, trim)
	draw("Disc", { 0.52, 0.86, 0.52 }, at(0, 0.45, 0), main)
	draw("Disc", { 0.46, 1, 0.46 }, at(0, 0.5, 0), Build.lighter(EBONY, 0.7), METAL)
	draw("Disc", { 0.53, 0.2, 0.53 }, at(0, 0.5, 0), trim)
	draw("Block", { 0.1, 0.03, 0.2 }, at(0, 1.01, -0.04), IVORY, METAL)
end

local Props = {}

function Props.make(kind: string, size: number, look: Look): Model
	local maker = MAKERS[kind]
	assert(maker, `there is no prop called {kind}`)
	local parts = {}
	local function draw(
		shape: any,
		s: { number },
		where: CFrame,
		color: Color3,
		material: Enum.Material?,
		name: string?
	): BasePart
		local options: Build.Options = {
			Material = material or look.Material,
			Reflectance = if material == METAL then 0.12 else 0,
			Name = name,
		}
		local place = CFrame.new(where.Position * size) * where.Rotation
		local part = if shape == "Disc"
			then Build.disc(s[1] * size, s[2] * size, place, color, options)
			else Build.part(shape, Vector3.new(s[1], s[2], s[3]) * size, place, color, options)
		table.insert(parts, part)
		return part
	end
	maker(draw, look.Color, look.Trim or BRASS, (look.Detail or 1) < 0.5)
	return Build.model(kind, parts)
end

return Props

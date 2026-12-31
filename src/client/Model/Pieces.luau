--!strict
--[[
	Pieces: the six chess pieces, built from parts, and the props in Model/Props.
	One set of outlines for the whole game, so that every rook anywhere is the same rook. Shapes: docs/v3/ART.md, section 4.
	A mesh called like the piece in ReplicatedStorage/Assets/Meshes replaces ours.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Build = require("./Build")
local Props = require("./Props")

local Pieces = {}

-- Clear: how far one sees through it; its trim stays solid, so that it keeps an outline.
export type Look = { Color: Color3, Trim: Color3?, Material: Enum.Material?, Detail: number?, Clear: number? }

local BIG, HUGE = 3, 20 -- studs: from here on a bevel, from here on worn edges
local FELT = Color3.fromRGB(47, 93, 80)
local MAPLE = Color3.fromRGB(201, 154, 98)
local BRASS = Color3.fromRGB(217, 164, 65)
local WALNUT = Color3.fromRGB(107, 68, 48)

-- Everything below is in shares of the height. A step is { bottom, top, width, trim? }.
type Step = { any }

local TURNED: { [string]: { Step } } = {
	Pawn = {
		{ 0, 0.02, 0.5, "Felt" },
		{ 0.02, 0.09, 0.52 },
		{ 0.09, 0.14, 0.44, "Edge" },
		{ 0.14, 0.28, 0.32 },
		{ 0.28, 0.44, 0.25 },
		{ 0.44, 0.56, 0.22 },
		{ 0.56, 0.61, 0.36, "Trim" },
	},
	Knight = {
		{ 0, 0.02, 0.46, "Felt" },
		{ 0.02, 0.09, 0.48 },
		{ 0.09, 0.14, 0.42, "Edge" },
		{ 0.14, 0.18, 0.4, "Trim" },
	},
	Bishop = {
		{ 0, 0.02, 0.42, "Felt" },
		{ 0.02, 0.08, 0.44 },
		{ 0.08, 0.13, 0.36, "Edge" },
		{ 0.13, 0.28, 0.28 },
		{ 0.28, 0.46, 0.2 },
		{ 0.46, 0.62, 0.17 },
		{ 0.62, 0.665, 0.32, "Trim" },
	},
	Rook = {
		{ 0, 0.02, 0.48, "Felt" },
		{ 0.02, 0.09, 0.5 },
		{ 0.09, 0.15, 0.44, "Edge" },
		{ 0.15, 0.32, 0.37 },
		{ 0.32, 0.52, 0.33 },
		{ 0.52, 0.68, 0.34 },
		{ 0.68, 0.73, 0.44, "Trim" },
		{ 0.73, 0.89, 0.46 },
	},
	Queen = {
		{ 0, 0.02, 0.38, "Felt" },
		{ 0.02, 0.07, 0.4 },
		{ 0.07, 0.12, 0.33, "Edge" },
		{ 0.12, 0.3, 0.25 },
		{ 0.3, 0.52, 0.18 },
		{ 0.52, 0.7, 0.15 },
		{ 0.7, 0.745, 0.3, "Trim" },
		{ 0.745, 0.82, 0.24 },
		{ 0.82, 0.88, 0.32, "Edge" },
	},
	King = {
		{ 0, 0.02, 0.36, "Felt" },
		{ 0.02, 0.07, 0.38 },
		{ 0.07, 0.12, 0.32, "Edge" },
		{ 0.12, 0.3, 0.25 },
		{ 0.3, 0.52, 0.18 },
		{ 0.52, 0.7, 0.16 },
		{ 0.7, 0.745, 0.29, "Trim" },
		{ 0.745, 0.81, 0.22 },
		{ 0.81, 0.86, 0.28, "Edge" },
	},
}

type Maker = {
	Height: number,
	Parts: { BasePart },
	Color: Color3,
	Trim: Color3,
	Edge: Color3,
	Options: Build.Options,
	Solid: Build.Options, -- for the trim
	Simple: boolean,
}

local function put(m: Maker, shape: Build.Shape, size: { number }, at: CFrame, color: Color3?)
	local h = m.Height
	table.insert(
		m.Parts,
		Build.part(
			shape,
			Vector3.new(size[1], size[2], size[3]) * h,
			CFrame.new(at.Position * h) * at.Rotation,
			color or m.Color,
			if color == m.Trim then m.Solid else m.Options
		)
	)
end

local function disc(m: Maker, bottom: number, top: number, width: number, color: Color3)
	local h = m.Height
	table.insert(
		m.Parts,
		Build.disc(
			width * h,
			(top - bottom) * h,
			CFrame.new(0, (bottom + top) / 2 * h, 0),
			color,
			if color == m.Trim then m.Solid else m.Options
		)
	)
end

local turn = Build.turn

local HEADS: { [string]: (Maker) -> () } = {}

function HEADS.Pawn(m)
	put(m, "Ball", { 0.38, 0.38, 0.38 }, CFrame.new(0, 0.78, 0))
	if m.Height >= BIG then
		disc(m, 0.61, 0.635, 0.28, m.Edge)
	end
end

-- Seen from the side, looking along -z. A little too proud.
function HEADS.Knight(m)
	local neck = CFrame.new(0, 0.42, 0.04) * turn(-14, 0, 0)
	put(m, "Block", { 0.2, 0.5, 0.26 }, neck)
	put(m, "Wedge", { 0.2, 0.36, 0.14 }, CFrame.new(0, 0.34, -0.13) * turn(0, 0, 0)) -- chest
	local head = CFrame.new(0, 0.74, -0.1) * turn(-25, 0, 0)
	put(m, "Block", { 0.19, 0.2, 0.32 }, head)
	put(m, "Block", { 0.15, 0.15, 0.16 }, head * CFrame.new(0, -0.03, -0.22), m.Edge) -- muzzle
	put(m, "Wedge", { 0.17, 0.12, 0.2 }, head * CFrame.new(0, -0.15, 0.02) * turn(180, 180, 0)) -- jaw
	for side = -1, 1, 2 do
		put(m, "Wedge", { 0.055, 0.15, 0.08 }, head * CFrame.new(0.06 * side, 0.16, 0.11) * turn(-8, 0, -6 * side)) -- ear
		put(m, "Ball", { 0.055, 0.055, 0.055 }, head * CFrame.new(0.093 * side, 0.03, -0.03), m.Trim)
	end
	if m.Simple then
		put(m, "Block", { 0.06, 0.5, 0.08 }, neck * CFrame.new(0, 0.06, 0.15), m.Trim)
		return
	end
	for i, at in { { 0.86, 0.13, -30 }, { 0.68, 0.165, -12 }, { 0.48, 0.2, -8 } } do
		put(m, "Block", { 0.07, 0.2, 0.1 }, CFrame.new(0, at[1], at[2] - 0.01 * i) * turn(at[3], 0, 0), m.Trim)
	end
	for side = -1, 1, 2 do
		put(m, "Block", { 0.012, 0.02, 0.05 }, head * CFrame.new(0.077 * side, -0.06, -0.26), m.Trim) -- nostril and mouth
	end
end

function HEADS.Bishop(m)
	put(m, "Ball", { 0.26, 0.35, 0.26 }, CFrame.new(0, 0.785, 0))
	put(m, "Ball", { 0.075, 0.075, 0.075 }, CFrame.new(0, 0.962, 0), m.Trim)
	put(m, "Block", { 0.03, 0.16, 0.2 }, CFrame.new(0.075, 0.845, 0) * turn(0, 0, -38), Build.darker(m.Color, 0.6)) -- the slit
end

function HEADS.Rook(m)
	disc(m, 0.89, 0.9, 0.34, Build.darker(m.Color, 0.45)) -- the hollow on top
	local count = if m.Simple then 4 else 6
	for i = 1, count do
		local at = CFrame.Angles(0, i / count * math.pi * 2, 0) * CFrame.new(0, 0.945, -0.185)
		put(m, "Block", { if m.Simple then 0.16 else 0.14, 0.11, 0.09 }, at)
	end
end

function HEADS.Queen(m)
	local count = if m.Simple then 5 else 8
	for i = 1, count do
		local at = CFrame.Angles(0, i / count * math.pi * 2, 0) * CFrame.new(0, 0.9, -0.135)
		put(m, "Ball", { 0.075, 0.075, 0.075 }, at, m.Trim)
	end
	put(m, "Ball", { 0.2, 0.2, 0.2 }, CFrame.new(0, 0.875, 0))
	put(m, "Ball", { 0.075, 0.075, 0.075 }, CFrame.new(0, 0.985, 0), m.Trim)
end

function HEADS.King(m)
	put(m, "Ball", { 0.2, 0.2, 0.2 }, CFrame.new(0, 0.84, 0))
	put(m, "Block", { 0.055, 0.16, 0.055 }, CFrame.new(0, 0.945, 0), m.Trim)
	put(m, "Block", { 0.18, 0.055, 0.055 }, CFrame.new(0, 0.955, 0), m.Trim)
end

-- Pieces as big as houses have been knocked about.
local function wear(m: Maker, steps: { Step })
	local foot = steps[2][3] / 2
	for i, angle in { 20, 95, 160, 245, 310 } do
		local step = steps[2 + i % 2]
		local at = CFrame.Angles(0, math.rad(angle), 0) * CFrame.new(0, step[2] - 0.004, -(step[3] / 2 - 0.004))
		put(m, "Block", { 0.03 + 0.008 * i, 0.012, foot * 0.06 }, at * turn(35, 0, 4 * i), MAPLE)
	end
end

local function mesh(kind: string): Instance?
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local meshes = assets and assets:FindFirstChild("Meshes")
	return if meshes then meshes:FindFirstChild(kind) else nil
end

-- A hand-made mesh keeps its own shape and takes our colour.
local function fromMesh(source: Instance, height: number, look: Look): Model
	local part = source:Clone() :: any
	part.Size *= height / part.Size.Y
	part.CFrame = CFrame.new(0, height / 2, 0)
	part.Color = look.Color
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.Massless = false, false, false, false, true
	return Build.model(source.Name, { part })
end

-- White pieces get brass, dark ones walnut, unless the look says otherwise.
local function trimFor(color: Color3): Color3
	local _, _, value = color:ToHSV()
	return if value > 0.45 then BRASS else WALNUT
end

-- kind: Pawn, Knight, Bishop, Rook, Queen, King. height in studs. The model's pivot is in the middle under its foot; the
-- knight looks along -z. Detail under 0.5 leaves out what one doesn't see from afar.
function Pieces.piece(kind: string, height: number, look: Look): Model
	local steps = TURNED[kind]
	assert(steps, `there is no piece called {kind}`)
	local source = mesh(kind)
	if source and source:IsA("BasePart") then
		return fromMesh(source, height, look)
	end
	local simple = (look.Detail or 1) < 0.5
	local _, _, value = look.Color:ToHSV()
	local maker: Maker = {
		Height = height,
		Parts = {},
		Color = look.Color,
		Trim = look.Trim or trimFor(look.Color),
		-- Dark pieces disappear in the shadow without a lighter edge; light ones need a shade to have one at all.
		Edge = if value > 0.45 then Build.darker(look.Color, 0.14) else Build.lighter(look.Color, 0.15),
		Options = { Material = look.Material, Shadow = height >= 0.8 and not look.Clear, Transparency = look.Clear },
		Solid = { Material = look.Material, Shadow = height >= 0.8 },
		Simple = simple,
	}
	local colors: { [string]: Color3 } = { Felt = FELT, Trim = maker.Trim, Edge = maker.Edge }
	for i, step in steps do
		if simple and (step[4] == "Felt" or (i > 4 and i % 2 == 0 and not step[4])) then
			-- The step below grows into the gap.
			if #maker.Parts > 0 and step[4] ~= "Felt" then
				disc(maker, step[1], step[2], step[3], maker.Color)
			end
			continue
		end
		disc(maker, step[1], step[2], step[3], if step[4] then colors[step[4]] else maker.Color)
	end
	HEADS[kind](maker)
	if height >= HUGE and not simple then
		wear(maker, steps)
	end
	return Build.model(kind, maker.Parts)
end

-- kind: Clock, FoldingBoard, Chair, Briefcase, Headphones, Microphone, Lamp, Whistle, Can, Board. size: its longest side.
function Pieces.prop(kind: string, size: number, look: Look): Model
	return Props.make(kind, size, look)
end

return Pieces

--!strict
--[[
	Posters: what hangs on the walls of the subway. Words, one large shape, two colours. Read docs/guardrails.md first.
	The shapes also stand on the upper walls of the hall, as tall as a house.
]]

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Paint = require("@game/ReplicatedStorage/Shared/MapKit/Paint")
local Signs = require("@game/ReplicatedStorage/Shared/MapKit/Signs")

type Bench = Bench.Bench
type Poster = { Big: string, Small: string, Ground: string, Ink: string, Shape: string }

local WIDE, HIGH = 6.4, 8.6
local EDGE = 0.3 -- studs of brass around it
local PIXELS = 24 -- per stud
local MURAL_PIXELS = 8
local MURAL_SEEN = 600 -- studs: farther than the hall is long

local POSTERS: { [string]: Poster } = {
	Gap = {
		Big = "MIND\nTHE GAP",
		Small = "in your preparation",
		Ground = "Brass",
		Ink = "Ebony",
		Shape = "Gap",
	},
	Queen = {
		Big = "HAVE YOU SEEN THIS QUEEN?",
		Small = "Last seen on d8. Left without a word.",
		Ground = "Ivory",
		Ink = "Ebony",
		Shape = "Queen",
	},
	Pawns = {
		Big = "ISOLATED?",
		Small = "Talk to the pawn next to you. Oh.",
		Ground = "Sky--",
		Ink = "Ivory",
		Shape = "Pawn",
	},
	Pieces = {
		Big = "UNATTENDED PIECES",
		Small = "will be taken.",
		Ground = "Felt-",
		Ink = "Ivory",
		Shape = "Rook",
	},
	Move = {
		Big = "TOUCHED IT?",
		Small = "Then you're taking this train.",
		Ground = "Flag--",
		Ink = "Ivory",
		Shape = "Pawn",
	},
	Bishop = {
		Big = "THE BISHOP LINE",
		Small = "Runs straight. Please don't tell him.",
		Ground = "Ink",
		Ink = "Ivory",
		Shape = "Bishop",
	},
	Gym = {
		Big = "NEVER RESIGN",
		Small = "Gym on the Queenside. First push free.",
		Ground = "Maple",
		Ink = "Ebony",
		Shape = "Pawn",
	},
	Rook = {
		Big = "WORK WITH US",
		Small = "Open files. Long hours. Corner office.",
		Ground = "Ivory",
		Ink = "Felt-",
		Shape = "Rook",
	},
	Draw = {
		Big = "DRAW?",
		Small = "Offer it at the counter. Expect a look.",
		Ground = "Brass-",
		Ink = "Ebony",
		Shape = "Board",
	},
	Passing = {
		Big = "YOU ARE ONLY PASSING",
		Small = "and somebody saw it.",
		Ground = "Sky--",
		Ink = "Ivory",
		Shape = "Pawn",
	},
}

-- Outlines from below: how wide each course is, as a share of the picture, how high, and whether it is round.
type Course = { Wide: number, High: number, Round: boolean? }
local SHAPES: { [string]: { Course } } = {
	Pawn = {
		{ Wide = 0.6, High = 0.13 },
		{ Wide = 0.44, High = 0.08 },
		{ Wide = 0.24, High = 0.3 },
		{ Wide = 0.42, High = 0.07 },
		{ Wide = 0.4, High = 0.36, Round = true },
	},
	Rook = {
		{ Wide = 0.62, High = 0.13 },
		{ Wide = 0.46, High = 0.08 },
		{ Wide = 0.36, High = 0.42 },
		{ Wide = 0.54, High = 0.09 },
		{ Wide = 0.54, High = 0.12 },
	},
	Bishop = {
		{ Wide = 0.6, High = 0.12 },
		{ Wide = 0.42, High = 0.07 },
		{ Wide = 0.22, High = 0.32 },
		{ Wide = 0.4, High = 0.06 },
		{ Wide = 0.32, High = 0.34, Round = true },
		{ Wide = 0.1, High = 0.09, Round = true },
	},
	Queen = {
		{ Wide = 0.58, High = 0.12 },
		{ Wide = 0.42, High = 0.07 },
		{ Wide = 0.2, High = 0.4 },
		{ Wide = 0.36, High = 0.06 },
		{ Wide = 0.5, High = 0.14 },
		{ Wide = 0.6, High = 0.07 },
		{ Wide = 0.13, High = 0.1, Round = true },
	},
}

local Posters = {}

local function frame(parent: Instance, paint: string, x: number, y: number, wide: number, high: number): Frame
	local one = Instance.new("Frame")
	one.BorderSizePixel = 0
	one.BackgroundColor3 = Paint.color(paint)
	one.AnchorPoint = Vector2.new(0.5, 1)
	one.Position = UDim2.fromScale(x, y)
	one.Size = UDim2.fromScale(wide, high)
	one.Parent = parent
	return one
end

local function boxed(gui: Instance, at: UDim2, size: UDim2): Frame
	local box = Instance.new("Frame")
	box.Name = "Picture"
	box.BackgroundTransparency = 1
	box.AnchorPoint = Vector2.new(0.5, 0.5)
	box.Position = at
	box.Size = size
	box.Parent = gui
	return box
end

local function piece(box: Frame, shape: string, ink: string, ground: string)
	local y = 1
	for i, course in SHAPES[shape] do
		local own = frame(box, ink, 0.5, y, course.Wide, course.High + 0.005)
		if course.Round then
			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(0.5, 0)
			corner.Parent = own
		elseif shape == "Rook" and i == #SHAPES.Rook then
			for _, x in { 0.36, 0.64 } do
				frame(own, ground, x, 0.72, 0.13, 0.76)
			end
		end
		if shape == "Bishop" and i == 5 then
			local slit = frame(own, ground, 0.62, 0.62, 0.12, 0.5)
			slit.Rotation = 35
		end
		y -= course.High
	end
end

local function picture(gui: Instance, poster: Poster)
	local box = boxed(gui, UDim2.fromScale(0.5, 0.455), UDim2.fromScale(0.66, 0.41))
	local ink, ground = poster.Ink, poster.Ground
	if poster.Shape == "Gap" then
		-- Two platforms and nothing between them.
		frame(box, ink, 0.17, 0.9, 0.42, 0.34)
		frame(box, ink, 0.83, 0.9, 0.42, 0.34)
		for i = 0, 2 do
			frame(box, ink, 0.5, 0.86 - i * 0.12, 0.05, 0.06)
		end
		return
	elseif poster.Shape == "Board" then
		frame(box, ink, 0.5, 0.98, 0.72, 0.94)
		for row = 0, 3 do
			for column = row % 2, 3, 2 do
				frame(box, ground, 0.5 + (column - 1.5) * 0.165, 0.92 - row * 0.21, 0.165, 0.21)
			end
		end
		return
	end
	piece(box, poster.Shape, ink, ground)
end

-- A piece painted on a wall, `high` studs of it, its foot `foot` studs over the lower edge of the wall.
function Posters.mural(
	wall: BasePart,
	face: Enum.NormalId,
	shape: string,
	foot: number,
	high: number,
	ink: string,
	ground: string
)
	local gui = Signs.canvas(wall, face, MURAL_PIXELS, "Mural")
	gui.MaxDistance = MURAL_SEEN
	local all = wall.Size.Y * MURAL_PIXELS
	local box = boxed(
		gui,
		UDim2.new(0.5, 0, 0, all - (foot + high / 2) * MURAL_PIXELS),
		UDim2.fromOffset(high * 0.72 * MURAL_PIXELS, high * MURAL_PIXELS)
	)
	piece(box, shape, ink, ground)
end

-- Hangs at the origin of the bench, `high` studs over its floor (the middle), and looks to -z.
function Posters.hang(bench: Bench, name: string, high: number?)
	local poster = POSTERS[name]
	local at = CFrame.new(0, high or 8.2, 0)
	local sheet = bench:block(
		Vector3.new(WIDE + EDGE * 2, HIGH + EDGE * 2, 0.3),
		at,
		"Brass-",
		{ Drawn = true, Shadow = false, Name = "Poster" }
	)
	local canvas = Signs.canvas(sheet, Enum.NormalId.Front, PIXELS, "Poster")
	canvas.MaxDistance = 130
	local gui = frame(canvas, poster.Ground, 0.5, 0.5, 1, 1)
	gui.AnchorPoint = Vector2.new(0.5, 0.5)
	gui.Size = UDim2.new(1, -EDGE * 2 * PIXELS, 1, -EDGE * 2 * PIXELS)
	Signs.label(
		gui,
		poster.Big,
		UDim2.fromScale(0.5, 0.115),
		UDim2.fromScale(0.9, 0.2),
		{ Color = poster.Ink, Lines = 2 }
	)
	picture(gui, poster)
	frame(gui, poster.Ink, 0.5, 0.71, 0.86, 0.01)
	Signs.label(
		gui,
		poster.Small,
		UDim2.fromScale(0.5, 0.84),
		UDim2.fromScale(0.86, 0.22),
		{ Color = poster.Ink, Lines = 3, Font = "Text" }
	)
end

return Posters

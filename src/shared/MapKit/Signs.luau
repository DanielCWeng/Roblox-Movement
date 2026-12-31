--!strict
--[[
	Signs: everything on the map that can be read. Words go through Names, like all text a player sees.
	The canvas is small and stretched: a sign costs one draw call and stays sharp from where one reads it.
]]

local Bench = require("./Bench")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Names = require("@game/ReplicatedStorage/Shared/Names")
local Paint = require("./Paint")

export type Text = {
	Font: string?, -- of Config.Art.Fonts; default "Sign"
	Color: string?, -- a paint
	Name: string?, -- of the label, for whoever writes on it later
	Lines: number?, -- how many the space is meant for; default 1
	Fill: number?, -- share of the face, default 0.86
	Glow: boolean?, -- readable in the dark
	Align: Enum.TextXAlignment?,
}

local LARGEST_TEXT = 100 -- pixels; Roblox scales no text beyond that
local SHARPEST = 40 -- pixels per stud
local FACES = {
	[Enum.NormalId.Front] = true,
	[Enum.NormalId.Back] = true,
}

local SEEN_FROM = 60 -- times the short side of the canvas
local NEAREST, FARTHEST = 80, 600 -- studs

local ARROW = Vector3.new(11, 2.2, 0.3) -- of a signpost: read from across the street
local ARROW_APART = 2.6

local Signs = {}

local function sideOf(part: BasePart, face: Enum.NormalId): (number, number)
	local size = part.Size
	if FACES[face] then
		return size.X, size.Y
	elseif face == Enum.NormalId.Top or face == Enum.NormalId.Bottom then
		return size.X, size.Z
	end
	return size.Z, size.Y
end

-- An empty canvas on a face. pixelsPerStud: how fine. It isn't drawn where nobody could read it: phones have to paint
-- every canvas they see.
function Signs.canvas(part: BasePart, face: Enum.NormalId, pixelsPerStud: number, name: string?): SurfaceGui
	local gui = Instance.new("SurfaceGui")
	gui.Name = name or "Sign"
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = pixelsPerStud
	gui.LightInfluence = 1
	gui.MaxDistance = math.clamp(math.min(sideOf(part, face)) * SEEN_FROM, NEAREST, FARTHEST)
	gui.Active = false
	gui.ClipsDescendants = true
	gui.Parent = part
	return gui
end

function Signs.font(name: string): Font
	local font = (Config.Art.Fonts :: any)[name]
	return Font.new(font.Family, (Enum.FontWeight :: any)[font.Weight])
end

-- One piece of text in a frame of the canvas; at and size as shares of it.
function Signs.label(parent: Instance, text: string, at: UDim2, size: UDim2, options: Text?): TextLabel
	local o: Text = options or {}
	local label = Instance.new("TextLabel")
	label.Name = o.Name or "Words"
	label.BackgroundTransparency = 1
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = at
	label.Size = size
	label.FontFace = Signs.font(o.Font or "Sign")
	label.Text = Names.text(text)
	label.TextColor3 = Paint.color(o.Color or "Ebony")
	label.TextWrapped = true -- Roblox turns TextScaled off again when wrapping goes off, and the words fall back to 8 pixels
	label.TextScaled = true
	label.TextXAlignment = o.Align or Enum.TextXAlignment.Center
	label.Parent = parent
	return label
end

-- Fills a face with words.
function Signs.write(part: BasePart, face: Enum.NormalId, text: string, options: Text?): TextLabel
	local o: Text = options or {}
	local _, high = sideOf(part, face)
	local fill = o.Fill or 0.86
	local gui = Signs.canvas(part, face, math.min(SHARPEST, LARGEST_TEXT * (o.Lines or 1) / (high * fill)))
	if o.Glow then
		gui.LightInfluence = 0
	end
	return Signs.label(gui, text, UDim2.fromScale(0.5, 0.5), UDim2.fromScale(math.min(0.94, fill + 0.06), fill), o)
end

export type Board = {
	Paper: string?, -- paint
	Frame: string?,
	Text: Text?,
	Both: boolean?, -- written on both sides
}

-- A sheet on a wooden back. at: its middle; it looks to -z. Returns the sheet.
function Signs.board(bench: Bench.Bench, width: number, height: number, at: CFrame, text: string?, board: Board?): Part
	local b: Board = board or {}
	bench:block(Vector3.new(width + 0.5, height + 0.5, 0.3), at, b.Frame or "Walnut", { Drawn = true })
	local thick = if b.Both then 0.5 else 0.3
	local offset = if b.Both then 0 else -0.12
	local sheet = bench:block(
		Vector3.new(width, height, thick),
		at * CFrame.new(0, 0, offset),
		b.Paper or "Ivory",
		{ Drawn = true, Shadow = false }
	)
	if text then
		Signs.write(sheet, Enum.NormalId.Front, text, b.Text)
		if b.Both then
			Signs.write(sheet, Enum.NormalId.Back, text, b.Text)
		end
	end
	return sheet
end

-- A post with arrows of paper. 0 degrees points to -z, 90 to -x.
export type Arrow = { Words: string, Degrees: number }
function Signs.post(bench: Bench.Bench, arrows: { Arrow })
	local high = 7.2 + #arrows * ARROW_APART
	bench:disc(1.6, 0.5, CFrame.new(0, 0.25, 0), "Walnut-")
	bench:disc(0.6, high, CFrame.new(0, high / 2, 0), "Walnut")
	bench:ball(1, CFrame.new(0, high + 0.2, 0), "Brass", { Drawn = true })
	for i, arrow in arrows do
		-- The board hangs beside the post; its long side runs the way it points.
		local turn = CFrame.new(0, high - 0.4 - i * ARROW_APART + 0.3, 0)
			* CFrame.Angles(0, math.rad(arrow.Degrees - 90), 0)
		local at = turn * CFrame.new(-(ARROW.X / 2 + 0.2), 0, 0)
		local sheet = bench:block(ARROW, at, "Ivory", { Drawn = true })
		Signs.write(sheet, Enum.NormalId.Front, arrow.Words, { Fill = 0.9 })
		Signs.write(sheet, Enum.NormalId.Back, arrow.Words, { Fill = 0.9 })
		for flip = -1, 1, 2 do
			-- Two wedges make the tip.
			bench:wedge(
				Vector3.new(0.3, ARROW.Y / 2, 1.5),
				at
					* CFrame.new(-(ARROW.X / 2 + 0.75), ARROW.Y / 4 * flip, 0)
					* CFrame.Angles(0, math.rad(90), if flip < 0 then math.pi else 0),
				"Ivory",
				{ Drawn = true }
			)
		end
	end
end

return Signs

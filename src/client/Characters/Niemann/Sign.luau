--!strict
--[[
	Sign: words on boards. He is a man of few words and many signs: the lanyard, the demonstration boards, the results wall, the
	marquee over the tent. One size of text for everything, scaled to the board it stands on.
]]

local Build = require("../../Model/Build")
local Config = require("@game/ReplicatedStorage/Shared/Config")

export type Options = {
	Face: Enum.NormalId?, -- default Front (-z)
	Font: string?, -- "Display", "Text" or "Clock"
	Glow: number?, -- above 1 it shines
	Fill: UDim2?, -- how much of the board the words may use
	At: UDim2?, -- their middle
}

local PIXELS = 80 -- per stud
local MOST = 1000
local TALLEST = 96 -- pixels: Roblox doesn't scale text beyond 100, so a big board gets a coarser canvas

local Sign = {}

-- Writes on one side of a block. Returns the label, whose Text and TextColor3 may change.
function Sign.write(part: BasePart, words: string, color: Color3, options: Options?): TextLabel
	local o: Options = options or {}
	local face = o.Face or Enum.NormalId.Front
	local isSide = face == Enum.NormalId.Left or face == Enum.NormalId.Right
	local isFlat = face == Enum.NormalId.Top or face == Enum.NormalId.Bottom
	local wide = if isSide then part.Size.Z else part.Size.X
	local high = if isFlat then part.Size.Z else part.Size.Y
	local fill = o.Fill or UDim2.fromScale(0.88, 0.76)
	local scale = math.min(PIXELS, MOST / math.max(wide, high), TALLEST / (high * fill.Y.Scale))
	local name = "Sign" .. face.Name
	local gui = part:FindFirstChild(name) :: SurfaceGui?
	if not gui then
		local made = Instance.new("SurfaceGui")
		made.Name = name
		made.Face = face
		made.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
		made.CanvasSize = Vector2.new(math.floor(wide * scale), math.floor(high * scale))
		made.LightInfluence = 0
		made.Brightness = o.Glow or 1
		made.Parent = part
		gui = made
	end
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = o.At or UDim2.fromScale(0.5, 0.5)
	label.Size = fill
	label.Text = words
	label.TextScaled = true
	label.TextColor3 = color
	local font = (Config.Art.Fonts :: any)[o.Font or "Display"]
	label.FontFace = Font.new(font.Family, (Enum.FontWeight :: any)[font.Weight])
	label.Parent = gui
	return label
end

-- A framed board with words on both sides, as two parts: the frame and the board.
function Sign.board(size: Vector3, at: CFrame, words: string, paper: Color3, ink: Color3, frame: Color3): { BasePart }
	local edge = math.min(size.X, size.Y) * 0.1
	local back = Build.part("Block", size + Vector3.new(edge, edge, -size.Z * 0.4), at, frame, { Name = "Frame" })
	local face = Build.part("Block", size, at, paper, { Name = "Face", Shadow = false })
	Sign.write(face, words, ink)
	Sign.write(face, words, ink, { Face = Enum.NormalId.Back })
	return { back, face }
end

return Sign

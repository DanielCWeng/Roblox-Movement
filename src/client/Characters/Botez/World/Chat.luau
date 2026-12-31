--!strict
--[[
	Chat: what the wall of messages says. The lines and the names are ours and fixed: never what real players write, and
	nobody's name. A line comes in at the bottom and pushes the others up.
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")
local Look = require("../Look")

export type Wall = {
	Say: (from: string, words: string, color: Color3) -> (),
	Next: () -> (), -- one of ours
}
type Row = { Name: TextLabel, Words: TextLabel }
type Line = { From: string, Words: string, Color: Color3 }

local ROWS = 7
local NAMES = {
	"pawn_e5",
	"rook4rent",
	"castled_late",
	"mr_en_passant",
	"knight_shift",
	"two_bishops",
	"touch_move",
	"g3_enjoyer",
	"flag_me",
	"sixty_four",
	"stale_mate",
	"tempo_tom",
}
local LINES = {
	"hi from the back row",
	"CLAP CLAP",
	"who is winning??",
	"it was HER fault",
	"no it was the other one",
	"the queen again...",
	"oh no her queen",
	"it's a gambit",
	"we planned that",
	"louder!!",
	"drop it drop it",
	"which one is which",
	"pink team",
	"teal team",
	"I called the bluff",
	"that was the horse",
	"block it!",
	"step in!",
	"good one",
	"again again",
	"first time here, what is this",
	"best sisters",
	"my mum plays that opening",
	"they're not sorry",
	"both of them??",
	"hello from the train",
}
local COLORS = { Look.Pink, Look.Teal, Look.Brass, Color3.fromRGB(150, 130, 240), Color3.fromRGB(120, 190, 250) }

local Chat = {}

function Chat.label(parent: Instance, at: UDim2, size: UDim2, words: string, color: Color3, side: string?): TextLabel
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Position, label.Size, label.Text = at, size, words
	label.TextScaled, label.TextColor3 = true, color
	label.TextXAlignment = (Enum.TextXAlignment :: any)[side or "Center"]
	label.FontFace = Font.new(Config.Art.Fonts.Display.Family)
	label.Parent = parent
	return label
end

-- The writing surface of a part: its front is -z.
function Chat.surface(face: BasePart, pixels: number): SurfaceGui
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	gui.CanvasSize = Vector2.new(face.Size.X * pixels, face.Size.Y * pixels)
	gui.LightInfluence = 0
	gui.Brightness = 1.4
	gui.Parent = face
	return gui
end

function Chat.wall(face: BasePart, seed: number): Wall
	local gui = Chat.surface(face, 18)
	local rows: { Row } = {}
	local lines: { Line } = {}
	for i = 1, ROWS do
		local y = 0.03 + (i - 1) / ROWS * 0.96
		rows[i] = {
			Name = Chat.label(
				gui,
				UDim2.fromScale(0.03, y),
				UDim2.fromScale(0.27, 0.95 / ROWS * 0.62),
				"",
				Look.Pink,
				"Right"
			),
			Words = Chat.label(
				gui,
				UDim2.fromScale(0.33, y),
				UDim2.fromScale(0.64, 0.95 / ROWS * 0.78),
				"",
				Look.Paper,
				"Left"
			),
		}
	end
	local count = seed
	local function say(from: string, words: string, color: Color3)
		table.insert(lines, { From = from, Words = words, Color = color })
		if #lines > ROWS then
			table.remove(lines, 1)
		end
		for i, line in lines do
			local row = rows[i]
			row.Name.Text, row.Name.TextColor3 = line.From, line.Color
			row.Words.Text = line.Words
		end
	end
	local function nextOne()
		count += 1
		say(NAMES[count * 5 % #NAMES + 1], LINES[count * 7 % #LINES + 1], COLORS[count * 3 % #COLORS + 1])
	end
	for _ = 1, ROWS do
		nextOne()
	end
	return { Say = say, Next = nextOne }
end

return Chat

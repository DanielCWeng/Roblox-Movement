--!strict
--[[
	Chat: the bubbles of his viewers. The lines are ours and fixed: never what real players write.
	A bubble is a billboard on an invisible part, kept and used again.
]]

local Build = require("../../Model/Build")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Pool = require("../../Fx/Pool")
local Timeline = require("../../Fx/Timeline")
local Words = require("../../Screens/Words")

export type Bubble = {
	Part: BasePart,
	Board: BillboardGui,
	Paper: Frame,
	Tail: Frame,
	Label: TextLabel,
	-- size in studs of its height; fade 0 to 1
	Place: (at: Vector3, size: number, fade: number) -> (),
}

local LINES = Words.Viewers
local FOUNTAIN = 1.3 -- seconds
local GUESSES = 0.7 -- share of the messages in the studio

local EBONY = Build.rgb(Config.Art.Colors.Ebony)
local WHITE = Color3.fromRGB(250, 246, 255)
local LILAC = Color3.fromRGB(202, 180, 255)
local CREAM = Color3.fromRGB(255, 236, 210)
local VIOLET = Color3.fromRGB(118, 86, 190)

local Chat = {}

Chat.Violet = VIOLET
Chat.Lilac = LILAC
Chat.Cream = CREAM

local free: { Bubble } = {}
local home: Folder?
local random = Random.new()

local function block(parent: Instance, name: string): Frame
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.BorderSizePixel = 0
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Parent = parent
	return frame
end

local function make(): Bubble
	local folder = home
	if not folder then
		folder = Instance.new("Folder")
		assert(folder)
		folder.Name = "Chat"
		folder.Parent = workspace:FindFirstChild("Effects")
		home = folder
	end
	local part = Instance.new("Part")
	part.Name = "Bubble"
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = true, false, false, false, false
	part.Size, part.Transparency = Vector3.one * 0.1, 1
	part.Parent = folder

	local board = Instance.new("BillboardGui")
	board.LightInfluence = 0
	board.MaxDistance = 160
	board.Adornee = part
	local tail = block(board, "Tail")
	tail.Rotation = 45
	tail.Position = UDim2.fromScale(0.24, 0.78)
	local paper = block(board, "Paper")
	paper.Position = UDim2.fromScale(0.5, 0.44)
	paper.Size = UDim2.fromScale(0.98, 0.74)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.24, 0)
	corner.Parent = paper
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = UDim2.fromScale(0.5, 0.5)
	label.Size = UDim2.fromScale(0.84, 0.7)
	label.FontFace = Font.new(Config.Art.Fonts.Display.Family)
	label.TextScaled = true
	label.TextColor3 = EBONY
	label.ZIndex = 2
	label.Parent = paper
	board.Parent = part

	local wide = 1
	local bubble: Bubble
	bubble = {
		Part = part,
		Board = board,
		Paper = paper,
		Tail = tail,
		Label = label,
		Place = function(at, size, fade)
			wide = math.clamp(0.9 + 0.42 * #label.Text, 1.5, 5)
			part.CFrame = CFrame.new(at)
			board.Enabled = fade < 1 and size > 0.02
			board.Size = UDim2.fromScale(wide * size, 1.35 * size)
			tail.Size = UDim2.fromScale(0.3 * 1.35 / wide, 0.3)
			paper.BackgroundTransparency = fade
			tail.BackgroundTransparency = fade
			label.TextTransparency = fade
		end,
	}
	return bubble
end

function Chat.line(): string
	return LINES[random:NextInteger(1, #LINES)]
end

-- In his studio they guess the rating, mostly too high.
function Chat.guess(): string
	return if random:NextNumber() < GUESSES then Words.Guesses[random:NextInteger(1, #Words.Guesses)] else Chat.line()
end

-- text: default one of our lines. color: default one of the three of his chat.
function Chat.take(text: string?, color: Color3?): Bubble
	local bubble = table.remove(free) or make()
	local tint = color or (({ WHITE, WHITE, LILAC, CREAM }) :: { Color3 })[random:NextInteger(1, 4)]
	bubble.Paper.BackgroundColor3 = tint
	bubble.Tail.BackgroundColor3 = tint
	bubble.Label.Text = text or Chat.line()
	return bubble
end

function Chat.give(bubble: Bubble)
	bubble.Board.Enabled = false
	if #free < 60 then
		table.insert(free, bubble)
	else
		bubble.Part:Destroy()
	end
end

-- What he has just done was so good that everybody writes at once: a fountain of bubbles around
-- the place, small enough that nobody loses sight of the fight.
function Chat.fountain(at: Vector3, texts: { string }, count: number)
	for i = 1, count do
		local bubble = Chat.take(texts[(i - 1) % #texts + 1])
		local angle = i / count * math.pi * 2 + random:NextNumber(-0.3, 0.3)
		local out, high = random:NextNumber(5, 8), random:NextNumber(6, 10)
		local way = Vector3.new(math.cos(angle) * out, high, math.sin(angle) * out)
		local waits = 0.04 * (i - 1)
		Timeline.add(FOUNTAIN + waits, function(t)
			local now = t * (FOUNTAIN + waits) - waits
			local u = math.clamp(now / FOUNTAIN, 0, 1)
			local pop = math.clamp(now / 0.1, 0, 1)
			-- fast at first, then they hang in the air
			bubble.Place(at + way * (1 - (1 - u) ^ 3), 0.95 * pop, math.clamp((u - 0.75) / 0.25, 0, 1))
		end, function()
			Chat.give(bubble)
		end)
	end
end

-- A bubble without words, for the crowd behind the ones you can read: a small flat block.
function Chat.dot(size: number): BasePart
	return Pool.take("Block", Vector3.new(size * 1.5, size, 0.08), Pool.Away, {
		Color = (({ WHITE, LILAC, VIOLET, CREAM }) :: { Color3 })[random:NextInteger(1, 4)],
		Material = Enum.Material.Neon,
	})
end

return Chat

--!strict
--[[
	Ratings: the number over everybody's head in Guess the Rating. The server keeps it as the attribute "GuessRating"; here it
	falls in steps, like a scoreboard, and says for a moment what it was that cost so much.
]]

local Bodies = require("../../../Bodies")
local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Doubles = require("../../../Scenes/Doubles")
local RunService = game:GetService("RunService")

type Card = {
	Board: BillboardGui,
	Number: TextLabel,
	Note: TextLabel,
	Edge: Frame,
	Shown: number,
	NextAt: number,
	NoteUntil: number,
}

local ATTRIBUTE = "GuessRating"
local COLORS = Config.Art.Colors
local EBONY, IVORY = Build.rgb(COLORS.Ebony), Build.rgb(COLORS.Ivory)
local CLIMBS, FALLS = Build.rgb(COLORS.Mint), Build.rgb(COLORS.Brass)
-- Never only the colour: the lower, the bigger the number gets as well.
local TIERS = {
	{ Min = 1500, Color = IVORY, Size = 1 },
	{ Min = 1000, Color = Color3.fromRGB(255, 226, 150), Size = 1.08 },
	{ Min = 600, Color = Color3.fromRGB(255, 176, 96), Size = 1.18 },
	{ Min = 0, Color = Color3.fromRGB(255, 120, 104), Size = 1.32 },
}
local TOO_CLOSE = 5 -- studs from the camera: it would fill the picture
local STEP_SECONDS = 0.035
local WHY: { [string]: string } = {
	Whiff = "missed an attack",
	Hit = "got hit",
	Skill = "hit by a skill",
	GuardBreak = "block broken",
	Law = "a small mistake",
	Block = "good block",
	Parry = "great parry",
	Dodge = "great dodge",
}

local Ratings = {}

local cards: { [number]: Card } = {}

local function frame(parent: Instance, size: UDim2, color: Color3): Frame
	local made = Instance.new("Frame")
	made.BorderSizePixel = 0
	made.AnchorPoint = Vector2.new(0.5, 0.5)
	made.Position = UDim2.fromScale(0.5, 0.5)
	made.Size, made.BackgroundColor3 = size, color
	made.Parent = parent
	return made
end

local function text(parent: Instance, size: UDim2, at: UDim2, font: string): TextLabel
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Size, label.Position = size, at
	label.TextScaled = true
	label.TextColor3 = IVORY
	label.FontFace = Font.new(font, Enum.FontWeight.Bold)
	label.Parent = parent
	return label
end

local function make(body: ClientTypes.Body, rating: number): Card
	local head = (body.Model:FindFirstChild("Head") :: BasePart?) or body.Root
	local board = Instance.new("BillboardGui")
	board.Name = "Rating"
	board.LightInfluence = 0
	board.AlwaysOnTop = true
	board.MaxDistance = 200
	board.StudsOffsetWorldSpace = Vector3.new(0, 2.7, 0)
	board.Size = UDim2.fromScale(4, 2.3)
	board.Adornee = head
	local edge = frame(board, UDim2.fromScale(0.98, 0.62), IVORY)
	edge.Position = UDim2.fromScale(0.5, 0.33)
	local plate = frame(edge, UDim2.new(1, -4, 1, -4), EBONY)
	local card = {
		Board = board,
		Number = text(plate, UDim2.fromScale(0.92, 0.94), UDim2.fromScale(0.5, 0.5), Config.Art.Fonts.Clock.Family),
		Note = text(board, UDim2.fromScale(1, 0.3), UDim2.fromScale(0.5, 0.84), Config.Art.Fonts.Display.Family),
		Edge = edge,
		Shown = rating,
		NextAt = 0,
		NoteUntil = 0,
	}
	card.Note.TextStrokeTransparency, card.Note.TextStrokeColor3 = 0, EBONY
	board.Parent = head
	return card
end

local function draw(card: Card, rating: number)
	local now = os.clock()
	if card.Shown ~= rating and now >= card.NextAt then
		card.NextAt = now + STEP_SECONDS
		local way = rating - card.Shown
		local step = math.max(10, math.ceil(math.abs(way) / 5 / 10) * 10)
		card.Shown = if math.abs(way) <= step then rating else card.Shown + math.sign(way) * step
	end
	local tier = TIERS[#TIERS]
	for _, one in TIERS do
		if card.Shown >= one.Min then
			tier = one
			break
		end
	end
	local moving = card.Shown ~= rating
	local size = tier.Size * (if moving then 1.12 else 1)
	card.Board.Size = UDim2.fromScale(4 * size, 2.3 * size)
	card.Number.Text = tostring(card.Shown)
	card.Number.TextColor3 = tier.Color
	card.Edge.BackgroundColor3 = if moving then (if rating < card.Shown then FALLS else CLIMBS) else tier.Color
	card.Note.Visible = now < card.NoteUntil
end

-- each(lowest): called every frame with the lowest number in the room.
function Ratings.run(maid: ClientTypes.Maid, each: (lowest: number) -> ())
	local link = RunService.RenderStepped:Connect(function()
		local lowest = math.huge
		local seen: { [number]: boolean } = {}
		for id, body in Bodies.all() do
			local rating = body.Model:GetAttribute(ATTRIBUTE) :: number?
			if rating then
				seen[id] = true
				lowest = math.min(lowest, rating)
				local card = cards[id] or make(body, rating)
				cards[id] = card
				local away = (workspace.CurrentCamera.CFrame.Position - body.Root.Position).Magnitude
				card.Board.Enabled = away > TOO_CLOSE and not Doubles.isCovered(body)
				draw(card, rating)
			end
		end
		for id, card in cards do
			if not seen[id] then
				card.Board:Destroy()
				cards[id] = nil
			end
		end
		if lowest < math.huge then
			each(lowest)
		end
	end)
	maid:Add(function()
		link:Disconnect()
		for _, card in cards do
			card.Board:Destroy()
		end
		table.clear(cards)
	end)
end

-- For everybody outside; nil when nobody has a number.
function Ratings.lowest(): number?
	local lowest: number?
	for _, body in Bodies.all() do
		local rating = body.Model:GetAttribute(ATTRIBUTE) :: number?
		if rating then
			lowest = math.min(lowest or math.huge, rating)
		end
	end
	return lowest
end

function Ratings.note(id: number, change: number, why: string)
	local card = cards[id]
	if card then
		card.Note.Text = `{if change > 0 then "+" else ""}{change}  {WHY[why] or ""}`
		card.Note.TextColor3 = if change > 0 then CLIMBS else FALLS
		card.NoteUntil = os.clock() + 0.9
	end
end

return Ratings

--!strict
--[[
	Clocks: the clock over everybody's head in One Plus Zero. The server counts and tells two attributes, the whole seconds left
	and whether it runs; here they become a small tournament clock that is bright while it runs and amber when it gets tight.
]]

local Bodies = require("../../../Bodies")
local ClientTypes = require("../../../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Doubles = require("../../../Scenes/Doubles")
local Look = require("../Look")
local RunService = game:GetService("RunService")

type Card = {
	Board: BillboardGui,
	Number: TextLabel,
	Note: TextLabel,
	Edge: Frame,
	Bar: Frame,
	PressedAt: number,
	NoteUntil: number,
	TickedAt: number,
}

local LEFT, RUNS = "BulletClock", "BulletRuns"
local START = 60
local TIGHT, LAST = 20, 10 -- seconds on the clock
local TOO_CLOSE = 5 -- studs from the camera: it would fill the picture
local WAITS = Color3.fromRGB(122, 138, 146)
local PRESS_SECONDS = 0.14
local TICK_EVERY, TICK_TIGHT = 6, 3 -- seconds on the clock between two ticks

local Clocks = {}

local cards: { [number]: Card } = {}

local function frame(parent: Instance, size: UDim2, at: UDim2, color: Color3): Frame
	local made = Instance.new("Frame")
	made.BorderSizePixel = 0
	made.AnchorPoint = Vector2.new(0.5, 0.5)
	made.Position, made.Size, made.BackgroundColor3 = at, size, color
	made.Parent = parent
	return made
end

local function text(parent: Instance, size: UDim2, at: UDim2, font: string): TextLabel
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Size, label.Position = size, at
	label.TextScaled = true
	label.TextColor3 = Look.Paper
	label.FontFace = Font.new(font, Enum.FontWeight.Bold)
	label.Parent = parent
	return label
end

local function make(body: ClientTypes.Body): Card
	local head = (body.Model:FindFirstChild("Head") :: BasePart?) or body.Root
	local board = Instance.new("BillboardGui")
	board.Name = "Clock"
	board.LightInfluence = 0
	board.AlwaysOnTop = true
	board.MaxDistance = 200
	board.StudsOffsetWorldSpace = Vector3.new(0, 2.7, 0)
	board.Adornee = head
	local edge = frame(board, UDim2.fromScale(0.68, 0.46), UDim2.fromScale(0.5, 0.25), Look.Paper)
	local plate = frame(edge, UDim2.new(1, -4, 1, -4), UDim2.fromScale(0.5, 0.5), Look.Night)
	local bar = frame(plate, UDim2.fromScale(1, 0.1), UDim2.fromScale(0.5, 0.95), Look.Mint)
	local card = {
		Board = board,
		Number = text(plate, UDim2.fromScale(0.92, 0.86), UDim2.fromScale(0.5, 0.45), Config.Art.Fonts.Clock.Family),
		Note = text(board, UDim2.fromScale(1, 0.4), UDim2.fromScale(0.5, 0.74), Config.Art.Fonts.Display.Family),
		Edge = edge,
		Bar = bar,
		PressedAt = 0,
		NoteUntil = 0,
		TickedAt = START,
	}
	card.Note.TextStrokeTransparency, card.Note.TextStrokeColor3 = 0, Look.Night
	board.Parent = head
	return card
end

local function draw(card: Card, seconds: number, runs: boolean)
	local now = os.clock()
	local color = if not runs then WAITS elseif seconds <= LAST then Look.Amber else Look.Paper
	local pressed = now - card.PressedAt < PRESS_SECONDS
	-- Never only the colour: a clock that runs is bigger than one that waits, and the last seconds beat.
	local size = if not runs then 0.86 elseif seconds <= LAST then 1.2 + 0.08 * math.sin(now * 14) else 1
	card.Board.Size = UDim2.fromScale(5.4 * size, 3.1 * size)
	card.Board.StudsOffsetWorldSpace = Vector3.new(0, if pressed then 2.45 else 2.7, 0)
	card.Number.Text = string.format("%d:%02d", seconds // 60, seconds % 60)
	card.Number.TextColor3 = color
	card.Edge.BackgroundColor3 = if pressed then Look.Mint else color
	card.Bar.Size = UDim2.fromScale(math.clamp(seconds / START, 0, 1), 0.1)
	card.Bar.BackgroundColor3 = if seconds <= TIGHT then Look.Amber elseif runs then Look.Mint else WAITS
	card.Note.Visible = now < card.NoteUntil
end

local function tick(card: Card, body: ClientTypes.Body, seconds: number)
	local every = if seconds <= TIGHT then TICK_TIGHT else TICK_EVERY
	if seconds > card.TickedAt then
		card.TickedAt = seconds
	elseif card.TickedAt - seconds >= every then
		card.TickedAt = seconds
		Look.sound("ClockTick", body.Root, { Pitch = if seconds <= LAST then 1.25 else 1 })
	end
end

-- each(lowest): called every frame with the lowest clock in the room.
function Clocks.run(maid: ClientTypes.Maid, each: (lowest: number) -> ())
	local link = RunService.RenderStepped:Connect(function()
		local lowest = START
		local seen: { [number]: boolean } = {}
		local eye = workspace.CurrentCamera.CFrame.Position
		for id, body in Bodies.all() do
			local seconds = body.Model:GetAttribute(LEFT) :: number?
			if seconds then
				seen[id] = true
				lowest = math.min(lowest, seconds)
				local card = cards[id] or make(body)
				cards[id] = card
				local runs = body.Model:GetAttribute(RUNS) == true
				card.Board.Enabled = (eye - body.Root.Position).Magnitude > TOO_CLOSE and not Doubles.isCovered(body)
				draw(card, seconds, runs)
				if body.IsLocal and runs and card.Board.Enabled then
					tick(card, body, seconds)
				end
			end
		end
		for id, card in cards do
			if not seen[id] then
				card.Board:Destroy()
				cards[id] = nil
			end
		end
		each(lowest)
	end)
	maid:Add(function()
		link:Disconnect()
		for _, card in cards do
			card.Board:Destroy()
		end
		table.clear(cards)
	end)
end

-- For everybody outside; nil when nobody has a clock.
function Clocks.lowest(): number?
	local lowest: number?
	for _, body in Bodies.all() do
		local seconds = body.Model:GetAttribute(LEFT) :: number?
		if seconds then
			lowest = math.min(lowest or math.huge, seconds)
		end
	end
	return lowest
end

function Clocks.press(id: number)
	local card = cards[id]
	if card then
		card.PressedAt = os.clock()
	end
end

function Clocks.note(id: number, words: string, seconds: number)
	local card = cards[id]
	if card then
		card.Note.Text = words
		card.Note.TextColor3 = Look.Amber
		card.NoteUntil = os.clock() + seconds
	end
end

return Clocks

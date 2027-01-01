--!strict
--[[
	Introduction: the one question of a first visit, straight after the title: who do you want to play first? Everybody stands
	there in person. The first press chooses, the second one on the same card begins their lesson; whoever wants none plays
	at once. docs/v3/GAME.md, section 3.
]]

local Ask = require("./Shared/Ask")
local Cabinet = require("./Shared/Cabinet")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local ClientState = require("../Modes/ClientState")
local ClientTypes = require("../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local FirstChoice = require("@game/ReplicatedStorage/Shared/Core/FirstChoice")
local Layer = require("./Kit/Layer")
local Look = require("./Kit/Look")
local Make = require("./Kit/Make")
local Names = require("@game/ReplicatedStorage/Shared/Names")
local Now = require("./Shared/Now")
local Shape = require("./Kit/Shape")
local Slip = require("./Kit/Slip")
local Sounds = require("../Sound/Sounds")
local Theme = require("./Kit/Theme")
local Tile = require("./Kit/Tile")
local Words = require("./Words")
local Write = require("./Kit/Write")

local PHASE = "Introduction"
local GOOD = Config.Game.Introduction.GoodToStart
local ORDER = FirstChoice.order(Characters.all() :: any, GOOD)
local SHELF = 18 -- how much of its edge one sees between feet and card
local WORD_COLORS: { [string]: Theme.Tint } = { Easy = "Mint", Medium = "Brass", Hard = "Flag" }

type Card = { Tile: Tile.Tile, Cell: Frame, Words: { GuiObject }, Begin: Frame }
type Sizes = { Columns: number, Head: number, Foot: number, Card: number, Gap: number, Name: number, Plays: number }

local Introduction = { Order = Look.Layers.Cards, Holds = true, Focus = `Pick{ORDER[1]}` }

local cabinet: Cabinet.Cabinet? = nil
local chosen: string? = nil
local sent = false

function Introduction.Shows(now: Now.Now): boolean
	return now.Phase == PHASE
end

local function answer(name: string, id: string)
	if not sent then
		sent = true
		Ask(name, id, { "Phase" })
		-- No answer: the same press may be tried again.
		task.delay(Look.AnswerSeconds, function()
			sent = false
		end)
	end
end

local function opened(): Cabinet.Cabinet
	local case = cabinet or Cabinet.open(ORDER)
	if not cabinet then
		cabinet = case
		case:choose(chosen)
	end
	return case
end

function Introduction.start()
	Now.Changed:Connect(function()
		if cabinet and Now.State.Phase ~= PHASE then
			cabinet:close()
			cabinet, chosen, sent = nil, nil, false
		end
	end)
end

local function sizes(shape: Shape.Shape): Sizes
	if shape.Portrait then
		return {
			Columns = 3,
			Head = shape.Top + 60,
			Foot = 64,
			Card = 74,
			Gap = 6,
			Name = Look.Small,
			Plays = Look.Tiny - 1,
		}
	elseif shape.Compact then
		return { Columns = 6, Head = 52, Foot = 4, Card = 74, Gap = 6, Name = Look.Small, Plays = Look.Tiny - 1 }
	end
	return { Columns = 6, Head = 100, Foot = 16, Card = 94, Gap = 10, Name = Look.Big, Plays = Look.Small }
end

-- Name, the one line on how they play, and the plain word. Of the chosen one the word makes room for "Begin"; on a small
-- card the line as well, so that the button is large enough for a finger.
local function card(
	root: Frame,
	id: string,
	size: Sizes,
	at: Vector2,
	wide: number,
	high: number,
	isSmall: boolean,
	press: () -> ()
): Card
	local character = Characters.get(id)
	local cell = Make("Frame", {
		Name = `Cell{id}`,
		Position = UDim2.fromOffset(at.X, at.Y),
		Size = UDim2.fromOffset(wide, high - size.Card),
		Parent = root,
	})
	-- Whoever presses the figure instead of the card means the same.
	local body =
		Make("TextButton", { Name = `Figure{id}`, Size = UDim2.fromScale(1, 1), Selectable = false, Parent = cell })
	body.Activated:Connect(function()
		Sounds.play("Press")
		press()
	end)
	local tile = Tile.new({
		Parent = root,
		Name = `Pick{id}`,
		Position = UDim2.fromOffset(at.X, at.Y + high - size.Card),
		Size = UDim2.fromOffset(wide, size.Card),
		OnPress = press,
	})
	local foot = size.Name + 8
	Write.fit(tile.Face, Names.text(character.Name), 11, {
		Name = "Name",
		Font = "Display",
		TextSize = size.Name,
		TextXAlignment = Enum.TextXAlignment.Center,
		Position = UDim2.fromOffset(4, 3),
		Size = UDim2.new(1, -8, 0, size.Name + 5),
	})
	local plays = Write.text(tile.Face, character.Plays, {
		Name = "Plays",
		TextSize = size.Plays,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		AutomaticSize = Enum.AutomaticSize.None,
		LineHeight = 0.95,
		Position = UDim2.fromOffset(4, size.Name + 7),
		Size = UDim2.new(1, -8, 1, -size.Name - 7 - foot),
	})
	local word = FirstChoice.word(character.Difficulty)
	local line = Make("Frame", {
		Name = "Difficulty",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -3),
		Size = UDim2.fromOffset(70, foot - 4),
		Parent = tile.Face,
	})
	Make("Frame", {
		Name = "Square",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.fromOffset(10, 10),
		BackgroundColor3 = WORD_COLORS[word],
		Parent = line,
	}, { Make("UIStroke", { Color = "Ebony", Thickness = Look.ThinLine }) })
	Write.line(line, Words.Introduction[word], {
		Name = "Word",
		TextSize = size.Plays,
		Position = UDim2.fromOffset(17, 0),
		Size = UDim2.new(1, -17, 1, 0),
	})
	local begin = Make("Frame", {
		Name = "Begin",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -3),
		Size = UDim2.new(1, -8, 0, if isSmall then size.Card - size.Name - 18 else foot - 2),
		BackgroundColor3 = "Ebony",
		Visible = false,
		Parent = tile.Face,
	})
	Write.line(begin, Words.Introduction.Begin, {
		Name = "BeginWord",
		Font = "Display",
		TextSize = size.Name,
		TextColor3 = "Ivory",
		TextXAlignment = Enum.TextXAlignment.Center,
		Size = UDim2.fromScale(1, 1),
	})
	-- Written on the edge of the shelf, under their feet.
	if table.find(GOOD, id) then
		local mark = Slip({
			Name = "Good",
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.fromOffset(at.X + wide / 2, at.Y + high - size.Card - Look.ThinLine),
			Parent = root,
		}, SHELF - Look.ThinLine)
		Write.line(mark, Words.Introduction.Good, {
			TextSize = size.Plays,
			Size = UDim2.fromOffset(0, size.Plays + 4),
			AutomaticSize = Enum.AutomaticSize.X,
		})
	end
	return { Tile = tile, Cell = cell, Words = if isSmall then { line, plays } else { line }, Begin = begin }
end

local function heading(root: Frame, shape: Shape.Shape, size: Sizes)
	local narrow = shape.Compact
	local high = if narrow then 30 else 46
	local top = if shape.Portrait then shape.Top + 2 elseif narrow then 2 else 12
	local room = if shape.Portrait then shape.Width - 16 else shape.Width - 2 * 210
	Write.over(root, Words.Introduction.Title, {
		Name = "Question",
		Font = "Display",
		TextSize = if narrow then Look.Big + 1 else 42,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, top),
		Size = UDim2.fromOffset(room, high),
	})
	Write.over(root, Words.Introduction.Later, {
		Name = "Later",
		TextSize = if narrow then Look.Tiny else Look.Body,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, top + high),
		Size = UDim2.fromOffset(room, if narrow then 20 else 26),
	})
	local wide = if narrow then 168 else 190
	Tile.new({
		Parent = root,
		Name = "JustPlay",
		Text = Words.Introduction.JustPlay,
		TextSize = if narrow then Look.Tiny else Look.Small,
		AnchorPoint = if shape.Portrait then Vector2.new(0.5, 1) else Vector2.new(1, 0),
		Position = if shape.Portrait then UDim2.new(0.5, 0, 1, -10) else UDim2.new(1, -12, 0, if narrow then 2 else 14),
		Size = UDim2.fromOffset(wide, Look.TileHeight),
		OnPress = function()
			answer("JustPlay", chosen or ClientState.State.Character)
		end,
	})
end

function Introduction.build(root: Frame, maid: ClientTypes.Maid, shape: Shape.Shape): (number) -> ()
	local size = sizes(shape)
	local cards: { [string]: Card } = {}
	local margin = if shape.Compact then Look.MarginCompact else Look.Margin
	local rows = math.ceil(#ORDER / size.Columns)
	local wide = math.floor((shape.Width - 2 * margin - (size.Columns - 1) * size.Gap) / size.Columns)
	local high = math.floor((shape.Height - size.Head - size.Foot - (rows - 1) * size.Gap) / rows)

	local drawn: string? = nil
	local function show()
		drawn = chosen
		for id, one in cards do
			local isChosen = id == chosen
			one.Tile:set({ Chosen = isChosen })
			one.Begin.Visible = isChosen
			for _, words in one.Words do
				words.Visible = not isChosen
			end
		end
		if cabinet then
			cabinet:choose(chosen)
		end
	end
	heading(root, shape, size)
	for i, id in ORDER do
		local column, row = (i - 1) % size.Columns, math.floor((i - 1) / size.Columns)
		local at = Vector2.new(margin + column * (wide + size.Gap), size.Head + row * (high + size.Gap))
		cards[id] = card(root, id, size, at, wide, high, shape.Compact, function()
			if chosen == id then
				Sounds.play("Choose")
				answer("Learn", id)
			else
				chosen = id
			end
		end)
	end
	show()

	-- The corner of the whole screen, to know where in the picture a card is.
	local corner = Layer.new("IntroductionCorner", 0, shape, true)
	maid:Add(corner.Gui)
	return function()
		if drawn ~= chosen then
			show()
		end
		local case = opened()
		local origin = corner.Root.AbsolutePosition
		local cells = {}
		for id, one in cards do
			local at, box = one.Cell.AbsolutePosition - origin, one.Cell.AbsoluteSize
			local edge = SHELF * shape.Factor
			cells[id] =
				{ X = at.X + box.X / 2, Feet = at.Y + box.Y - edge, Width = box.X, Height = box.Y - edge, Edge = edge }
		end
		case:arrange(cells)
	end
end

return Introduction

--!strict
--[[
	Corner: top right, small and always there: changing character (the brass one, with words), players, menu, emotes. Below them today's tasks, which fold away after a few
	seconds or with the first blow, and the Pawns whenever their number changes.
]]

local Bodies = require("../Bodies")
local ClientState = require("../Modes/ClientState")
local ClientTypes = require("../ClientTypes")
local Events = require("../Events")
local Input = require("../Control/Input")
local KeyCap = require("./Kit/KeyCap")
local LeftEdge = require("./Shared/LeftEdge")
local Look = require("./Kit/Look")
local Make = require("./Kit/Make")
local Mine = require("./Shared/Mine")
local NextStep = require("./NextStep")
local Motion = require("./Kit/Motion")
local Newcomer = require("./Shared/Newcomer")
local Now = require("./Shared/Now")
local Numbers = require("./Shared/Numbers")
local Pages = require("./Kit/Pages")
local Shape = require("./Kit/Shape")
local Sheet = require("./Kit/Sheet")
local Sign = require("./Kit/Sign")
local Signs = require("./Signs")
local TaskLine = require("./Shared/TaskLine")
local Tile = require("./Kit/Tile")
local TopPlace = require("./Shared/TopPlace")
local Words = require("./Words")
local Write = require("./Kit/Write")

-- Later: not before the first K.O. of somebody new, and not in a lesson.
local BUTTONS: { { Button: string, Page: string, Sign: string, Text: string?, Later: boolean? } } = {
	{ Button = "Characters", Page = "Characters", Sign = "Characters", Text = Words.ChangeCharacter },
	{ Button = "Players", Page = "Players", Sign = "Players", Later = true },
	{ Button = "Menu", Page = "Menu", Sign = "Menu" },
	{ Button = "Emotes", Page = "EmoteWheel", Sign = "Emotes", Later = true },
}
local TEXT_WIDTH = 176 -- of the button that says what it is for
local WORDS_FROM = 1200 -- on a narrower screen (a tablet) its words would lie under the strip at the top
local LESSON_SIZE, LESSON_SHOWS = 36, 0.35 -- in a lesson: how large, and how much one still sees of them
local TODAY_SECONDS = 6
local PAWNS_SECONDS = 3
local AWAY = 340 -- where folded things wait, outside the screen

local Corner = { Order = Look.Layers.Hud }

local todayUntil = 0
local pawnsUntil = 0
local pawns: number? = nil
local greeted = false

function Corner.Shows(now: Now.Now): boolean
	return now.Phase == "Playing" and not now.Card and not now.InScene and now.Page == nil
end

function Corner.start()
	for _, one in BUTTONS do
		Input.on(one.Button, function(down)
			-- With a gamepad the D-pad walks through the menu that is open; B closes it.
			local walks = Input.device() == "Gamepad" and Pages.top() ~= nil
			local phase = Now.State.Phase
			if down and not walks and not Now.State.InScene and (phase == "Playing" or phase == "Watching") then
				Pages.toggle(one.Page)
			end
		end)
	end
	ClientState.Changed:Connect(function(field)
		if field == "Tasks" then
			-- One goal at a time: somebody new has the strip at the top.
			todayUntil = if NextStep.isNew() then 0 else os.clock() + TODAY_SECONDS
		elseif field == "Profile" then
			local new = Mine.get("Pawns")
			if pawns and pawns ~= new then
				pawnsUntil = os.clock() + PAWNS_SECONDS
			end
			pawns = new
		end
	end)
	Events.HitSeen:Connect(function(hit)
		local own = Bodies.mine()
		if own and (hit.Attacker == own.Id or hit.Victim == own.Id) then
			todayUntil = 0
			greeted = true
		end
	end)
end

-- isLesson: nobody needs them now. Two small signs without words, as pale as one can still find them.
local function buttons(root: Frame, shape: Shape.Shape, isNew: boolean, isLesson: boolean): number
	local size = if shape.Touch then 50 elseif isLesson then LESSON_SIZE else 46
	local wordless = isLesson or shape.Compact or shape.Portrait or shape.Width < WORDS_FROM
	local x = 0
	for i = #BUTTONS, 1, -1 do
		local one = BUTTONS[i]
		local key = KeyCap.text(one.Button)
		if key == "" and not shape.Touch then
			continue -- no button for it on this device; it is in the menu
		elseif one.Later and (isNew or isLesson) then
			continue
		end
		local text = if wordless then nil else one.Text
		local width = if text then TEXT_WIDTH else size
		local tile = Tile.new({
			Parent = root,
			Name = `Open{one.Page}`,
			Sign = one.Sign,
			Text = text,
			TextSize = if text then Look.Small else nil,
			Color = if one.Text and not isLesson then "Brass" else nil,
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -Look.Margin / 2 - Look.Shadow - x, 0, if shape.Compact then 6 else 12),
			Size = UDim2.fromOffset(width, size),
			OnPress = function()
				Pages.toggle(one.Page)
			end,
		})
		tile.Button.Selectable = shape.Gamepad and tile.Button.Selectable
		if isLesson then
			Make("Frame", {
				Name = "Veil",
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = "Ebony",
				BackgroundTransparency = LESSON_SHOWS,
				ZIndex = 10,
				Parent = tile.Block,
			})
		else
			KeyCap.new(key, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 1, 9),
				Parent = tile.Face,
			})
		end
		x += width + Look.Gap + 2
	end
	return x
end

-- Today's tasks as a small scoresheet.
local function today(root: Frame, side: number, at: UDim2, shape: Shape.Shape): Frame
	local tasks = ClientState.State.Tasks
	local line = if shape.Compact then 36 else 46
	local width = if shape.Compact then 230 else 270
	local head = 34
	local face, whole = Sheet({
		Name = "Today",
		AnchorPoint = Vector2.new(side, 0),
		Position = at,
		Size = UDim2.fromOffset(width, head + #tasks * line + 12),
		Visible = #tasks > 0,
		Parent = root,
	})
	local title = Words.Today
	if not greeted and Mine.get("TutorialDone") then
		title = Words.welcomeBack(Mine.rank())
	end
	Write.line(face, title, { Font = "Display", TextSize = Look.Big - 1, Position = UDim2.fromOffset(10, 4) })
	for i, task in tasks do
		TaskLine({
			Position = UDim2.fromOffset(10, head + (i - 1) * line),
			Size = UDim2.new(1, -20, 0, line - 4),
			Parent = face,
		}, task)
	end
	return whole
end

function Corner.build(root: Frame, maid: ClientTypes.Maid, shape: Shape.Shape): (number) -> ()
	local isNew, isLesson = Newcomer.isNew(), ClientState.State.Tutorial ~= nil
	local row = Make("Frame", { Name = "Buttons", Size = UDim2.fromScale(1, 1), Parent = root })
	local wide = buttons(row, shape, isNew, isLesson)
	-- On a phone held sideways the right side belongs to the thumb: the tasks come in from the left.
	local fromLeft = shape.Compact and not shape.Portrait
	local top = if fromLeft then shape.Top + 4 elseif shape.Portrait then 72 else 92
	local side = if fromLeft then 0 else 1
	local gap = Look.Margin / 2 + Look.Shadow
	local home = UDim2.new(side, if fromLeft then gap else -gap, 0, top)
	local away = UDim2.new(side, if fromLeft then -AWAY else AWAY, 0, top)
	local sheet = today(root, side, away, shape)
	local isOpen = false
	maid:Connect(ClientState.Changed, function(field: string)
		if field == "Tasks" or field == "Profile" then
			sheet:Destroy()
			sheet = today(root, side, away, shape)
			isOpen = false
		end
	end)

	local purse, purseWhole = Sheet({
		Name = "Pawns",
		AnchorPoint = Vector2.new(1, 0),
		Size = UDim2.fromOffset(116, 38),
		Visible = false,
		Parent = root,
	})
	Sign(Signs.button("Pawn"), { Position = UDim2.fromOffset(4, 4), Size = 24, Parent = purse }, { Paper = "Walnut" })
	local number = Write.line(purse, "", {
		Font = "Clock",
		TextXAlignment = Enum.TextXAlignment.Right,
		Position = UDim2.fromOffset(30, 0),
		Size = UDim2.new(1, -38, 1, 0),
	})
	local counted = Mine.get("Pawns")

	return function()
		local now = os.clock()
		if isNew ~= Newcomer.isNew() or isLesson ~= (ClientState.State.Tutorial ~= nil) then
			isNew, isLesson = Newcomer.isNew(), ClientState.State.Tutorial ~= nil
			row:ClearAllChildren()
			wide = buttons(row, shape, isNew, isLesson)
		end
		local wants = now < todayUntil and TopPlace.Taken == 0 and not isLesson
		if wants ~= isOpen then
			isOpen = wants
			Motion.to(sheet, { Position = if wants then home else away })
			LeftEdge.Taken = if wants and fromLeft then sheet.Size.Y.Offset + 8 else 0
		end
		purseWhole.Visible = now < pawnsUntil and not shape.Compact and not isNew and not isLesson -- there a slip at the top says it
		if purseWhole.Visible then
			-- Beside our buttons, or below them while the strip at the top is in use: it reaches as far as here.
			purseWhole.Position = if TopPlace.Taken > 0
				then UDim2.new(1, -gap, 0, top)
				else UDim2.new(1, -wide - Look.Margin, 0, 16)
			-- Counts up, like everything that is counted here.
			local goal = Mine.get("Pawns")
			counted += (goal - counted) * 0.15
			counted = if math.abs(goal - counted) < 1 then goal else counted
			number.Text = Numbers.spaced(counted)
		end
	end
end

return Corner

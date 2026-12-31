--!strict
--[[
	Lesson: half a minute at the lone king. First the offer, which goes away by itself; then one line at a time, the key it is
	about, and how often still; Screens/Coach shows the combo itself. Whoever hasn't done it after a while gets a second
	line. One press ends all of it.
]]

local Answer = require("./Shared/Answer")
local Bodies = require("../Bodies")
local Box = require("./Kit/Box")
local ComboCoach = require("./Shared/ComboCoach")
local ComboWalk = require("@game/ReplicatedStorage/Shared/Core/ComboWalk")
local ClientState = require("../Modes/ClientState")
local ClientTypes = require("../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Events = require("../Events")
local KeyCap = require("./Kit/KeyCap")
local Look = require("./Kit/Look")
local Make = require("./Kit/Make")
local Motion = require("./Kit/Motion")
local Now = require("./Shared/Now")
local OverHead = require("./Shared/OverHead")
local Pointer = require("./Shared/Pointer")
local Shape = require("./Kit/Shape")
local Sheet = require("./Kit/Sheet")
local Sign = require("./Kit/Sign")
local Signs = require("./Signs")
local Sounds = require("../Sound/Sounds")
local Tile = require("./Kit/Tile")
local TopPlace = require("./Shared/TopPlace")
local Words = require("./Words")
local Write = require("./Kit/Write")

local RULES = Config.Game.Tutorial
local OFFER_WIDTH, STEP_WIDTH = 380, 550
local OFFER_HIGH, STEP_HIGH = 112, 84
local PICTURE = 54 -- the key, or how it went
local DONE_SECONDS = 4
local NEAR_STUDS = 5
-- What stands on the picture where the device has no keys: the sign of the button to touch.
local TOUCH_SIGNS: { [string]: string } = {
	M1 = "Punch",
	Special = "Special",
	Block = "Block",
}
-- The steps about a skill of the combo: which blow of it.
local BLOWS: { [string]: (combo: { string }) -> number } = {
	Chain = function()
		return 4
	end,
	Combo = function(combo)
		return #combo
	end,
}

local Lesson = { Order = Look.Layers.Strips, Top = OFFER_HIGH + 6 }

-- GaveUp: done without having managed it. Help: they have been at it for a while.
type Step = {
	Step: string,
	Progress: number,
	Goal: number,
	Index: number,
	Of: number,
	King: number,
	Done: boolean?,
	GaveUp: boolean?,
	Help: boolean?,
}

local offeredUntil = 0
local doneUntil = 0
local running = false

local function what(): string?
	local step = ClientState.State.Tutorial
	if step then
		return step.Step
	elseif os.clock() < offeredUntil then
		return "Offer"
	elseif os.clock() < doneUntil then
		return "Done"
	end
	return nil
end

function Lesson.Shows(now: Now.Now): boolean
	return now.Phase == "Playing" and not now.InScene and not now.InDuel and now.Page == nil and what() ~= nil
end

function Lesson.start()
	ClientState.Toast:Connect(function(kind, data)
		if kind == "Offer" then
			offeredUntil = os.clock() + RULES.OfferSeconds
		elseif kind == "Badge" and data.Id == "Tutorial" then
			doneUntil = os.clock() + DONE_SECONDS
		end
	end)
	ClientState.Changed:Connect(function(field)
		if field == "Tutorial" then
			local now = ClientState.State.Tutorial ~= nil
			if now ~= running then
				running = now
				offeredUntil = 0
			end
		end
	end)
	Events.HitSeen:Connect(function(hit)
		-- Whoever is already hitting somebody has found out.
		local own = Bodies.mine()
		if own and hit.Attacker == own.Id then
			offeredUntil = 0
		end
	end)
end

local function buttonOf(step: string): string
	local route, blow = ComboCoach.Route, BLOWS[step]
	return if route and blow
		then ComboWalk.button(route.Character, route.Steps[blow(route.Steps)]) or "M1"
		else Words.LessonSteps[step].Button or "M1"
end

-- The key itself, big, in the language of the device in hand.
local function picture(face: Frame, button: string, size: number)
	local frame = Box({
		Name = "KeyPicture",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 12, 0.5, 0),
		Size = UDim2.fromOffset(size, size),
		Parent = face,
	}, { Face = "Maple" })
	local text = KeyCap.text(button)
	local drawing = KeyCap.drawing(text)
	if drawing then
		Sign(drawing, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = 36,
			Parent = frame,
		}, { Paper = "Walnut", Main = "Ivory" })
	elseif text == "" then
		local body = Bodies.mine()
		local number = tonumber(string.match(button, "^Skill(%d)$"))
		local move = if body and number then body.Character.Slots[number] else nil
		Sign(if move and body then Signs.move(body.Character, move) else Signs.button(TOUCH_SIGNS[button] or "Punch"), {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = 36,
			Parent = frame,
		}, { Paper = "Ebony", Main = "Walnut" })
	else
		Write.fit(frame, text, 12, {
			Font = "Clock",
			TextSize = if #text > 2 then Look.Body else Look.Title,
			TextXAlignment = Enum.TextXAlignment.Center,
			Position = UDim2.fromOffset(2, 0),
			Size = UDim2.new(1, -4, 1, 0),
		})
	end
end

local function squares(parent: Frame, step: { Progress: number, Goal: number }, props: { [string]: any })
	props.Name = "Progress"
	props.Size = UDim2.fromOffset(step.Goal * 22, 18)
	props.Parent = parent
	local row = Make("Frame", props)
	for i = 1, step.Goal do
		Make("Frame", {
			Name = "Square",
			Position = UDim2.fromOffset((i - 1) * 22 + 2, 0),
			Size = UDim2.fromOffset(16, 16),
			BackgroundColor3 = if i <= step.Progress then "Mint" else "Rule",
			Parent = row,
		}, { Make("UIStroke", { Color = "Ebony", Thickness = Look.ThinLine }) })
	end
end

function Lesson.build(root: Frame, maid: ClientTypes.Maid, shape: Shape.Shape): (number) -> ()
	local whole: Frame? = nil
	local known: string? = nil
	local since = 0
	local help: TextLabel? = nil
	local stopListening: (() -> ())? = nil

	local function clear()
		if stopListening then
			stopListening()
			stopListening = nil
		end
		if whole then
			whole:Destroy()
			whole = nil
		end
		help = nil
	end
	maid:Add(clear)
	local point = Pointer.new(root, "Lesson", "Brass", NEAR_STUDS)
	local thisOne = OverHead.new(maid, shape.Factor)

	local function sheet(wide: number, high: number): (Frame, number)
		local props, width = TopPlace.of(shape, wide)
		props.Name = "Lesson"
		props.Size = UDim2.fromOffset(width, high)
		props.Parent = root
		local face, made = Sheet(props)
		whole = made
		return face, width - 6
	end

	local function key(tile: Tile.Tile, text: string)
		tile.Button.Selectable = false
		KeyCap.new(text, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(4, 2), Parent = tile.Face })
	end

	local function drawOffer()
		local face, width = sheet(OFFER_WIDTH, OFFER_HIGH)
		Motion.enter(whole :: Frame, 0, -OFFER_HIGH)
		Write.fit(face, Words.LessonOffer, 14, {
			Font = "Display",
			TextSize = Look.Big + 2,
			TextXAlignment = Enum.TextXAlignment.Center,
			Position = UDim2.fromOffset(8, 6),
			Size = UDim2.new(1, -16, 0, 34),
		})
		local function yes()
			Sounds.play("Choose") -- the card stays until the lesson begins: the server may say "not now"
			ClientState.ask("Lesson", "Start")
		end
		local function no()
			Sounds.play("Press")
			offeredUntil = 0
			ClientState.ask("Lesson", "Stop")
		end
		local yesKey, noKey = Answer.keys()
		key(
			Tile.new({
				Parent = face,
				Text = Words.ShowMe,
				Color = "Brass",
				Position = UDim2.fromOffset(12, 46),
				Size = UDim2.fromOffset(width * 0.38 - 16, Look.TileHeight),
				OnPress = yes,
			}),
			yesKey
		)
		key(
			Tile.new({
				Parent = face,
				Text = Words.KnowHow,
				TextSize = if width < 340 then Look.Tiny else Look.Small,
				Position = UDim2.fromOffset(width * 0.38 + 6, 46),
				Size = UDim2.fromOffset(width * 0.62 - 20, Look.TileHeight),
				OnPress = no,
			}),
			noKey
		)
		stopListening = Answer.listen("Lesson", root, yes, no)
	end

	-- Between two steps: how it went.
	local function drawDone(gaveUp: boolean)
		local face = sheet(STEP_WIDTH, STEP_HIGH)
		local frame = Box({
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 12, 0.5, 0),
			Size = UDim2.fromOffset(PICTURE, PICTURE),
			Parent = face,
		}, { Face = if gaveUp then "Maple" else "Mint" })
		Sign(Signs.button(if gaveUp then "Lesson" else "Tick"), {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = 36,
			Parent = frame,
		})
		Write.fit(face, if gaveUp then Words.StepGaveUp else Words.StepDone, 12, {
			Name = "StepLine",
			TextSize = Look.Big,
			Position = UDim2.new(0, PICTURE + 26, 0.5, -19),
			Size = UDim2.new(1, -PICTURE - 40, 0, 38),
		})
	end

	local function drawStep(step: Step)
		local text = Words.LessonSteps[step.Step]
		if not text then
			return
		elseif step.Done then
			drawDone(step.GaveUp == true)
			return
		end
		local face, width = sheet(STEP_WIDTH, STEP_HIGH)
		local side = PICTURE
		picture(face, buttonOf(step.Step), side)
		local tileWidth = if width < 420 then 64 else 88
		local room = width - side - 26 - tileWidth - 18
		Write.fit(face, text.Line, 12, {
			Name = "StepLine",
			Font = "Display",
			TextSize = if width < 420 then Look.Big else Look.Title,
			TextWrapped = true,
			Position = UDim2.fromOffset(side + 26, 6),
			Size = UDim2.fromOffset(room, 38),
		})
		if step.Goal > 1 then
			squares(face, step, { Position = UDim2.fromOffset(side + 26, 50) })
		else
			Write.line(face, `{step.Index}/{step.Of}`, {
				Font = "Clock",
				TextSize = Look.Small,
				TextColor3 = "Quiet",
				Position = UDim2.fromOffset(side + 26, 48),
				Size = UDim2.fromOffset(60, 22),
			})
		end
		help = Write.fit(face, Words.LessonHelp[step.Step] or "", 10, {
			Name = "Help",
			TextSize = Look.Small,
			TextColor3 = "Quiet",
			Position = UDim2.fromOffset(side + 26 + math.max(step.Goal * 22 + 8, 44), 48),
			Size = UDim2.fromOffset(room - math.max(step.Goal * 22 + 8, 44), 24),
			Visible = false,
		})
		local function skip()
			Sounds.play("Press")
			ClientState.ask("Lesson", "Stop")
		end
		local _, noKey = Answer.keys()
		key(
			Tile.new({
				Parent = face,
				Text = Words.Skip,
				TextSize = Look.Small,
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -12, 0.5, 0),
				Size = UDim2.fromOffset(tileWidth, Look.TileHeight),
				OnPress = skip,
			}),
			noKey
		)
		stopListening = Answer.listen("Lesson", root, nil, skip)
	end

	return function()
		local now = what()
		local step: Step? = ClientState.State.Tutorial :: any
		local id = if step then `{step.Step}{step.Progress}{step.Done}` else now
		if id ~= known then
			local other = not (step and known and string.find(known, step.Step, 1, true) == 1)
			known = id
			clear()
			if other then
				since = os.clock()
			end
			if step then
				drawStep(step)
				if step.Done then
					Sounds.play("Choose")
				elseif other and whole then
					Sounds.play("Ready")
					Motion.enter(whole, 0, -STEP_HIGH)
				end
			elseif now == "Offer" then
				drawOffer()
			elseif now == "Done" then
				local face = sheet(STEP_WIDTH, 56)
				Write.fit(face, Words.LessonDone, 12, {
					TextSize = Look.Body,
					TextXAlignment = Enum.TextXAlignment.Center,
					Position = UDim2.fromOffset(10, 0),
					Size = UDim2.new(1, -20, 1, 0),
				})
			end
		end
		local king = if step then Bodies.get(step.King) else nil
		point(shape, king)
		thisOne(king)
		if help and step then
			help.Visible = os.clock() - since > RULES.HelpAfterSeconds or step.Help == true
		end
	end
end

return Lesson

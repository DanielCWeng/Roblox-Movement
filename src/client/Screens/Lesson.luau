--!strict
--[[
	Lesson: the strip at the top while somebody learns a character. One sentence at a time, what the move is good for; its key,
	which changes with what is to be done now; how often still; and the two ways on: skip this step, skip all of it. The combo
	itself is shown by Screens/Coach. The same place has the one line that offers a lesson to whoever is new to a character.
]]

local Answer = require("./Shared/Answer")
local Bodies = require("../Bodies")
local Box = require("./Kit/Box")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local ClientState = require("../Modes/ClientState")
local ClientTypes = require("../ClientTypes")
local ComboCoach = require("./Shared/ComboCoach")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Events = require("../Events")
local KeyCap = require("./Kit/KeyCap")
local LessonGuide = require("./Shared/LessonGuide")
local LessonPlan = require("@game/ReplicatedStorage/Shared/Core/LessonPlan")
local Look = require("./Kit/Look")
local Make = require("./Kit/Make")
local Motion = require("./Kit/Motion")
local Names = require("@game/ReplicatedStorage/Shared/Names")
local Now = require("./Shared/Now")
local OverHead = require("./Shared/OverHead")
local Pointer = require("./Shared/Pointer")
local Shape = require("./Kit/Shape")
local Sheet = require("./Kit/Sheet")
local Sign = require("./Kit/Sign")
local Signs = require("./Signs")
local Sounds = require("../Sound/Sounds")
local Theme = require("./Kit/Theme")
local Tile = require("./Kit/Tile")
local TopPlace = require("./Shared/TopPlace")
local Words = require("./Words")
local Write = require("./Kit/Write")

local WIDE = 640
local HIGH, HIGH_NARROW = 92, 146 -- narrow: the two tiles stand under the sentence
local NARROW = 440
local CORNER = 2 -- squares that stay in the corner during a lesson (Screens/Corner)
local OFFER_WIDE, OFFER_HIGH = 520, 66
local PICTURE = 60 -- the key, or how it went
local PAD = 12
local SKIPS = { 88, 100 } -- the two tiles
local SKIPS_SMALL = { 62, 76 }
local LINE = 24 -- the small line under the sentence
local SQUARE, SQUARES_MOST = 20, 4
local NEAR_STUDS = 5
local WAITS, ASKS = "Rule", "Brass" -- the face of the button: nothing to do for the moment, or now
-- What stands on the picture where the device has no keys: the sign of the button to touch.
local TOUCH_SIGNS: { [string]: string } = { M1 = "Punch", Block = "Block", Awaken = "Awaken" }

local Lesson = { Order = Look.Layers.Strips, Top = HIGH + 6 }

type Told = {
	Character: string,
	Step: string,
	Index: number,
	Of: number,
	Progress: number,
	Goal: number,
	King: number,
	Help: boolean,
	Watch: boolean,
	Done: boolean,
	GaveUp: boolean,
}

local offeredUntil = 0
local offered = "" -- whose lesson

local function nameOf(id: string): string
	return Names.text(Characters.get(id).Name)
end

function Lesson.Shows(now: Now.Now): boolean
	local isOffered = os.clock() < offeredUntil
	return now.Phase == "Playing"
		and not now.InScene
		and not now.InDuel
		and now.Page == nil
		and (ClientState.State.Tutorial ~= nil or isOffered)
end

function Lesson.start()
	ClientState.Toast:Connect(function(kind, data)
		if kind == "Offer" then
			offeredUntil, offered = os.clock() + Config.Game.Tutorial.OfferSeconds, data.Character
		end
	end)
	ClientState.Changed:Connect(function(field)
		if field == "Tutorial" then
			offeredUntil = 0
			ComboCoach.Lit = nil
		end
	end)
	Events.HitSeen:Connect(function(hit)
		-- Whoever is already hitting somebody would rather find out by themselves.
		local own = Bodies.mine()
		if own and hit.Attacker == own.Id then
			offeredUntil = 0
		end
	end)
end

-- The button itself, big, in the language of the device in hand. It lights up while it is asked for (see build).
local function picture(parent: Frame, button: string): (Frame, Frame)
	local face, whole = Box({
		Name = "KeyPicture",
		Position = UDim2.fromOffset(PAD, PAD + 2),
		Size = UDim2.fromOffset(PICTURE, PICTURE),
		Parent = parent,
	}, { Face = WAITS })
	local text = KeyCap.text(button)
	local drawing = KeyCap.drawing(text)
	local middle =
		{ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = 40, Parent = face }
	if drawing then
		Sign(drawing, middle, { Paper = "Walnut", Main = "Ivory" })
	elseif text == "" then
		local body = Bodies.mine()
		local number = tonumber(string.match(button, "^Skill(%d)$"))
		local character = if body then body.Character else nil
		local awake = body ~= nil and body.Model:GetAttribute("Awake") == true
		local kit: any = if character and awake then character.Awakening else character
		local move = if kit and number
			then kit.Slots[number]
			elseif character and button == "Special" then kit.Special or character.Special
			else nil
		Sign(
			if move and character then Signs.move(character, move) else Signs.button(TOUCH_SIGNS[button] or "Punch"),
			middle,
			{ Paper = "Ebony", Main = "Walnut" }
		)
	else
		Write.fit(face, text, 12, {
			Font = "Clock",
			TextSize = if #text > 2 then Look.Body else Look.Title,
			TextXAlignment = Enum.TextXAlignment.Center,
			Position = UDim2.fromOffset(2, 0),
			Size = UDim2.new(1, -4, 1, 0),
		})
	end
	return face, whole
end

local function badge(face: Frame, sign: string, color: Theme.Tint)
	local frame = Box({
		Name = "Badge",
		Position = UDim2.fromOffset(PAD, PAD + 2),
		Size = UDim2.fromOffset(PICTURE, PICTURE),
		Parent = face,
	}, { Face = color })
	Sign(Signs.button(sign), {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = 38,
		Parent = frame,
	})
end

-- How often still, as squares; a lot of them as a number.
local function progress(parent: Frame, told: Told, at: UDim2): number
	if told.Goal < 2 or told.Goal > SQUARES_MOST then
		return 0
	end
	local row = Make("Frame", {
		Name = "Progress",
		Position = at,
		Size = UDim2.fromOffset(told.Goal * SQUARE, LINE),
		Parent = parent,
	})
	for i = 1, told.Goal do
		Make("Frame", {
			Name = "Square",
			Position = UDim2.fromOffset((i - 1) * SQUARE + 2, 5),
			Size = UDim2.fromOffset(SQUARE - 6, SQUARE - 6),
			BackgroundColor3 = if i <= told.Progress then "Mint" else "Rule",
			Parent = row,
		}, { Make("UIStroke", { Color = "Ebony", Thickness = Look.ThinLine }) })
	end
	return told.Goal * SQUARE + 8
end

local function sentence(told: Told, step: LessonPlan.Step?): string
	if told.Watch then
		return Words.LessonWatch
	elseif told.Done then
		return if told.GaveUp then Words.StepGaveUp else Words.StepDone
	end
	return (step and step.Say) or Words.LessonSteps[told.Step] or ""
end

-- The small line: what to do with the button, or what somebody who can't get on should try.
local function small(told: Told, step: LessonPlan.Step): string
	local how = LessonGuide.How
	if told.Watch or told.Done then
		return ""
	elseif how == "Again" then
		return Words.LessonHow.Again
	elseif how == "Release" then
		return Words.LessonHow.Release
	elseif how == "Hold" and step.Move then
		return Words.LessonHow.Hold
	elseif step.First then
		local first, second = KeyCap.text(step.First.Button), KeyCap.text(step.Button)
		-- The buttons of a phone have no names: they light up one after the other.
		return if first == "" then Words.LessonHow.Two else Words.firstThen(first, second)
	elseif told.Help then
		return Words.LessonHelp[told.Step] or ""
	end
	return ""
end

function Lesson.build(root: Frame, maid: ClientTypes.Maid, shape: Shape.Shape): (number) -> ()
	local whole: Frame? = nil
	local key: Frame?, keyBox: Frame? = nil, nil
	local note: TextLabel? = nil
	local face: Frame
	local known, knownStep, knownButton = "", "", ""
	local stopListening: (() -> ())? = nil

	local function clear()
		if stopListening then
			stopListening()
			stopListening = nil
		end
		if whole then
			whole:Destroy()
		end
		whole, key, keyBox, note = nil, nil, nil, nil
		knownButton = ""
	end
	maid:Add(clear)
	local _, width = TopPlace.of(shape, WIDE, CORNER)
	Lesson.Top = (if width < NARROW then HIGH_NARROW else HIGH) + 6
	local point = Pointer.new(root, "Lesson", "Brass", NEAR_STUDS)
	local thisOne = OverHead.new(maid, shape.Factor)

	-- Returns how wide the inside is, and whether the tiles have to stand under the sentence.
	local function sheet(wide: number, high: number, highNarrow: number?): (number, boolean)
		local props, width = TopPlace.of(shape, wide, if ClientState.State.Tutorial then CORNER else nil)
		local narrow = highNarrow ~= nil and width < NARROW
		props.Name = "Lesson"
		props.Size = UDim2.fromOffset(width, if narrow then highNarrow :: number else high)
		props.Parent = root
		face, whole = Sheet(props)
		return width - 6, narrow
	end

	local function tile(props: Tile.Props, cap: string)
		props.Parent = face
		local made = Tile.new(props)
		made.Button.Selectable = false
		KeyCap.new(cap, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(4, 2), Parent = made.Face })
	end

	local function drawOffer()
		local name = nameOf(offered)
		local width = sheet(OFFER_WIDE, OFFER_HIGH)
		local yesWide, noWide = 104, if width < NARROW then 48 else 92
		Write.text(face, Words.newTo(name), {
			Name = "OfferLine",
			TextSize = if width < NARROW then Look.Small else Look.Body,
			TextYAlignment = Enum.TextYAlignment.Center,
			AutomaticSize = Enum.AutomaticSize.None,
			Position = UDim2.fromOffset(PAD, 0),
			Size = UDim2.new(1, -PAD * 2 - yesWide - noWide - 14, 1, 0),
		})
		local function yes()
			Sounds.play("Choose")
			ClientState.ask("Learn", offered) -- the line stays until it begins: the server may say "not now"
		end
		local function no()
			Sounds.play("Press")
			offeredUntil = 0
		end
		local yesKey, noKey = Answer.keys()
		tile({
			Name = "Learn",
			Text = Words.ShowMe,
			Color = "Brass",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -8 - noWide - 10, 0.5, 0),
			Size = UDim2.fromOffset(yesWide, Look.TileHeight),
			OnPress = yes,
		}, yesKey)
		tile({
			Name = "NotNow",
			Text = if width < NARROW then nil else Words.NotNow,
			Sign = if width < NARROW then "Close" else nil,
			TextSize = Look.Small,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -8, 0.5, 0),
			Size = UDim2.fromOffset(noWide, Look.TileHeight),
			OnPress = no,
		}, noKey)
		stopListening = Answer.listen("Lesson", root, yes, no)
	end

	local function drawOver(told: Told)
		sheet(WIDE, HIGH)
		badge(face, "Tick", "Brass")
		Write.fit(face, Words.thatIs(nameOf(told.Character)), 14, {
			Name = "StepLine",
			Font = "Display",
			TextSize = Look.Title,
			Position = UDim2.fromOffset(PICTURE + PAD * 2 + 4, 10),
			Size = UDim2.new(1, -PICTURE - PAD * 3 - 4, 0, 38),
		})
		Write.fit(face, Words.LessonOver, 11, {
			TextColor3 = "Quiet",
			TextSize = Look.Body,
			Position = UDim2.fromOffset(PICTURE + PAD * 2 + 4, 50),
			Size = UDim2.new(1, -PICTURE - PAD * 3 - 4, 0, 26),
		})
	end

	local function skips(width: number, narrow: boolean)
		local function all()
			Sounds.play("Press")
			ClientState.ask("Lesson", "Stop")
		end
		local function one()
			Sounds.play("Press")
			ClientState.ask("Lesson", "Next")
		end
		local sizes = if width < NARROW + 60 and not narrow then SKIPS_SMALL else SKIPS
		local allKey, oneKey = Answer.keys()
		local y = if narrow then UDim2.new(1, -8, 1, -8) else UDim2.new(1, -PAD, 0.5, 0)
		local anchor = if narrow then Vector2.one else Vector2.new(1, 0.5)
		tile({
			Name = "SkipStep",
			Text = Words.Skip,
			TextSize = Look.Small,
			AnchorPoint = anchor,
			Position = y,
			Size = UDim2.fromOffset(sizes[1], Look.TileHeight),
			OnPress = one,
		}, oneKey)
		tile({
			Name = "SkipAll",
			Text = Words.SkipAll,
			TextSize = if sizes == SKIPS_SMALL then Look.Tiny else Look.Small,
			AnchorPoint = anchor,
			Position = y - UDim2.fromOffset(sizes[1] + 10, 0),
			Size = UDim2.fromOffset(sizes[2], Look.TileHeight),
			OnPress = all,
		}, allKey)
		stopListening = Answer.listen("Lesson", root, all, one)
		return sizes[1] + sizes[2] + 10
	end

	local function drawStep(told: Told, step: LessonPlan.Step)
		local width, narrow = sheet(WIDE, HIGH, HIGH_NARROW)
		local tiles = skips(width, narrow)
		if told.Done then
			badge(face, if told.GaveUp then "Lesson" else "Tick", if told.GaveUp then "Maple" else "Mint")
		elseif told.Watch then
			badge(face, "Lesson", "Brass")
		end
		local left = PICTURE + PAD * 2 + 4
		local room = width - left - PAD - (if narrow then 0 else tiles + 6)
		Write.text(face, sentence(told, step), {
			Name = "StepLine",
			TextSize = if shape.Compact then Look.Body - 1 else Look.Big - 2,
			TextYAlignment = Enum.TextYAlignment.Center,
			AutomaticSize = Enum.AutomaticSize.None,
			Position = UDim2.fromOffset(left, 6),
			Size = UDim2.fromOffset(room, 50),
		})
		local at = UDim2.fromOffset(left, 58)
		local used = progress(face, told, at)
		if used == 0 then
			Write.line(face, `{told.Index}/{told.Of}`, {
				Name = "Count",
				Font = "Clock",
				TextSize = Look.Tiny,
				TextColor3 = "Quiet",
				Position = at,
				Size = UDim2.fromOffset(48, LINE),
			})
			used = 48
		end
		note = Write.fit(face, "", 11, {
			Name = "How",
			TextSize = Look.Small,
			Position = at + UDim2.fromOffset(used, 0),
			Size = UDim2.fromOffset(room - used, LINE),
		})
	end

	local function draw(told: Told?, step: LessonPlan.Step?)
		if told and not step then
			drawOver(told)
			Sounds.play("Ready")
		elseif told and step then
			drawStep(told, step)
			local now = `{told.Index}{told.Watch}`
			if told.Done then
				Sounds.play("Choose")
			elseif now ~= knownStep and whole then
				Sounds.play("Ready")
				Motion.enter(whole, 0, -HIGH)
			end
			knownStep = now
		elseif os.clock() < offeredUntil then
			drawOffer()
			Motion.enter(whole :: Frame, 0, -OFFER_HIGH)
		end
	end

	return function()
		LessonGuide.look()
		local told: Told? = ClientState.State.Tutorial
		local step = LessonGuide.step()
		local id = if told
			then `{told.Index}/{told.Progress}/{told.Done}/{told.Watch}`
			else `Offer{os.clock() < offeredUntil and offered}`
		if id ~= known then
			known = id
			clear()
			draw(told, step)
		end
		local king = if told and step then Bodies.get(told.King) else nil
		point(shape, king)
		thisOne(king)
		if not told or not step or told.Done or told.Watch then
			return
		end
		-- In the combo the coach says which button; where nothing is asked just now, the last one stays.
		local isCombo = told.Step == "Combo"
		local wanted = if isCombo then ComboCoach.Lit else LessonGuide.Button
		if not isCombo then
			ComboCoach.Lit = wanted
		end
		if note then
			note.Text = small(told, step)
		end
		local button = wanted or (if key then knownButton else step.Button)
		if button ~= knownButton then
			if keyBox then
				keyBox:Destroy()
			end
			key, keyBox = picture(face, button)
			knownButton = button
		end
		if key then
			key.BackgroundColor3 = Theme.color(if wanted then ASKS else WAITS)
		end
	end
end

return Lesson

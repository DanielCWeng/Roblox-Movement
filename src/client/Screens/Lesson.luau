--!strict
--[[
	Lesson: the prompt while somebody learns a character. It stands below the fighters, where one looks anyway, and says one
	thing: the key to press, large and red, and beside it "Press 1 to use ...". Under that, smaller, what it does, or why the
	last try missed. A second press at the right moment takes the whole prompt; what has worked turns it green. The same
	button turns red on the bar or on the glass (Shared/ComboCoach.Lit), and everything else steps back.
	The sentences: Shared/LessonText. Which button, and when: Shared/LessonGuide.
]]

local Answer = require("./Shared/Answer")
local Beacon = require("./Shared/Beacon")
local Bodies = require("../Bodies")
local Box = require("./Kit/Box")
local Camera = require("../View/Camera")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local ClientState = require("../Modes/ClientState")
local ClientTypes = require("../ClientTypes")
local ComboCoach = require("./Shared/ComboCoach")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Input = require("../Control/Input")
local KeyCap = require("./Kit/KeyCap")
local KeyRow = require("./Shared/KeyRow")
local LessonGuide = require("./Shared/LessonGuide")
local LessonPlan = require("@game/ReplicatedStorage/Shared/Core/LessonPlan")
local LessonText = require("./Shared/LessonText")
local Look = require("./Kit/Look")
local Make = require("./Kit/Make")
local Motion = require("./Kit/Motion")
local MoveNames = require("./Shared/MoveNames")
local Names = require("@game/ReplicatedStorage/Shared/Names")
local Now = require("./Shared/Now")
local OverHead = require("./Shared/OverHead")
local Pointer = require("./Shared/Pointer")
local Shape = require("./Kit/Shape")
local Sign = require("./Kit/Sign")
local Signs = require("./Signs")
local Sounds = require("../Sound/Sounds")
local Theme = require("./Kit/Theme")
local Tile = require("./Kit/Tile")
local Words = require("./Words")
local Write = require("./Kit/Write")

type Told = LessonText.Told & { Character: string, Of: number, Goal: number, King: number }
type Sizes = { -- in design pixels; Foot: of its lower edge over the lower edge of the screen, Side: of its middle
	Wide: number,
	High: number,
	Foot: number,
	Side: number,
	Key: number,
	RowKey: number, -- one of several
	Say: number,
	Note: number,
}

local PAD = 16
local NEAR_STUDS = 5
local POP = 1.12
local SKIP = { Width = 124, Height = 34 }
local SKIP_TOUCH = { Width = 112, Height = 40 }
local SKIPS_SHOW = 0.5 -- how much of those two one still sees
local STICK_ENDS = 172 -- from the left, where the prompt begins beside it
local STICK = { X = 96, Y = -96, Size = 110 } -- about where Roblox's stick comes up, from the lower left corner

-- How the prompt looks: its face, its edge, its writing (LessonText.Said.Look).
local LOOKS: { [string]: { Face: string, Edge: string, Ink: string } } = {
	Ask = { Face = "Ebony", Edge = "Ivory", Ink = "Ivory" },
	Now = { Face = "Flag", Edge = "Ivory", Ink = "Ivory" },
	Done = { Face = "Mint", Edge = "Ebony", Ink = "Ebony" },
	Watch = { Face = "Ink", Edge = "Sky", Ink = "Ivory" },
}

local Lesson = { Order = Look.Layers.Strips }

function Lesson.Shows(now: Now.Now): boolean
	return now.Phase == "Playing"
		and not now.InScene
		and not now.InDuel
		and now.Page == nil
		and ClientState.State.Tutorial ~= nil
end

function Lesson.start()
	ClientState.Changed:Connect(function(field)
		if field == "Tutorial" then
			ComboCoach.Lit = nil
			Camera.lower(if ClientState.State.Tutorial then Config.Game.Tutorial.LowerEyeStuds else 0)
		end
	end)
end

local function sizesOf(shape: Shape.Shape): Sizes
	if shape.Touch and shape.Portrait then
		return {
			Wide = math.min(shape.Width - 20, 440),
			High = 92,
			Foot = 300,
			Side = 0,
			Key = 56,
			RowKey = 30,
			Say = 20,
			Note = 15,
		}
	elseif shape.Compact then
		-- Between the stick and the buttons: those begin 256 from the right (Shared/TouchPlan).
		local wide = 440
		local side = math.min(0, shape.Width / 2 - 262 - wide / 2)
		return { Wide = wide, High = 88, Foot = 34, Side = side, Key = 62, RowKey = 38, Say = 26, Note = 16 }
	elseif shape.Touch then
		return { Wide = 560, High = 96, Foot = 60, Side = -60, Key = 66, RowKey = 46, Say = 27, Note = 18 }
	end
	return { Wide = 700, High = 104, Foot = 176, Side = 0, Key = 72, RowKey = 50, Say = 40, Note = 21 }
end

-- The drawing on a button, for a device whose buttons have no letters.
local function signOf(button: string): string
	local body = Bodies.mine()
	local move = nil
	if body then
		local isAwake = body.Model:GetAttribute("Awake") == true
		local kit: any = if isAwake then body.Character.Awakening else body.Character
		local number = tonumber(string.match(button, "^Skill(%d)$"))
		move = if number then kit.Slots[number] elseif button == "Special" then kit.Special else nil
		move = move or (if button == "Special" then body.Character.Special else nil)
	end
	return if body and move
		then Signs.move(body.Character, move)
		else Signs.button(if button == "M1" then "Punch" else button)
end

local function itemsOf(told: Told, step: LessonPlan.Step): { KeyRow.Item }
	if told.Step == "Combo" and ComboCoach.Route then
		return KeyRow.ofCombo(ComboCoach.Route.Character, ComboCoach.Route.Steps)
	end
	local item =
		{ Button = step.Button, Sign = signOf(step.Button), Times = if told.Step == "Punch" then told.Goal else 1 }
	if step.First then
		return { { Button = step.First.Button, Sign = signOf(step.First.Button), Times = 1 }, item }
	end
	return { item }
end

local function linesOf(told: Told, step: LessonPlan.Step): LessonText.Lines
	return {
		Device = Input.device(),
		Key = KeyCap.text(step.Button),
		First = if step.First then KeyCap.text(step.First.Button) else "",
		Move = MoveNames.name(
			Characters.get(told.Character),
			if told.Progress > 0 then step.Back or step.Move else step.Move
		),
	}
end

-- How many of its presses are done.
local function doneOf(told: Told, step: LessonPlan.Step): number
	if told.Step == "Combo" then
		return if ComboCoach.Route then ComboCoach.Route.Done else 0
	elseif told.Step == "Punch" then
		return told.Progress
	end
	return if LessonGuide.IsSecond then 1 else 0
end

-- The two ways out, small and dark in the middle of the upper edge.
local function skips(root: Frame, maid: ClientTypes.Maid, shape: Shape.Shape)
	local size = if shape.Touch then SKIP_TOUCH else SKIP
	local function all()
		Sounds.play("Press")
		ClientState.ask("Lesson", "Stop")
	end
	local function one()
		Sounds.play("Press")
		ClientState.ask("Lesson", "Next")
	end
	local allKey, oneKey = Answer.keys()
	local top = if shape.Portrait then shape.Top + 62 else 8 -- there under the three buttons of the corner
	local function tile(name: string, text: string, key: string, side: number, press: () -> ())
		local made = Tile.new({
			Parent = root,
			Name = name,
			Text = if key == "" then text else `{text} ({key})`,
			TextSize = Look.Tiny - 1,
			AnchorPoint = Vector2.new(if side < 0 then 1 else 0, 0),
			Position = UDim2.new(0.5, side * Look.Gap / 2, 0, top),
			Size = UDim2.fromOffset(
				if #key > 1 then size.Width + 70 elseif key == "" then size.Width else size.Width + 24,
				size.Height
			),
			OnPress = press,
		})
		made.Button.Selectable = false
		Make("Frame", {
			Name = "Veil",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = "Ebony",
			BackgroundTransparency = SKIPS_SHOW,
			ZIndex = 10,
			Parent = made.Block,
		})
	end
	tile("SkipStep", Words.Skip, oneKey, -1, one)
	tile("SkipAll", Words.SkipAll, allKey, 1, all)
	maid:Add(Answer.listen("Lesson", root, all, one))
end

-- Roblox's stick can't turn red: this is where it comes up.
local function stickMark(root: Frame): (isOn: boolean) -> ()
	local mark = Make("Frame", {
		Name = "Stick",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, STICK.X, 1, STICK.Y),
		Size = UDim2.fromOffset(STICK.Size, STICK.Size),
		BackgroundColor3 = "Flag",
		BackgroundTransparency = 0.45,
		Visible = false,
		Parent = root,
	}, { Make("UICorner", { CornerRadius = UDim.new(0.5, 0) }), Make("UIStroke", { Color = "Ivory", Thickness = 4 }) })
	Make("Frame", {
		Name = "Knob",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.4),
		Size = UDim2.fromScale(0.42, 0.42),
		BackgroundColor3 = "Ivory",
		Parent = mark,
	}, { Make("UICorner", { CornerRadius = UDim.new(0.5, 0) }) })
	local beacon: Beacon.Beacon? = nil
	return function(isOn)
		mark.Visible = isOn
		if isOn then
			beacon = beacon or Beacon.arrow(mark);
			(beacon :: Beacon.Beacon):step()
		end
	end
end

function Lesson.build(root: Frame, maid: ClientTypes.Maid, shape: Shape.Shape): (number) -> ()
	local size = sizesOf(shape)
	local face, whole = Box({
		Name = "Prompt",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, size.Side, 1, -size.Foot),
		Size = UDim2.fromOffset(size.Wide, size.High),
		Parent = root,
	}, { Face = "Ebony", Line = 4 })
	local edge = face.Parent :: Frame
	local scale = Make("UIScale", { Parent = whole })
	local inside: Frame? = nil
	local row: KeyRow.KeyRow? = nil
	local known, knownStep = "", ""
	skips(root, maid, shape)
	local point = Pointer.new(root, "Lesson", "Flag", NEAR_STUDS)
	local thisOne = OverHead.new(maid, shape.Factor)
	local atStick = stickMark(root)

	local function write(parent: Frame, left: number, wide: number, said: LessonText.Said, ink: string)
		local room = wide - left - PAD - 8
		local isAlone = said.Note == ""
		local high = size.High - 8
		-- What to press may take two lines if it has to, and what it does as well: nobody reads what is cut off.
		local split = math.floor(high * (if isAlone then 1 else 0.52))
		Write.fit(parent, said.Say, 14, {
			Name = "Say",
			Font = "Display",
			TextSize = size.Say,
			TextColor3 = ink,
			TextWrapped = true,
			TextYAlignment = if isAlone then Enum.TextYAlignment.Center else Enum.TextYAlignment.Bottom,
			Position = UDim2.fromOffset(left, 2),
			Size = UDim2.fromOffset(room, split - 2),
		})
		Write.fit(parent, said.Note, 11, {
			Name = "Note",
			TextSize = size.Note,
			TextColor3 = ink,
			TextWrapped = true,
			TextYAlignment = Enum.TextYAlignment.Top,
			Position = UDim2.fromOffset(left, split + 2),
			Size = UDim2.fromOffset(room, high - split - 4),
		})
	end

	-- A new sentence, or the same one in another colour.
	local function draw(said: LessonText.Said, items: { KeyRow.Item }?)
		if inside then
			inside:Destroy()
		end
		local look = LOOKS[said.Look]
		face.BackgroundColor3, edge.BackgroundColor3 = Theme.color(look.Face), Theme.color(look.Edge)
		local new = Make("Frame", { Name = "Inside", Size = UDim2.fromScale(1, 1), Parent = face })
		inside, row = new, nil
		-- While one walks with a finger the mark on the glass is the picture, and the prompt leaves it free.
		local isAtStick = shape.Touch and not shape.Portrait and items ~= nil and items[1].Button == "Move"
		local begins = shape.Width / 2 + size.Side - size.Wide / 2
		local cut = if isAtStick then math.max(0, STICK_ENDS - begins) else 0
		whole.Size = UDim2.fromOffset(size.Wide - cut, size.High)
		whole.Position = UDim2.new(0.5, size.Side + cut / 2, 1, -size.Foot)
		local key = if items and #items > 1 then size.RowKey else size.Key
		local width = key
		if isAtStick then
			width = -PAD
		elseif items then
			local made = KeyRow.new(items, key, {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, PAD + 2, 0.5, 0),
				Parent = new,
			})
			row, width = made, made.Width
		else
			Sign(Signs.button(if said.Look == "Done" then "Tick" else "Eye"), {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, PAD, 0.5, 0),
				Size = math.floor(key / 12) * 12,
				Parent = new,
			}, { Paper = look.Ink, Main = look.Ink })
		end
		write(new, PAD * 2 + width + 6, size.Wide - cut, said, look.Ink)
	end

	local function sound(told: Told, said: LessonText.Said)
		local step = `{told.Index}{told.Watch}{told.Done}`
		if said.Look == "Done" then
			Sounds.play("Choose")
		elseif said.Look == "Now" or step ~= knownStep then
			Sounds.play("Ready")
		end
		knownStep = step
	end

	return function()
		LessonGuide.look()
		ComboCoach.Top = size.Foot + size.High
		local told: Told? = ClientState.State.Tutorial
		if not told then
			return
		end
		local step = LessonGuide.step()
		local isAsking = step ~= nil and not told.Done and not told.Watch
		ComboCoach.Lit = if isAsking then LessonGuide.Button else nil
		local said: LessonText.Said
		if step then
			said = LessonText.of(told, step, LessonGuide.How, linesOf(told, step))
		else
			said = {
				Say = Words.Lesson.Over,
				Note = Words.lessonOver(Names.text(Characters.get(told.Character).Name)),
				Look = "Done",
			}
		end
		local id = `{told.Index}/{said.Say}/{said.Note}/{said.Look}`
		if id ~= known then
			known = id
			draw(said, if step and isAsking then itemsOf(told, step) else nil)
			sound(told, said)
			Motion.pop(scale, POP)
		end
		if row and step then
			row:show(doneOf(told, step), LessonGuide.Button ~= nil)
			row:fill(LessonGuide.Held)
		end
		local king = if step then Bodies.get(told.King) else nil
		local own = Bodies.mine()
		local isWalk = isAsking and told.Step == "Walk"
		point(shape, king)
		if isWalk and king and own then
			local studs = math.floor((king.Root.Position - own.Root.Position).Magnitude + 0.5)
			thisOne(king, Words.studsAway(studs))
		else
			thisOne(nil)
		end
		atStick(isWalk and shape.Touch)
	end
end

return Lesson

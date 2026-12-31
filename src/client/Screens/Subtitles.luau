--!strict
--[[
	Subtitles: what is said, the big titles of the scenes, and the two bars of a cutscene. In a scene the lines stand on the
	lower bar; in a fight above the health bar, on a dark strip, so that they never depend on what is behind them.
]]

local BoothPage = require("./Shared/BoothPage")
local ClientTypes = require("../ClientTypes")
local Column = require("./Shared/Column")
local ComboCoach = require("./Shared/ComboCoach")
local Events = require("../Events")
local Input = require("../Control/Input")
local KeyCap = require("./Kit/KeyCap")
local Lay = require("./Kit/Lay")
local Look = require("./Kit/Look")
local Make = require("./Kit/Make")
local Motion = require("./Kit/Motion")
local Now = require("./Shared/Now")
local ScenePlayer = require("../Scenes/ScenePlayer")
local Settings = require("../Modes/Settings")
local Shape = require("./Kit/Shape")
local Theme = require("./Kit/Theme")
local Words = require("./Words")
local Write = require("./Kit/Write")

local OVER_COACH = 34 -- over Screens/Coach, with room for one line of Screens/Hud in between
local BELOW_SAFE = 22 -- on a phone this screen begins lower than theirs: under the safe area
local BAR = 0.11 -- of the height, each
local TITLE_SECONDS = 1.7
local BESIDE = 46 -- the strip is so much wider than its words
local SECONDS_PER_LETTER, LEAST_SECONDS = 0.055, 1.6

type Line = { Text: string, Color: Color3?, Until: number }

local Subtitles = { Order = Look.Layers.Bars, Whole = true }

local line: Line? = nil
local title: { Text: string, Below: string?, At: number }? = nil

function Subtitles.Shows(_now: Now.Now): boolean
	return true
end

function Subtitles.start()
	Events.Said:Connect(function(body, text, seconds)
		line = {
			Text = text,
			Color = if body then Theme.character(body.Character).Main else nil,
			Until = os.clock() + (seconds or math.max(LEAST_SECONDS, #text * SECONDS_PER_LETTER)),
		}
	end)
	Events.Titled:Connect(function(text, below)
		title = { Text = text, Below = below, At = os.clock() }
	end)
end

-- Outside of scenes: above the HUD; over the shelf with the figures; next to an open menu; under the top edge while the K.O. card is up.
local function place(shape: Shape.Shape): UDim2
	local now = Now.State
	local overCoach = ComboCoach.reach() + OVER_COACH + if shape.Touch then BELOW_SAFE else 0
	if Column.isUsed(shape, now) then
		return UDim2.fromOffset(Column.width(shape) / 2, shape.Top + 170)
	elseif now.PageKind == "Whole" then
		return (BoothPage.saysAt(shape))
	elseif now.Page and not shape.Portrait then
		return UDim2.new(0.22, 0, 1, if shape.Compact then -72 else -Look.Margin - 120)
	elseif now.Phase == "KnockedOut" then
		return UDim2.new(0.5, 0, 0, 200)
	elseif shape.Compact and not shape.Portrait then
		return UDim2.new(0.44, 0, 1, -math.max(150, overCoach)) -- left of the skills
	end
	return UDim2.new(0.5, 0, 1, -math.max(if shape.Portrait then 410 else 250, overCoach))
end

local function widthOf(shape: Shape.Shape, widest: number): number
	if Column.isUsed(shape, Now.State) then
		return Column.width(shape) - BESIDE
	elseif Now.State.PageKind == "Whole" then
		local _, width = BoothPage.saysAt(shape)
		return math.min(widest, width - BESIDE)
	end
	return widest
end

function Subtitles.build(root: Frame, _maid: ClientTypes.Maid, shape: Shape.Shape): (number) -> ()
	local bars = {}
	for i = 0, 1 do
		bars[i] = Make("Frame", {
			Name = if i == 0 then "BarAbove" else "BarBelow",
			AnchorPoint = Vector2.new(0, i),
			Position = UDim2.fromScale(0, i),
			Size = UDim2.fromScale(1, 0),
			BackgroundColor3 = "Ebony",
			Parent = root,
		})
	end
	local strip = Make("Frame", {
		Name = "Said",
		AnchorPoint = Vector2.new(0.5, 1),
		AutomaticSize = Enum.AutomaticSize.XY,
		BackgroundColor3 = "Ebony",
		BackgroundTransparency = 0.25,
		Visible = false,
		Parent = root,
	}, { Lay.row(8), Lay.pad(12, 5) })
	local speaker = Make("Frame", {
		Name = "Speaker",
		Size = UDim2.fromOffset(6, 24),
		BackgroundColor3 = "Brass",
		Parent = strip,
	})
	local widest = shape.Width * (if shape.Portrait then 0.86 elseif shape.Compact then 0.36 else 0.56)
	local words = Write.text(strip, "", {
		TextSize = if shape.Compact then Look.Body else Look.Big,
		TextColor3 = "Ivory",
		LayoutOrder = 2,
		Size = UDim2.new(),
		AutomaticSize = Enum.AutomaticSize.XY,
	})
	local limit = Make("UISizeConstraint", { MaxSize = Vector2.new(widest, math.huge), Parent = words })

	local banner = Make("Frame", {
		Name = "Title",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.42),
		Size = UDim2.new(1, 0, 0, 100),
		Visible = false,
		Parent = root,
	})
	local scale = Make("UIScale", { Parent = banner })
	local big = Write.over(banner, "", {
		Font = "Display",
		TextSize = if shape.Portrait then 40 elseif shape.Compact then 46 else 76,
		Size = UDim2.new(1, 0, 0, 84),
	})
	local below = Write.over(banner, "", { TextSize = Look.Big, Position = UDim2.fromOffset(0, 84) })

	local skip = Make("Frame", {
		Name = "Skip",
		AnchorPoint = Vector2.new(1, 1),
		Size = UDim2.fromOffset(0, 26),
		AutomaticSize = Enum.AutomaticSize.X,
		Visible = false,
		ZIndex = 3,
		Parent = root,
	}, { Lay.row(8) })
	if Input.device() ~= "Touch" then
		KeyCap.of("Jump", { Parent = skip })
	end
	Write.over(skip, Words.HoldToSkip, {
		TextSize = Look.Small,
		LayoutOrder = 2,
		Size = UDim2.fromOffset(0, 24),
		AutomaticSize = Enum.AutomaticSize.X,
	})

	local bar = 0
	local known: any = nil
	return function(dt)
		local inScene = Now.State.InScene
		local goal = if inScene and not shape.Portrait then BAR else 0
		if bar ~= goal then
			bar += (goal - bar) * math.min(1, dt * 14)
			bar = if math.abs(goal - bar) < 0.002 then goal else bar
			for i = 0, 1 do
				bars[i].Size = UDim2.fromScale(1, bar)
			end
		end
		local clock = os.clock()
		local said = line
		local covered = shape.Portrait and Now.State.PageKind == "Side"
		local shows = said ~= nil and clock < said.Until and Settings.get("Subtitles") and not covered
		strip.Visible = shows
		if shows and said then
			if words.Text ~= said.Text then
				words.Text = said.Text
			end
			speaker.BackgroundColor3 = said.Color or Theme.color("Brass")
			limit.MaxSize = Vector2.new(if inScene then widest else widthOf(shape, widest), math.huge)
			strip.Position = if inScene
				then UDim2.new(0.5, 0, 1 - math.max(bar, 0.06), if shape.Portrait then -60 else -10)
				else place(shape)
			strip.BackgroundTransparency = if inScene then 0.45 else 0.25
		end
		local now = title
		local running = now ~= nil and clock - now.At < TITLE_SECONDS
		banner.Visible = running
		if running and now and known ~= now then
			known = now
			big.Text = now.Text
			below.Text = now.Below or ""
			Motion.pop(scale, 1.25, 0.2)
		end
		local canSkip = inScene and ScenePlayer.canSkip()
		skip.Visible = canSkip
		if canSkip then
			skip.Position = UDim2.new(1, -Look.Margin - 20, 1, -12)
		end
	end
end

return Subtitles

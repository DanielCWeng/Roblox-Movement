--!strict
--[[
	EvalBar: the awakening meter, standing up like the bar beside the board in every chess program: white rises from below.
	Full it turns to brass and breathes. Awakened it is the time that is left. A character who counts points (Meter "Score")
	gets six squares instead.
]]

local Box = require("../Kit/Box")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local KeyCap = require("../Kit/KeyCap")
local Look = require("../Kit/Look")
local Make = require("../Kit/Make")
local Theme = require("../Kit/Theme")
local Vitals = require("../../Vitals")
local Words = require("../Words")

export type EvalBar = { Whole: Frame, show: (EvalBar, vitals: Vitals.Vitals, longest: number) -> () }

local POINTS = 6
local FULL = 100
local FOOT = 20 -- pixels at the start of the bar that are always white, for the figure to stand on

local EvalBar = {}
EvalBar.__index = EvalBar

-- lying: on its side, for screens held upright. options.Width: how thick.
function EvalBar.new(props: { [string]: any }, options: { Lying: boolean?, TextSize: number? }): EvalBar
	local face, whole = Box(props, { Face = "Shade", Clip = true })
	local lying = options.Lying == true
	local fill = Make("Frame", {
		Name = "Fill",
		AnchorPoint = if lying then Vector2.zero else Vector2.new(0, 1),
		Position = if lying then UDim2.new() else UDim2.fromScale(0, 1),
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = "Ivory",
		Parent = face,
	})
	local middle = Make("Frame", {
		Name = "Middle",
		Position = if lying then UDim2.fromScale(0.5, 0) else UDim2.fromScale(0, 0.5),
		Size = if lying then UDim2.new(0, 2, 1, 0) else UDim2.new(1, 0, 0, 2),
		BackgroundColor3 = "Flag",
		BackgroundTransparency = 0.3,
		Parent = face,
	})
	local foot = if lying then 58 else FOOT
	local text = Make("TextLabel", {
		Name = "Value",
		Font = "Clock",
		TextSize = options.TextSize or Look.Tiny + 2,
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = if lying then UDim2.new(0, foot, 1, 0) else UDim2.new(1, 0, 0, foot),
		BackgroundColor3 = "Ivory",
		ZIndex = 3,
		Parent = face,
	})
	local key = Make("Frame", {
		Name = "KeyPlace",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = if lying then UDim2.new(1, -16, 0.5, 11) else UDim2.new(0.5, 0, 0, -6),
		Size = UDim2.fromOffset(26, 24),
		Visible = false,
		ZIndex = 4,
		Parent = whole,
	})
	KeyCap.of("Awaken", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(28, 26),
		TextSize = Look.Body,
		Parent = key,
	})
	-- What the key does, or a full bar looks like one that is stuck.
	local caption = Make("TextLabel", {
		Name = "Caption",
		Text = Words.PressToAwaken,
		TextSize = Look.Small,
		TextColor3 = "Ivory",
		BackgroundColor3 = "Ebony",
		AnchorPoint = if lying then Vector2.new(1, 0.5) else Vector2.new(0.5, 1),
		Position = if lying then UDim2.new(0, -8, 0.5, 0) else UDim2.new(0.5, 0, 0, -8),
		Size = UDim2.fromOffset(60, 22),
		Visible = false,
		ZIndex = 4,
		Parent = key,
	})
	local squares: { Frame } = {}
	for i = 1, POINTS do
		local from = (i - 1) / POINTS
		squares[i] = Make("Frame", {
			Name = `Point{i}`,
			AnchorPoint = if lying then Vector2.zero else Vector2.new(0, 1),
			Position = if lying then UDim2.new(from, 1, 0, 1) else UDim2.new(0, 1, 1 - from, -1),
			Size = if lying then UDim2.new(1 / POINTS, -2, 1, -2) else UDim2.new(1, -2, 1 / POINTS, -2),
			BackgroundColor3 = "Ivory",
			Visible = false,
			ZIndex = 2,
			Parent = face,
		})
	end
	return setmetatable({
		Whole = whole,
		Fill = fill,
		Middle = middle,
		Text = text,
		Key = key,
		Caption = caption,
		Squares = squares,
		Lying = lying,
		Kind = "",
		Shown = 0,
	}, EvalBar) :: any
end

function EvalBar.show(self: any, vitals: Vitals.Vitals, longest: number)
	local awaken = vitals.Awaken
	local points = vitals.Meter == "Score" and not awaken.Awake
	local ready = awaken.Ready or awaken.DomainReady
	local kind = (if ready then "Ready" elseif awaken.Awake then "Awake" else "Eval")
		.. (if points then "Points" else "")
	if kind ~= self.Kind then
		self.Kind = kind
		self.Fill.BackgroundColor3 = Theme.color(if ready or awaken.Awake then "Brass" else "Ivory")
		self.Text.BackgroundColor3 = self.Fill.BackgroundColor3
		self.Key.Visible = ready
		self.Caption.Visible = ready and KeyCap.text("Awaken") ~= "" -- on touch the button says it
		self.Middle.Visible = not points and not awaken.Awake
		self.Fill.Visible = not points
		self.Text.Visible = not points
	end
	if ready then
		local another = if Characters.get(vitals.Character).Ultimate
			then Words.PressForUltimate
			else Words.PressForDomain
		self.Caption.Text = if awaken.Awake then another else Words.PressToAwaken
	end
	if points then
		for i, square in self.Squares do
			square.Visible = i <= vitals.Score
			square.BackgroundColor3 = Theme.color(if ready then "Brass" elseif i % 2 == 0 then "Rule" else "Ivory")
		end
		return
	elseif self.Squares[1].Visible then
		for _, square in self.Squares do
			square.Visible = false
		end
	end
	local goal
	if awaken.Awake then
		goal = math.clamp(awaken.SecondsLeft / math.max(longest, 1), 0, 1)
		self.Text.Text = tostring(math.ceil(awaken.SecondsLeft))
	else
		goal = vitals.Eval / FULL
		self.Text.Text = vitals.EvalText
	end
	self.Shown += (goal - self.Shown) * 0.25
	self.Fill.Size = if self.Lying then UDim2.fromScale(self.Shown, 1) else UDim2.fromScale(1, self.Shown)
	if ready then
		-- Two seconds in and out: it waits, it doesn't blink.
		local breath = 0.5 + 0.5 * math.sin(os.clock() * math.pi)
		self.Fill.BackgroundColor3 = Theme.color("Brass"):Lerp(Theme.color("BrassEdge"), breath)
		self.Text.BackgroundColor3 = self.Fill.BackgroundColor3
	end
end

return EvalBar

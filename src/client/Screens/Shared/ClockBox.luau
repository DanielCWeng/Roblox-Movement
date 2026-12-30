--!strict
--[[
	ClockBox: your chess clock, a walnut box with a green display. It is what an escape from the floor costs. While you are
	down it says which key gets you up, as soon as there is enough on it.
]]

local Box = require("../Kit/Box")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Lay = require("../Kit/Lay")
local Look = require("../Kit/Look")
local Make = require("../Kit/Make")
local Theme = require("../Kit/Theme")
local Vitals = require("../../Vitals")
local Words = require("../Words")

export type ClockBox = { Whole: Frame, show: (ClockBox, vitals: Vitals.Vitals) -> () }

local COST = Config.Feel.Clock.EscapeCostSeconds

local ClockBox = {}
ClockBox.__index = ClockBox

-- alone: there is no dash tile beside it to say how one gets up.
function ClockBox.new(props: { [string]: any }, small: boolean, alone: boolean): ClockBox
	props.Size = if small then UDim2.fromOffset(92, 34) else UDim2.fromOffset(112, 46)
	local face, whole = Box(props, { Face = "Walnut" })
	local glass = Make("Frame", {
		Name = "Glass",
		Position = 4,
		Size = UDim2.new(1, -8, 1, -8),
		BackgroundColor3 = "Display",
		Parent = face,
	})
	local text = Make("TextLabel", {
		Name = "Time",
		Font = "Clock",
		TextSize = if small then Look.Body else Look.Big,
		Size = UDim2.fromScale(1, 1),
		Parent = glass,
	})
	-- What it is good for, in the one moment when that matters.
	local hint = Make("Frame", {
		Name = "Hint",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, 0, 0, -14),
		Size = UDim2.fromOffset(0, 26),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = "Mint",
		Visible = false,
		Parent = whole,
	}, { Lay.row(6), Lay.pad(6, 0), Make("UIStroke", { Color = "Ebony", Thickness = Look.ThinLine }) })
	local word = Make("TextLabel", {
		TextSize = Look.Small,
		LayoutOrder = 2,
		Size = UDim2.fromOffset(0, 24),
		AutomaticSize = Enum.AutomaticSize.X,
		Parent = hint,
	})
	return setmetatable(
		{ Whole = whole, Glass = glass, Text = text, Hint = hint, Word = word, Alone = alone },
		ClockBox
	) :: any
end

function ClockBox.show(self: any, vitals: Vitals.Vitals)
	if self.Text.Text ~= vitals.ClockText then
		self.Text.Text = vitals.ClockText
	end
	local enough = vitals.ClockSeconds >= COST
	if enough ~= self.Enough then
		self.Enough = enough
		self.Glass.BackgroundColor3 = Theme.color(if enough then "Display" else "MapleDark")
	end
	local can = vitals.CanEscape or vitals.CanBurst
	if self.Hint.Visible ~= can then
		self.Hint.Visible = can
		self.Word.Text = if vitals.CanBurst then Words.Burst elseif self.Alone then Words.DashUpTouch else Words.DashUp
	end
end

return ClockBox

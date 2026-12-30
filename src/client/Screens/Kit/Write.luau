--!strict
--[[
	Write: writing on paper and writing over the world.
		Write.line(parent, "Moves", { Font = "Display", TextSize = Look.Title })     one line, left
		Write.text(parent, hint, { ... })                                            wraps, as high as it needs to be
		Write.over(parent, "STREAK 5", { ... })                                      ivory with a dark edge
]]

local Look = require("./Look")
local Make = require("./Make")

local Write = {}

type Props = { [string]: any }

local function with(all: Props, props: Props?): Props
	if props then
		for name, value in props do
			all[name] = value
		end
	end
	return all
end

function Write.line(parent: Instance, text: string, props: Props?): TextLabel
	local all = with({
		Text = text,
		Name = "Line",
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, props)
	all.Size = all.Size or UDim2.new(1, 0, 0, math.ceil((all.TextSize or Look.Body) * 1.3))
	all.Parent = parent
	return Make("TextLabel", all)
end

-- A line that gets smaller when it is too long, down to `least`, before it is cut off.
function Write.fit(parent: Instance, text: string, least: number, props: Props?): TextLabel
	local label = Write.line(parent, text, props)
	local most = label.TextSize
	label.TextScaled = true
	Make("UITextSizeConstraint", { MinTextSize = least, MaxTextSize = most, Parent = label })
	return label
end

function Write.text(parent: Instance, text: string, props: Props?): TextLabel
	local all = with({
		Text = text,
		Name = "Text",
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextWrapped = true,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
	}, props)
	all.Parent = parent
	return Make("TextLabel", all)
end

function Write.over(parent: Instance, text: string, props: Props?): TextLabel
	local all = with({ TextColor3 = "Ivory", TextXAlignment = Enum.TextXAlignment.Center }, props)
	local label = Write.line(parent, text, all)
	Make("UIStroke", { Color = "Ebony", Thickness = Look.TitleOutline, Parent = label })
	return label
end

return Write

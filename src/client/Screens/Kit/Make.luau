--!strict
--[[
	Make: one line per thing on the screen.
		Make("TextLabel", { Text = "Again", Font = "Display", TextColor3 = "Ivory", Parent = tile }, { ...children })
	Colours may be names (Kit/Theme), Font is one of Config.Art.Fonts, a number as Size or Position means pixels square.
	What Roblox draws by default and nobody ever wants (grey backgrounds, borders, black text) is off.
]]

local Look = require("./Look")
local Theme = require("./Theme")

local TEXT = { TextLabel = true, TextButton = true }
local VISIBLE = { Frame = true, TextLabel = true, TextButton = true, ScrollingFrame = true, CanvasGroup = true }

return function(class: string, props: { [string]: any }, children: { any }?): any
	local made = Instance.new(class :: any) :: any
	if VISIBLE[class] then
		made.BorderSizePixel = 0
		if props.BackgroundColor3 == nil then
			made.BackgroundTransparency = 1
		end
	end
	if TEXT[class] then
		made.FontFace = Theme.font(props.Font or "Text")
		made.TextSize = Look.Body
		made.TextColor3 = Theme.color("Ebony")
		if props.Text == nil then
			made.Text = ""
		end
	end
	if class == "TextButton" then
		made.AutoButtonColor = false
	end
	for name, value in props do
		if name == "Parent" or name == "Font" then
			continue
		elseif type(value) == "string" and (string.find(name, "Color3", 1, true) or name == "Color") then
			made[name] = Theme.color(value)
		elseif type(value) == "number" and (name == "Size" or name == "Position") then
			made[name] = UDim2.fromOffset(value, value)
		else
			made[name] = value
		end
	end
	if children then
		for _, child in children do
			child.Parent = made
		end
	end
	if props.Parent then
		made.Parent = props.Parent
	end
	return made
end

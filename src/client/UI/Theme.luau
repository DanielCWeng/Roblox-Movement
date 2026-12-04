--[[ Theme: UI helpers (gold / black / white chessboard palette). ]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Vec = require(Shared.Util.Vec)

local Theme = {}

Theme.Gold = Vec.color(Config.Arena.Gold)
Theme.Black = Vec.color(Config.Arena.Black)
Theme.White = Vec.color(Config.Arena.White)
Theme.Panel = Color3.fromRGB(18, 18, 22)
Theme.Font = Enum.Font.GothamBold
Theme.FontHeavy = Enum.Font.GothamBlack

function Theme.make(className: string, props: { [string]: any }, children: { Instance }?): Instance
	local inst = Instance.new(className)
	for k, v in props do
		if k ~= "Parent" then
			(inst :: any)[k] = v
		end
	end
	for _, c in ipairs(children or {}) do
		c.Parent = inst
	end
	if props.Parent then
		inst.Parent = props.Parent
	end
	return inst
end

function Theme.corner(parent: Instance, radius: number?)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius or 6)
	c.Parent = parent
end

function Theme.stroke(parent: Instance, color: Color3?, thickness: number?)
	local s = Instance.new("UIStroke")
	s.Color = color or Theme.Gold
	s.Thickness = thickness or 1.5
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
end

function Theme.label(props: { [string]: any }): TextLabel
	local l = Theme.make("TextLabel", {
		BackgroundTransparency = 1,
		Font = props.Font or Theme.Font,
		TextColor3 = props.TextColor3 or Theme.White,
		TextScaled = true,
		Text = props.Text or "",
	}) :: TextLabel
	for k, v in props do
		if k ~= "Parent" then
			(l :: any)[k] = v
		end
	end
	if props.Parent then
		l.Parent = props.Parent
	end
	return l
end

-- A horizontal bar: returns (container, fill).
function Theme.bar(parent: Instance, position: UDim2, size: UDim2, color: Color3): (Frame, Frame)
	local back = Theme.make("Frame", {
		Position = position,
		Size = size,
		BackgroundColor3 = Color3.fromRGB(40, 40, 46),
		BorderSizePixel = 0,
		Parent = parent,
	}) :: Frame
	Theme.corner(back, 4)
	local fill = Theme.make("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = color,
		BorderSizePixel = 0,
		Parent = back,
	}) :: Frame
	Theme.corner(fill, 4)
	return back, fill
end

return Theme

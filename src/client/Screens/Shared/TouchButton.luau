--!strict
--[[
	TouchButton: one fight button for a thumb. It answers when the finger lands, not when it leaves, and lets go when that
	very finger leaves the glass, wherever it is by then.
]]

local UserInputService = game:GetService("UserInputService")

local ClientTypes = require("../../ClientTypes")
local Look = require("../Kit/Look")
local Make = require("../Kit/Make")
local Motion = require("../Kit/Motion")
local Sign = require("../Kit/Sign")
local Signs = require("../Signs")
local Theme = require("../Kit/Theme")
local Words = require("../Words")

export type TouchButton = {
	Button: TextButton,
	Block: Frame,
	light: (TouchButton, on: boolean) -> (),
	cue: (TouchButton, on: boolean) -> (), -- press it now: Shared/ComboCoach
	say: (TouchButton, word: string?) -> (), -- for as long as it does something else; nil: its own word
}

local COLORS: { [string]: string } = { M1 = "Brass", Dash = "Sky", Jump = "Ivory", Lock = "Felt", Awaken = "Brass" }
local SIGNS: { [string]: string } =
	{ M1 = "Punch", Dash = "Dash", Jump = "Jump", Block = "Block", Lock = "Unlocked", Awaken = "Awaken" }

local CUE_POP = 1.22

local TouchButton = {}
TouchButton.__index = TouchButton

-- pressed: called with true and false. A skill's tile is drawn by SkillTile on Block; the others get a sign and a word.
function TouchButton.new(
	name: string,
	size: number,
	maid: ClientTypes.Maid,
	pressed: ((down: boolean) -> ())?
): TouchButton
	local button = Make("TextButton", {
		Name = name,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = size,
		Selectable = false,
	})
	Make("Frame", {
		Name = "Shadow",
		Position = UDim2.fromOffset(Look.Shadow, Look.Shadow),
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = "Ebony",
		BackgroundTransparency = 1 - Look.ShadowOpacity,
		Parent = button,
	})
	local block = Make("Frame", { Name = "Block", Size = UDim2.fromScale(1, 1), Parent = button })
	local self: any = setmetatable({ Button = button, Block = block, Name = name }, TouchButton)
	local color = COLORS[name]
	if SIGNS[name] then
		block.BackgroundColor3, block.BackgroundTransparency = Theme.color("Ebony"), 0
		self.Color = color or "Maple"
		self.Face = Make("Frame", {
			Name = "Face",
			Position = Look.Line,
			Size = UDim2.new(1, -2 * Look.Line, 1, -2 * Look.Line),
			BackgroundColor3 = self.Color,
			Parent = block,
		})
		self:_sign(SIGNS[name])
	end

	local finger: InputObject? = nil
	local function sink(down: boolean)
		block.Position = UDim2.fromOffset(if down then Look.Sink else 0, if down then Look.Sink else 0)
	end
	if pressed then
		button.InputBegan:Connect(function(input: InputObject)
			local kind = input.UserInputType
			if not finger and (kind == Enum.UserInputType.Touch or kind == Enum.UserInputType.MouseButton1) then
				finger = input
				sink(true)
				pressed(true)
			end
		end)
		maid:Connect(UserInputService.InputEnded, function(input: InputObject)
			if input == finger then
				finger = nil
				sink(false)
				pressed(false)
			end
		end)
		maid:Add(function()
			if finger then
				finger = nil
				pressed(false)
			end
		end)
	end
	return self
end

function TouchButton._sign(self: any, sign: string)
	for _, old in self.Face:GetChildren() do
		old:Destroy()
	end
	local size = self.Button.Size.X.Offset
	local ink = Theme.inkOn(self.Color)
	Sign(Signs.button(sign), {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, -6),
		Size = math.max(24, math.floor(size * 0.62 / 12) * 12),
		Parent = self.Face,
	}, { Paper = ink, Main = if self.Color == "Brass" then "Walnut" elseif ink == "Ivory" then "Brass" else "Walnut" })
	Make("TextLabel", {
		Text = self.Word or Words.Touch[self.Name],
		TextSize = Look.Tiny,
		TextColor3 = ink,
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -1),
		Size = UDim2.new(1, 0, 0, 16),
		Parent = self.Face,
	})
end

-- The lock button: closed while the lock is on.
function TouchButton.light(self: any, on: boolean)
	if self.Lit ~= on then
		self.Lit = on
		self.Color = if on then "Brass" else COLORS[self.Name]
		self.Face.BackgroundColor3 = Theme.color(self.Color)
		self:_sign(if on then "Lock" else SIGNS[self.Name])
	end
end

function TouchButton.cue(self: any, on: boolean)
	if self.Cued ~= on then
		self.Cued = on
		self.Color = if on then "Ivory" else COLORS[self.Name]
		self.Face.BackgroundColor3 = Theme.color(self.Color)
		self:_sign(SIGNS[self.Name])
		if on then
			self.Scale = self.Scale or Make("UIScale", { Parent = self.Block })
			Motion.pop(self.Scale, CUE_POP)
		end
	end
end

function TouchButton.say(self: any, word: string?)
	if self.Word ~= word then
		self.Word = word
		self:_sign(SIGNS[self.Name])
	end
end

return TouchButton

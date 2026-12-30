--!strict
-- PromptCard: the card over a thing one can use: the key, what happens, and a line that fills while one holds. Owner: MAP.

local TweenService = game:GetService("TweenService")

local Names = require("@game/ReplicatedStorage/Shared/Names")
local Paint = require("@game/ReplicatedStorage/Shared/MapKit/Paint")
local Signs = require("@game/ReplicatedStorage/Shared/MapKit/Signs")

export type Card = {
	Gui: BillboardGui,
	Button: TextButton,
	Remove: () -> (),
	Fill: (share: number, seconds: number) -> (),
}

local HEIGHT, KEY = 52, 40 -- pixels
local RISE = 2.4 -- studs over the thing

local PromptCard = {}

local function round(parent: Instance, pixels: number)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, pixels)
	corner.Parent = parent
end

local function text(parent: Instance, words: string, font: string, size: number, at: UDim2, box: UDim2): TextLabel
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.FontFace = Signs.font(font)
	label.Text = Names.text(words)
	label.TextSize = size
	label.TextColor3 = Paint.color("Ebony")
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Position = at
	label.Size = box
	label.Parent = parent
	return label
end

-- key: what to print on the key cap; "" on touch, where the whole card is the button.
function PromptCard.make(prompt: ProximityPrompt, key: string): Card
	local object = prompt.ObjectText
	local wide = math.clamp(math.max(#prompt.ActionText * 11, #object * 7) + KEY + 34, 130, 300)
	local gui = Instance.new("BillboardGui")
	gui.Name = "Prompt"
	-- Up is up, however the thing itself lies.
	local pin = Instance.new("Attachment")
	pin.Name = "PromptPin"
	pin.Parent = prompt.Parent
	pin.WorldPosition = (prompt.Parent :: BasePart).Position + Vector3.new(0, RISE, 0)
	gui.Adornee = pin
	gui.Size = UDim2.fromOffset(wide, HEIGHT)
	gui.AlwaysOnTop = true
	gui.Active = true
	gui.ResetOnSpawn = false

	local sheet = Instance.new("TextButton")
	sheet.Name = "Card"
	sheet.AutoButtonColor = false
	sheet.Text = ""
	sheet.Size = UDim2.fromScale(1, 1)
	sheet.BackgroundColor3 = Paint.color("Ivory")
	sheet.Parent = gui
	round(sheet, 8)
	local edge = Instance.new("UIStroke")
	edge.Thickness = 2
	edge.Color = Paint.color("Walnut")
	edge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	edge.Parent = sheet

	local cap = Instance.new("Frame")
	cap.Size = UDim2.fromOffset(KEY, KEY)
	cap.Position = UDim2.fromOffset(6, 6)
	cap.BackgroundColor3 = Paint.color("Walnut")
	cap.Parent = sheet
	round(cap, 6)
	local letter = text(cap, if key == "" then "●" else key, "Display", 24, UDim2.new(), UDim2.fromScale(1, 1))
	letter.TextColor3 = Paint.color("Ivory")
	letter.TextXAlignment = Enum.TextXAlignment.Center

	local left = KEY + 14
	local both = object ~= ""
	text(
		sheet,
		prompt.ActionText,
		"Display",
		21,
		UDim2.fromOffset(left, if both then 5 else 0),
		UDim2.new(1, -left, if both then 0.5 else 1, 0)
	)
	if both then
		text(sheet, object, "Text", 14, UDim2.new(0, left, 0.5, 2), UDim2.new(1, -left, 0.36, 0))
	end

	local bar = Instance.new("Frame")
	bar.Name = "Bar"
	bar.BorderSizePixel = 0
	bar.AnchorPoint = Vector2.new(0, 1)
	bar.Position = UDim2.fromScale(0, 1)
	bar.Size = UDim2.new(0, 0, 0, 4)
	bar.BackgroundColor3 = Paint.color("Flag")
	bar.Parent = sheet

	return {
		Gui = gui,
		Button = sheet,
		Remove = function()
			gui:Destroy()
			pin:Destroy()
		end,
		Fill = function(share, seconds)
			TweenService
				:Create(bar, TweenInfo.new(seconds, Enum.EasingStyle.Linear), { Size = UDim2.new(share, 0, 0, 4) })
				:Play()
		end,
	}
end

return PromptCard

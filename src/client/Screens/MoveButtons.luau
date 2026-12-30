--!strict
--[[
	MoveButtons: the touch buttons as they lie in the game, to be dragged where one's own thumb is. Every button stays inside
	the picture and lets go where the finger does. It counts at once.
]]

local UserInputService = game:GetService("UserInputService")

local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local Look = require("./Kit/Look")
local Make = require("./Kit/Make")
local Pages = require("./Kit/Pages")
local Settings = require("../Modes/Settings")
local Sheet = require("./Kit/Sheet")
local SkillTile = require("./Shared/SkillTile")
local Tile = require("./Kit/Tile")
local TouchButton = require("./Shared/TouchButton")
local TouchPlan = require("./Shared/TouchPlan")
local Vitals = require("../Vitals")
local Words = require("./Words")
local Write = require("./Kit/Write")

local BUTTONS = 316

return {
	Title = Words.Edit,
	Kind = "Whole",
	page = function(page: Pages.Page)
		local shape = page.Shape
		Make("Frame", {
			Name = "Shade",
			Position = UDim2.fromScale(-0.5, -0.5),
			Size = UDim2.fromScale(2, 2),
			BackgroundColor3 = "Ebony",
			BackgroundTransparency = 0.45,
			Parent = page.Root,
		})
		local spots = TouchPlan.spots(
			shape.Width,
			shape.Height,
			shape.Factor,
			shape.Portrait,
			Settings.get("ButtonSize"),
			Settings.get("ButtonPlaces")
		)
		local vitals = Vitals.read()
		local character = Characters.get(vitals.Character)
		local dragging: { Name: string, Input: InputObject, Button: GuiObject, Grip: Vector2 }? = nil

		local function drag(name: string, button: GuiObject)
			button.InputBegan:Connect(function(input: InputObject)
				local kind = input.UserInputType
				if not dragging and (kind == Enum.UserInputType.Touch or kind == Enum.UserInputType.MouseButton1) then
					local middle = button.AbsolutePosition + button.AbsoluteSize / 2
					dragging = {
						Name = name,
						Input = input,
						Button = button,
						Grip = Vector2.new(input.Position.X, input.Position.Y) - middle,
					}
				end
			end)
		end
		for _, name in TouchPlan.Order do
			local spot = spots[name]
			local size = math.floor(spot.Size)
			local one = TouchButton.new(name, size, page.Maid)
			one.Button.Position = UDim2.fromOffset(spot.X, spot.Y)
			local number = tonumber(string.match(name, "^Skill(%d)$"))
			local skill = if number then vitals.Slots[number] elseif name == "Special" then vitals.Special else nil
			if skill then
				SkillTile.new({ Name = "Skill", Parent = one.Block }, size, { Button = name })
					:show(character, skill, false)
			end
			one.Button.Parent = page.Root
			drag(name, one.Button)
		end

		-- In shares of the safe area, and never closer to its edge than half the button.
		local function place(input: InputObject): (number, number)
			local now = dragging :: any
			local root = page.Root
			local at = Vector2.new(input.Position.X, input.Position.Y) - now.Grip - root.AbsolutePosition
			local half = now.Button.AbsoluteSize / 2
			local x = math.clamp(at.X, half.X, root.AbsoluteSize.X - half.X) / root.AbsoluteSize.X
			local y = math.clamp(at.Y, half.Y, root.AbsoluteSize.Y - half.Y) / root.AbsoluteSize.Y
			return x, y
		end
		page.Maid:Connect(UserInputService.InputChanged, function(input: InputObject)
			if dragging and (input == dragging.Input or input.UserInputType == Enum.UserInputType.MouseMovement) then
				local x, y = place(input)
				dragging.Button.AnchorPoint = Vector2.new(0.5, 0.5)
				dragging.Button.Position = UDim2.fromScale(x, y)
			end
		end)
		page.Maid:Connect(UserInputService.InputEnded, function(input: InputObject)
			if dragging and input == dragging.Input then
				local x, y = place(input)
				local places = table.clone(Settings.get("ButtonPlaces"))
				places[dragging.Name] = { math.floor(x * 1000 + 0.5), math.floor(y * 1000 + 0.5) }
				dragging = nil
				Settings.set("ButtonPlaces", places)
			end
		end)

		local width = math.min(shape.Width - 24, if shape.Compact then 360 else 420)
		local face = Sheet({
			Name = "Say",
			AnchorPoint = Vector2.new(if shape.Portrait then 0.5 else 1, 0),
			-- Left of where the buttons lie by themselves.
			Position = if shape.Portrait
				then UDim2.new(0.5, 0, 0, shape.Top + 14)
				else UDim2.new(1, -BUTTONS, 0, shape.Top + 14),
			Size = UDim2.fromOffset(width, 106),
			Parent = page.Root,
		})
		Write.fit(face, Words.MoveButtons, 12, {
			TextXAlignment = Enum.TextXAlignment.Center,
			Position = UDim2.fromOffset(10, 8),
			Size = UDim2.new(1, -20, 0, 26),
		})
		Tile.new({
			Parent = face,
			Text = Words.ButtonsBack,
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 12, 1, -10),
			Size = UDim2.new(0.5, -18, 0, Look.TileHeight),
			OnPress = function()
				Settings.set("ButtonPlaces", {})
				page:redraw()
			end,
		})
		Tile.new({
			Parent = face,
			Text = Words.Done,
			Color = "Brass",
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, -12, 1, -10),
			Size = UDim2.new(0.5, -18, 0, Look.TileHeight),
			OnPress = function()
				page:back()
			end,
		})
	end,
}

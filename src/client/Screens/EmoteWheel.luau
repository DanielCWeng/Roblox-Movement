--!strict
--[[
	EmoteWheel: hold the key, point at a square, let go: it plays. Whoever only taps the key gets the wheel to choose from in
	peace. The fight goes on around it and nothing is covered but the middle.
]]

local ClientState = require("../Modes/ClientState")
local EmoteList = require("./Shared/EmoteList")
local Input = require("../Control/Input")
local KeyCap = require("./Kit/KeyCap")
local Look = require("./Kit/Look")
local Make = require("./Kit/Make")
local Mine = require("./Shared/Mine")
local Motion = require("./Kit/Motion")
local Pages = require("./Kit/Pages")
local Tile = require("./Kit/Tile")
local WheelBoard = require("./Shared/WheelBoard")
local Words = require("./Words")
local Write = require("./Kit/Write")

local PAGE = "EmoteWheel"
local HOLD_SECONDS = 0.22 -- longer than a tap

local pointed: number? = nil
local openedAt = 0

local function play(emote: EmoteList.Emote?)
	Pages.close()
	if emote then
		ClientState.ask("Emote", emote.Id)
	end
end

return {
	Title = Words.Pages.Emotes,
	Kind = "Middle",
	start = function()
		-- Corner opens it when the key goes down.
		Input.on("Emotes", function(down)
			if down or Pages.top() ~= PAGE or os.clock() - openedAt < HOLD_SECONDS then
				return
			end
			local wheel = Mine.get("Wheel")
			if pointed and wheel[pointed] then
				play(EmoteList.find(wheel[pointed]))
			end
		end)
	end,
	Opened = function()
		pointed = nil
		openedAt = os.clock()
	end,
	page = function(page: Pages.Page)
		local shape = page.Shape
		local square = if shape.Compact then 92 else 112
		local whole = 3 * square + 12
		local holder = Make("Frame", {
			Name = "Middle",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, if shape.Compact and not shape.Portrait then 0.5 else 0.42),
			Size = UDim2.fromOffset(whole, whole),
			Parent = page.Root,
		})
		local scale = Make("UIScale", { Parent = holder })
		local hint: TextLabel
		WheelBoard.new({ Parent = holder }, {
			Square = square,
			OnPress = function(_, emote)
				if emote then
					play(emote)
				else
					page:open("Emotes")
				end
			end,
			OnPoint = function(field, on)
				if on then
					pointed = field
					local emote = EmoteList.find(Mine.get("Wheel")[field])
					hint.Text = if emote then emote.Hint else Words.WheelEdit
				elseif pointed == field then
					pointed = nil
				end
			end,
		})
		-- The king's own square: out of here.
		Tile.new({
			Parent = holder,
			Name = "Close",
			Sign = "King",
			SignSize = 48,
			Position = UDim2.fromOffset(square + 6, square + 6),
			Size = UDim2.fromOffset(square, square),
			Color = "Ivory",
			OnPress = function()
				page:close()
			end,
		})
		local beside = not shape.Portrait
		hint = Write.over(holder, Words.WheelHint, {
			Name = "Hint",
			TextSize = Look.Body,
			TextTruncate = Enum.TextTruncate.None,
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 0, -8),
			Size = UDim2.fromOffset(420, 24),
			Visible = shape.Portrait or not shape.Compact,
		})
		Tile.new({
			Parent = holder,
			Text = Words.WheelEdit,
			TextSize = Look.Small,
			AnchorPoint = if beside then Vector2.new(0, 0.5) else Vector2.new(0.5, 0),
			Position = if beside then UDim2.new(1, 16, 0.5, 0) else UDim2.new(0.5, 0, 1, 14),
			Size = UDim2.fromOffset(if beside then 150 else 190, Look.TileHeight),
			OnPress = function()
				page:open("Emotes")
			end,
		})
		KeyCap.new(if shape.Gamepad then "B" else "", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(square * 1.5 + 6, 2 * square + 2),
			Parent = holder,
		})
		page.Keep.Focus = page.Keep.Focus or "Close"
		Motion.pop(scale, 0.8, 0.14)
	end,
}

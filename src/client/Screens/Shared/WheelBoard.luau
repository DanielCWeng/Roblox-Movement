--!strict
--[[
	WheelBoard: the emote wheel: nine squares, you are the king in the middle, and the eight squares a king can go to hold
	the eight emotes. The first is straight up, then clockwise.
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")
local Emblem = require("./Emblem")
local EmoteList = require("./EmoteList")
local Look = require("../Kit/Look")
local Make = require("../Kit/Make")
local Mine = require("./Mine")
local Sign = require("../Kit/Sign")
local Signs = require("../Signs")
local Tile = require("../Kit/Tile")
local Words = require("../Words")

local STEPS = { { 0, -1 }, { 1, -1 }, { 1, 0 }, { 1, 1 }, { 0, 1 }, { -1, 1 }, { -1, 0 }, { -1, -1 } }

export type Options = {
	Square: number, -- pixels
	Chosen: number?, -- which field is marked
	OnPress: (field: number, emote: EmoteList.Emote?) -> (),
	OnPoint: ((field: number, on: boolean) -> ())?,
}

local WheelBoard = {}

function WheelBoard.new(props: { [string]: any }, options: Options): Frame
	local size = options.Square
	local gap = 6
	props.Name = "Wheel"
	props.Size = UDim2.fromOffset(3 * size + 2 * gap, 3 * size + 2 * gap)
	local board = Make("Frame", props)
	local wheel: { string } = Mine.get("Wheel")
	for field = 1, Config.Game.Emotes.WheelSlots do
		local step = STEPS[field]
		local emote = EmoteList.find(wheel[field])
		local dark = field % 2 == 1 -- like the squares around a king on a light one
		local tile = Tile.new({
			Parent = board,
			Name = `Field{field}`,
			Color = if dark then "Walnut" else "Maple",
			Chosen = options.Chosen == field,
			Position = UDim2.fromOffset((step[1] + 1) * (size + gap), (step[2] + 1) * (size + gap)),
			Size = UDim2.fromOffset(size, size),
			OnPress = function()
				options.OnPress(field, emote)
			end,
			OnPoint = function(on)
				if options.OnPoint then
					options.OnPoint(field, on)
				end
			end,
		})
		local ink = if dark and options.Chosen ~= field then "Ivory" else "Ebony"
		local named = Make("TextLabel", {
			Name = "EmoteName",
			Text = if emote then emote.Name else Words.WheelEmpty,
			TextColor3 = ink,
			TextTransparency = if emote then 0 else 0.3,
			TextWrapped = true,
			TextScaled = true,
			Position = UDim2.new(0, 4, 0.42, 0),
			Size = UDim2.new(1, -8, 0.56, 0),
			Parent = tile.Face,
		}, { Make("UITextSizeConstraint", { MinTextSize = 11, MaxTextSize = Look.Small }) })
		if not emote then
			named.Position, named.Size = UDim2.fromOffset(4, 0), UDim2.new(1, -8, 1, 0)
		elseif
			not Emblem(emote.Character, 30, {
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.new(0.5, 0, 0, 5),
				Parent = tile.Face,
			})
		then
			Sign(Signs.button("Emotes"), {
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.new(0.5, 0, 0, 7),
				Size = 24,
				Parent = tile.Face,
			}, { Paper = ink, Main = ink })
		end
	end
	return board
end

return WheelBoard

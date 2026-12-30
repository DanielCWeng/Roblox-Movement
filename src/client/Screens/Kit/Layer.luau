--!strict
--[[
	Layer: one ScreenGui with a frame in design pixels in it. Everything of ours sits in one of these: scaled for the screen,
	inside the safe area, and on a TV away from the edge.
]]

local Players = game:GetService("Players")

local Look = require("./Look")
local Make = require("./Make")
local Shape = require("./Shape")

export type Layer = { Gui: ScreenGui, Root: Frame }

local Layer = {}

-- whole: covers the entire screen, notch included. For curtains and bars, never for anything one reads or presses.
function Layer.new(name: string, order: number, shape: Shape.Shape, whole: boolean?): Layer
	local gui = Make("ScreenGui", {
		Name = name,
		DisplayOrder = order,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		ScreenInsets = if whole then Enum.ScreenInsets.None else Enum.ScreenInsets.DeviceSafeInsets,
	})
	local edge = if shape.Far and not whole then Look.TvEdge else 0
	local root = Make("Frame", {
		Name = "Root",
		Position = UDim2.fromScale(edge, edge),
		Size = UDim2.fromScale((1 - 2 * edge) / shape.Factor, (1 - 2 * edge) / shape.Factor),
		Parent = gui,
	}, { Make("UIScale", { Scale = shape.Factor }) })
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	return { Gui = gui, Root = root }
end

return Layer

--!strict
-- Sign: paints one of the drawings in Screens/Signs with frames. Give it a size that is a multiple of twelve.

local Make = require("./Make")
local Signs = require("../Signs")
local Theme = require("./Theme")

export type Inks = { Paper: Theme.Tint?, Main: Theme.Tint?, Accent: Theme.Tint? }

local INK: { [string]: string } = { o = "Paper", x = "Main", ["+"] = "Accent" }
local CELL = 1 / Signs.Cells

return function(drawing: string, props: { [string]: any }, inks: Inks?): Frame
	local tints: Inks = inks or {}
	local paper = tints.Paper or "Ebony"
	local main = tints.Main or paper
	local colors: { [string]: Color3 } = {
		Paper = Theme.color(paper),
		Main = Theme.color(main),
		Accent = Theme.color(tints.Accent or main),
	}
	props.Name = props.Name or "Sign"
	local frame = Make("Frame", props)
	for _, block in Signs.blocks(drawing) do
		Make("Frame", {
			-- One pixel over: neighbours would show a hair of background between them where a scale isn't a whole number.
			Position = UDim2.fromScale(block.X * CELL, block.Y * CELL),
			Size = UDim2.new(block.Width * CELL, 1, block.Height * CELL, 1),
			BackgroundColor3 = colors[INK[block.Ink]],
			Name = block.Ink,
			Parent = frame,
		})
	end
	return frame
end

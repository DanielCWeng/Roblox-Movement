--!strict
-- TaskLine: one of today's tasks: what, how far, and a little rank of squares that fills. Used by the corner and the page.

local Box = require("../Kit/Box")
local Look = require("../Kit/Look")
local Make = require("../Kit/Make")
local Sign = require("../Kit/Sign")
local Signs = require("../Signs")
local Write = require("../Kit/Write")

local COUNT = 56

return function(props: { [string]: any }, task: any): Frame
	local row = Make("Frame", props)
	row.Name = task.Id
	local done = task.Progress >= task.Goal
	Write.line(row, task.Text, { TextSize = Look.Small, Size = UDim2.new(1, -COUNT - 4, 0, 20) })
	if done then
		Sign(Signs.button("Tick"), {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.fromScale(1, 0),
			Size = 24,
			Parent = row,
		}, { Paper = "Felt" })
	else
		Write.line(row, `{task.Progress}/{task.Goal}`, {
			Font = "Clock",
			TextSize = Look.Tiny + 1,
			TextXAlignment = Enum.TextXAlignment.Right,
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.fromScale(1, 0),
			Size = UDim2.fromOffset(COUNT, 20),
		})
	end
	local face = Box({
		AnchorPoint = Vector2.new(0, 0),
		Position = UDim2.fromOffset(0, 23),
		Size = UDim2.new(1, 0, 0, 10),
		Parent = row,
	}, { Face = "Rule", Line = 2, Shadow = 0 })
	Make("Frame", {
		Name = "Full",
		Size = UDim2.fromScale(math.clamp(task.Progress / task.Goal, 0, 1), 1),
		BackgroundColor3 = "Mint",
		Parent = face,
	})
	return row
end

--!strict
--[[
	Slip: a small strip of paper that is as wide as what is written on it. For lists over the game and little hints.
	Returns the strip; put things into it, they lie in a row.
]]

local Lay = require("./Lay")
local Look = require("./Look")
local Make = require("./Make")
local Theme = require("./Theme")

return function(props: { [string]: any }, height: number, color: Theme.Tint?): Frame
	props.Size = UDim2.fromOffset(0, height)
	props.AutomaticSize = Enum.AutomaticSize.X
	props.BackgroundColor3 = color or "Ivory"
	return Make("Frame", props, {
		Lay.row(6),
		Lay.pad(8, 0),
		Make("UIStroke", { Color = "Ebony", Thickness = Look.ThinLine }),
	})
end

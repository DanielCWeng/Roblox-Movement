--!strict
--[[
	Box: the block everything here is cut from: a face with a dark line around it and a hard shadow to the lower right.
	Returns the face; its parent is the whole box, which is what one places and moves.
]]

local Look = require("./Look")
local Make = require("./Make")
local Theme = require("./Theme")

export type Options = {
	Face: Theme.Tint,
	Line: number?,
	LineColor: Theme.Tint?,
	Shadow: number?, -- 0: none
	Clip: boolean?,
}

return function(props: { [string]: any }, options: Options): (Frame, Frame)
	local line = options.Line or Look.Line
	local shadow = options.Shadow or Look.Shadow
	local whole = Make("Frame", props)
	if shadow > 0 then
		Make("Frame", {
			Name = "Shadow",
			Position = UDim2.fromOffset(shadow, shadow),
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = "Ebony",
			BackgroundTransparency = 1 - Look.ShadowOpacity,
			ZIndex = 0,
			Parent = whole,
		})
	end
	local edge = Make("Frame", {
		Name = "Edge",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = options.LineColor or "Ebony",
		Parent = whole,
	})
	local face = Make("Frame", {
		Name = "Face",
		Position = UDim2.fromOffset(line, line),
		Size = UDim2.new(1, -2 * line, 1, -2 * line),
		BackgroundColor3 = options.Face,
		ClipsDescendants = options.Clip == true,
		Parent = edge,
	})
	return face, whole
end

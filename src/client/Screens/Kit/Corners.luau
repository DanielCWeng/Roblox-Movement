--!strict
-- Corners: marks something with four corners, like the frame of a viewfinder but square and with a dark edge.

local Make = require("./Make")

export type Options = { Color: string, Thickness: number, Share: number } -- Share: length of each arm

return function(parent: GuiObject, options: Options): { Frame }
	local pieces = {}
	local thick = options.Thickness
	for _, x in { 0, 1 } do
		for _, y in { 0, 1 } do
			for _, along in { "X", "Y" } do
				local size = if along == "X"
					then UDim2.new(options.Share, 0, 0, thick)
					else UDim2.new(0, thick, options.Share, 0)
				Make("Frame", {
					AnchorPoint = Vector2.new(x, y),
					Position = UDim2.new(x, if x == 0 then -1 else 1, y, if y == 0 then -1 else 1),
					Size = size + UDim2.fromOffset(2, 2),
					BackgroundColor3 = "Ebony",
					Parent = parent,
				})
				table.insert(
					pieces,
					Make("Frame", {
						AnchorPoint = Vector2.new(x, y),
						Position = UDim2.fromScale(x, y),
						Size = size,
						BackgroundColor3 = options.Color,
						ZIndex = 2,
						Parent = parent,
					})
				)
			end
		end
	end
	return pieces
end

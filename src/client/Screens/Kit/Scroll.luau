--!strict
-- Scroll: a list that is as long as it has to be. With a gamepad the chosen line is always in view (Roblox does that).

local Lay = require("./Lay")
local Look = require("./Look")
local Make = require("./Make")

-- props: Size, Position, Parent ... Gap: between the lines. keep: a page's Keep table, to be at the same place again when
-- the page is drawn anew. Returns the frame to put lines into.
return function(props: { [string]: any }, keep: { [string]: any }?): ScrollingFrame
	local gap = props.Gap or Look.Gap
	props.Gap = nil
	props.Name = props.Name or "Scroll"
	props.CanvasSize = UDim2.new()
	props.AutomaticCanvasSize = Enum.AutomaticSize.Y
	props.ScrollingDirection = Enum.ScrollingDirection.Y
	props.ScrollBarThickness = 6
	props.ScrollBarImageColor3 = "Walnut"
	props.TopImage, props.BottomImage = "", ""
	props.VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar
	props.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable
	props.Selectable = false
	local scroll = Make("ScrollingFrame", props, {
		Lay.column(gap),
		-- Room for the shadows of the tiles, which would be cut off at the edge.
		Lay.pad(3, 3, 8, 10),
	})
	if keep then
		local at = keep.Scroll
		-- Its length is only known once everything in it has been laid out.
		task.defer(function()
			if at then
				scroll.CanvasPosition = at
			end
			scroll:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
				keep.Scroll = scroll.CanvasPosition
			end)
		end)
	end
	return scroll
end

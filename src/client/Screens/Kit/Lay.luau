--!strict
-- Lay: how things lie next to each other. Rows, columns and edges, as children for Kit/Make.

local Make = require("./Make")

local Lay = {}

local function list(direction: Enum.FillDirection, gap: number, across: string?, along: string?, wraps: boolean?): any
	local isRow = direction == Enum.FillDirection.Horizontal
	local vertical = (if isRow then across else along) or (if isRow then "Center" else "Top")
	local horizontal = (if isRow then along else across) or "Left"
	return Make("UIListLayout", {
		FillDirection = direction,
		Padding = UDim.new(0, gap),
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = (Enum.VerticalAlignment :: any)[vertical],
		HorizontalAlignment = (Enum.HorizontalAlignment :: any)[horizontal],
		Wraps = wraps == true,
	})
end

-- across: Top, Center, Bottom. along: Left, Center, Right.
function Lay.row(gap: number, across: string?, along: string?, wraps: boolean?): any
	return list(Enum.FillDirection.Horizontal, gap, across, along, wraps)
end

-- across: Left, Center, Right. along: Top, Center, Bottom.
function Lay.column(gap: number, across: string?, along: string?): any
	return list(Enum.FillDirection.Vertical, gap, across, along)
end

-- One number for all sides, or left and right, top and bottom.
function Lay.pad(x: number, y: number?, right: number?, bottom: number?): any
	local top = y or x
	return Make("UIPadding", {
		PaddingLeft = UDim.new(0, x),
		PaddingRight = UDim.new(0, right or x),
		PaddingTop = UDim.new(0, top),
		PaddingBottom = UDim.new(0, bottom or top),
	})
end

return Lay

--!strict
--[[
	Squares: a chessboard that covers the whole picture square by square, from one corner to the other, and opens again.
	The game's curtain: at the end of loading, and between town and a duel.
]]

local Look = require("./Look")
local Make = require("./Make")
local Shape = require("./Shape")

local ALONG = 10 -- squares along the longer side
local SPREAD = 1.6 -- how much later the last corner starts than the first, in lengths of one square's own movement

export type Squares = (closed: number) -> ()

-- Returns the function that says how far it is closed: 0 open, 1 closed.
return function(parent: Frame, shape: Shape.Shape): Squares
	local columns, rows
	if shape.Portrait then
		columns, rows = math.ceil(ALONG * shape.Width / shape.Height), ALONG
	else
		columns, rows = ALONG, math.ceil(ALONG * shape.Height / shape.Width)
	end
	local pattern = Make("Frame", { Name = "Pattern", Size = UDim2.fromScale(1, 1), Parent = parent })
	local tiles: { { Frame: Frame, Late: number } } = {}
	for x = 0, columns - 1 do
		for y = 0, rows - 1 do
			table.insert(tiles, {
				Late = (x + y) / (columns + rows - 2),
				Frame = Make("Frame", {
					Name = "Square",
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale((x + 0.5) / columns, (y + 0.5) / rows),
					BackgroundColor3 = if (x + y) % 2 == 0 then "Walnut" else "WalnutDark",
					Parent = pattern,
				}),
			})
		end
	end
	local shown = -1
	return function(closed: number)
		if closed == shown then
			return
		end
		shown = closed
		for _, tile in tiles do
			local own = math.clamp(closed * (1 + SPREAD) - tile.Late * SPREAD, 0, 1)
			tile.Frame.Visible = own > 0
			-- A little over the edge, or the picture shows through as hairlines.
			tile.Frame.Size =
				UDim2.new(own / columns, if own == 1 then Look.ThinLine else 0, own / rows, if own == 1 then 2 else 0)
		end
	end
end

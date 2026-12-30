--!strict
-- Cut: lengths into pieces, rectangles around holes. For whatever on the map is made of many equal parts.

export type Box = { number } -- { from x, from y, to x, to y }

local SLIVER = 0.01

local Cut = {}

-- Cuts a length into equal pieces that are not longer than `most`. Where there is no length, there is no piece.
function Cut.even(from: number, to: number, most: number, fn: (middle: number, long: number) -> ())
	if to - from < SLIVER then
		return
	end
	local count = math.max(1, math.ceil((to - from) / most - SLIVER))
	local long = (to - from) / count
	for i = 1, count do
		fn(from + (i - 0.5) * long, long)
	end
end

-- What is left of a rectangle when others are cut out of it.
function Cut.without(whole: Box, holes: { Box }): { Box }
	local rest = { whole }
	for _, hole in holes do
		local pieces = {}
		for _, one in rest do
			local x0, y0 = math.max(one[1], hole[1]), math.max(one[2], hole[2])
			local x1, y1 = math.min(one[3], hole[3]), math.min(one[4], hole[4])
			if x0 >= x1 or y0 >= y1 then
				table.insert(pieces, one)
				continue
			end
			for _, piece in
				{
					{ one[1], one[2], x0, one[4] },
					{ x1, one[2], one[3], one[4] },
					{ x0, one[2], x1, y0 },
					{ x0, y1, x1, one[4] },
				}
			do
				if piece[3] - piece[1] > SLIVER and piece[4] - piece[2] > SLIVER then
					table.insert(pieces, piece)
				end
			end
		end
		rest = pieces
	end
	return rest
end

return Cut

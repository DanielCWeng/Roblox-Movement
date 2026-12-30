-- Short helpers for writing engine values into scene files.
local Numbers = {}

local function round(x: number): number
	-- JSON has no inf or nan, and five digits are finer than a pixel at any distance the game uses.
	if x ~= x then
		return 0
	end
	return math.round(math.clamp(x, -1e7, 1e7) * 1e5) / 1e5
end
Numbers.round = round

function Numbers.vector(v: any): { number }
	return { round(v.X), round(v.Y), round(v.Z) }
end

function Numbers.color(c: any): { number }
	return { round(c.R), round(c.G), round(c.B) }
end

function Numbers.frame(cf: any): { number }
	local out = { cf:GetComponents() }
	for i, x in out do
		out[i] = round(x)
	end
	return out
end

return Numbers

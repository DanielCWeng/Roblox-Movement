--!strict
-- Numbers: how large ones are written. Pure.

local Numbers = {}

-- 12 345, as on a scoreboard.
function Numbers.spaced(value: number): string
	local digits = tostring(math.floor(value + 0.5))
	local out = string.gsub(string.reverse(digits), "(%d%d%d)", "%1 ")
	return (string.gsub(string.reverse(out), "^%s+", ""))
end

return Numbers

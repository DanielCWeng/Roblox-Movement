--!strict
-- The D-pad with one arm pressed, by the label Control/Input gives it: an arrow alone could also mean the stick.

local function pad(left: string, up: string, right: string, down: string): string
	local top, bottom = `....{string.rep(up, 4)}....\n`, `....{string.rep(down, 4)}....\n`
	local middle = `{string.rep(left, 4)}oooo{string.rep(right, 4)}\n`
	return string.sub(string.rep(top, 4) .. string.rep(middle, 4) .. string.rep(bottom, 4), 1, -2)
end

return {
	["D-pad left"] = pad("x", "o", "o", "o"),
	["D-pad up"] = pad("o", "x", "o", "o"),
	["D-pad right"] = pad("o", "o", "x", "o"),
	["D-pad down"] = pad("o", "o", "o", "x"),
}

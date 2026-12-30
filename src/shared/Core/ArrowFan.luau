--!strict
--[[
	ArrowFan: the directions of Fifteen Arrows, from left to right. The server hits along them, clients draw them.
	Owner: HIKARU. Pure module.
]]

local ArrowFan = {}

-- Radians to turn left (positive) or right for arrow `index` of `count`, spread evenly over `degrees`.
function ArrowFan.turn(index: number, count: number, degrees: number): number
	if count < 2 then
		return 0
	end
	return math.rad(degrees) * (0.5 - (index - 1) / (count - 1))
end

return ArrowFan

--!strict
--[[
	WrongNumbers: what a number says where two and two are five. Always wrong, never by so much that nobody would believe it, and the same for
	everybody who asks at the same time.
]]

local WrongNumbers = {}

WrongNumbers.Seconds = 0.9 -- then it says something else
WrongNumbers.Mark = "?" -- behind every wrong number, so that nobody is really fooled

local MOST = 0.35 -- of the number, up or down
local LEAST = 1

function WrongNumbers.of(number: number, now: number): number
	local round = math.floor(now / WrongNumbers.Seconds)
	-- Two numbers side by side are not wrong in the same way.
	local way = (round * 7 + math.floor(number) * 3) % 11 / 10 * 2 - 1
	local off = math.round(number * MOST * way)
	if math.abs(off) < LEAST then
		off = if number <= LEAST or round % 2 == 0 then LEAST else -LEAST
	end
	return math.max(0, number + off)
end

return WrongNumbers

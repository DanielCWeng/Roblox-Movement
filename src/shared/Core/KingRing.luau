--!strict
--[[
	KingRing: where the giant kings of the Hall of Kings stand, and how big the floor is while so many are left. They stand on a
	spiral: the first to fall furthest out, the last one furthest in, so that every one of them is still on the floor when its
	turn comes. The server hangs the cords on it, the client builds the kings. Pure module.
]]

export type Rules = { Kings: number, KingsAt: number, FloorFrom: number, FloorTo: number }

local KingRing = {}

local TURN = 360 * 3 / 7 -- degrees from one to the next: never two neighbours after each other
local FIRST = 205 -- behind her left shoulder when she stands on her mark

-- fallen: how many are gone.
function KingRing.floor(rules: Rules, fallen: number): number
	return rules.FloorFrom + (rules.FloorTo - rules.FloorFrom) * math.clamp(fallen / rules.Kings, 0, 1)
end

-- x and z from the middle of the hall; index: the order in which they fall, from 1.
function KingRing.place(rules: Rules, index: number): (number, number)
	local radius = KingRing.floor(rules, index - 1) * rules.KingsAt
	local angle = math.rad(FIRST + TURN * (index - 1))
	return math.sin(angle) * radius, math.cos(angle) * radius
end

return KingRing

--!strict
--[[
	PremoveSide: on which side of the other one Hikaru comes out of his Premove. The server decides with it and his own
	screen draws the ghost with it, so that both show the same place. Owner: HIKARU. Pure module.
]]

export type Side = string -- "Left", "Right" or "Behind", as he sees them when he presses
export type Input = {
	Turned: number, -- degrees the camera has turned since the press, to the right positive
	Right: number, -- the stick, -1 to 1
	Back: number, -- the stick, 1 is towards the camera
}

local TURN_DEGREES = 3
local STICK = 0.5

local PremoveSide = {}

-- The camera speaks loudest, then the stick. Nothing said: he stays where the ghost already is.
function PremoveSide.choose(input: Input, before: Side?): Side
	if input.Back > STICK then
		return "Behind"
	elseif math.abs(input.Turned) >= TURN_DEGREES then
		return if input.Turned > 0 then "Right" else "Left"
	elseif math.abs(input.Right) > STICK then
		return if input.Right > 0 then "Right" else "Left"
	end
	return before or "Right"
end

-- Where that is from the other one's feet, x to his right, z away from him (both level).
function PremoveSide.offset(side: Side, studs: number): (number, number)
	if side == "Behind" then
		return 0, studs
	end
	return if side == "Right" then studs else -studs, 0
end

return PremoveSide

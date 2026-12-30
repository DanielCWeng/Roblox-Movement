--!strict
--[[
	LaunchMath: turns "14 studs away, 4 high" into a starting speed and a time in the air. Owner: CORE_FEEL. Pure module.
	Bodies fly on an ordinary throw curve, with no drag, so the landing place is known the moment they leave the floor.
]]

local Feel = require("../Config/Feel")

export type Throw = { Up: number, Along: number, Seconds: number }

local LaunchMath = {}

function LaunchMath.throw(distance: number, height: number, gravity: number): Throw
	if height <= 0 then
		local seconds = 0.1
		return { Up = -Feel.Ragdoll.SlamSpeed, Along = distance / seconds, Seconds = seconds }
	end
	local up = math.sqrt(2 * gravity * height)
	local seconds = 2 * up / gravity
	return { Up = up, Along = distance / seconds, Seconds = seconds }
end

return LaunchMath

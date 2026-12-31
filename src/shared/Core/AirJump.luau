--!strict
--[[
	AirJump: the arithmetic of the second jump. The player's client asks here for its own body, the server for bodies nobody
	plays, so both fly alike. Numbers: Config.Feel.Jump.Air. Pure module.
]]

local Feel = require("../Config/Feel")

local Rules = Feel.Jump.Air

local AirJump = {}

-- How many studs a jump of this power goes up.
function AirJump.height(power: number, gravity: number): number
	return power * power / (2 * gravity)
end

-- The flat speed after it. x, z: the speed so far; wishX, wishZ: the stick in the world, length 0 to 1. Without a stick
-- the flight goes on as it was; with one a good part of it turns there. Jumping ahead costs no speed.
function AirJump.turned(x: number, z: number, wishX: number, wishZ: number, walk: number): (number, number)
	local push = math.min(1, math.sqrt(wishX * wishX + wishZ * wishZ))
	if push < 0.05 then
		return x, z
	end
	local fast = math.max(walk, math.sqrt(x * x + z * z))
	local share = Rules.TurnShare
	return x * (1 - share) + wishX * fast * share, z * (1 - share) + wishZ * fast * share
end

-- A press just before landing is meant for the ground. landsIn: seconds until the feet are down (math.huge: no floor);
-- left: how much longer the press is kept. If the floor goes away meanwhile, the next frame says no and the jump comes then.
function AirJump.waitsForGround(landsIn: number, left: number): boolean
	return landsIn <= math.min(left, Rules.LandingFrames / Feel.FPS)
end

return AirJump

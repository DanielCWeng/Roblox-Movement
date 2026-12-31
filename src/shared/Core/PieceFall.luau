--!strict
--[[
	PieceFall: what a small chess piece does when somebody hits the table it stands on: it jumps, turns over, lies there,
	rolls a little, and later somebody puts it up again. Where it is at a time, not what happens next: the same second always
	gives the same picture. Lengths in studs, relative to the foot it stood on. Pure module.
]]

export type Fall = {
	Tall: number,
	Rise: number, -- how high it jumps
	Out: { number }, -- x, z: where it lies in the end
	Drop: number, -- how far below its foot that is: 0 on the board, more on the floor
	Heading: number, -- the way it falls, radians
	Turns: number, -- whole somersaults on the way
	Rolls: number, -- seconds it rolls on when it is down
	Arc: number, -- radians it rolls around its own tip
}

-- Middle: of the piece, over where its foot was. Tilt: 0 stands, a quarter turn lies. Spin: around its own axis.
export type State = { X: number, Y: number, Z: number, Heading: number, Tilt: number, Spin: number, Down: boolean }

local PieceFall = {}

PieceFall.Gravity = 60 -- studs per second²: small things fall fast here
PieceFall.Middle = 0.45 -- share of the height at which it turns
local LIES = 0.2 -- how high the middle of a lying one is, share of the height
local HOP_SECONDS, HOP = 0.16, 0.12 -- the second, tiny jump
local STANDS_SECONDS = 0.26

-- Seconds from the blow until it touches down.
function PieceFall.air(fall: Fall): number
	local up = math.sqrt(2 * fall.Rise / PieceFall.Gravity)
	local down = fall.Rise + (PieceFall.Middle - LIES) * fall.Tall + fall.Drop
	return up + math.sqrt(2 * down / PieceFall.Gravity)
end

-- Seconds until nothing about it moves any more.
function PieceFall.still(fall: Fall): number
	return PieceFall.air(fall) + math.max(HOP_SECONDS, fall.Rolls)
end

function PieceFall.at(fall: Fall, seconds: number): State
	local air = PieceFall.air(fall)
	local t = math.max(seconds, 0)
	local share = math.min(t / air, 1)
	local floor = LIES * fall.Tall - fall.Drop
	local y = PieceFall.Middle * fall.Tall
		+ math.sqrt(2 * fall.Rise * PieceFall.Gravity) * t
		- PieceFall.Gravity / 2 * t * t
	local after = t - air
	if after >= 0 then
		y = floor + math.max(0, math.sin(math.min(after / HOP_SECONDS, 1) * math.pi)) * HOP * fall.Tall
	end
	-- Rolling dies out; a piece is a cone, so it goes round its tip.
	local rolled = if fall.Rolls > 0 then 1 - (1 - math.clamp(after / fall.Rolls, 0, 1)) ^ 2.2 else 0
	local turned = fall.Arc * rolled
	local reach = fall.Tall * 0.5
	local x = fall.Out[1] * share + (math.sin(fall.Heading + turned) - math.sin(fall.Heading)) * reach
	local z = fall.Out[2] * share + (math.cos(fall.Heading + turned) - math.cos(fall.Heading)) * reach
	return {
		X = x,
		Y = y,
		Z = z,
		Heading = fall.Heading + turned,
		Tilt = share * (math.pi / 2 + fall.Turns * math.pi * 2),
		Spin = turned * reach / (LIES * fall.Tall),
		Down = after >= 0,
	}
end

-- Somebody puts it up again, `share` 0 to 1: lifted, turned upright, set down where it belongs.
function PieceFall.putBack(fall: Fall, share: number): State
	local from = PieceFall.at(fall, PieceFall.still(fall))
	local u = math.clamp(share, 0, 1)
	local s = u * u * (3 - 2 * u)
	return {
		X = from.X * (1 - s),
		Y = from.Y + (PieceFall.Middle * fall.Tall - from.Y) * s + math.sin(s * math.pi) * fall.Tall * 0.4,
		Z = from.Z * (1 - s),
		Heading = from.Heading,
		Tilt = math.pi / 2 * (1 - s),
		Spin = from.Spin,
		Down = u >= 1,
	}
end

PieceFall.PutBackSeconds = STANDS_SECONDS

return PieceFall

--!strict
--[[
	Clockwork: everything on the map that moves by the clock, as functions of the time all machines share
	(workspace:GetServerTimeNow()). The server judges with it, every client draws with it, so nothing has to be sent.
	Owner: MAP. Pure module. Numbers: Config.Place.
]]

local Place = require("../Config/Place")

local Clockwork = {}

export type Ride = {
	Number: number, -- which run since the beginning of time
	Until: number, -- seconds until it leaves the tunnel; negative once it has
	Warning: boolean, -- bell and lights
	Running: boolean,
	Z: number, -- of its middle
	Direction: number, -- 1 southwards, -1 northwards
}

local EXPRESS = Place.Express
local PENDULUM = Place.Pendulum
local WEIGHTS = Place.TowerWeights

-- From end to end, and as far as the tunnels reach on both sides.
function Clockwork.expressSeconds(): number
	return (EXPRESS.ToZ - EXPRESS.FromZ + EXPRESS.Tunnel * 2) / EXPRESS.Speed
end

function Clockwork.express(now: number): Ride
	local number = math.floor(now / EXPRESS.EverySeconds)
	local since = now - number * EXPRESS.EverySeconds
	local lasts = Clockwork.expressSeconds()
	local running = since < lasts
	if not running then
		number += 1
	end
	local untilStart = if running then -since else EXPRESS.EverySeconds - since
	local direction = if number % 2 == 0 then 1 else -1
	local gone = if running then since * EXPRESS.Speed else 0
	local from = if direction > 0 then EXPRESS.FromZ - EXPRESS.Tunnel else EXPRESS.ToZ + EXPRESS.Tunnel
	return {
		Number = number,
		Until = untilStart,
		Warning = running or untilStart <= EXPRESS.WarnSeconds,
		Running = running,
		Z = from + direction * gone,
		Direction = direction,
	}
end

-- Radians from the vertical, towards +x.
function Clockwork.pendulum(now: number): number
	return math.rad(PENDULUM.Degrees) * math.sin(now % PENDULUM.EverySeconds / PENDULUM.EverySeconds * 2 * math.pi)
end

-- The bob, seen from the foot of the tower: x to the side, y up.
function Clockwork.bob(now: number): (number, number)
	local angle = Clockwork.pendulum(now)
	return math.sin(angle) * PENDULUM.Length, PENDULUM.Pivot - math.cos(angle) * PENDULUM.Length
end

local function ease(x: number): number
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end

-- How far up the weight in the tower is, 0 to 1. It goes with every Express: the bell rings, then it climbs.
function Clockwork.weight(now: number): number
	local since = now % EXPRESS.EverySeconds
	local up = ease(since / WEIGHTS.UpSeconds)
	local down = ease((since - WEIGHTS.UpSeconds - WEIGHTS.StaySeconds) / WEIGHTS.DownSeconds)
	return up - down
end

return Clockwork

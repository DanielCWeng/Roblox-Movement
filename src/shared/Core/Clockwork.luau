--!strict
--[[
	Clockwork: everything on the map that moves by the clock, as functions of the time all machines share
	(workspace:GetServerTimeNow()). The server judges with it, every client draws with it, so nothing has to be sent.
	Pure module. Numbers: Config.Place.
]]

local Place = require("../Config/Place")

local EDGE = 1 -- studs: half a body may stand over the edge of a weight

local Clockwork = {}

export type Ride = {
	Number: number, -- which run since the beginning of time
	Until: number, -- seconds until it leaves the tunnel; negative once it has
	Warning: boolean, -- bell and lights
	Running: boolean,
	X: number, -- of the track it takes: down in the east, back up in the west
	Z: number, -- of its middle
	Direction: number, -- 1 southwards, -1 northwards
}

export type Train = {
	Number: number,
	Until: number,
	Warning: boolean,
	Running: boolean,
	X: number, -- of its middle
	Direction: number, -- 1 eastwards, -1 westwards
}

local EXPRESS = Place.Express
local SUBWAY = Place.Subway
local PENDULUM = Place.Pendulum
local WEIGHTS = Place.TowerWeights
local TOWER = Place.Districts.ClockTower.At

-- Something that goes along a line from -reach to reach and next time back: which run it is, seconds until it starts (negative
-- once it has), is it on its way, where, and in which direction.
local function shuttle(
	now: number,
	every: number,
	reach: number,
	speed: number
): (number, number, boolean, number, number)
	local number = math.floor(now / every)
	local since = now - number * every
	local running = since < reach * 2 / speed
	if not running then
		number += 1
	end
	local direction = if number % 2 == 0 then 1 else -1
	local gone = if running then since * speed else 0
	return number, if running then -since else every - since, running, direction * (gone - reach), direction
end

-- Seconds until something comes along this track (its x), 0 while it is there.
function Clockwork.expressUntil(ride: Ride, x: number): number
	if x * ride.X > 0 then
		return math.max(0, ride.Until)
	end
	return ride.Until + EXPRESS.EverySeconds
end

-- From end to end, and as far as the tunnels reach on both sides.
function Clockwork.expressSeconds(): number
	return (EXPRESS.ToZ - EXPRESS.FromZ + EXPRESS.Tunnel * 2) / EXPRESS.Speed
end

function Clockwork.express(now: number): Ride
	local reach = EXPRESS.ToZ + EXPRESS.Tunnel
	local number, untilStart, running, z, direction = shuttle(now, EXPRESS.EverySeconds, reach, EXPRESS.Speed)
	return {
		Number = number,
		Until = untilStart,
		Warning = running or untilStart <= EXPRESS.WarnSeconds,
		Running = running,
		X = direction * EXPRESS.X,
		Z = z,
		Direction = direction,
	}
end

-- It starts and ends behind the ends of the tunnels, where nobody sees it.
function Clockwork.subwaySeconds(): number
	return (SUBWAY.Hall[3] - SUBWAY.Hall[1] + SUBWAY.Tunnel.Deep * 2 + SUBWAY.Train.Length) / SUBWAY.Speed
end

function Clockwork.subway(now: number): Train
	local reach = Clockwork.subwaySeconds() * SUBWAY.Speed / 2
	local number, untilStart, running, x, direction = shuttle(now, SUBWAY.EverySeconds, reach, SUBWAY.Speed)
	return {
		Number = number,
		Until = untilStart,
		Warning = running or untilStart <= SUBWAY.WarnSeconds,
		Running = running,
		X = x,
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

-- How high the top of a weight is. side: 1 for the one that goes up with the Express, -1 for the other one.
function Clockwork.weightHeight(now: number, side: number): number
	local share = Clockwork.weight(now)
	return WEIGHTS.Low + (WEIGHTS.High - WEIGHTS.Low) * (if side > 0 then share else 1 - share)
end

-- The top of the weight at this place; nil beside them.
function Clockwork.weightAt(now: number, x: number, z: number): number?
	for side = -1, 1, 2 do
		local aside, along = x - TOWER[1] - WEIGHTS.At[1], z - TOWER[2] - side * WEIGHTS.At[2]
		if math.abs(aside) <= WEIGHTS.Size[1] / 2 + EDGE and math.abs(along) <= WEIGHTS.Size[3] / 2 + EDGE then
			return Clockwork.weightHeight(now, side)
		end
	end
	return nil
end

return Clockwork

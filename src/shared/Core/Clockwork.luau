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

export type Train = {
	Leg: number, -- which stop or ride since the beginning of time
	X: number, -- of its middle
	Speed: number, -- studs per second along x, with its sign
	Stands: boolean, -- at a station, doors open or not
	Station: number, -- where it stands or is going
	Doors: number, -- 0 shut, 1 open
	Warning: boolean, -- it will stop at Station in a moment
	Until: number, -- seconds until it stops at Station, or until it leaves
}

local EXPRESS = Place.Express
local SUBWAY = Place.Subway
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

-- How far a train that speeds up and brakes evenly has come after u seconds of its ride, 0 to 1, and how fast it goes.
local function travelled(u: number): (number, number)
	local time = SUBWAY.Timetable
	local ramp, last = time.RampSeconds, time.RideSeconds
	local top = 1 / (last - ramp)
	if u < ramp then
		return top * u * u / (2 * ramp), top * u / ramp
	elseif u > last - ramp then
		local left = last - u
		return 1 - top * left * left / (2 * ramp), top * left / ramp
	end
	return top * (u - ramp / 2), top
end

local DOOR_SECONDS = 0.6

-- The subway: it stands at the first station, rides to the second, stands there, rides back.
function Clockwork.subway(now: number): Train
	local time, stations = SUBWAY.Timetable, SUBWAY.Stations
	local leg = time.StandSeconds + time.RideSeconds
	local number = math.floor(now / leg)
	local since = now - number * leg
	local here = number % 2 + 1
	local there = 3 - here
	if since < time.StandSeconds then
		local opened = (since - time.OpenAfter) / DOOR_SECONDS
		local closes = (time.StandSeconds - time.CloseBefore - since) / DOOR_SECONDS
		return {
			Leg = number * 2,
			X = stations[here].X,
			Speed = 0,
			Stands = true,
			Station = here,
			Doors = math.clamp(math.min(opened, closes), 0, 1),
			Warning = false,
			Until = time.StandSeconds - since,
		}
	end
	local share, speed = travelled(since - time.StandSeconds)
	local way = stations[there].X - stations[here].X
	return {
		Leg = number * 2 + 1,
		X = stations[here].X + way * share,
		Speed = way * speed,
		Stands = false,
		Station = there,
		Doors = 0,
		Warning = leg - since <= time.WarnSeconds,
		Until = leg - since,
	}
end

-- Seconds until the train stops at this station; 0 while it stands there.
function Clockwork.nextTrain(now: number, station: number): number
	local train = Clockwork.subway(now)
	if train.Station == station then
		return if train.Stands then 0 else train.Until
	end
	local time = SUBWAY.Timetable
	return train.Until + (if train.Stands then 0 else time.StandSeconds) + time.RideSeconds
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

--!strict
--[[
	Paths: every way a body is carried, as one kind of thing: how far along, aside and up it is after so many frames.
	Dashes, the Motion entries of moves, slides and throws all become a Path; shared/Mover carries it out, the server's movement
	check adds up its length, and other clients draw it. Pure module.
]]

local DashCurve = require("./DashCurve")
local Feel = require("../Config/Feel")
local LaunchMath = require("./LaunchMath")
local Types = require("../Types")

export type Path = {
	Kind: string,
	Frames: number, -- when it ends by itself; a Throw and a Dive end on the floor
	-- Add: on top of walking. Ground: gravity goes on. Fly: the path has the height too. Fall: until the floor.
	Mode: "Add" | "Ground" | "Fly" | "Fall",
	At: (frames: number) -> (number, number, number), -- studs along, to the right, up
	Exit: number, -- studs per second along at the end
	Steer: number, -- degrees per second the direction may follow the camera
	SteerUntil: number, -- share of the frames during which it does
	StopShort: number?, -- stops this far from whoever is ahead
	Reach: number, -- studs it can cover, for the movement check
	Lift: number?, -- and how high it goes
}

local Paths = {
	CLEARANCE = 0.5, -- how much higher than the edge the feet go
}

local FPS = 60
local BODY = 1.2 -- half a body, seen from the side
local PERSONAL_SPACE = Feel.Walk.PersonalSpace

local CARRIES = 0.9 -- share of its own middle speed that a dash can still have at its end

local function curve(distance: number, frames: number, exit: number, sharpness: number): (number) -> number
	local dash = { Distance = distance, Frames = frames, ExitSpeed = exit, Sharpness = sharpness }
	return function(at: number): number
		return DashCurve.travelled(dash, FPS, at / FPS)
	end
end

local function straight(along: (number) -> number): (number) -> (number, number, number)
	return function(at)
		return along(at), 0, 0
	end
end

-- kind: Side, Back, Front, Chase. dash: Config.Feel.Dash[kind]. kept: the speed somebody comes with, out of a swing: as much
-- of it as the dash can carry is there again at its end.
function Paths.dash(kind: string, dash: any, steer: number, steerUntil: number, kept: number?): Path
	local exit = math.max(dash.ExitSpeed, math.min(kept or 0, dash.Distance / dash.Frames * FPS * CARRIES))
	return {
		Kind = "Dash" .. kind,
		Frames = dash.Frames,
		Mode = "Ground",
		At = straight(curve(dash.Distance, dash.Frames, exit, dash.Sharpness)),
		Exit = exit,
		Steer = steer,
		SteerUntil = steerUntil,
		StopShort = dash.StopShort, -- a side or back dash goes past people
		Reach = dash.Distance,
	}
end

-- exit: studs per second at the end, for whoever is carried by something that keeps its speed.
function Paths.slide(studs: number, frames: number, exit: number?): Path
	return {
		Kind = "Slide",
		Frames = frames,
		Mode = "Ground",
		At = straight(curve(studs, frames, exit or 0, 1)),
		Exit = exit or 0,
		Steer = 0,
		SteerUntil = 0,
		Reach = studs,
	}
end

function Paths.throw(launch: Types.Launch, gravity: number): Path
	local throw = LaunchMath.throw(launch.Distance, launch.Height, gravity)
	local pull = if launch.Height > 0 then gravity else 0
	return {
		Kind = "Throw",
		Frames = throw.Seconds * FPS,
		Mode = "Fall",
		At = function(at)
			local t = at / FPS
			return throw.Along * t, 0, throw.Up * t - pull * t * t / 2
		end,
		Exit = 0,
		Steer = 0,
		SteerUntil = 0,
		Reach = math.abs(launch.Distance) + 2 * math.max(launch.Height, 0),
		Lift = math.max(launch.Height, 0),
	}
end

-- Over an edge `height` studs up and `toWall` studs ahead. ends: how much higher than here the feet are afterwards.
-- over: how much higher than the edge they go; less than usual under a low ceiling.
function Paths.climb(
	toWall: number,
	distance: number,
	height: number,
	ends: number,
	frames: number,
	exit: number,
	over: number?
): Path
	local peak = height + (over or Paths.CLEARANCE)
	local wallAt = math.clamp((toWall - BODY) / distance, 0.05, 0.6)
	-- Up first: the body may only pass the edge once its feet are above it.
	local rise = math.clamp(height / 14, 0.25, 0.6)
	return {
		Kind = "Vault",
		Frames = frames,
		Mode = "Fly",
		At = function(at)
			local u = math.clamp(at / frames, 0, 1)
			local along, up
			if u < rise then
				local v = u / rise
				along, up = wallAt * v, peak * v * (2 - v)
			else
				local v = (u - rise) / (1 - rise)
				along, up = wallAt + (1 - wallAt) * v, peak + (ends - peak) * v * v
			end
			return distance * along, 0, up
		end,
		Exit = exit,
		Steer = 0,
		SteerUntil = 0,
		Reach = distance + height,
	}
end

-- A Motion entry of a move. A Blink isn't a path: it has no way in between.
function Paths.of(motion: Types.Motion): Path?
	local m = motion :: any
	if m.Kind == "Step" then
		return {
			Kind = "Step",
			Frames = m.Frames,
			Mode = "Add",
			At = straight(curve(m.Distance, m.Frames, 0, 1)),
			Exit = 0,
			Steer = 0,
			SteerUntil = 0,
			StopShort = PERSONAL_SPACE,
			Reach = m.Distance,
		}
	elseif m.Kind == "Rush" then
		return {
			Kind = "Rush",
			Frames = m.Frames,
			Mode = "Ground",
			At = straight(curve(m.Distance, m.Frames, m.Exit or 0, 1)),
			Exit = m.Exit or 0,
			Steer = m.Steer or 0,
			SteerUntil = 1,
			StopShort = if m.StopAtTarget then PERSONAL_SPACE + 0.5 else nil,
			Reach = m.Distance,
		}
	elseif m.Kind == "Leap" then
		local frames, side = m.Frames, m.Side or 0
		return {
			Kind = "Leap",
			Frames = frames,
			Mode = "Fly",
			At = function(at)
				local u = math.clamp(at / frames, 0, 1)
				-- The sideways part comes late: two squares forward, then one across.
				return m.Distance * u, side * u * u * (3 - 2 * u), 4 * m.Height * u * (1 - u)
			end,
			Exit = 0,
			Steer = 0,
			SteerUntil = 0,
			StopShort = if m.StopAtTarget then PERSONAL_SPACE + 0.5 else nil,
			Reach = m.Distance + math.abs(side) + 2 * m.Height,
			Lift = m.Height,
		}
	elseif m.Kind == "Dive" then
		return {
			Kind = "Dive",
			Frames = 90,
			Mode = "Fall",
			At = function(at)
				return m.Forward * at / FPS, 0, -m.Speed * at / FPS
			end,
			Exit = 0,
			Steer = 0,
			SteerUntil = 0,
			Reach = m.Forward + m.Speed,
		}
	elseif m.Kind == "Walk" then
		return {
			Kind = "Walk",
			Frames = m.Frames,
			Mode = "Ground",
			At = function(at)
				return m.Speed * math.min(at, m.Frames) / FPS, 0, 0
			end,
			Exit = m.Speed,
			Steer = 90,
			SteerUntil = 1,
			StopShort = PERSONAL_SPACE,
			Reach = m.Speed * m.Frames / FPS,
		}
	end
	return nil
end

--[[
	A Zip motion: straight at a place that lies `ahead` studs along and `up` studs higher. Both slow down together at the end,
	so whoever arrives in the air doesn't fly on.
]]
function Paths.zip(motion: any, ahead: number, up: number): Path
	local away = math.max(math.sqrt(ahead * ahead + up * up), 0.01)
	local studs = math.clamp(away - motion.Short, 0.5, motion.Distance)
	local flat, rise = math.max(ahead, 0) / away, up / away
	local exit = motion.Exit or 0
	local frames = math.max(4, studs / motion.Speed * FPS)
	local along = curve(studs, frames, exit, 1)
	return {
		Kind = "Zip",
		Frames = frames,
		Mode = "Fly",
		At = function(at)
			local gone = along(at)
			return gone * flat, 0, gone * rise
		end,
		Exit = exit * flat,
		Steer = 0,
		SteerUntil = 0,
		Reach = studs,
	}
end

--[[
	The leap somebody really makes. side: 1 or -1. ahead: how far his target is in front of him, nil without one.
	The server and the client that jumps both ask here, so they agree.
]]
function Paths.leap(motion: any, side: number, ahead: number?): any
	local leap = table.clone(motion)
	leap.Side = (motion.Side or 0) * side
	if motion.Beside and ahead then
		leap.Distance = math.clamp(ahead, motion.Distance / 3, motion.Distance)
	end
	return leap
end

return Paths

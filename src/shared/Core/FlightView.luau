--!strict
--[[
	FlightView: somebody else's dash, step or knockback as this client draws it. Owner: CORE_FEEL. Pure module.

	Positions of other players arrive late and in packets. The order to move arrives sooner and says everything, so the
	path is drawn at once, and the body that arrives later is only watched: how far along is it, and has it come? What
	comes out is the difference between picture and body; Control/Overlay shows it and wears it off afterwards.

	Roblox moves other players' bodies after we have posed them, so the difference is taken to where the body will be in
	this frame: it follows the same path, so that can be foreseen.
]]

local Paths = require("./Paths")

type Watched = { Frame: number, Along: number, Up: number, NextAlong: number, NextUp: number }

export type View = {
	Path: Paths.Path,
	Frame: number,
	Along: number, -- studs drawn so far
	Up: number,
	Over: boolean, -- drawn to its end
	End: number, -- studs along when it was over
	Waited: number, -- seconds since then
	Exit: number, -- studs per second it goes on with while the body catches up
	Body: Watched, -- the real body: how far along the path, and where it was expected in this frame
	SlipAlong: number, -- wrong expectations that are still being worn off
	SlipUp: number,
}

local FPS = 60
local NEAR = 1.2 -- a dash has arrived when the body is this close to its end: it may be walking on
local LANDED = 0.3 -- a fall ends on the spot
local PATIENCE = 0.7 -- seconds; after that it isn't coming
local SLOWING = 12 -- per second: how the guessed speed after a dash dies down. Most people walk on, some stop dead
local SLIP_KEEP = 0.7 -- share of a wrong expectation left a frame later: put right at once, it shows as a tremble
local STILL = 1e-3

local FlightView = {}

function FlightView.new(path: Paths.Path): View
	return {
		Path = path,
		Frame = 0,
		Along = 0,
		Up = 0,
		Over = false,
		End = math.huge,
		Waited = 0,
		Exit = 0,
		Body = { Frame = 0, Along = 0, Up = 0, NextAlong = 0, NextUp = 0 },
		SlipAlong = 0,
		SlipUp = 0,
	}
end

-- One frame of the picture along the path.
local function draw(view: View, dt: number, rate: number, room: number, floor: number)
	local path = view.Path
	if view.Over then
		view.Waited += dt
		view.Exit *= math.exp(-SLOWING * dt)
		view.Along += math.min(view.Exit * dt * rate, math.max(0, room))
		return
	end
	local from = view.Frame
	local to = from + dt * rate * FPS
	local a1, _, u1 = path.At(from)
	local a2, _, u2 = path.At(if path.Mode == "Fall" then to else math.min(to, path.Frames))
	view.Frame = to
	local step = math.min(a2 - a1, math.max(0, room))
	local blocked = path.StopShort ~= nil and step < a2 - a1 - 1e-6
	if path.Mode == "Fall" and to > 3 and u2 < u1 and view.Up + u2 - u1 <= floor then
		-- Lands within this step: only the part until the floor.
		local share = math.clamp((view.Up - floor) / math.max(u1 - u2, 1e-6), 0, 1)
		view.Along += step * share
		view.Up = floor
		view.Over = true
	else
		view.Along += step
		view.Up += u2 - u1
		if blocked or (path.Mode ~= "Fall" and to >= path.Frames) then
			view.Over = true
			view.Exit = if blocked then 0 else path.Exit
		end
	end
	if view.Over then
		view.End = view.Along
	end
end

-- Where the real body, now at along and up, will be when this frame is drawn.
local function foresee(view: View, along: number, up: number, dt: number)
	local path, body = view.Path, view.Body
	local came = math.abs(along - body.Along) + math.abs(up - body.Up)
	view.SlipAlong = (view.SlipAlong + along - body.NextAlong) * SLIP_KEEP
	view.SlipUp = (view.SlipUp + up - body.NextUp) * SLIP_KEEP
	body.Along, body.Up, body.NextAlong, body.NextUp = along, up, along, up
	if came < STILL then
		return
	end
	while body.Frame < path.Frames * 2 and (path.At(body.Frame)) < along do
		body.Frame += 0.25
	end
	local to = body.Frame + dt * FPS
	if path.Mode ~= "Fall" and to >= path.Frames then
		body.NextAlong = along + path.Exit * dt
		return
	end
	local a1, _, u1 = path.At(body.Frame)
	local a2, _, u2 = path.At(to)
	body.NextAlong = math.max(along, math.min(along + a2 - a1, view.End))
	body.NextUp = if view.Over then math.max(math.min(up, view.Up), up + u2 - u1) else up + u2 - u1
end

--[[
	One drawn frame. room: studs until it is too close to somebody. floor: height of the floor under the picture, seen from
	where the path began. along, up: how far the real body has come. Returns what to add to the real body's place, along and
	up, and whether it is all over.
]]
function FlightView.step(
	view: View,
	dt: number,
	rate: number,
	room: number,
	floor: number,
	along: number,
	up: number
): (number, number, boolean)
	draw(view, dt, rate, room, floor)
	foresee(view, along, up, dt)
	local body, mode = view.Body, view.Path.Mode
	local ahead = view.Along - body.NextAlong
	local above = if mode == "Fly" or mode == "Fall" then view.Up - body.NextUp else 0
	local there = if mode == "Fall"
		then math.abs(ahead) < LANDED and math.abs(above) < LANDED
		else math.min(ahead, view.End - along) < NEAR and math.abs(above) < NEAR
	local arrived = view.Over and (there or view.Waited > PATIENCE)
	return ahead + view.SlipAlong, above + (if above == 0 then 0 else view.SlipUp), arrived
end

return FlightView

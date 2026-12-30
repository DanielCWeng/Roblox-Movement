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
	Rested: number, -- seconds the real body hasn't moved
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
local SLIP_KEEP = 0.9 -- share of a wrong expectation left after 1/60 s: put right at once, it shows as a tremble
local AS_BEFORE = 0.3 -- how much the body's last step says about its next one; the rest is the path's word. It starts late and softly
local STILL = 1e-3
local RESTS = 0.1 -- seconds without a move: more than a gap between two packets. A landed body comes no closer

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
		Rested = 0,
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

-- Where the real body, now at along and up, will be when this frame is drawn. wall: as far as anybody in the way lets it come.
local function foresee(view: View, along: number, up: number, wall: number, dt: number)
	local path, body = view.Path, view.Body
	local cameAlong, cameUp = along - body.Along, up - body.Up
	local keep = SLIP_KEEP ^ (dt * FPS)
	view.SlipAlong = (view.SlipAlong + along - body.NextAlong) * keep
	view.SlipUp = (view.SlipUp + up - body.NextUp) * keep
	body.Along, body.Up, body.NextAlong, body.NextUp = along, up, along, up
	if math.abs(cameAlong) + math.abs(cameUp) < STILL then
		view.Rested += dt
		return
	end
	view.Rested = 0
	while body.Frame < path.Frames * 2 and (path.At(body.Frame)) < along do
		body.Frame += 0.25
	end
	local to = body.Frame + dt * FPS
	if path.Mode ~= "Fall" and to >= path.Frames then
		body.NextAlong = math.max(along, math.min(along + path.Exit * dt, wall))
		return
	end
	local a1, _, u1 = path.At(body.Frame)
	local a2, _, u2 = path.At(to)
	local stepAlong = a2 - a1 + (cameAlong - (a2 - a1)) * AS_BEFORE
	local stepUp = u2 - u1 + (cameUp - (u2 - u1)) * AS_BEFORE
	body.NextAlong = math.max(along, math.min(along + stepAlong, view.End, wall))
	body.NextUp = if view.Over then math.max(math.min(up, view.Up), up + stepUp) else up + stepUp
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
	local body, mode = view.Body, view.Path.Mode
	-- Room was measured from the picture, slip and all; the path goes on from where it would be without.
	local free = room + view.SlipAlong + along - body.NextAlong
	local wall = view.Along + free
	draw(view, dt, rate, free, floor)
	foresee(view, along, up, wall, dt)
	local ahead = view.Along - body.NextAlong
	local above = if mode == "Fly" or mode == "Fall" then view.Up - body.NextUp else 0
	local there = if mode == "Fall"
		then math.abs(above) < LANDED and (math.abs(ahead) < LANDED or view.Rested > RESTS)
		else math.min(ahead, view.End - along) < NEAR and math.abs(above) < NEAR
	local arrived = view.Over and (there or view.Waited > PATIENCE)
	-- The slip must not press the picture into the floor.
	local slipUp = if mode == "Fall" then math.max(view.SlipUp, floor - view.Up) else view.SlipUp
	return ahead + view.SlipAlong, above + (if above == 0 then 0 else slipUp), arrived
end

return FlightView

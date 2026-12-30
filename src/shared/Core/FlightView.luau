--!strict
--[[
	FlightView: somebody else's dash, step or knockback as this client draws it. Owner: CORE_FEEL. Pure module.

	Positions of other players arrive late and in packets. The order to move arrives sooner and says everything, so the
	path is drawn at once, and the body that arrives later is only watched: how far along is it, and has it come? What
	comes out is the difference between picture and body; Control/Overlay shows it and wears it off afterwards.
]]

local Paths = require("./Paths")

export type View = {
	Path: Paths.Path,
	Frame: number,
	Along: number, -- studs drawn so far
	Up: number,
	Over: boolean, -- drawn to its end
	Waited: number, -- seconds since then
	Exit: number, -- studs per second it goes on with while the body catches up
}

local FPS = 60
local NEAR = 1.2 -- the body has arrived when it is this close to the end of the path
local PATIENCE = 0.7 -- seconds; after that it isn't coming
local SLOWING = 5 -- per second: how the guessed speed after a dash dies down

local FlightView = {}

function FlightView.new(path: Paths.Path): View
	return { Path = path, Frame = 0, Along = 0, Up = 0, Over = false, Waited = 0, Exit = 0 }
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
	local path = view.Path
	local lifts = path.Mode == "Fly" or path.Mode == "Fall"
	if not view.Over then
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
	else
		view.Waited += dt
		view.Exit *= math.exp(-SLOWING * dt)
		view.Along += math.min(view.Exit * dt * rate, math.max(0, room))
	end
	local ahead = view.Along - along
	local above = if lifts then view.Up - up else 0
	local arrived = view.Over and ((ahead < NEAR and math.abs(above) < NEAR) or view.Waited > PATIENCE)
	return ahead, above, arrived
end

return FlightView

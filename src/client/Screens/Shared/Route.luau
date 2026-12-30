--!strict
--[[
	Route: walking through one of the combos of shared/Combos, step by step. Pure.
	A step is a punch ("P1" to "P4") or a move id. A blow that is the next step goes on. A different move, a blow that didn't
	get through, or too long a pause breaks it, and Broke says at which step.
]]

local MoveFacts = require("./MoveFacts")

export type Route = {
	Steps: { string },
	Moves: { [string]: any }, -- of the character
	Done: number, -- steps that have landed
	Broke: number?, -- the step at which it broke last
	LastAt: number,
	Finished: boolean,
}

local PAUSE_SECONDS = 2.2 -- longer than any of the routes waits

local Route = {}

function Route.new(steps: { string }, moves: { [string]: any }): Route
	return { Steps = steps, Moves = moves, Done = 0, Broke = nil, LastAt = 0, Finished = false }
end

-- Is this move that step? The last punch has other names in the air or with jump held, and a skill may come out as one of
-- its variants.
function Route.is(route: Route, step: string?, moveId: string): boolean
	if not step then
		return false
	end
	local punch = string.match(moveId, "^M1_(.+)$")
	if punch then
		return step == (if tonumber(punch) then `P{punch}` else "P4")
	elseif step == moveId then
		return true
	end
	local move = route.Moves[step]
	if not move then
		return false
	end
	for _, id in move.With or {} do
		if id == moveId then
			return true
		end
	end
	return move.Air == moveId or (move.Again ~= nil and move.Again.Move == moveId)
end

-- Does pressing it already count? A step that hits nobody can't land.
function Route.countsAtOnce(route: Route, moveId: string): boolean
	local move = route.Moves[moveId]
	return move ~= nil and MoveFacts.damage(move) == nil
end

local function fail(route: Route)
	if route.Done > 0 then
		route.Broke = route.Done + 1
		route.Done = 0
	end
end

-- through: it hurt, and wasn't blocked or parried.
function Route.blow(route: Route, moveId: string, through: boolean, now: number)
	if route.Finished then
		route.Finished = false
		route.Done = 0
	end
	if not through then
		fail(route)
	elseif Route.is(route, route.Steps[route.Done + 1], moveId) then
		route.Done += 1
		route.Broke = nil
	elseif not Route.is(route, route.Steps[route.Done], moveId) then
		-- (the last step again is only its second hit)
		fail(route)
		route.Done = if Route.is(route, route.Steps[1], moveId) then 1 else 0
	end
	route.LastAt = now
	route.Finished = route.Done == #route.Steps
end

function Route.wait(route: Route, now: number)
	if route.Done > 0 and not route.Finished and now - route.LastAt > PAUSE_SECONDS then
		fail(route)
	end
end

return Route

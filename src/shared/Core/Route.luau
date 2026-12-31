--!strict
--[[
	Route: walking through a combo step by step (shared/Combos, Core/FirstCombo). Pure module.
	A step is a punch ("P1" to "P4") or a move id. A blow that is the next step goes on. A different move, a different victim,
	a blow that didn't get through, or too long a pause breaks it, and Broke says at which step.
]]

local MoveClass = require("./MoveClass")
local Punches = require("./Punches")
local Types = require("../Types")

export type Route = {
	Character: Types.Character,
	Steps: { string },
	Done: number, -- steps that have landed
	Broke: number?, -- the step at which it broke last
	LastAt: number,
	Victim: any?, -- whoever it is being done to
	Finished: boolean,
	Damage: number, -- of the steps that have landed
}

local PAUSE_SECONDS = 2.2 -- longer than any of the routes waits

local Route = {}

function Route.new(character: Types.Character, steps: { string }): Route
	return {
		Character = character,
		Steps = steps,
		Done = 0,
		Broke = nil,
		LastAt = 0,
		Victim = nil,
		Finished = false,
		Damage = 0,
	}
end

-- Is this move that step? The last punch has other names in the air or with jump held, and a skill may come out as one of
-- its variants.
function Route.is(character: Types.Character, step: string?, moveId: string): boolean
	if not step then
		return false
	end
	local punch = string.match(Punches.plain(moveId), "^M1_(.+)$")
	if punch then
		return step == (if tonumber(punch) then `P{punch}` else "P4")
	elseif step == moveId or step == MoveClass.cooldownKey(character, moveId) then
		return true
	end
	local move = character.Moves[step]
	if not move then
		return false
	end
	for _, id in move.With or {} :: { [string]: string } do
		if id == moveId then
			return true
		end
	end
	return move.Again ~= nil and move.Again.Move == moveId
end

-- Did it hurt? Blocked, parried and dodged blows end a combo.
function Route.through(outcome: string): boolean
	return outcome == "Hit" or outcome == "GuardBreak"
end

local function fail(route: Route)
	if route.Done > 0 then
		route.Broke = route.Done + 1
		route.Done, route.Damage = 0, 0
	end
end

local function forget(route: Route)
	route.Finished = false
	route.Done, route.Damage = 0, 0
end

function Route.blow(route: Route, moveId: string, through: boolean, now: number, damage: number?, victim: any?)
	local character = route.Character
	if victim ~= route.Victim then
		route.Victim = victim
		forget(route)
	end
	if route.Finished and not Route.is(character, route.Steps[route.Done], moveId) then
		forget(route)
	end
	if not through then
		fail(route)
	elseif Route.is(character, route.Steps[route.Done + 1], moveId) then
		route.Done += 1
		route.Broke = nil
	elseif not Route.is(character, route.Steps[route.Done], moveId) then
		-- (the last step again is only its second hit)
		fail(route)
		route.Done = if Route.is(character, route.Steps[1], moveId) then 1 else 0
	end
	route.Damage = if route.Done > 0 then route.Damage + (damage or 0) else 0
	route.LastAt = now
	route.Finished = route.Done == #route.Steps
end

function Route.wait(route: Route, now: number)
	if now - route.LastAt <= PAUSE_SECONDS then
		return
	elseif route.Finished then
		forget(route) -- once more
	else
		fail(route)
	end
end

return Route

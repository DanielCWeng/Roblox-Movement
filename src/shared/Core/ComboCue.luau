--!strict
--[[
	ComboCue: which button of a combo lights up now: the one whose press would come out in time to land. A press that comes a
	little early counts, the input buffer holds it; one that comes too late to reach them in their stun doesn't light. Pure module.
]]

local ComboWalk = require("./ComboWalk")
local MoveClass = require("./MoveClass")
local Route = require("./Route")
local Types = require("../Types")

export type View = {
	HeldFrames: number, -- so long the last blow of the route still holds them
	Running: { MoveId: string, Move: Types.Move, Frame: number, HasHit: boolean }?,
	CanAct: boolean, -- not stunned, held or down
	Reaches: (step: string) -> boolean, -- somebody stands close enough for it
	IsReady: (step: string) -> boolean, -- not cooling down
}

local ComboCue = {}

-- early: frames before a press counts that it may already be made. nil: nothing to press now.
function ComboCue.step(route: Route.Route, view: View, early: number): string?
	local step = route.Steps[route.Done + 1]
	if not step or route.Finished or not view.CanAct or not view.IsReady(step) or not view.Reaches(step) then
		return nil
	end
	local move, wait = ComboWalk.move(route.Character, step), 0
	local running = view.Running
	if running then
		if Route.is(route.Character, step, running.MoveId) then
			return nil -- on its way
		end
		local into = if ComboWalk.isPunch(step) then "M1" else "Skill"
		wait = MoveClass.roomIn(move, into, running.Move, running.Frame, running.HasHit, 0)
	end
	if wait > early or (route.Done > 0 and view.HeldFrames < wait + move.Startup) then
		return nil
	end
	return step
end

return ComboCue

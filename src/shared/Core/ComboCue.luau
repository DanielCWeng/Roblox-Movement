--!strict
--[[
	ComboCue: which button of a combo lights up now: the one whose press would come out in time to land. A press that comes a
	little early counts, the input buffer holds it; one that comes too late to reach them in their stun doesn't light. Pure module.
]]

local ComboWalk = require("./ComboWalk")
local MoveClass = require("./MoveClass")
local Route = require("./Route")
local Types = require("../Types")

export type Running = { MoveId: string, Move: Types.Move, Frame: number, HasHit: boolean }
export type View = {
	HeldFrames: number, -- so long the last blow of the route still holds them
	Running: Running?,
	CanAct: boolean, -- not stunned, held or down
	Reaches: (step: string) -> boolean, -- somebody stands close enough for it
	IsReady: (step: string) -> boolean, -- not cooling down
}

local ComboCue = {}

-- Frames until a press for the next step counts. nil: that step is on its way, and one more press would be the one after it.
function ComboCue.wait(route: Route.Route, running: Running?): number?
	local step = route.Steps[route.Done + 1]
	if not running or not step then
		return 0
	elseif Route.is(route.Character, step, running.MoveId) then
		return nil
	end
	local into = if ComboWalk.isPunch(step) then "M1" else "Skill"
	local move = ComboWalk.move(route.Character, step)
	return MoveClass.roomIn(move, into, running.Move, running.Frame, running.HasHit, 0)
end

-- early: frames before a press counts that it may already be made. nil: nothing to press now.
function ComboCue.step(route: Route.Route, view: View, early: number): string?
	local step = route.Steps[route.Done + 1]
	if not step or route.Finished or not view.CanAct or not view.IsReady(step) or not view.Reaches(step) then
		return nil
	end
	local wait, startup = ComboCue.wait(route, view.Running), ComboWalk.move(route.Character, step).Startup
	if not wait or wait > early or (route.Done > 0 and view.HeldFrames < wait + startup) then
		return nil
	end
	return step
end

return ComboCue

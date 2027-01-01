--!strict
--[[
	LessonCue: what to do with which button now, in a step of the lesson that is about one move: press it, hold it, let go,
	press again. The learner's screen lights the button up by it, and the clockwork double that shows the step follows the same
	one. Pure module.
]]

local LessonPlan = require("./LessonPlan")

export type Cue = {
	Step: LessonPlan.Step,
	FirstAt: number?, -- when the button that comes before it was pressed last, in seconds
	At: number?, -- when the move itself began last
	Twice: boolean, -- it has been pressed a second time since
}

local PATIENCE = 2.5 -- seconds: after that the other button is asked for again
local REST = 1.3 -- a move that has just begun isn't asked for again
local LATE = 0.4 -- so long after the time for the second press a press may still have been meant as one

local LessonCue = {}

function LessonCue.new(step: LessonPlan.Step): Cue
	return { Step = step, FirstAt = nil, At = nil, Twice = false }
end

-- Whoever it is about has begun a move, or theirs has turned into another one.
function LessonCue.began(cue: Cue, moveId: string, now: number)
	local step, at = cue.Step, cue.At
	if step.First and moveId == step.First.Move then
		cue.FirstAt, cue.At = now, nil
	elseif at and step.Again and now - at <= step.Again.To + LATE then
		cue.Twice = true
	elseif moveId == step.Move or moveId == step.Back then
		cue.At, cue.Twice = now, false
	end
end

-- The button, and what to do with it: "Press", "Again", "Hold", "Release". nil: nothing for the moment.
-- early: seconds before its time that the second press is asked for, for somebody who has to see it first.
function LessonCue.now(cue: Cue, now: number, early: number?): (string?, string?)
	local step, at = cue.Step, cue.At
	local since = if at then now - at else math.huge
	if step.Hold and since <= step.Hold + PATIENCE then
		if since < step.Hold then
			return step.Button, "Hold"
		end
		return nil, "Release"
	elseif step.Again and not cue.Twice and since <= step.Again.To then
		if since >= step.Again.From - (early or 0) then
			return step.Button, "Again"
		end
		return nil, nil
	elseif since < (step.Wait or REST) then
		return nil, nil
	end
	local first = step.First
	if first then
		local passed = if cue.FirstAt then now - cue.FirstAt else math.huge
		if passed > first.Seconds + PATIENCE then
			return first.Button, "Press"
		elseif passed < first.Seconds then
			return nil, nil
		end
	end
	return step.Button, if step.Hold then "Hold" else "Press"
end

-- How much of the time it should be held has passed, from 0 to 1. nil: it isn't being held.
function LessonCue.held(cue: Cue, now: number): number?
	local hold, at = cue.Step.Hold, cue.At
	if not hold or not at or now - at > hold + PATIENCE then
		return nil
	end
	return math.min((now - at) / hold, 1)
end

return LessonCue

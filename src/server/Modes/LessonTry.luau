--!strict
--[[
	LessonTry: one body at one step of the lesson: has it been done, or has a try come to nothing? The learner and the clockwork
	double that shows the step are judged alike. What a step asks for: Core/LessonPlan; which button it is at: Core/LessonCue.
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")
local FightTypes = require("../Fight/FightTypes")
local FirstCombo = require("@game/ReplicatedStorage/Shared/Core/FirstCombo")
local LessonCue = require("@game/ReplicatedStorage/Shared/Core/LessonCue")
local LessonPlan = require("@game/ReplicatedStorage/Shared/Core/LessonPlan")
local MoveClass = require("@game/ReplicatedStorage/Shared/Core/MoveClass")
local Route = require("@game/ReplicatedStorage/Shared/Core/Route")

type Fighter = FightTypes.Fighter

export type Try = {
	Step: LessonPlan.Step,
	Easy: boolean, -- it has been shown once: now the move alone will do, without the second press at the right moment
	Who: Fighter,
	Cue: LessonCue.Cue,
	Route: Route.Route?, -- of the combo
	Done: number, -- up to Step.Goal
	Hit: boolean, -- the move that is being tried has got through
	Cast: FightTypes.Cast?, -- the last one seen, and which move it was then
	MoveId: string,
	EndedAt: number?, -- when the move of this step was over, also if another one cut into it
	Missed: number, -- tries that have come to nothing
}

local RULES = Config.Game.Tutorial
local DEFENDED = { Blocked = true, Parried = true, Dodged = true }
local HELD_SHARE = 0.6 -- of the time a button should be held: nobody counts seconds

local LessonTry = {}

function LessonTry.new(step: LessonPlan.Step, who: Fighter, easy: boolean?): Try
	return {
		Step = step,
		Easy = easy == true,
		Who = who,
		Cue = LessonCue.new(step),
		Route = if step.Id == "Combo" then Route.new(who.Character, FirstCombo.of(who.Character)) else nil,
		Done = 0,
		Hit = false,
		Cast = who.Cast, -- what still runs from the step before isn't a try
		MoveId = if who.Cast then who.Cast.MoveId else "",
		EndedAt = nil,
		Missed = 0,
	}
end

function LessonTry.isDone(try: Try): boolean
	return try.Done >= try.Step.Goal
end

local function again(try: Try)
	try.Cue = LessonCue.new(try.Step)
	try.Hit, try.EndedAt = false, nil
end

local function success(try: Try)
	try.Done += 1
	again(try)
end

local function combo(try: Try, route: Route.Route, blow: FightTypes.Blow, now: number)
	local before = route.Done
	Route.wait(route, now)
	Route.blow(route, blow.MoveId, Route.through(blow.Outcome), now)
	try.Done = math.max(try.Done, route.Done)
	if route.Done < before then
		try.Missed += 1
	end
end

-- A blow between the one who tries and the king, either way.
function LessonTry.blow(try: Try, blow: FightTypes.Blow, now: number)
	local step = try.Step
	if blow.Victim == try.Who then
		if step.Counts == "Guard" then
			if DEFENDED[blow.Outcome] then
				success(try)
			elseif try.Who.Guard.blocking then
				try.Missed += 1 -- from behind; whoever is still reading hasn't tried yet
			end
		end
		return
	end
	local isPunch, through = MoveClass.of(blow.MoveId) == "M1", Route.through(blow.Outcome)
	if try.Route then
		combo(try, try.Route, blow, now)
	elseif step.Id == "Punch" then
		try.Done += if isPunch and through then 1 else 0
	elseif step.Counts == "Counter" then
		local counter = step.Move and try.Who.Character.Moves[step.Move].Counter
		if counter and blow.MoveId == counter.Into and through then
			success(try)
		end
	elseif step.Counts == "Hit" and through and not isPunch and try.Cue.At then
		if not step.Needs or try.Easy or blow.MoveId == step.Needs then
			try.Hit = true
		end
	end
end

-- Which move has begun since the last look.
local function watch(try: Try, now: number)
	local cast = try.Who.Cast
	local isSame = cast == try.Cast and (not cast or cast.MoveId == try.MoveId)
	if isSame then
		return
	end
	local isOther = cast ~= try.Cast
	try.Cast, try.MoveId = cast, if cast then cast.MoveId else ""
	if isOther and try.Cue.At then
		try.EndedAt = try.EndedAt or now
	end
	if cast then
		local before = try.Cue.At
		LessonCue.began(try.Cue, MoveClass.cooldownKey(try.Who.Character, cast.MoveId), now)
		if before and try.Cue.At == now and not try.Hit then
			try.Missed += 1 -- once more from the start: the one before has come to nothing
			try.EndedAt = nil
		end
	end
end

-- About 60 times a second. True when something has changed that the screen shows.
function LessonTry.step(try: Try, now: number): boolean
	watch(try, now)
	local step, cue = try.Step, try.Cue
	local at = cue.At
	if not at then
		return false
	end
	local asked = not step.Again or cue.Twice or try.Easy
	local since, isOver = now - at, try.Cast == nil
	if try.Hit and asked then
		success(try)
		return true
	elseif step.Counts == "Use" and try.EndedAt and asked then
		if try.EndedAt - at >= (step.Hold or 0) * HELD_SHARE then
			success(try)
		else
			try.Missed += 1
			again(try)
		end
		return true
	elseif
		isOver
		and since > RULES.TrySeconds + (step.Hold or step.Wait or 0) + (if step.Again then step.Again.To else 0)
	then
		try.Missed += 1
		again(try)
		return true
	end
	return false
end

return LessonTry

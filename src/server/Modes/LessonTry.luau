--!strict
--[[
	LessonTry: one body at one step of the lesson: has it been done, or has a try come to nothing? The learner and the clockwork
	double that shows the step are judged alike. What a step asks for: Core/LessonPlan; which button it is at: Core/LessonCue.
	A try that came to nothing says why (Why), and the screen turns that into a sentence (Screens/Shared/LessonText).
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")
local FightTypes = require("../Fight/FightTypes")
local FirstCombo = require("@game/ReplicatedStorage/Shared/Core/FirstCombo")
local LessonCue = require("@game/ReplicatedStorage/Shared/Core/LessonCue")
local LessonPlan = require("@game/ReplicatedStorage/Shared/Core/LessonPlan")
local MoveClass = require("@game/ReplicatedStorage/Shared/Core/MoveClass")
local MoveReach = require("@game/ReplicatedStorage/Shared/Core/MoveReach")
local Route = require("@game/ReplicatedStorage/Shared/Core/Route")

type Fighter = FightTypes.Fighter

export type Try = {
	Step: LessonPlan.Step,
	Easy: boolean, -- it has been shown once: now the move alone will do, without the second press at the right moment
	Who: Fighter,
	Foe: Fighter, -- the king
	Cue: LessonCue.Cue,
	Route: Route.Route?, -- of the combo
	Done: number, -- up to Step.Goal
	Hit: boolean, -- the move that is being tried has got through
	Cast: FightTypes.Cast?, -- the last one seen, and which move it was then
	MoveId: string,
	EndedAt: number?, -- when the move of this step was over, also if another one cut into it
	Missed: number, -- tries that have come to nothing
	Why: string?, -- the last one, or nil once something has worked: "Far", "Aside", "Again", "Early", "Back", "Late", "Order",
	-- "LetGo", "Missed"
	Told: number, -- how often Why has been said
	Sight: { Studs: number, Degrees: number }, -- how the king stood when the last move began
}

local RULES = Config.Game.Tutorial
local BLOCKED = { Blocked = true, Parried = true }
local PUNCH_REACH = 8 -- studs between two bodies: from further away no punch gets there
local HELD_SHARE = 0.6 -- of the time a button should be held: nobody counts seconds

local LessonTry = {}

function LessonTry.new(step: LessonPlan.Step, who: Fighter, foe: Fighter, easy: boolean?): Try
	return {
		Step = step,
		Easy = easy == true,
		Who = who,
		Foe = foe,
		Cue = LessonCue.new(step),
		Route = if step.Id == "Combo" then Route.new(who.Character, FirstCombo.of(who.Character)) else nil,
		Done = 0,
		Hit = false,
		Cast = who.Cast, -- what still runs from the step before isn't a try
		MoveId = if who.Cast then who.Cast.MoveId else "",
		EndedAt = nil,
		Missed = 0,
		Why = nil,
		Told = 0,
		Sight = { Studs = 0, Degrees = 0 },
	}
end

function LessonTry.isDone(try: Try): boolean
	return try.Done >= try.Step.Goal
end

local function again(try: Try)
	try.Cue = LessonCue.new(try.Step)
	try.Hit, try.EndedAt = false, nil
end

local function away(try: Try): Vector3
	local way = try.Foe.Root.Position - try.Who.Root.Position
	return Vector3.new(way.X, 0, way.Z)
end

local function sight(try: Try): { Studs: number, Degrees: number }
	local way, look = away(try), try.Who.Aim.Look
	local flat = Vector3.new(look.X, 0, look.Z)
	local degrees = if way.Magnitude > 0.5 and flat.Magnitude > 0.05 then math.deg(way:Angle(flat)) else 0
	return { Studs = way.Magnitude, Degrees = degrees }
end

local function say(try: Try, why: string?)
	try.Why = why
	try.Told += 1
end

-- From where the move began: too far away, not looking at him, or simply past him.
local function missedBy(try: Try, reach: number): string
	if reach > 0 and try.Sight.Studs > reach then
		return "Far"
	end
	return if try.Sight.Degrees > RULES.AsideDegrees then "Aside" else "Missed"
end

local function fail(try: Try, why: string)
	try.Missed += 1
	say(try, why)
end

local function whyNot(try: Try): string
	local step = try.Step
	local move = step.Move and try.Who.Character.Moves[step.Move]
	if step.Counts == "Counter" then
		return "Early"
	elseif step.Again and not try.Cue.Twice then
		return "Again"
	elseif step.Needs and try.Cue.Twice and try.Sight.Studs <= MoveReach.of(move :: any) then
		return "Again" -- it was pressed twice, but not in time
	end
	return missedBy(try, if move then MoveReach.of(move) else 0)
end

local function success(try: Try)
	try.Done += 1
	try.Why = nil
	again(try)
end

local function combo(try: Try, route: Route.Route, blow: FightTypes.Blow, now: number)
	local before = route.Done
	Route.wait(route, now)
	local isLate = route.Done < before
	Route.blow(route, blow.MoveId, Route.through(blow.Outcome), now)
	try.Done = math.max(try.Done, route.Done)
	if route.Done < before then
		fail(try, if isLate then "Late" else "Order")
	elseif route.Done > before then
		try.Why = nil
	end
end

-- A blow between the one who tries and the king, either way.
function LessonTry.blow(try: Try, blow: FightTypes.Blow, now: number)
	local step = try.Step
	if blow.Victim == try.Who then
		if step.Counts == "Guard" then
			if BLOCKED[blow.Outcome] then
				success(try)
			elseif try.Who.Guard.blocking then
				fail(try, "Back")
			end -- who is still reading or gets out of the way hasn't tried yet: the king simply strikes again
		end
		return
	end
	local isPunch, through = MoveClass.of(blow.MoveId) == "M1", Route.through(blow.Outcome)
	if try.Route then
		combo(try, try.Route, blow, now)
	elseif step.Id == "Punch" then
		if isPunch and through then
			success(try)
			try.Hit = true -- this punch; the next one begins anew
		end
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
	local wasPunch = MoveClass.of(try.MoveId) == "M1"
	try.Cast, try.MoveId = cast, if cast then cast.MoveId else ""
	if try.Step.Id == "Punch" then
		if isOther and wasPunch and not try.Hit then
			say(try, missedBy(try, PUNCH_REACH)) -- nobody is shown how to punch because of a few in the air
		end
		try.Hit = if isOther then false else try.Hit
	end
	if isOther and try.Cue.At then
		try.EndedAt = try.EndedAt or now
	end
	if cast then
		if isOther then
			try.Sight = sight(try)
		end
		local before = try.Cue.At
		LessonCue.began(try.Cue, MoveClass.cooldownKey(try.Who.Character, cast.MoveId), now)
		if before and try.Cue.At == now and not try.Hit then
			fail(try, whyNot(try)) -- once more from the start: the one before has come to nothing
			try.EndedAt = nil
		end
	end
end

-- About 60 times a second. True when something has changed that the screen shows.
function LessonTry.step(try: Try, now: number): boolean
	watch(try, now)
	local step, cue = try.Step, try.Cue
	if step.Counts == "Near" and away(try).Magnitude <= RULES.WalkToStuds then
		success(try)
		return true
	end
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
			fail(try, "LetGo")
			again(try)
		end
		return true
	elseif
		isOver
		and since > RULES.TrySeconds + (step.Hold or step.Wait or 0) + (if step.Again then step.Again.To else 0)
	then
		fail(try, whyNot(try))
		again(try)
		return true
	end
	return false
end

return LessonTry

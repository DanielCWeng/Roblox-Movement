--!strict
--[[
	LessonDouble: whoever has tried a step twice sees it done once. A body like the learner's own comes up beside them, does it
	to the king, and is gone. It presses the same buttons by the same cue (Core/LessonCue) as the learner's screen shows.
]]

local Awakenings = require("../Fight/Awakenings")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Driver = require("../Sparring/Driver")
local FightTypes = require("../Fight/FightTypes")
local Fighters = require("../Fight/Fighters")
local ComboWalk = require("@game/ReplicatedStorage/Shared/Core/ComboWalk")
local LessonCue = require("@game/ReplicatedStorage/Shared/Core/LessonCue")
local LessonKing = require("./LessonKing")
local LessonPlan = require("@game/ReplicatedStorage/Shared/Core/LessonPlan")
local LessonTry = require("./LessonTry")

type Fighter = FightTypes.Fighter

export type Double = {
	Fighter: Fighter,
	Try: LessonTry.Try,
	Until: number,
	NextPress: number,
	LeavesAt: number?, -- done; one more look at it
}

local RULES = Config.Game.Tutorial
local AGAIN_SECONDS = 0.25 -- a press that came to nothing is made again
local LEAVE_SECONDS = 0.7
local GUARD = "Block"

local LessonDouble = {}

function LessonDouble.new(learner: Fighter, king: Fighter, step: LessonPlan.Step): Double
	local fighter = Fighters.spawn({
		Character = learner.Character.Id,
		At = Fighters.feet(learner) * CFrame.new(RULES.DoubleStuds, 0, 0),
		Arena = learner.Arena,
		Team = learner.Team,
	})
	Driver.lead(fighter)
	fighter.Training.NoCooldowns = true
	if step.Id == "Awakened" then
		Awakenings.give(fighter)
	end
	Awakenings.setMeter(fighter, RULES.LeastEval)
	local now = os.clock()
	return {
		Fighter = fighter,
		Try = LessonTry.new(step, fighter, king),
		Until = now + (if step.Id == "Combo" then RULES.ShowComboSeconds else RULES.ShowSeconds + (step.Hold or 0)),
		NextPress = now,
		LeavesAt = nil,
	}
end

local function press(double: Double, button: string, now: number)
	if now >= double.NextPress then
		double.NextPress = now + AGAIN_SECONDS
		Driver.press(double.Fighter, button)
	end
end

local function act(double: Double, now: number)
	local try, fighter = double.Try, double.Fighter
	local step, route = try.Step, try.Route
	if route then
		local wanted = route.Steps[route.Done + 1]
		if wanted and (not fighter.Cast or ComboWalk.isPunch(wanted) or next(fighter.Cast.Landed) ~= nil) then
			press(double, ComboWalk.button(fighter.Character, wanted) or "M1", now)
		end
	elseif step.Id == "Guard" then
		Driver.hold(fighter, GUARD, true)
	elseif step.Id == "Punch" then
		press(double, step.Button, now)
	else
		local button, how = LessonCue.now(try.Cue, now)
		if how == "Release" then
			Driver.hold(fighter, step.Button, false)
		elseif how == "Hold" and button then
			if not try.Cue.At and now >= double.NextPress then
				double.NextPress = now + AGAIN_SECONDS * 2
				Driver.hold(fighter, button, false)
				Driver.hold(fighter, button, true)
			end
		elseif button then
			press(double, button, now)
		end
	end
end

-- About 60 times a second. False: it is over.
function LessonDouble.step(double: Double, king: LessonKing.King, dt: number): boolean
	local now, fighter = os.clock(), double.Fighter
	if double.LeavesAt then
		return now < double.LeavesAt
	elseif now >= double.Until or fighter.State.dead then
		return false
	end
	local target = king.Fighter
	Driver.aim(fighter, target.Root.Position, target)
	Driver.watch(fighter, target.Root.Position, dt)
	if LessonKing.isThere(king) or double.Try.Cue.At or double.Try.Cue.FirstAt or fighter.Cast then
		act(double, now)
	end
	LessonTry.step(double.Try, now)
	if LessonTry.isDone(double.Try) then
		Driver.hold(fighter, GUARD, false)
		double.LeavesAt = now + LEAVE_SECONDS
	end
	return true
end

return LessonDouble

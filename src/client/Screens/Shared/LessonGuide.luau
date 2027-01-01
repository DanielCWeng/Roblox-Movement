--!strict
--[[
	LessonGuide: which step of the lesson one is at, and which button it wants now. The server only says the number of the step;
	what is in it both sides read from the same plan (Core/LessonPlan), and the button comes from the own fight (Core/LessonCue).
	Screens/Lesson writes it down; the skill bar and the touch buttons turn red by it through ComboCoach.Lit.
]]

local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local ClientState = require("../../Modes/ClientState")
local ComboCoach = require("./ComboCoach")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local LessonCue = require("@game/ReplicatedStorage/Shared/Core/LessonCue")
local LessonPlan = require("@game/ReplicatedStorage/Shared/Core/LessonPlan")
local MoveClass = require("@game/ReplicatedStorage/Shared/Core/MoveClass")
local Own = require("../../Control/Own")

local LessonGuide = {
	Button = nil :: string?, -- to press now; nil: wait, watch, or do what the combo says
	How = nil :: string?, -- "Press", "Again", "Hold", "Release"
	Held = nil :: number?, -- how far a button that has to be held has come, from 0 to 1
	IsSecond = false, -- of a step with another button before it: that one has been pressed
}

-- Steps without a move behind them always want the same.
local ALWAYS: { [string]: string } = { Walk = "Press", Punch = "Press", Guard = "Hold", Awaken = "Press" }

local EARLY = Config.Game.Tutorial.EarlySeconds

local cue: LessonCue.Cue? = nil
local known = ""
local cast: any, moveId = nil, ""

-- The step that is on now; nil when there is none, or when the last line stands there.
function LessonGuide.step(): LessonPlan.Step?
	local told = ClientState.State.Tutorial
	return if told then LessonPlan.of(Characters.get(told.Character))[told.Index] else nil
end

-- Which move has begun since the last frame.
local function watch(own: LessonCue.Cue, now: number)
	local running = Own.Cast
	local id = if running then running.MoveId else ""
	if running == cast and id == moveId then
		return
	end
	cast, moveId = running, id
	if running and Own.Body then
		LessonCue.began(own, MoveClass.cooldownKey(Own.Body.Character, id), now)
	end
end

-- Every frame, by Screens/Lesson.
function LessonGuide.look()
	local told, step = ClientState.State.Tutorial, LessonGuide.step()
	LessonGuide.Button, LessonGuide.How, LessonGuide.Held, LessonGuide.IsSecond = nil, nil, nil, false
	if not told or not step or told.Done or told.Watch then
		known = ""
		return
	elseif step.Id == "Combo" then
		LessonGuide.Button, LessonGuide.How = ComboCoach.next(), "Press"
		return
	elseif not step.Move then
		if ALWAYS[step.Id] then
			LessonGuide.Button, LessonGuide.How = step.Button, ALWAYS[step.Id]
		end
		return
	end
	local id = `{told.Character}/{told.Index}/{told.Progress}`
	if id ~= known or not cue then
		known, cue = id, LessonCue.new(step)
		cast, moveId = Own.Cast, if Own.Cast then Own.Cast.MoveId else ""
	end
	local own, now = cue :: LessonCue.Cue, os.clock()
	watch(own, now)
	LessonGuide.Button, LessonGuide.How = LessonCue.now(own, now, EARLY)
	LessonGuide.Held = LessonCue.held(own, now)
	-- Until the first one is asked for again.
	LessonGuide.IsSecond = own.FirstAt ~= nil and step.First ~= nil and LessonGuide.Button ~= step.First.Button
end

return LessonGuide

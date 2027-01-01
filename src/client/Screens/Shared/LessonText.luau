--!strict
--[[
	LessonText: what the prompt of the lesson says: one line with what to press, and at most one under it with what that
	does, or why the last try came to nothing. In the texts {key} is the button, {first} the one before it, {move} the name
	of the move and {press} "press" or "tap"; buttons and names come from the bindings and the kit. Pure module.
]]

local Words = require("../Words")

export type Said = {
	Say: string,
	Note: string,
	Look: string, -- "Ask": do it. "Now": this very moment. "Done": it worked. "Watch": nothing to press
}

export type Lines = {
	Device: string, -- "Mouse", "Gamepad", "Touch"
	Key: string, -- what is printed on the button; "" on touch
	First: string, -- and on the one before it
	Move: string, -- its name
}

-- What the server tells of the lesson, as far as it is about words (server/Modes/Lesson).
export type Told = {
	Step: string,
	Index: number,
	Progress: number,
	Watch: boolean,
	Done: boolean,
	GaveUp: boolean,
	Why: string?,
}

-- Of a step (Core/LessonPlan) only this counts here.
export type Step = {
	Back: string?,
	Say: string?,
	Hold: number?,
	First: { Button: string, Move: string, Seconds: number }?,
}

local TEXT = Words.Lesson
local THE_BUTTON = "the red button" -- those of a phone have no names
local CLICK = "Click" -- Control/Input prints it on the punch of a mouse
local QUICKLY = 0.5 -- seconds: less between two buttons has to be said

local LessonText = {}

function LessonText.spell(text: string, lines: Lines): string
	local isTouch, isClick = lines.Device == "Touch", lines.Key == CLICK
	if isClick then
		text = string.gsub(text, "({%a+}) {key}", "%1") -- one doesn't "press Click"
	end
	local words: { [string]: string } = {
		press = if isTouch then "tap" elseif isClick then "left click" else "press",
		Press = if isTouch then "Tap" elseif isClick then "Left click" else "Press",
		key = if isTouch then THE_BUTTON else lines.Key,
		first = lines.First,
		move = lines.Move,
	}
	return (string.gsub(text, "{(%a+)}", words))
end

local function command(told: Told, step: Step, lines: Lines): string
	local device = lines.Device
	if told.Step == "Walk" then
		return (TEXT.Walk :: any)[device].Say
	elseif told.Step == "Punch" then
		return (TEXT.Punch :: any)[device]
	elseif told.Step == "Combo" and device == "Touch" then
		return TEXT.ComboTouch
	elseif (TEXT.Steps :: any)[told.Step] then
		return (TEXT.Steps :: any)[told.Step]
	elseif step.First then
		return if device == "Touch"
			then TEXT.AfterTouch
			elseif step.First.Seconds < QUICKLY then TEXT.AfterQuickly
			else TEXT.After
	elseif step.Hold then
		return TEXT.Hold
	end
	return if told.Progress > 0 and not step.Back then TEXT.UseAgain else TEXT.Use
end

local function note(told: Told, step: Step, lines: Lines): string
	if told.Why then
		return (TEXT.Why :: any)[told.Why]
	elseif told.Step == "Walk" then
		return (TEXT.Walk :: any)[lines.Device].Note
	end
	return step.Say or (TEXT.Notes :: any)[told.Step]
end

-- how: what is to be done with the button at this moment (Core/LessonCue).
function LessonText.of(told: Told, step: Step, how: string?, lines: Lines): Said
	if told.Watch then
		return { Say = TEXT.Watch, Note = "", Look = "Watch" }
	elseif told.Done then
		local praise = TEXT.Praise[(told.Index - 1) % #TEXT.Praise + 1]
		return {
			Say = if told.GaveUp then TEXT.GaveUp else praise,
			Note = "",
			Look = if told.GaveUp then "Watch" else "Done",
		}
	elseif how == "Again" or how == "Release" then
		local text = if how == "Again" then TEXT.Again else TEXT.Release
		return { Say = LessonText.spell(text, lines), Note = "", Look = "Now" }
	end
	return {
		Say = LessonText.spell(command(told, step, lines), lines),
		Note = LessonText.spell(note(told, step, lines), lines),
		Look = "Ask",
	}
end

return LessonText

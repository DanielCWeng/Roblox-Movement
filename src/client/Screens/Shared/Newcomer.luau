--!strict
--[[
	Newcomer: what is on the screen of somebody new on the screen before their first K.O.: health, skills, the combo they learn. Everything
	else comes when it first matters, in the lesson or in a fight: the clock with the first fall, the dash with the first dash,
	the bar when it is worth a look. After the first K.O. all of it is there for good. In a lesson everybody only has what
	the step is about: everything else would be one more thing to look at.
]]

local LessonGuide = require("./LessonGuide")
local Mine = require("./Mine")
local Own = require("../../Control/Own")
local Vitals = require("../../Vitals")

export type Part = "Health" | "Clock" | "Dash" | "Eval" | "Special" | "Passive" | "Lock"

local EVAL_FROM = 35 -- of 100

local Newcomer = {}

-- Of these steps (Core/LessonPlan) one sees more than the skills.
local STEP_SHOWS: { [string]: { string } } = {
	Guard = { "Health" },
	Awaken = { "Eval" },
}

local met: { [string]: boolean } = {}

function Newcomer.isNew(): boolean
	return Mine.get("Knockouts") == 0 and table.find(Mine.get("FirstSteps"), "Knockout") == nil
end

function Newcomer.shows(part: Part): boolean
	local step = LessonGuide.step()
	if step then
		if part == "Special" then
			return met.Special == true
		elseif part == "Health" and step.Hurt then
			return true
		end
		return table.find(STEP_SHOWS[step.Id] or {}, part) ~= nil
	end
	return part == "Health" or met[part] == true or not Newcomer.isNew()
end

-- Every frame, by the Hud.
function Newcomer.step()
	local vitals, cast, body = Vitals.read(), Own.Cast, Own.Body
	if not body then
		return
	end
	local lesson = LessonGuide.step()
	met.Clock = met.Clock or Own.isDown()
	met.Dash = met.Dash or Own.Dash ~= nil or (lesson ~= nil and lesson.Id == "Guard")
	met.Eval = met.Eval or vitals.Eval >= EVAL_FROM or vitals.Score > 0 or vitals.Awaken.Ready
	met.Special = met.Special
		or (lesson ~= nil and lesson.Button == "Special")
		or (cast ~= nil and cast.MoveId == body.Character.Special)
		or table.find(Mine.get("FirstSteps"), "Combo") ~= nil
end

return Newcomer

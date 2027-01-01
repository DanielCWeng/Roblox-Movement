--!strict
--[[
	Newcomer: what somebody new sees on the screen before their first K.O.: health, skills, the combo they learn. Everything
	else comes when it first matters, in the lesson or in a fight: the clock with the first fall, the dash with the first dash,
	the bar when it is worth a look. After the first K.O. all of it is there for good.
]]

local LessonGuide = require("./LessonGuide")
local Mine = require("./Mine")
local Own = require("../../Control/Own")
local Vitals = require("../../Vitals")

export type Part = "Clock" | "Dash" | "Eval" | "Special"

local EVAL_FROM = 35 -- of 100

local Newcomer = {}

local met: { [string]: boolean } = {}

function Newcomer.isNew(): boolean
	return Mine.get("Knockouts") == 0 and table.find(Mine.get("FirstSteps"), "Knockout") == nil
end

function Newcomer.shows(part: Part): boolean
	return met[part] == true or not Newcomer.isNew()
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

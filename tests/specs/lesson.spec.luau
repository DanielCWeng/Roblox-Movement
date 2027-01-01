--[[
	The lesson where it is only data and arithmetic: every character has a sentence a child understands for every button, the
	plan follows from the kit, and the light asks for the right button at the right time. What really happens on the board:
	tests/live/lesson_double.live.luau and lesson.live.luau.
]]

local Config = require("../../src/shared/Config")
local FirstChoice = require("../../src/shared/Core/FirstChoice")
local FirstCombo = require("../../src/shared/Core/FirstCombo")
local LessonCue = require("../../src/shared/Core/LessonCue")
local LessonPlan = require("../../src/shared/Core/LessonPlan")
local Roster = require("../Roster")
local Signs = require("../../src/client/Screens/Signs")
local Words = require("../../src/client/Screens/Words")

local FIELDS = { Say = true, King = true, Studs = true, Counts = true, Times = true, Again = true, Needs = true }
for _, name in { "First", "Hold", "Wait", "Hurt" } do
	FIELDS[name] = true
end
local KINGS = { Stand = true, Block = true, Strike = true, Away = true, Run = true, Busy = true }
local STEPS = { "Punch", "Skill", "Skill", "Skill", "Skill", "Skill", "Combo", "Guard", "Awaken", "Awakened" }
local LETTERS, WORDS = 62, 12 -- a sentence of the strip at most: two lines on a phone
local LONGEST_WORD = 10

return function(T)
	local function sentence(text: string?, where: string)
		T.truthy(text and #text >= 10 and #text <= LETTERS, `{where}: "{text}" is {text and #text} letters`)
		local count = 0
		for word in string.gmatch(text or "", "[%a']+") do
			count += 1
			T.truthy(#word <= LONGEST_WORD, `{where}: "{word}" is a long word`)
		end
		T.truthy(count <= WORDS, `{where}: {count} words`)
		T.falsy(string.find(text or "", "!", 1, true), `{where} shouts`)
	end

	T.describe("The lesson of every character", function()
		for _, id in Roster.Ids do
			T.it(id, function()
				local character = Roster.All[id]
				local own, moves = character.Lesson, character.Moves
				T.truthy(own, "no Lesson")
				local buttons = table.clone(character.Slots)
				table.insert(buttons, character.Special)
				table.insert(buttons, own.Awakened)
				for _, moveId in buttons do
					T.truthy(own.Moves[moveId], `no sentence for {moveId}`)
				end
				T.truthy(
					table.find(character.Awakening.Slots, own.Awakened) or character.Awakening.Special == own.Awakened,
					`{own.Awakened} has no button in the second kit`
				)
				for moveId, lesson in own.Moves do
					T.truthy(table.find(buttons, moveId), `{moveId} isn't part of the lesson`)
					sentence(lesson.Say, moveId)
					for field in lesson do
						T.truthy(FIELDS[field], `{moveId} has an unknown field {field}`)
					end
					T.truthy(lesson.King == nil or KINGS[lesson.King], `{moveId}: king`)
					T.truthy(lesson.Needs == nil or moves[lesson.Needs], `{moveId} needs {lesson.Needs}`)
					local first = lesson.First and lesson.First.Move
					T.truthy(not first or table.find(character.Slots, first), `{moveId}: {first} first`)
				end

				local plan = LessonPlan.of(character)
				T.eq(#plan, #STEPS)
				for i, step in plan do
					T.eq(step.Id, STEPS[i])
					T.truthy(KINGS[step.King], step.King)
					T.truthy(
						step.Studs > 0 and step.Studs <= Config.Game.Tutorial.FarStuds,
						`{step.Move}: {step.Studs}`
					)
					T.truthy(step.Goal >= 1, step.Id)
				end
				T.eq(plan[7].Goal, #FirstCombo.of(character))
				if moves[plan[6].Move].Counter then
					T.eq(plan[6].King, "Strike")
				end
			end)
		end

		T.it("a changed kit changes it", function()
			local character = table.clone(Roster.All.Gotham)
			character.Slots = { "TheRook", "KnightFork", "EnPassant", "CounterGambit" }
			T.eq(LessonPlan.of(character)[2].Move, "TheRook")
			T.eq(LessonPlan.of(character)[2].Button, "Skill1")
			T.eq(LessonPlan.of(Roster.All.Gotham)[2].Move, "KnightFork")
		end)

		T.it("the strip has its words and its pictures", function()
			for _, id in { "Punch", "Combo", "Guard", "Awaken" } do
				sentence(Words.LessonSteps[id], id)
			end
			for _, id in STEPS do
				T.truthy(Words.LessonHelp[id], id)
			end
			for _, sign in { "Punch", "Block", "Awaken", "Tick", "Lesson" } do
				T.truthy(Signs.button(sign), sign)
			end
		end)
	end)

	T.describe("The light of a lesson", function()
		local function step(more: { [string]: any }): any
			local all = { Button = "Skill2", Move = "Here" }
			for name, value in more do
				all[name] = value
			end
			return all
		end
		local function at(cue: any, now: number, early: number?): string
			local button, how = LessonCue.now(cue, now, early)
			return `{button or "-"} {how or "-"}`
		end

		T.it("a plain move: until it begins, and again if nothing came of it", function()
			local cue = LessonCue.new(step({}))
			T.eq(at(cue, 0), "Skill2 Press")
			LessonCue.began(cue, "Other", 1)
			T.eq(at(cue, 1), "Skill2 Press")
			LessonCue.began(cue, "Here", 2)
			T.eq(at(cue, 2.1), "- -")
			T.eq(at(cue, 4), "Skill2 Press")
		end)

		T.it("what strikes later isn't asked for again before that", function()
			local cue = LessonCue.new(step({ Wait = 3 }))
			LessonCue.began(cue, "Here", 10)
			T.eq(at(cue, 12.8), "- -")
			T.eq(at(cue, 13.1), "Skill2 Press")
		end)

		T.it("twice: the second press in its time, a little earlier for somebody who has to see it", function()
			local cue = LessonCue.new(step({ Again = { From = 0.5, To = 1 } }))
			LessonCue.began(cue, "Here", 10)
			T.eq(at(cue, 10.4), "- -")
			T.eq(at(cue, 10.4, 0.2), "Skill2 Again")
			T.eq(at(cue, 10.6), "Skill2 Again")
			T.eq(cue.Twice, false)
			LessonCue.began(cue, "Here", 10.8)
			T.eq(cue.Twice, true)
			T.eq(at(cue, 10.9), "- -")
		end)

		T.it("much later the same move is a new try, not a second press", function()
			local cue = LessonCue.new(step({ Again = { From = 0.2, To = 0.35 } }))
			LessonCue.began(cue, "Here", 10)
			LessonCue.began(cue, "Here", 11.6)
			T.eq(cue.Twice, false)
			T.eq(cue.At, 11.6)
		end)

		T.it("held, then let go; and another button before it", function()
			local cue = LessonCue.new(step({ Hold = 1 }))
			T.eq(at(cue, 0), "Skill2 Hold")
			LessonCue.began(cue, "Here", 1)
			T.eq(at(cue, 1.5), "Skill2 Hold")
			T.eq(at(cue, 2.1), "- Release")
			cue = LessonCue.new(step({ First = { Button = "Skill1", Move = "Before", Seconds = 1 } }))
			T.eq(at(cue, 0), "Skill1 Press")
			LessonCue.began(cue, "Before", 1)
			T.eq(at(cue, 1.5), "- -")
			T.eq(at(cue, 2.1), "Skill2 Press")
			T.eq(at(cue, 9), "Skill1 Press")
		end)
	end)

	T.describe("The first choice", function()
		local all = {}
		for _, id in Roster.Ids do
			table.insert(all, Roster.All[id])
		end
		local good = Config.Game.Introduction.GoodToStart

		T.it("two or three are good to start with, and they are easy", function()
			T.truthy(#good >= 2 and #good <= 3, `{#good}`)
			for _, id in good do
				T.eq(FirstChoice.word(Roster.All[id].Difficulty), "Easy", id)
			end
		end)

		T.it("everybody stands there once, the good ones first, then from easy to hard", function()
			local order = FirstChoice.order(all, good)
			T.eq(#order, #Roster.Ids)
			local place = { Easy = 1, Medium = 2, Hard = 3 }
			local last = 0
			for i, id in order do
				T.eq(table.find(good, id) ~= nil, i <= #good, id)
				if i > #good then
					local now = place[FirstChoice.word(Roster.All[id].Difficulty)]
					T.truthy(now >= last, id)
					last = now
				end
			end
		end)

		T.it("has all its words", function()
			for _, name in { "Title", "Later", "Good", "Begin", "JustPlay", "Easy", "Medium", "Hard" } do
				T.truthy(Words.Introduction[name], name)
			end
		end)
	end)
end

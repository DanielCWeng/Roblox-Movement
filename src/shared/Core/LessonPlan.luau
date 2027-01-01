--!nonstrict
--[[
	LessonPlan: what somebody does in the lesson of a character, step by step: the way to the king, the punches, every skill once, R, the first
	combo (Core/FirstCombo), a block, the awakening and one skill of it. Worked out from the character's data, so a changed kit
	changes its lesson. What the numbers can't say stands under Lesson in the data file: the sentence, and where a move needs it,
	what the king does and how the button is used (Types.LessonMove). Rules: docs/v3/GAME.md, section 8. Pure module.
]]

local FirstCombo = require("./FirstCombo")
local Game = require("../Config/Game")
local MoveReach = require("./MoveReach")
local Types = require("../Types")

export type Step = {
	Id: string, -- "Walk", "Punch", "Skill", "Combo", "Guard", "Awaken", "Awakened"
	Button: string, -- the one it is about: "Move", "M1", "Skill1" to "Skill4", "Special", "Block", "Awaken"
	Move: string?, -- behind that button
	Back: string?, -- and the second time, if that is another move
	Say: string?, -- what the move does, or when to use it. The other steps have their sentences in Screens/Words
	Goal: number, -- how often it has to be done
	Counts: string, -- "Hit": it got through to the king. "Use": it was done. "Counter": it was hit, and answered.
	-- "Near": the learner has come close to the king
	Needs: string?, -- only a blow by this follow-up counts
	King: string, -- what he does: see server/Modes/LessonKing
	Studs: number, -- how far in front of the learner he stands
	First: { Button: string, Move: string, Seconds: number }?, -- another button before it, and how long before
	Again: { From: number, To: number }?, -- seconds after the press: the same button once more
	Hold: number?, -- seconds the button stays down
	Wait: number?, -- seconds until it strikes: so long nobody is asked for it again
	Hurt: boolean?, -- the learner begins it with less health: a move that heals
}

local RULES = Game.Tutorial
local FPS = 60
local SPECIAL = "Special"

local LessonPlan = {}

local known: { [Types.Character]: { Step } } = {}

local function hasLabel(move: any, label: string): boolean
	return move.Labels ~= nil and table.find(move.Labels, label) ~= nil
end

-- What kind of king shows what the move is for.
local function kingFor(move: any): string
	if move.Counter then
		return "Strike"
	elseif hasLabel(move, "CAN'T BLOCK") or hasLabel(move, "BREAKS BLOCK") then
		return "Block"
	end
	return "Stand"
end

local function studsFor(move: any): number
	local reach = MoveReach.of(move)
	return if reach <= RULES.CloseReach then RULES.CloseStuds else math.min(reach * RULES.ReachShare, RULES.FarStuds)
end

local function countsFor(move: any): string
	if move.Counter then
		return "Counter"
	end
	return if move.Hit or move.Hits then "Hit" else "Use"
end

local function buttonOf(character: any, moveId: string): string
	local at = table.find(character.Slots, moveId)
	return if at then `Skill{at}` else SPECIAL
end

local function moveStep(character: any, id: string, button: string, moveId: string): Step
	local move = character.Moves[moveId]
	local own = (character.Lesson and character.Lesson.Moves[moveId]) or {}
	local again = nil
	if own.Again and move.Again then
		again = { From = move.Again.From / FPS, To = move.Again.To / FPS }
	elseif own.Again then
		again = { From = own.Again, To = own.Again + RULES.AgainSeconds }
	end
	return {
		Id = id,
		Button = button,
		Move = moveId,
		Back = own.Back,
		Say = own.Say or move.Does,
		Goal = own.Times or 1,
		Counts = own.Counts or countsFor(move),
		Needs = own.Needs,
		King = own.King or kingFor(move),
		Studs = own.Studs or studsFor(move),
		First = own.First and {
			Button = buttonOf(character, own.First.Move),
			Move = own.First.Move,
			Seconds = own.First.Seconds,
		},
		Again = again,
		Hold = own.Hold,
		Wait = own.Wait,
		Hurt = own.Hurt,
	}
end

local function plain(id: string, button: string, goal: number, counts: string, king: string): Step
	return { Id = id, Button = button, Goal = goal, Counts = counts, King = king, Studs = RULES.CloseStuds }
end

local function build(character: any): { Step }
	local steps = {
		plain("Walk", "Move", 1, "Near", "Wait"),
		plain("Punch", "M1", RULES.Punches, "Hit", "Stand"),
	}
	for i, moveId in character.Slots do
		table.insert(steps, moveStep(character, "Skill", `Skill{i}`, moveId))
	end
	table.insert(steps, moveStep(character, "Skill", SPECIAL, character.Special))
	table.insert(steps, plain("Combo", "M1", #FirstCombo.of(character), "Hit", "Stand"))
	table.insert(steps, plain("Guard", "Block", 1, "Guard", "Strike"))
	table.insert(steps, plain("Awaken", "Awaken", 1, "Awaken", "Stand"))
	local second = character.Awakening
	local moveId = (character.Lesson and character.Lesson.Awakened) or second.Slots[1]
	local at = table.find(second.Slots, moveId)
	table.insert(steps, moveStep(character, "Awakened", if at then `Skill{at}` else SPECIAL, moveId))
	return steps
end

function LessonPlan.of(character: Types.Character): { Step }
	local steps = known[character]
	if not steps then
		steps = build(character)
		known[character] = steps
	end
	return steps
end

return LessonPlan

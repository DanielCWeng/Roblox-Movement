--!strict
--[[
	SeenItBefore: Gotham's passive. Whoever uses the same skill on him three times in a row has taught it to him: from then
	on it does less and he can parry it for longer, until twelve seconds pass without it.
]]

local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local MoveClass = require("@game/ReplicatedStorage/Shared/Core/MoveClass")
local Tell = require("../../Fight/Tell")

type Fighter = FightTypes.Fighter
type Lesson = { Uses: number, At: number, Cast: FightTypes.Cast? }

local RULE: any = Characters.get("Gotham").Passive.Params

local SeenItBefore = {}

local function lessons(fighter: Fighter): { [Fighter]: { [string]: Lesson } }
	fighter.Memory.Lessons = fighter.Memory.Lessons or setmetatable({}, { __mode = "k" })
	return fighter.Memory.Lessons
end

local function find(fighter: Fighter, attacker: Fighter, moveId: string): Lesson?
	local known = lessons(fighter)[attacker]
	local lesson = known and known[MoveClass.cooldownKey(attacker.Character, moveId)]
	if lesson and Fighters.time(fighter) - lesson.At < RULE.ForgetSeconds then
		return lesson
	end
	return nil
end

local function knows(fighter: Fighter, attacker: Fighter, moveId: string): boolean
	local lesson = find(fighter, attacker, moveId)
	return lesson ~= nil and lesson.Uses >= RULE.Uses
end

function SeenItBefore.parryFrames(fighter: Fighter, attacker: Fighter, moveId: string): number?
	return if knows(fighter, attacker, moveId) then RULE.ParryFrames else nil
end

function SeenItBefore.weaken(fighter: Fighter, blow: FightTypes.Blow)
	if knows(fighter, blow.Attacker, blow.MoveId) and blow.Outcome == "Hit" then
		blow.Damage *= RULE.DamageTaken
		blow.Hit.Badge = "Inaccuracy" -- over the attacker: that is why it hurt less
	end
end

function SeenItBefore.remember(fighter: Fighter, blow: FightTypes.Blow)
	local attacker = blow.Attacker
	if MoveClass.of(blow.MoveId) ~= "Skill" or blow.Outcome == "Dodged" or attacker == fighter then
		return
	end
	local known: { [string]: Lesson } = lessons(fighter)[attacker] or {} :: any
	lessons(fighter)[attacker] = known
	local key = MoveClass.cooldownKey(attacker.Character, blow.MoveId)
	local lesson = find(fighter, attacker, blow.MoveId)
	-- Three in a row: another skill in between, and what he hadn't quite understood is gone.
	for other, half in table.clone(known) do
		if other ~= key and half.Uses < RULE.Uses then
			known[other] = nil
		end
	end
	if lesson and lesson.Cast and lesson.Cast == blow.Cast then
		lesson.At = Fighters.time(fighter) -- a later hit of the same use
		return
	end
	local uses = if lesson then lesson.Uses + 1 else 1
	known[key] = { Uses = uses, At = Fighters.time(fighter), Cast = blow.Cast }
	if uses == RULE.Uses then
		Tell.near(fighter, {
			Kind = "Show",
			Fighter = fighter.Id,
			Cast = 0,
			Cue = "SeenItBefore",
			Data = { Move = key, By = attacker.Character.Id },
		})
	end
end

return SeenItBefore

--!strict
--[[
	SeenItBefore: Gotham's passive. A skill does less to him if it is the one that the same person hit him with last. Another
	skill in between, and it is new again.
]]

local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local FightTypes = require("../../Fight/FightTypes")
local MoveClass = require("@game/ReplicatedStorage/Shared/Core/MoveClass")
local Tell = require("../../Fight/Tell")

type Fighter = FightTypes.Fighter
type Lesson = { Skill: string, Cast: FightTypes.Cast?, Knew: boolean }

local RULE: any = Characters.get("Gotham").Passive.Params

local SeenItBefore = {}

local function lessons(fighter: Fighter): { [Fighter]: Lesson }
	fighter.Memory.Lessons = fighter.Memory.Lessons or setmetatable({}, { __mode = "k" })
	return fighter.Memory.Lessons
end

local function skillOf(blow: FightTypes.Blow): string
	return MoveClass.cooldownKey(blow.Attacker.Character, blow.MoveId)
end

-- All hits of one use count as one: either he knew it when it began, or he didn't.
local function knows(fighter: Fighter, blow: FightTypes.Blow): boolean
	local last = lessons(fighter)[blow.Attacker]
	if not last or last.Skill ~= skillOf(blow) then
		return false
	end
	return last.Knew or last.Cast ~= blow.Cast or blow.Cast == nil
end

function SeenItBefore.weaken(fighter: Fighter, blow: FightTypes.Blow)
	if MoveClass.of(blow.MoveId) == "Skill" and blow.Outcome == "Hit" and knows(fighter, blow) then
		blow.Damage *= RULE.DamageTaken
		blow.Hit.Badge = "Inaccuracy" -- over the attacker: that is why it hurt less
	end
end

function SeenItBefore.remember(fighter: Fighter, blow: FightTypes.Blow)
	local attacker = blow.Attacker
	if MoveClass.of(blow.MoveId) ~= "Skill" or blow.Outcome == "Dodged" or attacker == fighter then
		return
	end
	local last, knew = lessons(fighter)[attacker], knows(fighter, blow)
	local isNewUse = not last or last.Cast ~= blow.Cast or blow.Cast == nil
	lessons(fighter)[attacker] = { Skill = skillOf(blow), Cast = blow.Cast, Knew = knew }
	if knew and isNewUse and blow.Outcome == "Hit" then
		Tell.near(fighter, {
			Kind = "Show",
			Fighter = fighter.Id,
			Cast = 0,
			Cue = "SeenItBefore",
			Data = { Move = skillOf(blow), By = attacker.Character.Id },
		})
	end
end

return SeenItBefore

--!strict
--[[
	Lives: while both are out each has a small bar of her own (Core/TwoLives). A blow takes all of it from hers and a part
	from the health they share. One of them down: the other is steered now, and gets her up after six seconds; both down, and
	it is over. The bars and the countdown are attributes of the model: LifeYounger, UpYounger (server time), and so on.
]]

local Awakenings = require("../../Fight/Awakenings")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local FightTypes = require("../../Fight/FightTypes")
local FighterState = require("@game/ReplicatedStorage/Shared/Core/FighterState")
local Fighters = require("../../Fight/Fighters")
local Hits = require("../../Fight/Hits")
local Minions = require("../../Fight/Minions")
local Out = require("./Out")
local Sister = require("./Sister")
local Tell = require("../../Fight/Tell")
local TwoLives = require("@game/ReplicatedStorage/Shared/Core/TwoLives")

type Fighter = FightTypes.Fighter
type Blow = FightTypes.Blow

local RULES: any = Characters.get("Botez").Awakening.Params
local BREATH = 0.6 -- seconds nobody can touch whoever has just taken over

local Lives = {}

local function say(fighter: Fighter, line: string)
	Tell.near(fighter, { Kind = "Say", Fighter = fighter.Id, Line = line })
end

function Lives.show(fighter: Fighter)
	local pair: TwoLives.Pair? = fighter.Memory.Lives
	for _, name in Out.Both do
		local life = pair and pair[name]
		fighter.Model:SetAttribute(`Life{name}`, life and life.Health / RULES.SisterHealth)
		fighter.Model:SetAttribute(
			`Up{name}`,
			life and life.UpAt and Tell.now() + life.UpAt - Fighters.time(fighter) or nil
		)
	end
end

function Lives.open(fighter: Fighter)
	fighter.Memory.Lives = TwoLives.new(Out.Both, RULES.SisterHealth)
	Lives.show(fighter)
end

function Lives.close(fighter: Fighter)
	fighter.Memory.Lives, fighter.Memory.Falls = nil, nil
	Lives.show(fighter)
end

function Lives.isSisterDown(fighter: Fighter): boolean
	local pair = fighter.Memory.Lives
	return pair ~= nil and TwoLives.isDown(pair, Out.resting(fighter))
end

local function lose(fighter: Fighter, who: string, amount: number): string
	local result = TwoLives.hurt(fighter.Memory.Lives, who, amount, Fighters.time(fighter), RULES.UpAgainSeconds)
	Lives.show(fighter)
	return result
end

------------------------------------------------------------------------------------------------
-- The one who is steered
------------------------------------------------------------------------------------------------

function Lives.beforeHit(fighter: Fighter, blow: Blow)
	local hurts = blow.Outcome == "Hit" or blow.Outcome == "GuardBreak"
	if not fighter.Memory.Lives or not hurts or blow.Damage <= 0 or blow.Scene then
		return
	end
	local result = lose(fighter, fighter.Style :: string, blow.Damage)
	blow.Damage *= RULES.SteeredPart
	if result ~= "Hurt" then
		fighter.Memory.Falls = result
	end
	if result == "Down" then
		-- She is the one who falls; whoever takes over stands somewhere else.
		blow.Hit.Down, blow.Hit.Launch, blow.Hit.Push, blow.Hit.Stun = nil, nil, nil, nil
	end
end

local function handOver(fighter: Fighter)
	local now, sister = Fighters.time(fighter), Sister.of(fighter)
	Out.hold(fighter, Out.resting(fighter))
	FighterState.clearStun(fighter.State)
	FighterState.addIFrames(fighter.State, now, now + BREATH, "WakeUp", false)
	if sister then
		Sister.trade(fighter, sister)
		sister:Say("SisterDown", { Seconds = RULES.UpAgainSeconds })
	end
	say(fighter, "SisterDown")
end

function Lives.afterHit(fighter: Fighter)
	local falls = fighter.Memory.Falls
	fighter.Memory.Falls = nil
	if not falls or fighter.State.dead then
		return
	elseif falls == "Both" then
		Awakenings.stop(fighter)
	else
		handOver(fighter)
	end
end

------------------------------------------------------------------------------------------------
-- The other one
------------------------------------------------------------------------------------------------

function Lives.sisterHurt(sister: Minions.Minion, by: Fighter, amount: number)
	local fighter = sister.Owner
	if not fighter.Memory.Lives or amount <= 0 or fighter.Safe or Lives.isSisterDown(fighter) then
		return
	end
	local result = lose(fighter, Out.resting(fighter), amount)
	sister.Memory.Act = nil
	sister.Memory.StaggerUntil = Fighters.time(fighter) + RULES.StaggerFrames / 60
	sister:Say("SisterHurt", { Damage = amount })
	Hits.hurt(fighter, amount * RULES.SharedPart, "Sister", true, by)
	if fighter.State.dead then
		return
	elseif result == "Down" then
		sister:Say("SisterDown", { Seconds = RULES.UpAgainSeconds })
		say(fighter, "SisterDown")
	elseif result == "Both" then
		Awakenings.stop(fighter)
	end
end

function Lives.step(fighter: Fighter)
	local pair = fighter.Memory.Lives
	if not pair then
		return
	end
	local up = TwoLives.step(pair, Fighters.time(fighter), RULES.SisterHealth * RULES.UpAgainShare)
	if #up > 0 then
		Lives.show(fighter)
		local sister = Sister.of(fighter)
		if sister then
			sister:Say("SisterUp")
		end
		say(fighter, "SisterUp")
	end
end

return Lives

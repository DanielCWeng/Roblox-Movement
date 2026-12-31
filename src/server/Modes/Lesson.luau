--!strict
--[[
	Lesson: one learner, one king of their own, nine steps. docs/v3/GAME.md, section 8; the steps are listed in
	Config.Game.Tutorial. It happens in the middle of the running town: nobody can hit the learner, and they can hit nobody else.
]]

local Awakenings = require("../Fight/Awakenings")
local ChessClock = require("@game/ReplicatedStorage/Shared/Core/ChessClock")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Dummies = require("../Sparring/Dummies")
local FightTypes = require("../Fight/FightTypes")
local Fighters = require("../Fight/Fighters")
local Figures = require("./Figures")
local Health = require("../Fight/Health")
local Hits = require("../Fight/Hits")
local Place = require("../World/Place")
local Publish = require("./Publish")
local Sessions = require("./Sessions")
local Tell = require("../Fight/Tell")
local Town = require("./Town")

type Fighter = FightTypes.Fighter
type Session = Sessions.Session

export type Lesson = {
	Session: Session,
	Learner: Fighter,
	King: Fighter,
	Dummy: Dummies.Dummy,
	Spot: number,
	At: Vector3,
	Before: string, -- the character they came as
	Step: number,
	Progress: number,
	Tries: number,
	Since: number, -- os.clock
	Helped: boolean,
	DoneAt: number?, -- this step is finished; the next one comes after a breath
	NextKnock: number,
}

local RULES = Config.Game.Tutorial
local PUNCH = "^M1_(%d)"
local KNOCK = "M1_4"

local Lesson = {}

local lessons: { [Player]: Lesson } = {}

function Lesson.of(player: Player): Lesson?
	return lessons[player]
end

function Lesson.all(): { [Player]: Lesson }
	return lessons
end

local function byFighter(fighter: Fighter): Lesson?
	for _, lesson in lessons do
		if lesson.Learner == fighter or lesson.King == fighter then
			return lesson
		end
	end
	return nil
end

Town.Busy.Lesson = function(player)
	return lessons[player] ~= nil
end
Town.Forbids.Lesson = function(attacker, victim)
	return byFighter(attacker) ~= byFighter(victim)
end
-- Somebody new is still reading whether they want the lesson: no clockwork walks up and hits them meanwhile.
Town.Forbids.Offer = function(attacker, victim)
	local session = victim.Player and Sessions.of(victim.Player)
	return attacker.Player == nil and session ~= nil and os.clock() < session.OfferedUntil
end

------------------------------------------------------------------------------------------------
-- Steps
------------------------------------------------------------------------------------------------

local function show(lesson: Lesson)
	local step = RULES.Steps[lesson.Step]
	Publish.set(lesson.Session.Player, "Tutorial", {
		Step = step.Id,
		Progress = lesson.Progress,
		Goal = step.Goal,
		Index = lesson.Step,
		Of = #RULES.Steps,
		Help = lesson.Helped, -- they have been at it for a while: say more
		Done = lesson.DoneAt ~= nil,
		GaveUp = lesson.DoneAt ~= nil and lesson.Progress < step.Goal, -- "That comes with time."
	})
end

local function refillClock(fighter: Fighter)
	local now = Fighters.time(fighter)
	ChessClock.reset(fighter.Clock, Config.Feel.Clock, now)
	Tell.vitals(fighter, {
		Kind = "Clock",
		Seconds = Config.Feel.Clock.MaxSeconds,
		At = Tell.now(),
		PerSecond = Config.Feel.Clock.RefillPerSecond,
	})
end

local function fillMeter(fighter: Fighter)
	fighter.Eval.value = Config.Fight.Eval.Max
	fighter.Model:SetAttribute("Eval", fighter.Eval.value)
	Tell.vitals(fighter, { Kind = "Meter", Eval = fighter.Eval.value, Score = fighter.Score })
end

local function enter(lesson: Lesson, index: number)
	lesson.Step, lesson.Progress, lesson.Tries = index, 0, 0
	lesson.Since, lesson.Helped, lesson.DoneAt = os.clock(), false, nil
	lesson.NextKnock = os.clock() + RULES.PauseSeconds
	local step = RULES.Steps[index]
	Dummies.setMode(lesson.Dummy, step.Dummy)
	if step.Id == "Awaken" then
		fillMeter(lesson.Learner)
	end
	show(lesson)
end

-- Enough of this step. The awakening may be enjoyed for a while.
local function done(lesson: Lesson)
	if not lesson.DoneAt then
		local isAwakening = RULES.Steps[lesson.Step].Id == "Awaken" and Awakenings.isAwake(lesson.Learner)
		lesson.DoneAt = os.clock() + (if isAwakening then RULES.FunSeconds else RULES.PauseSeconds)
		show(lesson)
	end
end

local function progress(lesson: Lesson, to: number)
	if lesson.DoneAt or to <= lesson.Progress then
		return
	end
	lesson.Progress = math.min(to, RULES.Steps[lesson.Step].Goal)
	if lesson.Progress >= RULES.Steps[lesson.Step].Goal then
		done(lesson)
	else
		show(lesson)
	end
end

local function idOf(lesson: Lesson): string
	return RULES.Steps[lesson.Step].Id
end

local function taught(lesson: Lesson, blow: FightTypes.Blow)
	local step = idOf(lesson)
	local punch = string.match(blow.MoveId, PUNCH)
	if step == "Hit" and blow.Outcome == "Hit" then
		progress(lesson, tonumber(punch) or if string.find(blow.MoveId, "^M1_") then 4 else 0)
	elseif step == "Launch" and blow.Outcome == "Hit" and blow.MoveId == "M1_Uppercut" then
		progress(lesson, 1)
	elseif step == "Skill" and blow.Outcome == "Hit" and blow.MoveId == RULES.SkillMove then
		progress(lesson, 1)
	end
end

local function defended(lesson: Lesson, blow: FightTypes.Blow)
	local step = RULES.Steps[lesson.Step]
	if step.Id == "Block" and (blow.Outcome == "Blocked" or blow.Outcome == "Parried") then
		progress(lesson, 1)
	elseif step.Id == "Parry" then
		if blow.Outcome == "Parried" then
			progress(lesson, 1)
		elseif not lesson.DoneAt then
			lesson.Tries += 1
			if lesson.Tries >= (step.Tries or math.huge) then
				done(lesson)
			end
		end
	end
end

-- Every blow of the server comes by here.
function Lesson.blow(blow: FightTypes.Blow)
	local session = blow.Attacker.Player and Sessions.of(blow.Attacker.Player)
	if session then
		session.OfferedUntil = 0 -- they have started without it
	end
	local lesson = byFighter(blow.Victim)
	if not lesson or lesson ~= byFighter(blow.Attacker) then
		return
	elseif blow.Victim == lesson.King then
		taught(lesson, blow)
	else
		defended(lesson, blow)
	end
end

function Lesson.awakened(fighter: Fighter)
	local lesson = byFighter(fighter)
	if lesson and idOf(lesson) == "Awaken" then
		progress(lesson, 1)
	end
end

function Lesson.airJumped(fighter: Fighter)
	local lesson = byFighter(fighter)
	if lesson and lesson.Learner == fighter and idOf(lesson) == "AirJump" then
		progress(lesson, 1)
	end
end

local function hasEscaped(fighter: Fighter): boolean
	for _, window in fighter.State.iframes do
		if window.Source == "Escape" then
			return true
		end
	end
	return false
end

------------------------------------------------------------------------------------------------
-- Beginning and ending
------------------------------------------------------------------------------------------------

local function freeSpot(): number?
	for index in RULES.Spots do
		local taken = false
		for _, lesson in lessons do
			taken = taken or lesson.Spot == index
		end
		if not taken then
			return index
		end
	end
	return nil
end

function Lesson.start(session: Session): boolean
	local index = freeSpot()
	if not index then
		return false
	end
	local spot = RULES.Spots[index]
	local before = session.Character
	Sessions.setCharacter(session, RULES.Character)
	local learner = Figures.give(session, { At = Place.freeSpot(CFrame.new(spot[1], 0, spot[2])) })
	if not learner then
		return false
	end
	local home = Fighters.feet(learner) * CFrame.new(0, 0, -RULES.KingStuds) * CFrame.Angles(0, math.pi, 0)
	local king = Fighters.spawn({ Character = "Dummy", Name = Config.Practice.KingName, At = home })
	learner.Training.NoCooldowns = true
	local lesson: Lesson = {
		Session = session,
		Learner = learner,
		King = king,
		Dummy = Dummies.new(king, "Stand", home),
		Spot = index,
		At = home.Position,
		Before = before,
		Step = 1,
		Progress = 0,
		Tries = 0,
		Since = 0,
		Helped = false,
		DoneAt = nil,
		NextKnock = 0,
	}
	lessons[session.Player] = lesson
	session.OfferedUntil = 0
	enter(lesson, 1)
	return true
end

-- Back to who they were, on the spot where they stand.
function Lesson.stop(player: Player)
	local lesson = lessons[player]
	if not lesson then
		return
	end
	lessons[player] = nil
	Fighters.remove(lesson.King)
	Publish.set(player, "Tutorial", nil)
	local session, learner = lesson.Session, lesson.Learner
	Sessions.setCharacter(session, lesson.Before)
	if Sessions.of(player) == session and Fighters.get(learner.Id) == learner and not learner.State.dead then
		local at = Fighters.feet(learner)
		Figures.take(session)
		session.Meter = nil -- the bar was a present
		Town.enter(session, Place.freeSpot(at))
	elseif Sessions.of(player) == session and learner.State.dead then
		-- Nobody else brings them back: while the lesson ran they were none of KnockoutSystem's business.
		task.delay(Config.Game.Spawn.RespawnSeconds, function()
			if Sessions.of(player) == session and Fighters.ofPlayer(player) == learner then
				Town.enter(session)
			end
		end)
	end
end

-- True once the last step is over.
function Lesson.next(lesson: Lesson): boolean
	if lesson.Step >= #RULES.Steps then
		return true
	end
	enter(lesson, lesson.Step + 1)
	return false
end

-- The king's blow that needs Q. It comes from in front of the learner, wherever they are.
local function knock(lesson: Lesson, now: number)
	local learner, king = lesson.Learner, lesson.King
	if now < lesson.NextKnock or lesson.DoneAt then
		return
	end
	lesson.NextKnock = now + RULES.KnockDownEverySeconds
	refillClock(learner)
	local feet = Fighters.feet(learner)
	Fighters.place(king, feet * CFrame.new(0, 0, -4) * CFrame.Angles(0, math.pi, 0))
	Hits.deal(king, learner, RULES.KnockDown, { MoveId = KNOCK })
end

-- About 60 times a second. Returns "Running", "Finished" or "Lost" (they walked away, or fell under the tram).
function Lesson.step(lesson: Lesson, dt: number): string
	local learner, now = lesson.Learner, os.clock()
	local away = (learner.Root.Position - lesson.At).Magnitude
	if Fighters.get(learner.Id) ~= learner or learner.State.dead then
		return "Lost"
	elseif learner.Arena == "Town" and away > RULES.LeaveStuds then
		return "Lost"
	end
	Dummies.step(lesson.Dummy, dt)
	if learner.State.hp < learner.State.maxHp * RULES.HealBelow then
		Health.heal(learner, learner.State.maxHp)
	end
	if lesson.DoneAt then
		if now >= lesson.DoneAt and Lesson.next(lesson) then
			return "Finished"
		end
		return "Running"
	end

	local step, passed = idOf(lesson), now - lesson.Since
	if step == "Lock" and learner.Aim.Locked then
		progress(lesson, 1)
	elseif step == "Escape" then
		if hasEscaped(learner) then
			progress(lesson, 1)
		else
			knock(lesson, now)
		end
	end
	if passed >= RULES.MaxSecondsPerStep then
		done(lesson)
	elseif passed >= RULES.HelpAfterSeconds and not lesson.Helped then
		lesson.Helped = true
		show(lesson)
	end
	return "Running"
end

return Lesson

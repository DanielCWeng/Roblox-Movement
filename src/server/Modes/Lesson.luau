--!strict
--[[
	Lesson: one learner as whoever they are, one king of their own, and the first combo of that character (Core/FirstCombo) in
	pieces. docs/v3/GAME.md, section 8; the steps are listed in Config.Game.Tutorial. It happens in the middle of the running
	town: nobody can hit the learner, and they can hit nobody else.
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")
local Dummies = require("../Sparring/Dummies")
local FightTypes = require("../Fight/FightTypes")
local Fighters = require("../Fight/Fighters")
local Figures = require("./Figures")
local FirstCombo = require("@game/ReplicatedStorage/Shared/Core/FirstCombo")
local Health = require("../Fight/Health")
local Place = require("../World/Place")
local Publish = require("./Publish")
local Route = require("@game/ReplicatedStorage/Shared/Core/Route")
local Sessions = require("./Sessions")
local Town = require("./Town")

type Fighter = FightTypes.Fighter
type Session = Sessions.Session

type Step = { Id: string, Goal: number, Dummy: string }

export type Lesson = {
	Session: Session,
	Learner: Fighter,
	King: Fighter,
	Dummy: Dummies.Dummy,
	Spot: number,
	At: Vector3,
	Route: Route.Route, -- the combo it is about
	Most: number, -- blows of it in a row, the best so far
	Steps: { Step },
	Step: number,
	Progress: number,
	Since: number, -- os.clock
	Helped: boolean,
	DoneAt: number?, -- this step is finished; the next one comes after a breath
}

local RULES = Config.Game.Tutorial
local PUNCHES = 3 -- the combo begins with so many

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
	local step = lesson.Steps[lesson.Step]
	Publish.set(lesson.Session.Player, "Tutorial", {
		Step = step.Id,
		Progress = lesson.Progress,
		Goal = step.Goal,
		Index = lesson.Step,
		Of = #lesson.Steps,
		King = lesson.King.Id,
		Help = lesson.Helped, -- they have been at it for a while: say more
		Done = lesson.DoneAt ~= nil,
		GaveUp = lesson.DoneAt ~= nil and lesson.Progress < step.Goal, -- "That comes with time."
	})
end

-- How much of a step the blows of the combo so far are worth.
local function reached(lesson: Lesson, step: Step): number
	if step.Id == "Hit" then
		return lesson.Most
	elseif step.Id == "Chain" then
		return if lesson.Most > PUNCHES then 1 else 0
	elseif step.Id == "Combo" then
		return if lesson.Most == #lesson.Route.Steps then 1 else 0
	end
	return 0
end

local function enter(lesson: Lesson, index: number)
	lesson.Step, lesson.Progress = index, 0
	lesson.Since, lesson.Helped, lesson.DoneAt = os.clock(), false, nil
	Dummies.setMode(lesson.Dummy, lesson.Steps[index].Dummy)
	show(lesson)
end

local function done(lesson: Lesson)
	if not lesson.DoneAt then
		lesson.DoneAt = os.clock() + RULES.PauseSeconds
		show(lesson)
	end
end

local function progress(lesson: Lesson, to: number)
	if lesson.DoneAt or to <= lesson.Progress then
		return
	end
	local goal = lesson.Steps[lesson.Step].Goal
	lesson.Progress = math.min(to, goal)
	if lesson.Progress >= goal then
		done(lesson)
	else
		show(lesson)
	end
end

local function taught(lesson: Lesson, blow: FightTypes.Blow)
	local route, now = lesson.Route, os.clock()
	Route.wait(route, now)
	Route.blow(route, blow.MoveId, Route.through(blow.Outcome), now)
	lesson.Most = math.max(lesson.Most, route.Done)
	progress(lesson, reached(lesson, lesson.Steps[lesson.Step]))
end

local function defended(lesson: Lesson, blow: FightTypes.Blow)
	if lesson.Steps[lesson.Step].Id == "Block" and (blow.Outcome == "Blocked" or blow.Outcome == "Parried") then
		progress(lesson, 1)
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

-- The one with a skill in the middle is only for combos that have one.
local function stepsFor(combo: { string }): { Step }
	local steps = {}
	for _, step in RULES.Steps do
		if step.Id ~= "Chain" or #combo > PUNCHES + 1 then
			table.insert(steps, step)
		end
	end
	return steps
end

function Lesson.start(session: Session): boolean
	local index = freeSpot()
	if not index then
		return false
	end
	local spot = RULES.Spots[index]
	local learner = Figures.give(session, { At = Place.freeSpot(CFrame.new(spot[1], 0, spot[2])) })
	if not learner then
		return false
	end
	local home = Fighters.feet(learner) * CFrame.new(0, 0, -RULES.KingStuds) * CFrame.Angles(0, math.pi, 0)
	local king = Fighters.spawn({ Character = "Dummy", Name = Config.Practice.KingName, At = home })
	learner.Training.NoCooldowns = true
	local combo = FirstCombo.of(learner.Character)
	local lesson: Lesson = {
		Session = session,
		Learner = learner,
		King = king,
		Dummy = Dummies.new(king, "Stand", home),
		Spot = index,
		At = home.Position,
		Route = Route.new(learner.Character, combo),
		Most = 0,
		Steps = stepsFor(combo),
		Step = 1,
		Progress = 0,
		Since = 0,
		Helped = false,
		DoneAt = nil,
	}
	lessons[session.Player] = lesson
	session.OfferedUntil = 0
	enter(lesson, 1)
	return true
end

-- They stay where they stand, whole and safe for a moment.
function Lesson.stop(player: Player)
	local lesson = lessons[player]
	if not lesson then
		return
	end
	lessons[player] = nil
	Fighters.remove(lesson.King)
	Publish.set(player, "Tutorial", nil)
	local session, learner = lesson.Session, lesson.Learner
	if Sessions.of(player) == session and Fighters.get(learner.Id) == learner and not learner.State.dead then
		table.clear(learner.Training)
		Health.heal(learner, learner.State.maxHp)
		Fighters.protect(learner, Config.Game.Spawn.SafeSeconds)
	elseif Sessions.of(player) == session and learner.State.dead then
		-- Nobody else brings them back: while the lesson ran they were none of KnockoutSystem's business.
		task.delay(Config.Game.Spawn.RespawnSeconds, function()
			if Sessions.of(player) == session and Fighters.ofPlayer(player) == learner then
				Town.enter(session)
			end
		end)
	end
end

-- True once the last step is over. What somebody has already shown isn't asked again.
function Lesson.next(lesson: Lesson): boolean
	local index = lesson.Step + 1
	while lesson.Steps[index] and reached(lesson, lesson.Steps[index]) >= lesson.Steps[index].Goal do
		index += 1
	end
	if index > #lesson.Steps then
		return true
	end
	enter(lesson, index)
	return false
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
	local king = lesson.King
	if king.State.hp < king.State.maxHp * RULES.HealBelow and not king.State.dead then
		Health.heal(king, king.State.maxHp)
	end
	if lesson.DoneAt then
		if now >= lesson.DoneAt and Lesson.next(lesson) then
			return "Finished"
		end
		return "Running"
	end

	local passed = now - lesson.Since
	if passed >= RULES.MaxSecondsPerStep then
		done(lesson)
	elseif passed >= RULES.HelpAfterSeconds and not lesson.Helped then
		lesson.Helped = true
		show(lesson)
	end
	return "Running"
end

return Lesson

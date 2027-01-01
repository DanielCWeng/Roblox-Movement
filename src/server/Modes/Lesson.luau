--!strict
--[[
	Lesson: one learner on a board of their own (World/LessonBoards), one king, and the character they have chosen, step by step
	(Core/LessonPlan). A step counts when it is done (LessonTry); after two tries that came to nothing a clockwork double shows it
	once (LessonDouble), and after that nobody is kept: it goes on. docs/v3/GAME.md, section 8. Who starts one, and what it
	pays: TutorialSystem.
]]

local Awakenings = require("../Fight/Awakenings")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local FightTypes = require("../Fight/FightTypes")
local Fighters = require("../Fight/Fighters")
local Figures = require("./Figures")
local Health = require("../Fight/Health")
local LessonBoards = require("../World/LessonBoards")
local LessonDouble = require("./LessonDouble")
local LessonKing = require("./LessonKing")
local LessonPlan = require("@game/ReplicatedStorage/Shared/Core/LessonPlan")
local LessonTry = require("./LessonTry")
local Publish = require("./Publish")
local Scenes = require("../Fight/Scenes")
local Sessions = require("./Sessions")
local Town = require("./Town")

type Fighter = FightTypes.Fighter
type Session = Sessions.Session

export type Lesson = {
	Session: Session,
	Character: string,
	Board: number,
	Learner: Fighter,
	King: LessonKing.King,
	Steps: { LessonPlan.Step },
	Index: number, -- one more than there are: it is over, and the last line stands there
	Try: LessonTry.Try,
	ShownDone: number, -- of Try.Done and Try.Told, what the screen knows
	ShownTold: number,
	Since: number, -- os.clock: when this step began, or was shown
	Double: LessonDouble.Double?, -- showing it now
	WasShown: boolean,
	DoneAt: number?, -- this step is finished; the next one comes after a breath
	Own: number, -- steps they have done themselves
	Home: CFrame?, -- where they were before; nil: they have never been anywhere
	Meter: Sessions.Meter?, -- the Eval they had there
}

local RULES = Config.Game.Tutorial
local AWAKENING = Config.Fight.Awakening
local BELOW = 15 -- studs under the board: whoever gets there is put back

local Lesson = {}

local lessons: { [Player]: Lesson } = {}
local boards: { [Player]: number } = {} -- also of those who are still choosing
local isSent: { [Player]: boolean } = {} -- the board has reached them

function Lesson.of(player: Player): Lesson?
	return lessons[player]
end

function Lesson.all(): { [Player]: Lesson }
	return lessons
end

Town.Busy.Lesson = function(player)
	return lessons[player] ~= nil
end

local function byFighter(fighter: Fighter): Lesson?
	for _, lesson in lessons do
		local double = lesson.Double
		if lesson.Learner == fighter or lesson.King.Fighter == fighter or (double and double.Fighter == fighter) then
			return lesson
		end
	end
	return nil
end

-- While the double shows it, the king belongs to the double.
Town.Forbids.Lesson = function(attacker, victim)
	local lesson = byFighter(attacker)
	return lesson ~= nil and lesson.Double ~= nil and (lesson.Learner == attacker or lesson.Learner == victim)
end

------------------------------------------------------------------------------------------------
-- The board
------------------------------------------------------------------------------------------------

-- Builds it and sends it ahead, so that nobody waits for it later.
function Lesson.prepare(player: Player)
	if not boards[player] then
		local board = LessonBoards.open()
		boards[player] = board
		task.spawn(function()
			pcall(player.RequestStreamAroundAsync, player, LessonBoards.middle(board))
			isSent[player] = boards[player] == board or nil :: any
		end)
	end
end

-- Yields until the board has reached them, or for as long as one may wait.
function Lesson.ready(player: Player)
	Lesson.prepare(player)
	local since = os.clock()
	while not isSent[player] and os.clock() - since < RULES.WaitForBoardSeconds do
		task.wait()
	end
end

-- They have left it, or won't come.
function Lesson.release(player: Player)
	local board = boards[player]
	if board then
		boards[player], isSent[player] = nil :: any, nil :: any
		LessonBoards.close(board)
	end
end

local function startOn(board: number): CFrame
	local middle = LessonBoards.middle(board)
	-- The king stands a little to the left in the picture: straight ahead, one's own back would hide him.
	local aside = CFrame.Angles(0, -math.rad(RULES.WalkPastDegrees), 0)
	return CFrame.lookAt(middle + Vector3.new(0, 0, RULES.WalkFromStuds), middle) * aside
end

local function arenaOf(board: number): string
	return `Lesson{board}`
end

local function giveBody(session: Session, board: number, at: CFrame): Fighter?
	local learner = Figures.give(session, { At = at, Arena = arenaOf(board), NoMeter = true })
	if learner then
		learner.Team = `Learner{session.Player.UserId}` -- the double is one of them
		learner.Training.NoCooldowns = true
	end
	return learner
end

------------------------------------------------------------------------------------------------
-- Steps
------------------------------------------------------------------------------------------------

local function show(lesson: Lesson)
	local step, try = lesson.Steps[lesson.Index], lesson.Try
	lesson.ShownDone, lesson.ShownTold = try.Done, try.Told
	Publish.set(lesson.Session.Player, "Tutorial", {
		Character = lesson.Character,
		Step = if step then step.Id else "Over",
		Index = lesson.Index,
		Of = #lesson.Steps,
		Progress = try.Done,
		Goal = if step then step.Goal else 0,
		King = lesson.King.Fighter.Id,
		Why = try.Why, -- the last try came to nothing: see LessonTry
		Watch = lesson.Double ~= nil, -- it is being shown
		Done = lesson.DoneAt ~= nil,
		GaveUp = lesson.DoneAt ~= nil and not LessonTry.isDone(try),
	})
end

-- What R costs is there, and nobody awakens before it is their turn. Whoever skips that turn is awake without the scene.
local function meter(learner: Fighter, step: LessonPlan.Step)
	if step.Id == "Awaken" then
		learner.Training.FullMeter = true -- TrainingSystem fills it
	elseif step.Id ~= "Awakened" then
		Awakenings.setMeter(learner, RULES.LeastEval)
	elseif not Awakenings.isAwake(learner) then
		Awakenings.give(learner)
	end
end

local function health(learner: Fighter, step: LessonPlan.Step)
	local state = learner.State
	Health.heal(learner, state.maxHp)
	if step.Hurt then
		Health.take(learner, state.maxHp * (1 - RULES.HurtShare), "Other", false)
	end
end

-- The other piece in hand, the other sister, or up on the cow: what comes now is done as they began.
local function isChanged(learner: Fighter): boolean
	for i, moveId in learner.Character.Slots do
		if learner.Slots[i] ~= moveId then
			return true
		end
	end
	return false
end

local function enter(lesson: Lesson, index: number)
	local step = lesson.Steps[index]
	lesson.Index, lesson.Since = index, os.clock()
	lesson.WasShown, lesson.DoneAt = false, nil
	if step.Id ~= "Awakened" and isChanged(lesson.Learner) then
		lesson.Learner = giveBody(lesson.Session, lesson.Board, Fighters.feet(lesson.Learner)) or lesson.Learner
	end
	lesson.Try = LessonTry.new(step, lesson.Learner, lesson.King.Fighter)
	meter(lesson.Learner, step)
	health(lesson.Learner, step)
	LessonKing.order(lesson.King, lesson.Learner, step)
	show(lesson)
end

local function endShow(lesson: Lesson)
	local double = lesson.Double
	if double then
		lesson.Double = nil
		Fighters.remove(double.Fighter)
		LessonKing.order(lesson.King, lesson.Learner, lesson.Steps[lesson.Index])
	end
end

local function done(lesson: Lesson)
	endShow(lesson)
	lesson.DoneAt = os.clock() + RULES.PauseSeconds
	show(lesson)
end

local function goOn(lesson: Lesson)
	if lesson.Index < #lesson.Steps then
		enter(lesson, lesson.Index + 1)
	else
		lesson.Index += 1
		lesson.DoneAt = os.clock() + RULES.OverSeconds
		show(lesson)
	end
end

-- "Next": this one they know, or don't want to.
function Lesson.skip(player: Player)
	local lesson = lessons[player]
	if lesson and lesson.Index <= #lesson.Steps and not Scenes.isLocked(lesson.Learner) then
		endShow(lesson)
		goOn(lesson)
	end
end

-- Every blow of the server comes by here.
function Lesson.blow(blow: FightTypes.Blow)
	local lesson = byFighter(blow.Attacker)
	if not lesson or lesson ~= byFighter(blow.Victim) then
		return
	elseif blow.Victim == lesson.King.Fighter then
		LessonKing.hit(lesson.King)
	end
	local now = os.clock()
	local double = lesson.Double
	if double and (blow.Attacker == double.Fighter or blow.Victim == double.Fighter) then
		LessonTry.blow(double.Try, blow, now)
	elseif not double and not lesson.DoneAt then
		LessonTry.blow(lesson.Try, blow, now)
	end
end

function Lesson.awakened(fighter: Fighter)
	local lesson = fighter.Player and lessons[fighter.Player]
	if lesson and lesson.Learner == fighter then
		-- The domain isn't for now: it would take both of them away from here.
		fighter.Eval.domainsOpened = AWAKENING.DomainsPerAwakening
		Awakenings.tell(fighter)
		fighter.Training.EndlessAwakening = true
		if lesson.Steps[lesson.Index] and lesson.Steps[lesson.Index].Id == "Awaken" then
			lesson.Try.Done = 1
		end
	end
end

-- Whoever can't do it sees it once, and is then let through. An awakening is simply given.
local function help(lesson: Lesson, step: LessonPlan.Step, now: number)
	local passed = now - lesson.Since
	if step.Id == "Walk" then
		if passed >= RULES.WalkSeconds then
			done(lesson) -- nothing to show: from now on he comes to them
		end
	elseif lesson.WasShown then
		if passed >= RULES.MaxSecondsPerStep or lesson.Try.Missed >= RULES.Tries * 2 then
			done(lesson)
		end
	elseif step.Id == "Awaken" then
		if passed >= RULES.ShowAfterSeconds then
			Awakenings.press(lesson.Learner)
		end
	elseif passed >= RULES.ShowAfterSeconds or lesson.Try.Missed >= RULES.Tries then
		if lesson.Learner.Cast == nil then
			lesson.WasShown = true
			lesson.Double = LessonDouble.new(lesson.Learner, lesson.King.Fighter, step)
			LessonKing.order(lesson.King, (lesson.Double :: LessonDouble.Double).Fighter, step)
			show(lesson)
		end
	end
end

-- Off the board, out of their body, or a king who has had too much: everybody is put back.
local function mend(lesson: Lesson)
	local session, learner, king = lesson.Session, lesson.Learner, lesson.King
	local own = Fighters.ofPlayer(session.Player)
	if own ~= learner or learner.State.dead then
		local new = giveBody(session, lesson.Board, startOn(lesson.Board))
		if new then
			lesson.Learner = new
			if lesson.Steps[lesson.Index] then
				endShow(lesson)
				enter(lesson, lesson.Index)
			end
		end
	elseif learner.Root.Position.Y < LessonBoards.middle(lesson.Board).Y - BELOW then
		Fighters.place(learner, startOn(lesson.Board))
	end
	if king.Fighter.State.dead or king.Fighter.Root.Position.Y < king.Middle.Y - BELOW then
		local at, step = Fighters.feet(lesson.Learner) * CFrame.new(0, 0, -RULES.CloseStuds), king.Step
		Fighters.remove(king.Fighter)
		lesson.King = LessonKing.new(arenaOf(lesson.Board), king.Middle, at, lesson.Learner, step)
		lesson.Try.Foe = lesson.King.Fighter
		show(lesson)
	elseif lesson.Learner.State.hp < lesson.Learner.State.maxHp * RULES.HealBelow * RULES.HurtShare then
		Health.heal(lesson.Learner, lesson.Learner.State.maxHp)
	end
	local step = lesson.Steps[lesson.Index]
	if step and step.Id ~= "Awaken" and step.Id ~= "Awakened" and lesson.Learner.Eval.value > RULES.MostEval then
		Awakenings.setMeter(lesson.Learner, RULES.LeastEval)
	end
end

-- About 60 times a second. True once it is over.
function Lesson.step(lesson: Lesson, dt: number): boolean
	local now = os.clock()
	mend(lesson)
	LessonKing.step(lesson.King, dt)
	if lesson.DoneAt then
		if now < lesson.DoneAt or Scenes.isLocked(lesson.Learner) then
			return false
		elseif lesson.Index > #lesson.Steps then
			return true
		end
		goOn(lesson)
		return false
	end
	local step, try, double = lesson.Steps[lesson.Index], lesson.Try, lesson.Double
	if double then
		if not LessonDouble.step(double, lesson.King, dt) then
			endShow(lesson)
			lesson.Try = LessonTry.new(step, lesson.Learner, lesson.King.Fighter, true)
			lesson.Since = now
			show(lesson)
		end
		return false
	end
	LessonTry.step(try, now)
	if LessonTry.isDone(try) then
		lesson.Own += 1
		done(lesson)
		return false
	elseif try.Done ~= lesson.ShownDone or try.Told ~= lesson.ShownTold then
		if try.Done > lesson.ShownDone then
			lesson.Since = now -- they are getting on
		end
		show(lesson)
	end
	help(lesson, step, now)
	return false
end

------------------------------------------------------------------------------------------------
-- Beginning and ending
------------------------------------------------------------------------------------------------

-- Lesson.prepare comes first. home: where they go afterwards; nil: into the town, to somebody to fight with.
function Lesson.start(session: Session, home: CFrame?): boolean
	local player = session.Player
	local board = boards[player]
	local before = Fighters.ofPlayer(player)
	if before then
		Figures.take(session)
	end
	local town = session.Meter
	local learner = board and giveBody(session, board, startOn(board))
	if not learner then
		return false
	end
	LessonBoards.paint(board, session.Character)
	local steps = LessonPlan.of(Characters.get(session.Character))
	local middle = LessonBoards.middle(board)
	local at = CFrame.lookAt(middle, middle + Vector3.zAxis)
	local king = LessonKing.new(arenaOf(board), middle, at, learner, steps[1])
	local lesson: Lesson = {
		Session = session,
		Character = session.Character,
		Board = board,
		Learner = learner,
		King = king,
		Steps = steps,
		Index = 1,
		Try = LessonTry.new(steps[1], learner, king.Fighter),
		ShownDone = 0,
		ShownTold = 0,
		Since = 0,
		Double = nil,
		WasShown = false,
		DoneAt = nil,
		Own = 0,
		Home = home,
		Meter = town,
	}
	lessons[player] = lesson
	enter(lesson, 1)
	return true
end

-- Takes everything down. Returns the lesson that it was; its learner still has to be put somewhere.
function Lesson.stop(player: Player): Lesson?
	local lesson = lessons[player]
	if not lesson then
		return nil
	end
	lessons[player] = nil
	if lesson.Double then
		Fighters.remove(lesson.Double.Fighter)
	end
	Fighters.remove(lesson.King.Fighter)
	Publish.set(player, "Tutorial", nil)
	return lesson
end

return Lesson

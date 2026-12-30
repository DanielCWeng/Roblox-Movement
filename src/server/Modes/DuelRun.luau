--!strict
--[[
	DuelRun: one duel from the handshake to the way home. Owner: MODES. docs/v3/GAME.md, section 6; numbers:
	Config.Game.Duel. A duel is one thread that waits for things to happen; whoever ends it early calls decide.
]]

local Awakenings = require("../Fight/Awakenings")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Daily = require("./Daily")
local Domains = require("../Fight/Domains")
local DuelBoard = require("./DuelBoard")
local DuelPay = require("./DuelPay")
local Duels = require("./Duels")
local DuelScore = require("@game/ReplicatedStorage/Shared/Core/DuelScore")
local Emotes = require("./Emotes")
local FightTypes = require("../Fight/FightTypes")
local FighterState = require("@game/ReplicatedStorage/Shared/Core/FighterState")
local Fighters = require("../Fight/Fighters")
local Figures = require("./Figures")
local Health = require("../Fight/Health")
local Place = require("../World/Place")
local Publish = require("./Publish")
local Scenes = require("../Fight/Scenes")
local Sessions = require("./Sessions")
local Sparring = require("../Sparring/Sparring")
local Tell = require("../Fight/Tell")
local Town = require("./Town")

type Duel = Duels.Duel
type Side = Duels.Side
type Fighter = FightTypes.Fighter

local RULES = Config.Game.Duel
local HOLD_AGAIN = 0.25 -- a new body forgets that it was told to stand still
local FLAGFALL = "Flagfall"

local DuelRun = {}

------------------------------------------------------------------------------------------------
-- Bodies
------------------------------------------------------------------------------------------------

local function alive(side: Side): Fighter?
	local fighter = side.Fighter
	return if fighter and Fighters.get(fighter.Id) == fighter and not fighter.State.dead then fighter else nil
end

-- Can look around, but nothing else; and nothing can happen to them.
local function hold(duel: Duel, seconds: number)
	for _, side in duel.Sides do
		local fighter = alive(side)
		if fighter then
			FighterState.lock(fighter.State, Fighters.time(fighter), seconds)
			Fighters.setSafe(fighter, true)
			Tell.body(fighter, { Kind = "Slow", Reason = "Duel", Share = 0 })
		end
	end
end

local function letGo(duel: Duel)
	for _, side in duel.Sides do
		local fighter = alive(side)
		if fighter then
			FighterState.unlock(fighter.State)
			Fighters.setSafe(fighter, false)
			Emotes.stop(fighter)
			Tell.body(fighter, { Kind = "Slow", Reason = "Duel", Share = 1 })
		end
	end
end

local function takeAway(side: Side)
	local fighter = side.Fighter
	side.Fighter = nil
	if fighter and not side.Session then
		Sparring.removePartner(fighter)
	end
end

-- Both get new bodies on their marks: full health, cooldowns ready, clocks full. Only the Eval bar goes on.
local function setUp(duel: Duel)
	local starts = { Place.duelStarts(duel.Board) }
	for index, side in duel.Sides do
		local arena = `Duel{duel.Board}`
		takeAway(side)
		local fighter: Fighter?
		if side.Session then
			side.Character = side.Session.Character
			Sessions.setPhase(side.Session, "Playing")
			fighter = Figures.give(side.Session, { At = starts[index], Arena = arena, NoMeter = true })
		else
			fighter = Sparring.addPartner({
				Character = side.Character,
				Difficulty = side.Difficulty :: string,
				At = starts[index],
				Name = side.Name,
				Arena = arena,
				Target = duel.Sides[3 - index].Fighter,
				StaysDown = true,
			})
		end
		if fighter then
			fighter.Eval.value = side.Eval
			fighter.Model:SetAttribute("Eval", side.Eval)
			Tell.vitals(fighter, { Kind = "Meter", Eval = side.Eval, Score = fighter.Score })
		end
		side.Fighter = fighter
		side.Fell = false
	end
end

------------------------------------------------------------------------------------------------
-- Waiting
------------------------------------------------------------------------------------------------

-- Until this server time, or until the duel is decided or `done` says so. each: called about 60 times a second.
local function waitUntil(duel: Duel, at: number, done: (() -> boolean)?, each: ((dt: number) -> ())?)
	while Tell.now() < at and not duel.Over and not (done and done()) do
		local dt = task.wait()
		if each then
			each(dt)
		end
	end
end

local function isPlaying(side: Side): boolean
	local fighter = alive(side)
	return fighter ~= nil and Scenes.isLocked(fighter)
end

-- A finisher plays out, a domain lets go of whoever is still in it.
local function clearUp(duel: Duel)
	local since = os.clock()
	while (isPlaying(duel.Sides[1]) or isPlaying(duel.Sides[2])) and os.clock() - since < RULES.SceneWaitSeconds do
		task.wait()
	end
	for _, side in duel.Sides do
		local fighter = alive(side)
		local domain = fighter and Domains.of(fighter)
		if domain then
			domain:Close("Duel")
			task.wait(Config.Fight.Domain.CloseSeconds + 0.1)
		end
	end
end

------------------------------------------------------------------------------------------------
-- A round
------------------------------------------------------------------------------------------------

local function countdown(duel: Duel)
	local curtain = if duel.Score.Round == 1 then RULES.CurtainSeconds else 0
	Place.openDuelBoard(duel.Board, duel.Sides[1].Character, duel.Sides[2].Character)
	setUp(duel)
	local ends = Tell.now() + curtain + RULES.CountdownSeconds
	Duels.setStage(duel, "Countdown", ends)
	DuelBoard.write(duel.Board, `{RULES.CountdownSeconds}`)
	hold(duel, curtain + RULES.CountdownSeconds)
	for _, side in duel.Sides do
		local fighter = side.Fighter
		if fighter and duel.Score.Round == 1 then
			Emotes.show(fighter, "Bow") -- they stand too far apart to shake hands
		end
	end
	local nextHold = 0
	waitUntil(duel, ends, nil, function()
		local left = ends - Tell.now()
		DuelBoard.write(duel.Board, `{math.clamp(math.ceil(left), 1, RULES.CountdownSeconds)}`)
		if os.clock() >= nextHold then
			nextHold = os.clock() + HOLD_AGAIN
			hold(duel, math.max(0, left))
		end
	end)
	letGo(duel)
end

local function measureLead(duel: Duel)
	local a, b = alive(duel.Sides[1]), alive(duel.Sides[2])
	if a and b then
		for index, ahead in { a.State.hp - b.State.hp, b.State.hp - a.State.hp } do
			local side = duel.Sides[index]
			if ahead > side.Lead then
				side.Lead, side.LeadAs = ahead, side.Character
			end
		end
	end
end

local function somebodyFell(duel: Duel): boolean
	return duel.Sides[1].Fell or duel.Sides[2].Fell
end

-- Both flags are down: health runs out for both at once, and only then is it looked at who still stands.
local function drain(duel: Duel, dt: number)
	if isPlaying(duel.Sides[1]) or isPlaying(duel.Sides[2]) then
		return
	end
	local gone: { Fighter } = {}
	for _, side in duel.Sides do
		local fighter = alive(side)
		if fighter then
			local amount = fighter.State.maxHp / RULES.SuddenDeathSeconds * dt
			local _, killed = Health.take(fighter, amount, FLAGFALL, true)
			if killed then
				table.insert(gone, fighter)
			end
		end
	end
	for _, fighter in gone do
		Health.fall(fighter, nil, FLAGFALL)
	end
end

local function fight(duel: Duel)
	local function fell(): boolean
		return somebodyFell(duel)
	end
	local ends = Tell.now() + RULES.RoundSeconds
	Duels.setStage(duel, "Fighting", ends)
	waitUntil(duel, ends, fell, function()
		measureLead(duel)
		DuelBoard.time(duel.Board, ends - Tell.now())
		DuelBoard.keepOn(duel)
	end)
	if not duel.Over and not fell() then
		duel.SuddenDeath = true
		Duels.setStage(duel, "Fighting", Tell.now() + RULES.SuddenDeathSeconds)
		DuelBoard.write(duel.Board, "0:00")
		waitUntil(duel, math.huge, fell, function(dt)
			measureLead(duel)
			drain(duel, dt)
			DuelBoard.keepOn(duel)
		end)
		duel.SuddenDeath = false
	end
	if fell() then
		task.wait() -- the other one may be falling in the very same step
	end
end

-- Who has won the round that has just ended; nil: both fell.
local function winnerOf(duel: Duel): number?
	local first, second = duel.Sides[1].Fell, duel.Sides[2].Fell
	return if first and second then nil elseif first then 2 else 1
end

local function countRound(duel: Duel): string
	local winner = winnerOf(duel)
	local result, by = DuelScore.round(duel.Score, winner, RULES)
	if winner then
		local side = duel.Sides[winner]
		DuelPay.round(duel, winner)
		if side.Session then -- a K.O. like any other for today's tasks; everything else is paid at the end
			Daily.count(side.Session.Player, "Knockouts", 1)
			Daily.count(side.Session.Player, "Characters", 1, side.Character)
		end
	end
	for _, side in duel.Sides do
		local fighter = side.Fighter
		side.Eval = if fighter and not Awakenings.isAwake(fighter) then fighter.Eval.value else 0
	end
	if result ~= "Next" then
		DuelRun.decide(duel, by, false)
	end
	return result
end

------------------------------------------------------------------------------------------------
-- The whole of it
------------------------------------------------------------------------------------------------

-- It's over: at once, so that somebody who is just leaving still gets what they deserve.
function DuelRun.decide(duel: Duel, winner: number?, void: boolean)
	if not duel.Over then
		duel.Over, duel.Winner, duel.Void = true, winner, void
		DuelPay.settle(duel)
	end
end

-- Somebody doesn't want to go on. Before the first punch that's no result, afterwards it's a loss.
function DuelRun.giveUp(duel: Duel, side: number)
	if duel.Stage == "Waiting" then
		DuelRun.decide(duel, nil, true)
	elseif duel.Stage == "Result" then
		duel.Sides[side].Rematch = false
	else
		DuelRun.decide(duel, 3 - side, duel.Stage == "Countdown" and duel.Score.Round == 1)
	end
end

function DuelRun.left(duel: Duel, side: number)
	DuelRun.giveUp(duel, side)
	local one, other = duel.Sides[side], duel.Sides[3 - side]
	if one.Session then
		Duels.forget(one.Session.Player)
	end
	if duel.Stage == "Waiting" and other.Session then
		Publish.refuse(other.Session.Player, `{one.Name} has left.`)
	end
	one.Session, one.Fighter, one.Gone = nil, nil, true
end

local function isReady(duel: Duel): boolean
	for _, side in duel.Sides do
		local session = side.Session
		if session then
			local fighter = Fighters.ofPlayer(session.Player)
			if
				session.Phase ~= "Playing"
				or not fighter
				or not Town.isCalm(fighter)
				or Health.secondsOfPeace(fighter) < RULES.CalmSeconds
			then
				return false
			end
		end
	end
	return true
end

-- When a board could be free, as far as one can tell.
local function guess(): number
	local soonest = math.huge
	for _, other in Duels.all() do
		if other.Board > 0 then
			soonest = math.min(soonest, other.EndsAt)
		end
	end
	return if soonest == math.huge then Tell.now() else math.max(soonest, Tell.now() + RULES.WaitGuessSeconds / 3)
end

local function waitForBoard(duel: Duel)
	local asked = 0
	while not duel.Over and not (isReady(duel) and Duels.takeBoard(duel)) do
		if os.clock() - asked > 5 then
			asked = os.clock()
			Duels.setStage(duel, "Waiting", guess())
		end
		task.wait(0.1)
	end
end

local function leaveTown(duel: Duel)
	for index, side in duel.Sides do
		local session = side.Session
		if session then
			local fighter = Fighters.ofPlayer(session.Player)
			side.Home = if fighter then Fighters.feet(fighter) else nil
			Figures.take(session)
			side.TownMeter = session.Meter
			local start = select(index, Place.duelStarts(duel.Board))
			task.spawn(pcall, session.Player.RequestStreamAroundAsync, session.Player, start.Position)
		end
	end
end

local function goHome(duel: Duel)
	for _, side in duel.Sides do
		takeAway(side)
		local session = side.Session
		if session and Sessions.of(session.Player) == session then
			Figures.take(session)
			session.Meter = side.TownMeter
			Town.enter(session, if side.Home then Place.freeSpot(side.Home) else nil)
		end
	end
	DuelBoard.write(duel.Board, "READY")
	Place.closeDuelBoard(duel.Board)
end

local function play(duel: Duel)
	repeat
		countdown(duel)
		if duel.Over then
			break
		end
		fight(duel)
		if duel.Over then -- somebody has left or given up
			clearUp(duel)
			break
		end
		local result = countRound(duel)
		local winner = duel.Sides[winnerOf(duel) or 1]
		clearUp(duel)
		hold(duel, RULES.ResultSeconds + 1)
		local standing = alive(winner)
		if standing then
			Emotes.show(standing, "Win")
		end
		if result == "Next" and not duel.Over then
			local ends = Tell.now() + RULES.BetweenRoundsSeconds
			Duels.setStage(duel, "BetweenRounds", ends)
			waitUntil(duel, ends)
		end
	until duel.Over
end

-- Returns true if both want to go again.
local function result(duel: Duel): boolean
	if duel.Void then
		return false
	end
	hold(duel, RULES.ResultSeconds + 1)
	for _, side in duel.Sides do
		side.Rematch = if side.Session or side.Gone then nil else true -- clockwork always wants to
	end
	local a, b = duel.Sides[1], duel.Sides[2]
	local isAlone = a.Gone or b.Gone -- nobody left to wait for, only something to read
	local ends = Tell.now() + (if isAlone then RULES.BetweenRoundsSeconds else RULES.ResultSeconds)
	Duels.setStage(duel, "Result", ends)
	while Tell.now() < ends and not duel.Void do
		if a.Rematch == false or b.Rematch == false then
			break
		elseif a.Rematch and b.Rematch then
			return duel.Rematches < RULES.MaxRematches
		end
		task.wait(0.05)
	end
	return false
end

local function again(duel: Duel)
	local a, b = duel.Sides[1], duel.Sides[2]
	duel.Rematches += 1
	duel.Score = DuelScore.new()
	duel.Over, duel.Winner = false, nil
	duel.Rated = a.Session ~= nil and b.Session ~= nil and DuelPay.isRated(a.Session.Player, b.Session.Player)
	for _, side in duel.Sides do
		side.Eval, side.Lead, side.Change = RULES.StartEval, 0, nil
	end
end

function DuelRun.run(duel: Duel)
	waitForBoard(duel)
	if duel.Board > 0 then
		leaveTown(duel)
		local ok, problem = xpcall(function()
			play(duel)
			while result(duel) do
				again(duel)
				play(duel)
			end
		end, debug.traceback)
		if not ok then
			warn(`[Duel] {problem}`) -- nobody stays on a board for ever because of our mistake
		end
		letGo(duel)
		goHome(duel)
	end
	Duels.remove(duel)
end

------------------------------------------------------------------------------------------------
-- Called by DuelSystem
------------------------------------------------------------------------------------------------

function DuelRun.fell(victim: Fighter)
	for _, duel in Duels.all() do
		for _, side in duel.Sides do
			if side.Fighter == victim then
				side.Fell = true
			end
		end
	end
end

function DuelRun.rematch(duel: Duel, side: number, yes: boolean)
	if duel.Stage == "Result" and duel.Over then
		duel.Sides[side].Rematch = yes
		Duels.show(duel)
	end
end

-- Would this K.O. end the duel? Its finisher is then shown in full.
function DuelRun.decides(victim: Fighter): boolean
	for _, duel in Duels.all() do
		for index, side in duel.Sides do
			if side.Fighter == victim then
				return DuelScore.decides(duel.Score, 3 - index, RULES)
			end
		end
	end
	return false
end

-- The server closes: nobody has won.
function DuelRun.callOff()
	for _, duel in Duels.all() do
		DuelRun.decide(duel, nil, true)
	end
end

return DuelRun

--!strict
--[[
	DuelRun: one duel from the handshake to the way home. docs/v3/GAME.md, section 6; numbers:
	Config.Game.Duel. A duel is one thread that waits for things to happen; whoever ends it early calls decide.
]]

local Awakenings = require("../Fight/Awakenings")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Cuts = require("../Fight/Cuts")
local Daily = require("./Daily")
local DuelBoard = require("./DuelBoard")
local DuelPay = require("./DuelPay")
local DuelRound = require("./DuelRound")
local Duels = require("./Duels")
local DuelScore = require("@game/ReplicatedStorage/Shared/Core/DuelScore")
local Emotes = require("./Emotes")
local FightTypes = require("../Fight/FightTypes")
local Fighters = require("../Fight/Fighters")
local Figures = require("./Figures")
local Health = require("../Fight/Health")
local Place = require("../World/Place")
local Publish = require("./Publish")
local Scenes = require("../Fight/Scenes")
local Sessions = require("./Sessions")
local Tell = require("../Fight/Tell")
local Town = require("./Town")

type Duel = Duels.Duel
type Fighter = FightTypes.Fighter

local RULES = Config.Game.Duel

local DuelRun = {}

------------------------------------------------------------------------------------------------
-- What a round has decided
------------------------------------------------------------------------------------------------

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
	for index, side in duel.Sides do
		DuelRound.takeAway(side)
		local session = side.Session
		if session and Sessions.of(session.Player) == session then
			Figures.take(session)
			session.Meter = side.TownMeter
			local fighter = Town.enter(session, if side.Home then Place.freeSpot(side.Home) else nil)
			if fighter and duel.Winner == 3 - index then
				Emotes.show(fighter, "Lose", true) -- a character without one simply stands there
			end
		end
	end
	DuelBoard.write(duel.Board, "READY")
	Place.closeDuelBoard(duel.Board)
end

local function watch(duel: Duel, scene: Scenes.Scene?): boolean
	while scene and Tell.now() < scene.EndsAt and not duel.Void do
		task.wait()
	end
	return scene ~= nil
end

-- The player of the other side, who sees it too.
local function audience(duel: Duel, side: number): { Player }?
	local session = duel.Sides[3 - side].Session
	return if session then { session.Player } else nil
end

-- The winner's own picture; false: there is none, or nobody wants to see it.
local function showOff(duel: Duel, standing: Fighter, winner: number): boolean
	return watch(duel, Cuts.victory(standing, audience(duel, winner)))
end

-- What the loser thinks of it: a picture, if they have one, and then for as long as the result is read the emote Lose.
local function sulk(duel: Duel, loser: number)
	local fighter = if duel.Void then nil else DuelRound.standAgain(duel, loser)
	if fighter then
		if Characters.get(duel.Sides[loser].Character).Scenes.Defeat then
			task.wait(RULES.StandAgainSeconds)
			watch(duel, Cuts.defeat(fighter, audience(duel, loser)))
		end
		Emotes.show(fighter, "Lose", true)
	end
end

local function play(duel: Duel)
	repeat
		DuelRound.countdown(duel)
		if duel.Over then
			break
		end
		DuelRound.fight(duel)
		if duel.Over then -- somebody has left or given up
			DuelRound.clearUp(duel)
			break
		end
		local result = countRound(duel)
		local index = winnerOf(duel) or 1
		DuelRound.clearUp(duel)
		DuelRound.hold(duel, RULES.ResultSeconds + 1)
		local standing = DuelRound.alive(duel.Sides[index])
		if standing and not (result ~= "Next" and showOff(duel, standing, index)) then
			Emotes.show(standing, "Win")
		end
		if result ~= "Next" and winnerOf(duel) then
			sulk(duel, 3 - index)
		end
		if result == "Next" and not duel.Over then
			local ends = Tell.now() + RULES.BetweenRoundsSeconds
			Duels.setStage(duel, "BetweenRounds", ends)
			DuelRound.waitUntil(duel, ends)
		end
	until duel.Over
end

-- Returns true if both want to go again.
local function result(duel: Duel): boolean
	if duel.Void then
		return false
	end
	DuelRound.hold(duel, RULES.ResultSeconds + 1)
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
		DuelRound.letGo(duel)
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

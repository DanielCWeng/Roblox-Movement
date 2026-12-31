--!strict
--[[
	DuelRound: one round on a duel board: bodies on their marks, the countdown, the fight, what is left to clear up.
	Who has won and what comes next: DuelRun. docs/v3/GAME.md, section 6; numbers: Config.Game.Duel.
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")
local Clash = require("../Fight/Clash")
local Cuts = require("../Fight/Cuts")
local Domains = require("../Fight/Domains")
local DuelBoard = require("./DuelBoard")
local Duels = require("./Duels")
local Emotes = require("./Emotes")
local FightTypes = require("../Fight/FightTypes")
local FighterState = require("@game/ReplicatedStorage/Shared/Core/FighterState")
local Fighters = require("../Fight/Fighters")
local Figures = require("./Figures")
local Health = require("../Fight/Health")
local Pace = require("../Body/Pace")
local Place = require("../World/Place")
local Scenes = require("../Fight/Scenes")
local Sessions = require("./Sessions")
local Sparring = require("../Sparring/Sparring")
local Tell = require("../Fight/Tell")

type Duel = Duels.Duel
type Side = Duels.Side
type Fighter = FightTypes.Fighter

local RULES = Config.Game.Duel
local HOLD_AGAIN = 0.25 -- a new body forgets that it was told to stand still
local FLAGFALL = "Flagfall"

local DuelRound = {}

------------------------------------------------------------------------------------------------
-- Bodies
------------------------------------------------------------------------------------------------

function DuelRound.alive(side: Side): Fighter?
	local fighter = side.Fighter
	return if fighter and Fighters.get(fighter.Id) == fighter and not fighter.State.dead then fighter else nil
end

-- Can look around, but nothing else; and nothing can happen to them.
function DuelRound.hold(duel: Duel, seconds: number)
	for _, side in duel.Sides do
		local fighter = DuelRound.alive(side)
		if fighter then
			FighterState.lock(fighter.State, Fighters.time(fighter), seconds)
			Fighters.setSafe(fighter, true)
			Pace.set(fighter, "Duel", 0)
		end
	end
end

function DuelRound.letGo(duel: Duel)
	for _, side in duel.Sides do
		local fighter = DuelRound.alive(side)
		if fighter then
			FighterState.unlock(fighter.State)
			Fighters.setSafe(fighter, false)
			Emotes.stop(fighter)
			Pace.set(fighter, "Duel", 1)
		end
	end
end

function DuelRound.takeAway(side: Side)
	local fighter = side.Fighter
	side.Fighter = nil
	if fighter and not side.Session then
		Sparring.removePartner(fighter)
	end
end

-- A new body for this side.
local function embody(duel: Duel, index: number, at: CFrame): Fighter?
	local side, arena = duel.Sides[index], `Duel{duel.Board}`
	DuelRound.takeAway(side)
	if side.Session then
		Sessions.setPhase(side.Session, "Playing")
		return Figures.give(side.Session, { At = at, Arena = arena, NoMeter = true })
	end
	return Sparring.addPartner({
		Character = side.Character,
		Difficulty = side.Difficulty :: string,
		At = at,
		Name = side.Name,
		Arena = arena,
		Target = duel.Sides[3 - index].Fighter,
		StaysDown = true,
	})
end

-- Both get new bodies on their marks: full health, cooldowns ready, clocks full. Only the Eval bar goes on.
local function setUp(duel: Duel)
	local starts = { Place.duelStarts(duel.Board) }
	for index, side in duel.Sides do
		if side.Session then
			side.Character = side.Session.Character
		end
		local fighter = embody(duel, index, starts[index])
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
function DuelRound.waitUntil(duel: Duel, at: number, done: (() -> boolean)?, each: ((dt: number) -> ())?)
	while Tell.now() < at and not duel.Over and not (done and done()) do
		local dt = task.wait()
		if each then
			each(dt)
		end
	end
end

local function isPlaying(side: Side): boolean
	local fighter = DuelRound.alive(side)
	return fighter ~= nil and Scenes.isLocked(fighter)
end

-- A finisher plays out, a domain lets go of whoever is still in it.
function DuelRound.clearUp(duel: Duel)
	local since = os.clock()
	while (isPlaying(duel.Sides[1]) or isPlaying(duel.Sides[2])) and os.clock() - since < RULES.SceneWaitSeconds do
		task.wait()
	end
	for _, side in duel.Sides do
		local fighter = DuelRound.alive(side)
		local domain = fighter and Domains.of(fighter)
		if fighter and Clash.of(fighter) then
			Clash.breakOff(fighter, "Duel")
			task.wait(Config.Fight.Domain.CloseSeconds + 0.1)
		elseif domain then
			domain:Close("Duel")
			task.wait(Config.Fight.Domain.CloseSeconds + 0.1)
		end
	end
end

------------------------------------------------------------------------------------------------
-- A round
------------------------------------------------------------------------------------------------

-- Whoever has lost the duel is there again for the result, on the mark that is farther from the winner and looking at them, and
-- shows what they think of it.
function DuelRound.showLoser(duel: Duel, index: number, winner: Fighter)
	local side = duel.Sides[index]
	if side.Gone or DuelRound.alive(side) then
		return
	end
	local feet = Fighters.feet(winner).Position
	local spot = Vector3.zero
	for _, start in { Place.duelStarts(duel.Board) } do
		if (start.Position - feet).Magnitude > (spot - feet).Magnitude or spot == Vector3.zero then
			spot = start.Position
		end
	end
	local fighter = embody(duel, index, CFrame.lookAt(spot, Vector3.new(feet.X, spot.Y, feet.Z)))
	side.Fighter = fighter
	if fighter then
		Emotes.show(fighter, "Lose", true)
	end
end

function DuelRound.countdown(duel: Duel)
	local curtain = if duel.Score.Round == 1 then RULES.CurtainSeconds else 0
	Place.openDuelBoard(duel.Board, duel.Sides[1].Character, duel.Sides[2].Character)
	setUp(duel)
	local ends = Tell.now() + curtain + RULES.CountdownSeconds
	Duels.setStage(duel, "Countdown", ends)
	DuelBoard.write(duel.Board, `{RULES.CountdownSeconds}`)
	DuelRound.hold(duel, curtain + RULES.CountdownSeconds)
	for _, side in duel.Sides do
		local fighter = side.Fighter
		if fighter and duel.Score.Round == 1 then
			Emotes.show(fighter, "Bow", true) -- they stand too far apart to shake hands
		end
	end
	local nextHold, introduced = 0, duel.Score.Round ~= 1
	DuelRound.waitUntil(duel, ends, nil, function()
		local left = ends - Tell.now()
		if not introduced and left <= RULES.CountdownSeconds then
			introduced = true
			local first, second = DuelRound.alive(duel.Sides[1]), DuelRound.alive(duel.Sides[2])
			if first and second then
				Cuts.entrance(first, second)
			end
		end
		DuelBoard.write(duel.Board, `{math.clamp(math.ceil(left), 1, RULES.CountdownSeconds)}`)
		if os.clock() >= nextHold then
			nextHold = os.clock() + HOLD_AGAIN
			DuelRound.hold(duel, math.max(0, left))
		end
	end)
	DuelRound.letGo(duel)
end

local function measureLead(duel: Duel)
	local a, b = DuelRound.alive(duel.Sides[1]), DuelRound.alive(duel.Sides[2])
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
		local fighter = DuelRound.alive(side)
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

function DuelRound.fight(duel: Duel)
	local function fell(): boolean
		return somebodyFell(duel)
	end
	local ends = Tell.now() + RULES.RoundSeconds
	Duels.setStage(duel, "Fighting", ends)
	DuelRound.waitUntil(duel, ends, fell, function()
		measureLead(duel)
		DuelBoard.time(duel.Board, ends - Tell.now())
		DuelBoard.keepOn(duel)
	end)
	if not duel.Over and not fell() then
		duel.SuddenDeath = true
		Duels.setStage(duel, "Fighting", Tell.now() + RULES.SuddenDeathSeconds)
		DuelBoard.write(duel.Board, "0:00")
		DuelRound.waitUntil(duel, math.huge, fell, function(dt)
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

return DuelRound

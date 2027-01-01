--!strict
--[[
	KnockoutSystem: what a K.O. in town means: who is paid, what the loser gets to see, and how they come back.
	docs/v3/GAME.md, sections 4 and 5. Duels and the lesson look after their own.
]]

local Asks = require("./Asks")
local Bays = require("./Bays")
local Blows = require("./Blows")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Duels = require("./Duels")
local Events = require("../Events")
local FightTypes = require("../Fight/FightTypes")
local Fighters = require("../Fight/Fighters")
local Figures = require("./Figures")
local Health = require("../Fight/Health")
local Profiles = require("./Profiles")
local Progress = require("./Progress")
local Publish = require("./Publish")
local Scenes = require("../Fight/Scenes")
local Sessions = require("./Sessions")
local Tell = require("../Fight/Tell")
local Town = require("./Town")

type Fighter = FightTypes.Fighter
type Session = Sessions.Session

local Game = Config.Game
local SPAWN = Game.Spawn

local settled: { [Fighter]: boolean } = setmetatable({}, { __mode = "k" }) :: any -- already counted as a K.O.

------------------------------------------------------------------------------------------------
-- Who gets it
------------------------------------------------------------------------------------------------

local function reward(victim: Fighter, winner: Fighter?, assists: { Fighter })
	local loser = victim.Player
	local session = loser and Sessions.of(loser)
	local by = winner and winner.Player
	if session then
		Progress.fall(session, victim.Character.Id, by)
	end
	local winning = by and Sessions.of(by)
	if winner and winning and by ~= loser then
		if loser then
			Progress.knockout(winning, winner.Character.Id, loser)
		else
			Progress.partner(winning, winner.Character.Id)
		end
	end
	for _, helper in assists do
		if helper.Player and helper.Player ~= loser and Sessions.of(helper.Player) then
			Progress.assist(helper.Player, loser)
		end
	end
end

-- Duels and lessons deal with their own falls; neither is a K.O. in town.
local function isElsewhere(victim: Fighter): boolean
	return Duels.has(victim) or (victim.Player ~= nil and Town.Busy.Lesson(victim.Player))
end

-- Whoever leaves in the middle of a fight has lost it.
local function left(fighter: Fighter)
	if
		settled[fighter]
		or not fighter.Player
		or fighter.State.dead
		or isElsewhere(fighter)
		or Bays.isPractice(fighter)
	then
		return
	end
	settled[fighter] = true
	local people = Blows.people(fighter, Game.CombatLogSeconds)
	local winner: Fighter?, assists = nil, {}
	for _, person in people do
		if person.By.Player and person.By.Player ~= fighter.Player then
			if not winner then
				winner = person.By
			elseif person.Amount >= Config.Fight.Knockout.AssistDamage then
				table.insert(assists, person.By)
			end
		end
	end
	if winner then
		reward(fighter, winner, assists)
		Tell.near(fighter, {
			Kind = "Knockout",
			Victim = fighter.Id,
			By = winner.Id,
			Assists = {},
			Move = "Left",
		})
	end
end

------------------------------------------------------------------------------------------------
-- What the loser sees
------------------------------------------------------------------------------------------------

local function card(session: Session, victim: Fighter, winner: Fighter?): { [string]: any }
	local character = victim.Character.Id
	local lines, damage = Blows.lines(victim, winner)
	local tip: string? = nil
	local data = Profiles.of(session.Player)
	local falls = if data and data.Characters[character] then data.Characters[character].Falls else 0
	if falls <= Game.KnockoutCard.QuietAfterFalls and not Bays.isPractice(victim) then
		local rule
		rule, tip = Blows.advice(victim, session.Tips[character])
		session.Tips[character] = rule :: any
	end
	return {
		By = if winner and winner.Player then winner.Player.UserId else nil,
		Fighter = if winner then winner.Id else nil,
		ByName = if winner then winner.Name else "",
		Left = if winner and not winner.State.dead then math.ceil(winner.State.hp) else nil,
		Move = Blows.last(victim),
		Damage = damage,
		Moves = lines,
		Tip = tip,
	}
end

local function comeBack(session: Session, victim: Fighter)
	if Sessions.of(session.Player) == session and Fighters.ofPlayer(session.Player) == victim then
		Town.enter(session)
	end
end

-- The card, once a finisher has played out; and after three seconds the way back, unless they chose something else.
local function show(session: Session, victim: Fighter, what: { [string]: any })
	local fell = os.clock()
	while Scenes.isLocked(victim) and os.clock() - fell < Game.Duel.SceneWaitSeconds do
		task.wait(0.1)
	end
	if Fighters.ofPlayer(session.Player) ~= victim or Town.isBusy(session.Player) then
		return
	end
	local passed = os.clock() - fell
	session.ReadyAt = Tell.now() + math.max(0, SPAWN.MinSeconds - passed)
	what.ReadyAt = session.ReadyAt
	Publish.set(session.Player, "Knockout", what)
	Sessions.setPhase(session, "KnockedOut")
	task.wait(math.max(SPAWN.RespawnSeconds - passed, SPAWN.MinSeconds))
	if session.Phase == "KnockedOut" then
		comeBack(session, victim)
	end
end

local function fallen(victim: Fighter, winner: Fighter?, assists: { Fighter })
	if isElsewhere(victim) or settled[victim] then
		return
	end
	settled[victim] = true
	local player = victim.Player
	local session = player and Sessions.of(player)
	local what = if session then card(session, victim, winner) else nil
	if not Bays.isPractice(victim) and not (winner and Bays.isPractice(winner)) then
		reward(victim, winner, assists)
	end
	if session and what then
		task.spawn(show, session, victim, what)
	end
end

------------------------------------------------------------------------------------------------
-- What they may ask for
------------------------------------------------------------------------------------------------

local function again(session: Session)
	if session.Phase == "KnockedOut" and Tell.now() >= session.ReadyAt then
		Town.enter(session)
	end
end

-- Stuck somewhere, or no hope left: gives up. In a fight that is a K.O. for the other one, like leaving.
local function reset(session: Session)
	local fighter = Fighters.ofPlayer(session.Player)
	if session.Phase == "Playing" and fighter and Town.isCalm(fighter) and not Town.isBusy(session.Player) then
		Fighters.endProtection(fighter)
		Health.take(fighter, math.huge, "Reset", true)
		Health.fall(fighter, nil, "Reset")
	end
end

return {
	Needs = { "PlaceSystem", "FightSystem" },
	init = function()
		Blows.watch()
		Events.KnockedOut:Connect(fallen)
		Figures.Lost = left
		Sessions.Leaving:Connect(function(session)
			local fighter = Fighters.ofPlayer(session.Player)
			if fighter then
				left(fighter)
			end
		end)
		Asks.on("Again", "None", again)
		Asks.on("Reset", "None", reset)
	end,
}

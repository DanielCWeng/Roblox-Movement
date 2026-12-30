--!strict
--[[
	WatchSystem: looking over somebody else's shoulder instead of playing. Owner: MODES. The watcher has no body; the fight
	tells them what the one they watch would see (Tell.Watching), and the map is streamed around that one.
]]

local Players = game:GetService("Players")

local Asks = require("./Asks")
local Events = require("../Events")
local FightTypes = require("../Fight/FightTypes")
local Fighters = require("../Fight/Fighters")
local Figures = require("./Figures")
local Publish = require("./Publish")
local Sessions = require("./Sessions")
local Tell = require("../Fight/Tell")
local Town = require("./Town")

type Fighter = FightTypes.Fighter
type Session = Sessions.Session

local function show(session: Session, fighter: Fighter?)
	local player = session.Player
	Tell.Watching[player] = fighter :: any
	player.ReplicationFocus = if fighter then fighter.Root else nil
	Publish.set(player, "Watching", if fighter then fighter.Id else nil)
end

-- Players first, by name; without any, whoever else is about.
local function choices(watcher: Player): { Fighter }
	local list, others = {}, {}
	for _, fighter in Fighters.all() do
		if fighter.Player and fighter.Player ~= watcher then
			table.insert(list, fighter)
		elseif not fighter.Player and fighter.Character.Order then
			table.insert(others, fighter)
		end
	end
	if #list == 0 then
		list = others
	end
	table.sort(list, function(a, b)
		return if a.Name ~= b.Name then a.Name < b.Name else a.Id < b.Id
	end)
	return list
end

local function stop(session: Session)
	show(session, nil)
	Town.enter(session)
end

local function start(session: Session, fighter: Fighter)
	Sessions.setPhase(session, "Watching")
	Publish.set(session.Player, "Knockout", nil)
	Figures.take(session)
	show(session, fighter)
end

local function step(session: Session, by: number)
	local list = choices(session.Player)
	if #list == 0 then
		stop(session)
		return
	end
	local now = Tell.Watching[session.Player]
	local place = table.find(list, now :: any) or 0
	show(session, list[(place - 1 + by) % #list + 1])
end

local function watch(session: Session, userId: number)
	local player = session.Player
	if userId == 0 then
		if session.Phase == "Watching" then
			stop(session)
		end
		return
	end
	local other = Players:GetPlayerByUserId(userId)
	local fighter = other and other ~= player and Fighters.ofPlayer(other)
	if not fighter then
		Publish.refuse(player, "There is nothing to see there right now.")
	elseif session.Phase == "Watching" then
		show(session, fighter)
	elseif session.Phase == "KnockedOut" then
		start(session, fighter)
	elseif session.Phase == "Playing" and not Town.isBusy(player) then
		local own = Fighters.ofPlayer(player)
		if own and Town.isFree(own) then
			start(session, fighter)
		else
			Publish.refuse(player, "Not in the middle of a fight.")
		end
	end
end

-- The one they looked at has a new body, or is gone.
local function lost(fighter: Fighter)
	for player, watched in table.clone(Tell.Watching) do
		local session = Sessions.of(player)
		if watched == fighter and session then
			task.defer(function()
				if session.Phase ~= "Watching" or Sessions.of(player) ~= session then
					return
				end
				local new = fighter.Player and Fighters.ofPlayer(fighter.Player)
				if new then
					show(session, new)
				else
					step(session, 1)
				end
			end)
		end
	end
end

return {
	Needs = { "JoinSystem" },
	init = function()
		Asks.on("Watch", "Number", watch)
		Asks.on("WatchNext", "Number", function(session, by)
			if session.Phase == "Watching" and (by == 1 or by == -1) then
				step(session, by)
			end
		end)
		Events.FighterRemoved:Connect(lost)
	end,
}

--!strict
--[[
	DuelRequests: asking somebody for a duel, and their answer. docs/v3/GAME.md, section 6.
	Whoever is in a fight hears of it when the fight is over.
]]

local Players = game:GetService("Players")

local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local DuelPay = require("./DuelPay")
local DuelRun = require("./DuelRun")
local Duels = require("./Duels")
local Fighters = require("../Fight/Fighters")
local Health = require("../Fight/Health")
local Profiles = require("./Profiles")
local Publish = require("./Publish")
local Sessions = require("./Sessions")
local Tell = require("../Fight/Tell")
local Town = require("./Town")

type Session = Sessions.Session

type Request = {
	From: Session,
	To: Session,
	AskedAt: number, -- server time
	EndsAt: number?, -- since the other one can see it
}

local RULES = Config.Game.Duel

local DuelRequests = {}

local requests: { Request } = {} -- the oldest first
local mayAskAt: { [Player]: { [number]: number } } = setmetatable({}, { __mode = "k" }) :: any -- os.clock, by user id

------------------------------------------------------------------------------------------------
-- Showing it to both
------------------------------------------------------------------------------------------------

local function showTo(session: Session)
	local cards = {}
	for _, request in requests do
		if request.To == session and request.EndsAt then
			local player = request.From.Player
			local data = Profiles.of(player)
			table.insert(cards, {
				From = player.UserId,
				Name = player.DisplayName,
				Character = request.From.Character,
				Rating = if data then data.Duels.Rating else RULES.Rating.Start,
				EndsAt = request.EndsAt,
			})
		end
	end
	Publish.set(session.Player, "Requests", cards)
end

local function showAsker(request: Request)
	local other = request.To
	Publish.set(request.From.Player, "Duel", {
		Id = 0,
		Stage = "Asked",
		Opponent = other.Player.UserId,
		OpponentName = other.Player.DisplayName,
		EndsAt = request.EndsAt or request.AskedAt + RULES.RequestHoldSeconds + RULES.RequestSeconds,
		Score = { 0, 0 },
	})
end

local function pause(asker: Player, other: Player)
	local times = mayAskAt[asker] or {}
	mayAskAt[asker] = times
	times[other.UserId] = os.clock() + RULES.RequestCooldownSeconds
end

local function drop(request: Request)
	local place = table.find(requests, request)
	pause(request.From.Player, request.To.Player)
	if place then
		table.remove(requests, place)
		if request.EndsAt then
			showTo(request.To)
		end
		if not Duels.of(request.From.Player) then
			Publish.set(request.From.Player, "Duel", nil)
		end
	end
end

local function from(session: Session): Request?
	for _, request in requests do
		if request.From == session then
			return request
		end
	end
	return nil
end

------------------------------------------------------------------------------------------------
-- Asking
------------------------------------------------------------------------------------------------

local function wantsIt(other: Session, asker: Session): boolean
	local data = Profiles.of(other.Player)
	local who = if data then data.Settings.DuelRequests else nil
	if other.Muted[asker.Player.UserId] or who == "Nobody" then
		return false
	elseif who == "Friends" then
		local ok, friends = pcall(function()
			return other.Player:IsFriendsWithAsync(asker.Player.UserId)
		end)
		return ok and friends
	end
	return true
end

local function ask(session: Session, userId: number)
	local player = session.Player
	local target = Players:GetPlayerByUserId(userId)
	local other = target and Sessions.of(target)
	if not other or other == session then
		return
	elseif Duels.of(player) or from(session) then
		Publish.refuse(player, "You can only play one duel at a time.")
		return
	elseif Town.isBusy(player) or session.Phase == "Loading" or session.Phase == "Title" then
		return
	elseif Duels.of(other.Player) or Town.isBusy(other.Player) or not other.Ready then
		Publish.refuse(player, `{other.Player.DisplayName} is busy right now. Ask again later.`)
		return
	end
	local times = mayAskAt[player]
	if times and os.clock() < (times[userId] or 0) then
		Publish.refuse(player, "You have just asked this player. Wait a moment before you ask again.")
		return
	end
	-- They ask each other: that's a yes.
	for _, request in requests do
		if request.From == other and request.To == session then
			DuelRequests.accept(request)
			return
		end
	end
	if not wantsIt(other, session) then -- may have taken a moment
		pause(player, other.Player)
		Publish.refuse(player, `{other.Player.DisplayName} doesn't take duels right now.`)
		return
	elseif Sessions.of(player) ~= session or Sessions.of(other.Player) ~= other or from(session) then
		return
	end
	local request: Request = { From = session, To = other, AskedAt = Tell.now(), EndsAt = nil }
	table.insert(requests, request)
	showAsker(request)
end

local function sideOf(session: Session): Duels.Side
	return {
		Session = session,
		Name = session.Player.DisplayName,
		Character = session.Character,
		Eval = RULES.StartEval,
		Fell = false,
		Lead = 0,
		LeadAs = "",
	}
end

function DuelRequests.accept(request: Request)
	local a, b = request.From, request.To
	drop(request)
	if Duels.of(a.Player) or Duels.of(b.Player) then
		return
	end
	for _, other in table.clone(requests) do -- whatever else the two had going on
		if other.From == a or other.From == b or other.To == a or other.To == b then
			drop(other)
		end
	end
	local duel = Duels.add(sideOf(a), sideOf(b), DuelPay.isRated(a.Player, b.Player))
	task.spawn(DuelRun.run, duel)
end

local function answer(session: Session, yes: boolean)
	for _, request in requests do
		if request.To == session and request.EndsAt then
			if yes then
				DuelRequests.accept(request)
			else
				drop(request)
				Publish.refuse(request.From.Player, `{session.Player.DisplayName}: not now.`)
			end
			return
		end
	end
end

local function cancel(session: Session)
	local request = from(session)
	if request then
		drop(request)
		return
	end
	local duel, side = Duels.of(session.Player)
	if duel then
		DuelRun.giveUp(duel, side)
	end
end

-- Against clockwork, from a board in the bays. Nobody has to be asked.
function DuelRequests.partner(session: Session, difficulty: string, character: string)
	if Duels.of(session.Player) or from(session) or Town.isBusy(session.Player) then
		return
	end
	local clockwork: Duels.Side = {
		Session = nil,
		Name = Config.Practice.PartnerName,
		Character = if Characters.has(character) then character else Config.Game.Spawn.FirstCharacter,
		Difficulty = difficulty,
		Eval = RULES.StartEval,
		Fell = false,
		Lead = 0,
		LeadAs = "",
	}
	task.spawn(DuelRun.run, Duels.add(sideOf(session), clockwork, false))
end

------------------------------------------------------------------------------------------------
-- Called by DuelSystem
------------------------------------------------------------------------------------------------

-- Several times a second: cards that may be shown now, and those whose time is over.
function DuelRequests.step()
	local now = Tell.now()
	for _, request in table.clone(requests) do
		local fighter = Fighters.ofPlayer(request.To.Player)
		if request.EndsAt then
			if now >= request.EndsAt then
				drop(request)
			end
		elseif now - request.AskedAt >= RULES.RequestHoldSeconds then
			drop(request)
			Publish.refuse(request.From.Player, `{request.To.Player.DisplayName} is still fighting. Ask again later.`)
		elseif
			(request.To.Phase == "Playing" or request.To.Phase == "KnockedOut" or request.To.Phase == "Watching")
			and not Town.isBusy(request.To.Player)
			and (not fighter or fighter.State.dead or Health.secondsOfPeace(fighter) >= RULES.CalmSeconds)
		then
			request.EndsAt = now + RULES.RequestSeconds
			showTo(request.To)
			showAsker(request)
		end
	end
end

function DuelRequests.left(session: Session)
	for _, request in table.clone(requests) do
		if request.From == session or request.To == session then
			drop(request)
		end
	end
end

DuelRequests.ask, DuelRequests.answer, DuelRequests.cancel = ask, answer, cancel

return DuelRequests

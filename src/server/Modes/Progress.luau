--!strict
--[[
	Progress: what K.O.s and assists are worth, streaks and the paper crown. docs/v3/GAME.md, sections 4 and 9.
]]

local Badges = require("./Badges")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Daily = require("./Daily")
local Events = require("../Events")
local Levels = require("@game/ReplicatedStorage/Shared/Core/Levels")
local Look = require("./Look")
local Payout = require("@game/ReplicatedStorage/Shared/Core/Payout")
local Private = require("./Private")
local Profiles = require("./Profiles")
local Publish = require("./Publish")
local Sessions = require("./Sessions")
local Signal = require("@game/ReplicatedStorage/Shared/Vendor/Signal")
local Titles = require("./Titles")

type Session = Sessions.Session

local Game = Config.Game
local STREAKS = Game.Streaks
local CLOCKWORK = 0 -- the user id of all partners together

local Progress = {
	StreakReached = Signal.new() :: Signal.Signal<Player, number>, -- one of those that are announced
}

-- When this player has knocked out that user id. Weak: gone with whoever leaves.
local beaten: { [Player]: { [number]: { number } } } = setmetatable({}, { __mode = "k" }) :: any

------------------------------------------------------------------------------------------------
-- Streaks
------------------------------------------------------------------------------------------------

local function crown(session: Session, on: boolean)
	Publish.toastAll("Crown", { Name = session.Player.DisplayName, UserId = session.Player.UserId, On = on })
end

local function longer(session: Session)
	local player = session.Player
	session.Streak += 1
	local streak = session.Streak
	if table.find(STREAKS.Announce, streak) then
		Publish.toastAll("Streak", { Name = player.DisplayName, UserId = player.UserId, Count = streak })
		Progress.StreakReached:Fire(player, streak)
	end
	if streak == STREAKS.CrownAt then
		crown(session, true)
		if Private.counts() then
			Badges.give(player, "Crown")
			Titles.earn(player, "PaperCrown")
		end
	end
	Daily.count(player, "Streak", streak)
	if Private.counts() then
		Profiles.change(player, function(data)
			data.BestStreak = math.max(data.BestStreak, streak)
		end)
	end
end

-- Whoever ends a streak with a crown gets something for it.
function Progress.endStreak(session: Session, by: Player?)
	local streak = session.Streak
	session.Streak = 0
	if streak >= STREAKS.CrownAt then
		crown(session, false)
		if by and by ~= session.Player and Private.counts() then
			local bounty = math.min(STREAKS.BountyMax, STREAKS.BountyPer * streak)
			Profiles.give(by, { Pawns = bounty, Reason = "Bounty" })
		end
	end
end

------------------------------------------------------------------------------------------------
-- K.O.s
------------------------------------------------------------------------------------------------

local function withEverybody(data: Profiles.Data): boolean
	for _, character in Characters.all() do
		local own = data.Characters[character.Id]
		if not own or own.Knockouts == 0 then
			return false
		end
	end
	return true
end

local function shareOf(winner: Player, victim: number): number
	local people = beaten[winner] or {}
	beaten[winner] = people
	local times = people[victim] or {}
	people[victim] = times
	return Payout.share(times, os.clock(), Game.Xp)
end

-- A partner made of clockwork: tasks and a little pay, but no rank, no streak and nothing on the boards.
function Progress.partner(session: Session, character: string)
	local player = session.Player
	Daily.count(player, "Knockouts", 1)
	Daily.count(player, "Characters", 1, character)
	if Private.counts() then
		local share = shareOf(player, CLOCKWORK)
		Profiles.give(player, { Pawns = Game.Pawns.Partner * share, Xp = Game.Xp.Partner * share, Reason = "Partner" })
		Badges.give(player, "FirstKnockout")
	end
end

function Progress.knockout(session: Session, character: string, victim: Player)
	local player = session.Player
	Daily.count(player, "Knockouts", 1)
	Daily.count(player, "Characters", 1, character)
	session.Knockouts += 1
	longer(session)
	Look.refresh(player)
	if not Private.counts() then
		return
	end
	local share = shareOf(player, victim.UserId)
	Profiles.give(player, { Pawns = Game.Pawns.Knockout * share, Xp = Game.Xp.Knockout * share, Reason = "Knockout" })
	Badges.give(player, "FirstKnockout")
	if share < 1 then
		return -- again and again the same person: nothing that stays
	end
	Profiles.change(player, function(data)
		local before = Levels.rank(data.Knockouts, Game.Ranks)
		data.Knockouts += 1
		Profiles.character(data, character).Knockouts += 1
		local place, rank = Levels.rank(data.Knockouts, Game.Ranks)
		if place > before then
			Publish.toast(player, "Title", { Id = rank.Name, Name = rank.Name })
			Look.refresh(player)
		end
		if withEverybody(data) then
			Badges.give(player, "FullBoard")
		end
	end)
end

function Progress.assist(player: Player, victim: Player?)
	Daily.count(player, "Assists", 1)
	if victim and Private.counts() then
		Profiles.change(player, function(data)
			data.Assists += 1
		end)
		Profiles.give(player, { Pawns = Game.Pawns.Assist, Xp = Game.Xp.Assist, Reason = "Assist" })
	end
end

-- Somebody was knocked out in open play, by another player, a partner or the tram.
function Progress.fall(session: Session, character: string, by: Player?)
	session.Falls += 1
	Progress.endStreak(session, by)
	if Private.counts() then
		Profiles.change(session.Player, function(data)
			data.Falls += 1
			Profiles.character(data, character).Falls += 1
		end)
	end
end

------------------------------------------------------------------------------------------------
-- Other things that happen once
------------------------------------------------------------------------------------------------

-- Called once, by ProgressSystem.
function Progress.watch()
	Events.SceneStarted:Connect(function(name, cast)
		if name == "DoubleKingWalk" and #cast >= 2 and Private.counts() then
			for _, fighter in cast do
				if fighter.Player then
					Badges.give(fighter.Player, "DoubleKingWalk")
					Titles.earn(fighter.Player, "HalfPoint")
				end
			end
		end
	end)
	Events.SecretFound:Connect(function(player, id)
		local all = Config.Place.Secrets
		if not table.find(all, id) then
			return
		end
		Profiles.change(player, function(data)
			if table.find(data.Secrets, id) then
				return
			end
			table.insert(data.Secrets, id)
			Publish.toast(player, "Secret", { Id = id, Found = #data.Secrets, Of = #all })
			Profiles.give(player, { Pawns = Game.Pawns.Secret, Reason = "Secret" })
			if #data.Secrets >= #all then
				Badges.give(player, "Secrets")
				Titles.earn(player, "UnderTable")
			end
		end)
	end)
end

return Progress

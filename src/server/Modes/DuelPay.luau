--!strict
-- DuelPay: what a finished duel changes: rating, wins and losses, Pawns and XP, tasks and titles.

local Badges = require("./Badges")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Daily = require("./Daily")
local Duels = require("./Duels")
local Private = require("./Private")
local Profiles = require("./Profiles")
local Rating = require("@game/ReplicatedStorage/Shared/Core/Rating")
local Tasks = require("@game/ReplicatedStorage/Shared/Core/Tasks")
local Titles = require("./Titles")

type Duel = Duels.Duel
type Side = Duels.Side

local Game = Config.Game
local RULES = Game.Duel

-- The title for winning from far behind, for those who have one.
local COMEBACKS: { [string]: string } = { Polgar = "OutOfReach", Gukesh = "StillThere", Tal = "AllAccordingToPlan" }

local DuelPay = {}

-- How many rated duels these two have had today, from the first one's book.
local function timesToday(data: Profiles.Data, other: number): number
	local day = Tasks.day(DateTime.now().UnixTimestamp)
	if data.RatedToday.Day ~= day then
		data.RatedToday = { Day = day, With = {} }
	end
	return data.RatedToday.With[tostring(other)] or 0
end

-- Will a duel between these two change ratings?
function DuelPay.isRated(one: Player, other: Player): boolean
	local a, b = Profiles.of(one), Profiles.of(other)
	return a ~= nil
		and b ~= nil
		and Private.counts()
		and timesToday(a, other.UserId) < RULES.Rating.SamePlayerPerDay
		and timesToday(b, one.UserId) < RULES.Rating.SamePlayerPerDay
end

local function rate(duel: Duel, index: number, mine: Profiles.Data, theirs: number, other: Player)
	local side = duel.Sides[index]
	local score = if duel.Winner == nil then 0.5 elseif duel.Winner == index then 1 else 0
	local own = mine.Duels
	side.Change = Rating.change(own.Rating, theirs, score, own.Rated, RULES.Rating)
	own.Rating += side.Change :: number
	own.Rated += 1
	local with = mine.RatedToday.With
	with[tostring(other.UserId)] = (with[tostring(other.UserId)] or 0) + 1
end

local function titles(duel: Duel, index: number, player: Player)
	local side = duel.Sides[index]
	if duel.Winner == index then
		if side.Character == "Magnus" then
			Titles.deed(player, "Denim", 1)
		elseif side.Character == "Fischer" and duel.Score.Won[3 - index] == 0 then
			Titles.deed(player, "Ovation", 1)
		elseif COMEBACKS[side.Character] and duel.Sides[3 - index].Lead >= RULES.GiantHealth then
			Titles.deed(player, COMEBACKS[side.Character], 1)
		end
	elseif duel.Winner and side.LeadAs == "Gotham" and side.Lead >= RULES.AheadHealth then
		Titles.deed(player, "TotallyWinning", 1)
	end
end

-- At once and in one go, also when one of them is just leaving.
function DuelPay.settle(duel: Duel)
	local one, other = duel.Sides[1].Session, duel.Sides[2].Session
	if duel.Void then
		return
	end
	for index, side in duel.Sides do
		if side.Session then
			Daily.count(side.Session.Player, "Duels", 1)
		end
		side.Change = nil
	end
	if not one or not other or not Private.counts() then
		return -- against clockwork: practice
	end
	local a, b = Profiles.of(one.Player), Profiles.of(other.Player)
	if duel.Rated and a and b then
		local before = a.Duels.Rating
		rate(duel, 1, a, b.Duels.Rating, other.Player)
		rate(duel, 2, b, before, one.Player)
	end
	for index, session in { one, other } do
		local player, won = session.Player, duel.Winner == index
		Profiles.change(player, function(data)
			local field = if won then "Won" elseif duel.Winner then "Lost" else "Drawn"
			data.Duels[field] += 1
		end)
		-- The same two all day long: a tenth, as with K.O.s.
		local share = if duel.Rated then 1 else Game.Xp.SamePlayerRest
		Profiles.give(player, {
			Pawns = (if won then Game.Pawns.DuelWin else Game.Pawns.DuelLoss) * share,
			Xp = (if won then Game.Xp.DuelWin else Game.Xp.DuelLoss) * share,
			Reason = if won then "DuelWin" else "DuelLoss",
		})
		titles(duel, index, player)
		if won then
			Badges.give(player, "FirstDuel")
			Titles.earn(player, "Handshake")
		end
	end
end

-- A round won with almost nothing left.
function DuelPay.round(duel: Duel, winner: number)
	local side = duel.Sides[winner]
	local fighter, session = side.Fighter, side.Session
	if session and duel.Sides[3 - winner].Session and fighter and side.Character == "Witty" then
		if fighter.State.hp < RULES.LastHealth then
			Titles.deed(session.Player, "FullPieceDown", 1)
		end
	end
end

return DuelPay

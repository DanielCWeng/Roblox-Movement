--!strict
-- RosterSystem: the player list that everybody sees, sent when something in it has changed, at most once a second.
-- Owner: MODES.

local Bays = require("./Bays")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Duels = require("./Duels")
local Fighters = require("../Fight/Fighters")
local Levels = require("@game/ReplicatedStorage/Shared/Core/Levels")
local Profiles = require("./Profiles")
local Publish = require("./Publish")
local Sessions = require("./Sessions")

local Game = Config.Game

local function placeOf(session: Sessions.Session): string
	local fighter = Fighters.ofPlayer(session.Player)
	if Duels.isDuelling(session.Player) then
		return "Duel"
	elseif session.Phase == "Choosing" or session.Phase == "Loading" or session.Phase == "Title" then
		return "Choosing"
	elseif fighter and Bays.of(fighter) then
		return "Training"
	end
	return "Town"
end

local function rowOf(session: Sessions.Session): { [string]: any }
	local player = session.Player
	local data = Profiles.of(player)
	local _, rank = Levels.rank(if data then data.Knockouts else 0, Game.Ranks)
	return {
		UserId = player.UserId,
		Name = player.DisplayName,
		Character = session.Character,
		Knockouts = session.Knockouts,
		Falls = session.Falls,
		Streak = session.Streak,
		Rank = rank.Name,
		Title = if data then data.Title else "",
		Rating = if data then data.Duels.Rating else Game.Duel.Rating.Start,
		Place = placeOf(session),
	}
end

local ORDER = { "UserId", "Character", "Knockouts", "Falls", "Streak", "Rank", "Title", "Rating", "Place" }

return {
	Needs = { "JoinSystem" },
	start = function()
		local last = ""
		while true do
			local rows, words = {}, {}
			for _, session in Sessions.all() do
				table.insert(rows, rowOf(session))
			end
			table.sort(rows, function(a, b)
				return a.UserId < b.UserId
			end)
			for _, row in rows do
				for _, field in ORDER do
					table.insert(words, tostring(row[field]))
				end
			end
			local now = table.concat(words, "|")
			if now ~= last then
				last = now
				for player in Sessions.all() do
					Publish.set(player, "Players", rows)
				end
			end
			task.wait(Game.Roster.EverySeconds)
		end
	end,
}

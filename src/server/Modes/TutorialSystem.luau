--!strict
-- TutorialSystem: starts, skips and ends lessons, and pays for the first one. The lesson itself: Lesson.

local RunService = game:GetService("RunService")

local Asks = require("./Asks")
local Badges = require("./Badges")
local Blows = require("./Blows")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Events = require("../Events")
local Fighters = require("../Fight/Fighters")
local Lesson = require("./Lesson")
local Profiles = require("./Profiles")
local Publish = require("./Publish")
local Sessions = require("./Sessions")
local Town = require("./Town")

local function start(session: Sessions.Session)
	local player = session.Player
	local fighter = Fighters.ofPlayer(player)
	if session.Phase ~= "Playing" or not fighter or Town.isBusy(player) then
		return
	elseif not Town.isCalm(fighter) or Blows.withPlayers(fighter, Config.Game.Spawn.ChangeOutOfCombatSeconds) then
		-- A fight with clockwork may be left for the lesson: nobody is cheated of anything.
		Publish.refuse(player, "Not in the middle of a fight.")
	elseif not Lesson.start(session) then
		Publish.refuse(player, "All the kings are busy. Try again in a minute.")
	end
end

local function finish(player: Player)
	Lesson.stop(player)
	Profiles.change(player, function(data)
		if not data.TutorialDone then
			data.TutorialDone = true
			Profiles.give(player, { Pawns = Config.Game.Pawns.Tutorial, Reason = "Tutorial" })
			Badges.give(player, "Tutorial")
		end
	end)
end

return {
	Needs = { "JoinSystem", "SparringSystem", "KnockoutSystem" },
	init = function()
		Events.HitLanded:Connect(Lesson.blow)
		Events.Awakened:Connect(Lesson.awakened)
		Events.AirJumped:Connect(Lesson.airJumped)
		Sessions.Leaving:Connect(function(session)
			Lesson.stop(session.Player)
		end)
		Asks.on("Lesson", "Text", function(session, wish)
			local lesson = Lesson.of(session.Player)
			if wish == "Start" and not lesson then
				start(session)
			elseif wish == "Skip" and lesson then
				if Lesson.next(lesson) then
					finish(session.Player)
				end
			elseif wish == "Skip" then
				session.OfferedUntil = 0 -- "I know how this goes"
			elseif wish == "Stop" and lesson then
				Lesson.stop(session.Player)
			end
		end)
	end,
	start = function()
		RunService.Heartbeat:Connect(function(dt)
			for player, lesson in table.clone(Lesson.all()) do
				local state = Lesson.step(lesson, dt)
				if state == "Finished" then
					finish(player)
				elseif state == "Lost" then
					Lesson.stop(player)
					Publish.refuse(player, "The lesson is over. It's in the menu whenever you want it.")
				end
			end
		end)
	end,
}

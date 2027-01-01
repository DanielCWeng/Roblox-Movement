--!strict
--[[
	TutorialSystem: the answer to "Who do you want to play first?", and the lesson of every character, as often as somebody
	wants it: starts, skips and ends it, pays for the first one, and offers it once to whoever is new to a character. The lesson
	itself: Lesson. docs/v3/GAME.md, sections 3 and 8.
]]

local RunService = game:GetService("RunService")

local Asks = require("./Asks")
local Badges = require("./Badges")
local Blows = require("./Blows")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Events = require("../Events")
local Fighters = require("../Fight/Fighters")
local Figures = require("./Figures")
local Lesson = require("./Lesson")
local Place = require("../World/Place")
local Profiles = require("./Profiles")
local Publish = require("./Publish")
local Sessions = require("./Sessions")
local Town = require("./Town")

type Session = Sessions.Session

local RULES = Config.Game.Tutorial
local DONE, OFFERED = "Done", "Offered"

local starting: { [Player]: boolean } = {}
Town.Busy.LessonSoon = function(player)
	return starting[player] == true
end

local function isPlayable(id: string): boolean
	return Characters.has(id) and Characters.get(id).Order ~= nil
end

local function note(player: Player, id: string, how: string)
	Profiles.change(player, function(data)
		if data.Lessons[id] ~= DONE then
			data.Lessons[id] = how
		end
	end)
end

local function become(session: Session, id: string)
	Sessions.setCharacter(session, id)
	Profiles.change(session.Player, function(data)
		data.LastCharacter = id
	end)
	note(session.Player, id, OFFERED)
end

-- May they leave what they are doing? A fight with clockwork may be left for the lesson: nobody is cheated of anything.
local function mayLeave(session: Session): boolean
	local player, phase = session.Player, session.Phase
	local fighter = Fighters.ofPlayer(player)
	if Town.isBusy(player) or not fighter then
		return false
	elseif phase == "Introduction" or phase == "KnockedOut" or fighter.State.dead then
		return true
	elseif phase ~= "Playing" and phase ~= "Choosing" then
		return false
	end
	return Town.isCalm(fighter) and not Blows.withPlayers(fighter, Config.Game.Spawn.ChangeOutOfCombatSeconds)
end

-- Where they go afterwards. nil: to the first partner; somebody new has nowhere to go back to.
local function homeOf(session: Session): CFrame?
	local fighter = Fighters.ofPlayer(session.Player)
	if session.Phase == "Introduction" then
		return nil
	elseif fighter and not fighter.State.dead then
		return Fighters.feet(fighter)
	end
	return Town.spawnPoint(session.Player)
end

local function learn(session: Session, id: string)
	local player = session.Player
	if not isPlayable(id) then
		return
	elseif not mayLeave(session) then
		if not Lesson.of(player) and not starting[player] then
			Publish.refuse(player, "You can't start the tutorial during a fight.")
		end
		return
	end
	starting[player] = true
	local home = homeOf(session)
	local waiting = Fighters.ofPlayer(player)
	if waiting then
		Fighters.protect(waiting, RULES.WaitForBoardSeconds + 1)
	end
	Lesson.ready(player)
	starting[player] = nil :: any
	if Sessions.of(player) ~= session then
		return
	end
	become(session, id)
	if Lesson.start(session, home) then
		Publish.set(player, "Knockout", nil)
		Sessions.setPhase(session, "Playing")
	else
		Lesson.release(player)
		Town.enter(session, home)
	end
end

-- Out into the town: back to where they were, or to somebody to fight with.
local function leave(player: Player)
	local lesson = Lesson.stop(player)
	local session = Sessions.of(player)
	if lesson and session == lesson.Session and session then
		Figures.take(session)
		session.Meter = lesson.Meter
		Town.enter(session, if lesson.Home then Place.freeSpot(lesson.Home) else Town.besidePartner())
	end
	Lesson.release(player)
end

local function finish(player: Player, lesson: Lesson.Lesson)
	local isOwn = lesson.Own >= #lesson.Steps * RULES.PayShare
	leave(player)
	note(player, lesson.Character, DONE)
	Profiles.change(player, function(data)
		if isOwn and not data.TutorialDone then
			data.TutorialDone = true
			Profiles.give(player, { Pawns = Config.Game.Pawns.Tutorial, Reason = "Tutorial" })
			Badges.give(player, "Tutorial")
		end
	end)
end

-- "Without a lesson": the first choice all the same.
local function justPlay(session: Session, id: string)
	if session.Phase == "Introduction" and isPlayable(id) and not starting[session.Player] then
		become(session, id)
		Town.enter(session, Town.firstSpot())
		Lesson.release(session.Player)
	end
end

-- One line, once for every character, and never to somebody who has already won with them.
local function offer(player: Player)
	local session, data, fighter = Sessions.of(player), Profiles.of(player), Fighters.ofPlayer(player)
	if not session or not data or not fighter or session.Phase ~= "Playing" or fighter.Arena ~= "Town" then
		return
	end
	local id = fighter.Character.Id
	local with = data.Characters[id]
	if not data.Lessons[id] and not (with and with.Knockouts > 0) then
		note(player, id, OFFERED)
		Publish.toast(player, "Offer", { Character = id })
	end
end

return {
	Needs = { "JoinSystem", "SparringSystem", "KnockoutSystem" },
	init = function()
		Events.HitLanded:Connect(Lesson.blow)
		Events.Awakened:Connect(Lesson.awakened)
		Events.FighterSpawned:Connect(function(fighter)
			if fighter.Player and fighter.Arena == "Town" then
				task.defer(offer, fighter.Player)
			end
		end)
		Sessions.Leaving:Connect(function(session)
			Lesson.stop(session.Player)
			Lesson.release(session.Player)
		end)
		Asks.on("Learn", "Text", learn)
		Asks.on("JustPlay", "Text", justPlay)
		Asks.on("Lesson", "Text", function(session, wish)
			if wish == "Next" then
				Lesson.skip(session.Player)
			elseif wish == "Stop" and Lesson.of(session.Player) then
				leave(session.Player)
			end
		end)
	end,
	start = function()
		RunService.Heartbeat:Connect(function(dt)
			for player, lesson in table.clone(Lesson.all()) do
				if Lesson.step(lesson, dt) then
					finish(player, lesson)
				end
			end
		end)
	end,
}

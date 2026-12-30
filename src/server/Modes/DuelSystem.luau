--!strict
-- DuelSystem: connects duels with the fight and with what players ask for. Owner: MODES.

local Players = game:GetService("Players")

local Asks = require("./Asks")
local Bays = require("./Bays")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local DuelRequests = require("./DuelRequests")
local DuelRun = require("./DuelRun")
local Duels = require("./Duels")
local Events = require("../Events")
local FightTypes = require("../Fight/FightTypes")
local Fighters = require("../Fight/Fighters")
local Publish = require("./Publish")
local Rules = require("../Fight/Rules")
local Sessions = require("./Sessions")
local Tell = require("../Fight/Tell")
local Titles = require("./Titles")

local LONG_LEFT = 60 -- "Thirty Minutes, Please": awake with this much on the clock
local STEP_SECONDS = 0.2

local function awakened(fighter: FightTypes.Fighter)
	local player = fighter.Player
	if player and fighter.Character.Id == "Hikaru" then
		local duel = Duels.of(player)
		if
			duel
			and duel.Sides[1].Session
			and duel.Sides[2].Session
			and duel.Stage == "Fighting"
			and not duel.SuddenDeath
		then
			if duel.EndsAt - Tell.now() >= LONG_LEFT then
				Titles.deed(player, "ThirtyMinutes", 1)
			end
		end
	end
end

local function mute(session: Sessions.Session, userId: number)
	if session.Muted[userId] then
		session.Muted[userId] = nil
	elseif Players:GetPlayerByUserId(userId) then
		session.Muted[userId] = true
	else
		return
	end
	local list = {}
	for id in session.Muted do
		table.insert(list, id)
	end
	Publish.set(session.Player, "Muted", list)
end

return {
	Needs = { "JoinSystem", "SparringSystem" },
	init = function()
		Rules.DecidesDuel = DuelRun.decides
		Events.KnockedOut:Connect(DuelRun.fell)
		Events.Awakened:Connect(awakened)
		Sessions.Leaving:Connect(function(session)
			DuelRequests.left(session)
			local duel, side = Duels.of(session.Player)
			if duel then
				DuelRun.left(duel, side)
			end
		end)

		Asks.on("Duel", "Number", DuelRequests.ask)
		Asks.on("DuelAnswer", "Flag", DuelRequests.answer)
		Asks.on("DuelCancel", "None", DuelRequests.cancel)
		Asks.on("DuelRematch", "Flag", function(session, yes)
			local duel, side = Duels.of(session.Player)
			if duel then
				DuelRun.rematch(duel, side, yes)
			end
		end)
		Asks.on("DuelPartner", "Text", function(session, difficulty)
			local fighter = Fighters.ofPlayer(session.Player)
			if fighter and Bays.of(fighter) and Config.Practice.Sparring.Difficulties[difficulty] then
				DuelRequests.partner(session, difficulty, Bays.characterFor(session.Player))
			end
		end)
		Asks.on("Mute", "Number", mute)
	end,
	start = function()
		while true do
			task.wait(STEP_SECONDS)
			DuelRequests.step()
		end
	end,
}

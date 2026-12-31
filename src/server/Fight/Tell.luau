--!strict
--[[
	Tell: who hears about what. Everything the fight says to clients goes through here, so that nobody
	else has to think about distance, arenas and people who are only watching.
]]

local Players = game:GetService("Players")

local FightTypes = require("./FightTypes")
local Messages = require("@game/ReplicatedStorage/Shared/Messages")
local Net = require("@game/ReplicatedStorage/Shared/Net")

type Fighter = FightTypes.Fighter

local NEAR_STUDS = 250

local Tell = {}

-- Filled by Fighters: everybody in the fight, by id.
Tell.Everybody = {} :: { [number]: Fighter }

-- Everybody's own time, kept by Fighters. Ask Fighters.time; this is for the modules that Fighters itself needs.
Tell.Times = {} :: { [Fighter]: number }

function Tell.timeOf(fighter: Fighter): number
	return Tell.Times[fighter] or 0
end

-- Somebody without a body of their own who looks at a fighter: Modes/Watch writes it.
Tell.Watching = {} :: { [Player]: Fighter }

local function ofPlayer(player: Player): Fighter?
	for _, fighter in Tell.Everybody do
		if fighter.Player == player then
			return fighter
		end
	end
	return nil
end

-- Every player who can see this fighter: same arena, within 250 studs. Whoever has no body yet sees the town.
function Tell.audience(fighter: Fighter, studs: number?): { Player }
	local found = {}
	local reach = studs or NEAR_STUDS
	for _, player in Players:GetPlayers() do
		local eyes = Tell.Watching[player] or ofPlayer(player)
		if
			player == fighter.Player
			or (not eyes and fighter.Arena == "Town")
			or (
				eyes
				and eyes.Arena == fighter.Arena
				and (eyes.Root.Position - fighter.Root.Position).Magnitude <= reach
			)
		then
			table.insert(found, player)
		end
	end
	return found
end

function Tell.near(fighter: Fighter, message: Messages.Fight)
	Net.tell("Fight", Tell.audience(fighter), message)
end

-- These two say whose body is meant, because the player may not have it yet, see client/Control/OwnMail.
function Tell.body(fighter: Fighter, message: Messages.Body)
	if fighter.Player then
		(message :: any).Fighter = fighter.Id
		Net.tell("Body", { fighter.Player }, message)
	end
end

function Tell.vitals(fighter: Fighter, message: Messages.Vitals)
	if fighter.Player then
		(message :: any).Fighter = fighter.Id
		Net.tell("Vitals", { fighter.Player }, message)
	end
end

-- "Now" for every message: the clock that all machines share.
function Tell.now(): number
	return workspace:GetServerTimeNow()
end

Players.PlayerRemoving:Connect(function(player)
	Tell.Watching[player] = nil
end)

return Tell

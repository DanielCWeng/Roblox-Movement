--!strict
--[[
	JoinSystem: from joining to standing on the map, and back there after a K.O. Owner: MODES.
	For now: everybody becomes the first character at a spawn point, again and again, so that the fight can be worked on.
]]

local Players = game:GetService("Players")

local Config = require("@game/ReplicatedStorage/Shared/Config")
local Events = require("../Events")
local Fighters = require("../Fight/Fighters")
local Place = require("../World/Place")

local function spawnPlayer(player: Player)
	local others = {}
	for _, fighter in Fighters.all() do
		table.insert(others, fighter.Root.Position)
	end
	Fighters.spawn({
		Player = player,
		Character = Config.Game.Spawn.FirstCharacter,
		At = Place.spawnPoint(others),
		SafeSeconds = Config.Game.Spawn.SafeSeconds,
	})
end

return {
	Needs = { "PlaceSystem", "FightSystem" },
	init = function()
		Players.CharacterAutoLoads = false
	end,
	start = function()
		Events.KnockedOut:Connect(function(victim)
			local player = victim.Player
			if player then
				task.wait(Config.Game.Spawn.RespawnSeconds)
				if player.Parent then
					spawnPlayer(player)
				end
			end
		end)
		Players.PlayerAdded:Connect(spawnPlayer)
		for _, player in Players:GetPlayers() do
			task.spawn(spawnPlayer, player)
		end
	end,
}

--[[
	Broadcast: sends combat events to clients. Every event is a table with a `Type` field.
	Clients route them in src/client/Net/ClientBus.luau.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared.Net)

local Broadcast = {}

function Broadcast.all(event: { [string]: any })
	Net.get("Combat"):FireAllClients(event)
end

function Broadcast.to(player: Player?, event: { [string]: any })
	if player and player.Parent == Players then
		Net.get("Combat"):FireClient(player, event)
	end
end

-- Annotation pop-up ("!!", "!", "?!", "?", "??") above a model.
function Broadcast.annotate(model: Model, kind: string)
	Broadcast.all({ Type = "Annotation", Model = model, Kind = kind })
end

-- Voice line / sound slot from Config.Sounds, played at a model (or globally if nil).
function Broadcast.sound(slot: string, model: Model?)
	Broadcast.all({ Type = "Sound", Slot = slot, Model = model })
end

return Broadcast

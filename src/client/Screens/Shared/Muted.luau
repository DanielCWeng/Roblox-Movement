--!strict
--[[
	Muted: players whose duel requests one doesn't want to see. For this visit only; for good there is a setting. The server
	keeps the list and passes nothing on from them.
]]

local ClientState = require("../../Modes/ClientState")

local Muted = {}

local wanted: { [number]: boolean } = {} -- pressed, and the server hasn't said so yet

ClientState.Changed:Connect(function(field)
	if field == "Muted" then
		table.clear(wanted)
	end
end)

function Muted.is(userId: number): boolean
	if wanted[userId] ~= nil then
		return wanted[userId]
	end
	local list: { number } = (ClientState.State :: any).Muted or {}
	return table.find(list, userId) ~= nil
end

function Muted.toggle(userId: number)
	wanted[userId] = not Muted.is(userId)
	ClientState.ask("Mute", userId)
end

return Muted

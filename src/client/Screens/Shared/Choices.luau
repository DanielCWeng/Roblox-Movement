--!strict
--[[
	Choices: the player changes a setting. It counts here at once; the server, which saves it, hears of it when the player
	has stopped moving the slider.
]]

local ClientState = require("../../Modes/ClientState")
local HttpService = game:GetService("HttpService")
local Settings = require("../../Modes/Settings")

local QUIET_SECONDS = 0.4

local Choices = {}

local latest: { [string]: number } = {}

function Choices.set(id: string, value: any)
	Settings.set(id, value)
	local ticket = (latest[id] or 0) + 1
	latest[id] = ticket
	task.delay(QUIET_SECONDS, function()
		if latest[id] == ticket then
			ClientState.ask("Setting", `{id}={HttpService:JSONEncode(Settings.get(id))}`)
		end
	end)
end

-- Moved a touch button: x and y in thousandths of the safe area. The server keeps each one by itself.
function Choices.place(button: string, x: number, y: number)
	local places = table.clone(Settings.get("ButtonPlaces"))
	places[button] = { x, y }
	Settings.set("ButtonPlaces", places)
	ClientState.ask("ButtonPlace", `{button}:{x}:{y}`)
end

return Choices

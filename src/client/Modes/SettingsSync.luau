--!strict
--[[
	SettingsSync: what is changed in Settings goes to the server to be saved, and comes back from there on the next visit.
	Owner: MODES. A slider changes sixty times a second; only the last value counts, and at most two messages a second go out.
]]

local HttpService = game:GetService("HttpService")

local ClientState = require("./ClientState")
local List = require("@game/ReplicatedStorage/Shared/Config/Settings")
local SettingValue = require("@game/ReplicatedStorage/Shared/Core/SettingValue")
local Settings = require("./Settings")

local SEND_SECONDS = 0.5
local BUTTONS = "ButtonPlaces"

local SettingsSync = {}

local waiting: { string } = {} -- messages to send, by name; each at most once
local isLoading = false
local savedPlaces: { [string]: { number } } = {}

local function queue(message: string)
	if not table.find(waiting, message) then
		table.insert(waiting, message)
	end
end

local function changed(id: string)
	if isLoading then
		return
	elseif id ~= BUTTONS then
		queue(id)
		return
	end
	-- One message has 64 characters, so buttons go one at a time.
	local places = Settings.get(BUTTONS) :: { [string]: { number } }
	if next(places) == nil then
		for i = #waiting, 1, -1 do
			if string.sub(waiting[i], 1, 1) == ":" then
				table.remove(waiting, i)
			end
		end
		savedPlaces = {}
		queue(":")
		return
	end
	for button, at in places do
		local old = savedPlaces[button]
		if not old or old[1] ~= at[1] or old[2] ~= at[2] then
			savedPlaces[button] = { at[1], at[2] }
			queue(`:{button}`)
		end
	end
end

local function send(message: string)
	if message == ":" then
		ClientState.ask("ButtonPlace", "")
	elseif string.sub(message, 1, 1) == ":" then
		local button = string.sub(message, 2)
		local at = savedPlaces[button]
		if at then
			ClientState.ask("ButtonPlace", `{button}:{math.round(at[1])}:{math.round(at[2])}`)
		end
	else
		ClientState.ask("Setting", `{message}={HttpService:JSONEncode(Settings.get(message))}`)
	end
end

-- What was saved. Anything the player has already changed in this visit stays as it is.
function SettingsSync.load(saved: { [string]: any })
	isLoading = true
	for _, setting in List do
		local value = SettingValue.check(setting :: any, saved[setting.Id])
		if value ~= nil and not table.find(waiting, setting.Id) then
			Settings.set(setting.Id, value)
		end
	end
	savedPlaces = table.clone(Settings.get(BUTTONS))
	isLoading = false
end

-- Never returns. Called once, by ModesSystem.
function SettingsSync.run()
	Settings.Changed:Connect(changed)
	while true do
		task.wait(SEND_SECONDS)
		if waiting[1] then
			send(table.remove(waiting, 1) :: string)
		end
	end
end

return SettingsSync

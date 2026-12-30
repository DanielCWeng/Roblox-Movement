--!strict
--[[
	SavedSettings: a player's settings, as text from the client, checked and kept in the profile. Owner: MODES. The client
	applies them by itself; the server only needs a few: cutscenes, duel requests.
]]

local HttpService = game:GetService("HttpService")

local Config = require("@game/ReplicatedStorage/Shared/Config")
local Profiles = require("./Profiles")
local SettingValue = require("@game/ReplicatedStorage/Shared/Core/SettingValue")

local SavedSettings = {}

local byId: { [string]: SettingValue.Setting } = {}
for _, setting in Config.Settings do
	byId[setting.Id] = setting :: any
end

-- "Shake=0.5": the value as JSON.
function SavedSettings.set(player: Player, text: string)
	local id, json = string.match(text, "^(%w+)=(.+)$")
	local setting = id and byId[id]
	if not setting or not json then
		return
	end
	local ok, value = pcall(HttpService.JSONDecode, HttpService, json)
	local checked = if ok then SettingValue.check(setting, value) else nil
	if checked ~= nil then
		Profiles.change(player, function(data)
			data.Settings[id :: string] = checked
		end)
	end
end

-- "M1:850:720", in thousandths; "" puts all buttons back where they were.
function SavedSettings.setButton(player: Player, text: string)
	Profiles.change(player, function(data)
		local places = if text == "" then {} else table.clone(data.Settings.ButtonPlaces or {})
		if text ~= "" then
			local button, x, y = string.match(text, "^(%w+):(%d+):(%d+)$")
			if not button then
				return
			end
			places[button] = { tonumber(x), tonumber(y) }
		end
		local checked = SettingValue.check(byId.ButtonPlaces, places)
		if checked then
			data.Settings.ButtonPlaces = checked
		end
	end)
end

function SavedSettings.get(player: Player, id: string): any
	local data = Profiles.of(player)
	local value = if data then data.Settings[id] else nil
	return if value == nil then byId[id].Default else value
end

-- What the client starts with. Values that have become invalid since they were saved are left out.
function SavedSettings.page(data: Profiles.Data): { [string]: any }
	local page = {}
	for id, value in data.Settings do
		if byId[id] and SettingValue.check(byId[id], value) ~= nil then
			page[id] = value
		end
	end
	return page
end

return SavedSettings

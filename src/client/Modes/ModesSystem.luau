--!strict
--[[
	ModesSystem: fills ClientState with what the server says, and tells the server when there is a picture. Owner: MODES.
]]

local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")

local Bodies = require("../Bodies")
local ClientState = require("./ClientState")
local Input = require("../Control/Input")
local Net = require("@game/ReplicatedStorage/Shared/Net")
local SettingsSync = require("./SettingsSync")

local LONGEST_LOADING = 8 -- seconds; then in with what is there
local PICTURES = 3 -- frames after the body has arrived
local RESET_TRIES = 20

-- The server doesn't know which keys somebody has: "{Awaken}" in a tip becomes "G", "D-pad down" or, on touch, "Awaken".
local function withKeys(text: string): string
	return (
		string.gsub(text, "{(%a+)}", function(button)
			local label = Input.label(button)
			return if label ~= "" then label else button
		end)
	)
end

local function heard(message: any)
	if message.Toast then
		ClientState.Toast:Fire(message.Toast, message.Data)
		return
	end
	local value = message.Value
	if message.Field == "Settings" then
		SettingsSync.load(value)
		return
	elseif message.Field == "Knockout" and value and value.Tip then
		value.Tip = withKeys(value.Tip)
	end
	ClientState.set(message.Field, value)
end

local function waitForPicture()
	local since = os.clock()
	while not Bodies.mine() and os.clock() - since < LONGEST_LOADING do
		RunService.Heartbeat:Wait()
	end
	for _ = 1, PICTURES do
		RunService.Heartbeat:Wait()
	end
end

-- Roblox's own reset button would do nothing here: health is ours. It gives up instead, like laying down the king.
local function takeResetButton()
	local pressed = Instance.new("BindableEvent")
	pressed.Event:Connect(function()
		ClientState.ask("Reset")
	end)
	for _ = 1, RESET_TRIES do -- Roblox registers it a little after we start
		if pcall(StarterGui.SetCore, StarterGui, "ResetButtonCallback", pressed) then
			return
		end
		task.wait(0.5)
	end
end

return {
	Needs = { "BodiesSystem" },
	init = function()
		Net.listen("Mode", heard)
	end,
	start = function()
		task.spawn(SettingsSync.run)
		task.spawn(takeResetButton)
		waitForPicture()
		ClientState.ask("Ready")
	end,
}

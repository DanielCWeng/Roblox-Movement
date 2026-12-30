--!strict
--[[
	PromptSystem: shows the prompts of the map as cards and answers those that only matter to this player. Owner: MAP.
	The server makes the prompts (server/World/Prompts) and decides about everything that matters to others.
]]

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")

local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local Events = require("../Events")
local Hands = require("./Hands")
local Names = require("@game/ReplicatedStorage/Shared/Names")
local Overlook = require("./Overlook")
local PromptCard = require("./PromptCard")
local Sounds = require("../Sound/Sounds")

local KEYS: { [Enum.ProximityPromptInputType]: string } = {
	[Enum.ProximityPromptInputType.Keyboard] = "E",
	[Enum.ProximityPromptInputType.Gamepad] = "L3",
	[Enum.ProximityPromptInputType.Touch] = "",
}
-- Kinds nobody on the server answers.
local OURS: { [string]: boolean } = { Bust = true, Bay = true, Telescope = true }

local gui: ScreenGui

local function allowed(prompt: ProximityPrompt): boolean
	local owner = prompt:GetAttribute("For")
	if owner and owner ~= Players.LocalPlayer.UserId then
		return false
	end
	return not OURS[prompt.Name] or Hands.answer(prompt.Name) ~= nil
end

local function check(prompt: Instance)
	if prompt:IsA("ProximityPrompt") and prompt.Style == Enum.ProximityPromptStyle.Custom then
		prompt.Enabled = allowed(prompt)
	end
end

local function checkAll()
	for _, part in CollectionService:GetTagged("Interest") do
		for _, item in part:GetChildren() do
			check(item)
		end
	end
end

local function shown(prompt: ProximityPrompt, input: Enum.ProximityPromptInputType)
	if prompt.Style ~= Enum.ProximityPromptStyle.Custom then
		return
	elseif not allowed(prompt) then
		prompt.Enabled = false
		return
	end
	local card = PromptCard.make(prompt, KEYS[input] or "E")
	card.Gui.Parent = gui
	card.Button.InputBegan:Connect(function(touch)
		if
			touch.UserInputType == Enum.UserInputType.Touch
			or touch.UserInputType == Enum.UserInputType.MouseButton1
		then
			prompt:InputHoldBegin()
		end
	end)
	card.Button.InputEnded:Connect(function(touch)
		if
			touch.UserInputType == Enum.UserInputType.Touch
			or touch.UserInputType == Enum.UserInputType.MouseButton1
		then
			prompt:InputHoldEnd()
		end
	end)
	local began = prompt.PromptButtonHoldBegan:Connect(function()
		card.Fill(1, prompt.HoldDuration)
	end)
	local ended = prompt.PromptButtonHoldEnded:Connect(function()
		card.Fill(0, 0.15)
	end)
	prompt.PromptHidden:Once(function()
		began:Disconnect()
		ended:Disconnect()
		card.Gui:Destroy()
	end)
end

local function triggered(prompt: ProximityPrompt)
	Sounds.play("BoardClack", nil, { Volume = 0.4, Group = "Interface" })
	local answer = if OURS[prompt.Name] then Hands.answer(prompt.Name) else nil
	if answer then
		answer(prompt.Parent :: BasePart)
	end
end

-- Until the interface has a page for it, a bust introduces itself.
local function introduce(part: BasePart)
	local character = Characters.get(part:GetAttribute("Character") :: string)
	Events.Said:Fire(nil, `{Names.text(character.Name :: any)}: {Names.text(character.Tagline)}`, 4)
end

return {
	init = function()
		Hands.Changed = checkAll
		Hands.on("Telescope", Overlook.start)
		Hands.on("Bust", introduce)
	end,
	start = function()
		gui = Instance.new("ScreenGui")
		gui.Name = "Prompts"
		gui.ResetOnSpawn = false
		gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
		ProximityPromptService.PromptShown:Connect(shown)
		ProximityPromptService.PromptTriggered:Connect(triggered)
		checkAll()
	end,
}

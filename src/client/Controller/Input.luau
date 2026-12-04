--[[
	Input: keyboard/mouse bindings from Config.Keybinds, battlegrounds-style:
	  Left click = M1 (hold to keep chaining)   F = block (hold; tap for parry)   Q = dash (+ W/A/S/D for direction;
	  while knocked down: ragdoll escape)   1 / 2 / 3 / 4 = skills   R = special (Takeback)
	  G = awakening (at "M1"; while awakened: the domain)   M = dummy menu   P = debug overlay
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage:WaitForChild("Shared").Config)

local ActionController = require(script.Parent.ActionController)

local Input = {}

local toggles: { [string]: () -> () } = {}
local m1Held = false
local lastM1Send = 0
local M1_REPEAT_SECONDS = 1 / 20

function Input.onToggle(name: string, fn: () -> ())
	toggles[name] = fn
end

local function matches(input: InputObject, bind: string): boolean
	if bind == "MouseButton1" then
		return input.UserInputType == Enum.UserInputType.MouseButton1
	end
	return input.KeyCode.Name == bind
end

function Input.init()
	local K = Config.Keybinds
	UserInputService.InputBegan:Connect(function(input, processed)
		if processed then
			return
		end
		if matches(input, K.M1) then
			m1Held = true
			lastM1Send = os.clock()
			ActionController.m1()
		elseif matches(input, K.Block) then
			ActionController.block(true)
		elseif matches(input, K.Dash) then
			ActionController.dash()
		elseif matches(input, K.Skill1) then
			ActionController.skill("Skill1")
		elseif matches(input, K.Skill2) then
			ActionController.skill("Skill2")
		elseif matches(input, K.Skill3) then
			ActionController.skill("Skill3")
		elseif matches(input, K.Skill4) then
			ActionController.skill("Skill4")
		elseif matches(input, K.Special) then
			ActionController.special()
		elseif matches(input, K.Awakening) then
			ActionController.awaken()
		elseif matches(input, K.ToggleDummyMenu) and toggles.DummyMenu then
			toggles.DummyMenu()
		elseif matches(input, K.ToggleDebug) and toggles.Debug then
			toggles.Debug()
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if matches(input, K.M1) then
			m1Held = false
		elseif matches(input, K.Block) then
			ActionController.block(false)
		end
	end)
	-- Holding M1 keeps the string going.
	RunService.RenderStepped:Connect(function()
		if m1Held and Config.M1.HoldToChain and not ActionController.isBusy() and os.clock() - lastM1Send >= M1_REPEAT_SECONDS then
			lastM1Send = os.clock()
			ActionController.m1()
		end
	end)
end

return Input

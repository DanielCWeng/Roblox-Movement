--[[
	Client entry point. Starts every client system in dependency order.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Net = require(Shared.Net)
local CombatClock = require(Shared.CombatClock)

local Client = script.Parent
local ClientBus = require(Client.ClientBus)
local AnimPlayer = require(Client.Animation.AnimPlayer)
local Shake = require(Client.Effects.Shake)
local Sound = require(Client.Effects.Sound)
local Afterimage = require(Client.Effects.Afterimage)
local Impact = require(Client.Effects.Impact)
local SlowMoFx = require(Client.Effects.SlowMoFx)
local MatchEffects = require(Client.Effects.MatchEffects)
local MoveVisuals = require(Client.Visuals.MoveVisuals)
local Movement = require(Client.Controller.Movement)
local ActionController = require(Client.Controller.ActionController)
local Input = require(Client.Controller.Input)
local FighterWatcher = require(Client.FighterWatcher)
local CutscenePlayer = require(Client.Cutscene.CutscenePlayer)
local HUD = require(Client.UI.HUD)
local DummyDisplay = require(Client.UI.DummyDisplay)
local DummyMenu = require(Client.UI.DummyMenu)
local DebugOverlay = require(Client.UI.DebugOverlay)

Net.init()
CombatClock.init()

-- The server tells us whether the developer tools are allowed; give it a moment to replicate.
local player = Players.LocalPlayer
local waited = 0
while player:GetAttribute("DebugAllowed") == nil and waited < 5 do
	waited += task.wait(0.1)
end
ClientBus.init()

AnimPlayer.init()
Shake.init()
Sound.init()
Afterimage.init()
Impact.init()
SlowMoFx.init()
CutscenePlayer.init()
MoveVisuals.init(Client.Visuals)
Movement.init()
ActionController.init()
Input.init()
FighterWatcher.init()
HUD.init()
DummyDisplay.init()
DummyMenu.init()
DebugOverlay.init(Config.Debug.ShowOverlayOnStart)
MatchEffects.init()
ActionController.onToast = MatchEffects.toast

DummyMenu.onDebugToggle = DebugOverlay.setVisible
Input.onToggle("DummyMenu", DummyMenu.toggle)
Input.onToggle("Debug", function()
	DummyMenu.setDebugVisible(not DummyMenu.debugVisible)
end)

print("[ChessShenanigans] client ready")

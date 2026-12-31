--!strict
--[[
	CameraSystem: our camera's one step per frame, right after Roblox's. It also gives blows their weight:
	the shake and the push of the view that belong to a Hit message.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Camera = require("./Camera")
local ClientTypes = require("../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Events = require("../Events")
local FirstPerson = require("./FirstPerson")
local Movement = require("../Control/Movement")
local Net = require("@game/ReplicatedStorage/Shared/Net")
local ShiftLock = require("../Control/ShiftLock")
local Shoulder = require("./Shoulder")

local Rules = Config.Feel.Camera
local KICK_SECONDS = 0.25

local body: ClientTypes.Body? = nil

local function step(dt: number)
	local focus, look = Camera.read()
	ShiftLock.step()
	local offset = Vector3.zero
	if focus then
		offset = Shoulder.step(body, focus, look, Camera.distance(), ShiftLock.isOn(), dt)
	end
	Camera.write(offset, Movement.isSprinting(), dt)
	FirstPerson.step(body, Camera.distance())
end

local SOFTER = { Tiny = "Tiny", Light = "Light", Medium = "Light", Heavy = "Medium" } -- a blow that was blocked

local function hit(message: any)
	local mine = body ~= nil and (message.Attacker == body.Id or message.Victim == body.Id)
	local outcome = message.Outcome
	if outcome == "Dodged" then
		return
	end
	local kind = message.Shake or "Tiny"
	if outcome == "Parried" or outcome == "GuardBreak" then
		kind = "Light"
	elseif outcome == "Blocked" then
		kind = (SOFTER :: any)[kind] or "Tiny"
	end
	Camera.shake(kind, message.At, mine)
	if mine and outcome == "Hit" and (kind == "Heavy" or kind == "Medium") then
		Camera.kick(Rules.HeavyHitFov)
	end
end

return {
	Needs = { "BodiesSystem" },
	init = function()
		Events.LocalBodyChanged:Connect(function(own)
			body = own
			if own then
				local camera = workspace.CurrentCamera
				camera.CameraSubject = own.Humanoid
				Camera.turn(own.Root.CFrame.LookVector)
			end
		end)
		Movement.JumpedAgain:Connect(function()
			Shoulder.leap()
			Camera.kick(Config.Feel.Jump.Air.Fov, KICK_SECONDS)
		end)
		Net.listen("Fight", function(message: any)
			if message.Kind == "Hit" then
				hit(message)
			end
		end)
	end,
	start = function()
		local player = Players.LocalPlayer
		player.CameraMinZoomDistance = Rules.MinDistance
		player.CameraMaxZoomDistance = Rules.MaxDistance
		RunService:BindToRenderStep("ViewBefore", Enum.RenderPriority.Camera.Value - 1, Camera.before)
		RunService:BindToRenderStep("View", Enum.RenderPriority.Camera.Value + 1, step)
	end,
}

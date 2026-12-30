--!strict
--[[
	ControlSystem: the order in which the parts of Control run. Owner: CORE_FEEL.

	Drawing: Roblox's controls and camera first, then our camera (View/CameraSystem, Camera + 1), then we: clocks, what the
	server said, presses, feet, direction. So everything decided in a frame uses the camera of that same frame.
	Physics: Motion moves the body in PreSimulation.
]]

local RunService = game:GetService("RunService")

local Bodies = require("../Bodies")
local Clocks = require("./Clocks")
local Events = require("../Events")
local Facing = require("./Facing")
local Input = require("./Input")
local LockOn = require("./LockOn")
local Motion = require("./Motion")
local Movement = require("./Movement")
local Own = require("./Own")
local Predict = require("./Predict")
local Settings = require("../Modes/Settings")
local ShiftLock = require("./ShiftLock")
local Stunts = require("./Stunts")
local Vibration = require("./Vibration")

local function become(body: any)
	Own.become(body)
	Motion.become(body)
	Movement.become(body)
	Facing.become(body)
	Predict.become()
	LockOn.release()
end

local function frame(dt: number)
	Clocks.step(dt, Bodies.all())
	LockOn.step(dt)
	Predict.step()
	Movement.step(dt)
	Facing.step(dt)
	Stunts.step()
end

return {
	Needs = { "BodiesSystem" },
	init = function()
		Clocks.listen()
		Own.listen()
		Motion.listen()
		Predict.listen()
		Vibration.listen()
		Motion.Placed:Connect(Facing.adopt)
		Events.LocalBodyChanged:Connect(become)
		Settings.watch("ShiftLock", ShiftLock.set)
	end,
	start = function()
		Input.listen()
		RunService:BindToRenderStep("Control", Enum.RenderPriority.Camera.Value + 2, frame)
		RunService.PreSimulation:Connect(function(dt)
			Motion.step(dt, Movement.walking())
		end)
	end,
}

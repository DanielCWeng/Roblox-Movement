--!strict
-- AnimatorSystem: moves everybody's joints once a frame, after the bodies' own movement. Owner: CORE_KIT.

local RunService = game:GetService("RunService")

local Animator = require("./Animator")
local Bodies = require("../Bodies")
local Events = require("../Events")
local Overlay = require("../Control/Overlay")

return {
	start = function()
		Events.BodyRemoved:Connect(Animator.forget)
		RunService.PreSimulation:Connect(function(dt)
			Animator.step(dt)
			for _, body in Bodies.all() do
				Overlay.apply(body, dt) -- falls, hitstop shake, other people's flights
			end
		end)
	end,
}

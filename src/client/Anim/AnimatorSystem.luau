--!strict
-- AnimatorSystem: moves everybody's joints once a frame, after the bodies' own movement. Owner: CORE_KIT.

local RunService = game:GetService("RunService")

local Animator = require("./Animator")
local Events = require("../Events")

return {
	start = function()
		Events.BodyRemoved:Connect(Animator.forget)
		RunService.PreSimulation:Connect(Animator.step)
	end,
}

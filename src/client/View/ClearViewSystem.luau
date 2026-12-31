--!strict
-- ClearViewSystem: ClearView and RivalRim, one step per frame, after the camera and everything that is drawn.

local RunService = game:GetService("RunService")

local Bodies = require("../Bodies")
local Camera = require("./Camera")
local ClearView = require("./ClearView")
local Events = require("../Events")
local RivalRim = require("./RivalRim")
local Rivals = require("../Moves/Rivals")

return {
	Needs = { "CameraSystem", "MovesSystem" },
	init = function()
		ClearView.watch(workspace:WaitForChild("Effects"))
		Events.BodyRemoved:Connect(function(body)
			Rivals.forget(body.Id)
			ClearView.forget(body.Id)
		end)
	end,
	start = function()
		RunService.PreRender:Connect(function(dt)
			local active = not Camera.isTaken() and Bodies.mine() ~= nil
			ClearView.step(dt, active)
			RivalRim.step(dt, active)
		end)
	end,
}

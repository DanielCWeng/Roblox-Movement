--!strict
-- ClearViewSystem: ClearView and RivalRim, one step per frame, after the camera and everything that is drawn.

local RunService = game:GetService("RunService")

local Bodies = require("../Bodies")
local Camera = require("./Camera")
local ClearView = require("./ClearView")
local Events = require("../Events")
local RivalRim = require("./RivalRim")
local Rivals = require("../Moves/Rivals")

-- A domain seen from outside is a dome in the middle of the town, and somebody may be fighting behind it. The rooms of
-- domains are left alone: they are places, not effects.
local function watchShell(room: Instance)
	if string.find(room.Name, "^Shell") then
		ClearView.watch(room)
	end
end

return {
	Needs = { "CameraSystem", "MovesSystem" },
	init = function()
		ClearView.watch(workspace:WaitForChild("Effects"))
		local domains = workspace:WaitForChild("Domains")
		domains.ChildAdded:Connect(watchShell)
		-- What a scene puts up on the map, for everybody who isn't in it: ScenePlayer makes a folder for each.
		workspace:WaitForChild("Scenes").ChildAdded:Connect(ClearView.watch)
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

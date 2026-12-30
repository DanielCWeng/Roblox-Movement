--!strict
--[[
	WatchCameraSystem: while one watches somebody, the camera circles around them instead. Owner: MODES. The server says whom
	(ClientState.State.Watching) and has the map around them sent here; zooming and turning stay with the player.
]]

local Bodies = require("../Bodies")
local Camera = require("../View/Camera")
local ClientState = require("./ClientState")
local Events = require("../Events")

local shown: number? = nil -- fighter id

local function look()
	local id = ClientState.State.Watching
	local body = if id then Bodies.get(id) else nil
	if not id then
		shown = nil -- one's own new body takes the camera back: View/CameraSystem
	elseif body and shown ~= id then
		shown = id
		workspace.CurrentCamera.CameraSubject = body.Humanoid
		Camera.turn(body.Root.CFrame.LookVector)
	end
end

return {
	Needs = { "BodiesSystem", "ModesSystem", "CameraSystem" },
	start = function()
		ClientState.Changed:Connect(function(field)
			if field == "Watching" then
				look()
			end
		end)
		Events.BodyAdded:Connect(look) -- they may still be on their way here
		look()
	end,
}

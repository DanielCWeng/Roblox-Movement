--!strict
--[[
	BodiesSystem: starts Bodies once the server's folder of fighters is there. Owner: CORE_KIT. And whoever is put somewhere
	else, into a domain or a scene, doesn't drag a ribbon from there to here.
]]

local Bodies = require("./Bodies")
local ClientTypes = require("./ClientTypes")
local RunService = game:GetService("RunService")

local ELSEWHERE = 60 -- studs in one frame: nobody has walked that

local places: { [ClientTypes.Body]: Vector3 } = setmetatable({}, { __mode = "k" }) :: any

local function clearTrails(model: Model)
	for _, item in model:GetDescendants() do
		if item:IsA("Trail") then
			item:Clear()
		end
	end
end

local function watchJumps()
	for _, body in Bodies.all() do
		local at, was = body.Root.Position, places[body]
		places[body] = at
		if was and (at - was).Magnitude > ELSEWHERE then
			clearTrails(body.Model)
		end
	end
end

return {
	start = function()
		Bodies.watch(workspace:WaitForChild("Fighters"))
		RunService.PreRender:Connect(watchJumps)
	end,
}

--!strict
--[[
	WarmUpSystem: loads what belongs to the characters (poses, effects, scenes, worlds) a little in each frame, before
	somebody needs it. Otherwise all of it is read in the frame in which a character is seen for the first time, and the game
	stops for a moment. Whoever is here comes first, then everybody else.
]]

local RunService = game:GetService("RunService")

local Events = require("./Events")
local PlugIns = require("./Characters")

local SECONDS = 0.002 -- of each frame, and then the module that is being read
local MOST = 3 -- modules in one frame

local waiting: { ModuleScript } = {} -- the last one is the next
local asked: { [string]: boolean } = {}

local function depthOf(item: Instance, top: Instance): number
	local depth = 0
	local at: Instance? = item
	while at and at ~= top do
		depth += 1
		at = at.Parent
	end
	return depth
end

-- Small pieces first: whatever is made of them has little left to do.
local function want(folder: Instance)
	if asked[folder.Name] then
		return
	end
	asked[folder.Name] = true
	local list: { ModuleScript } = {}
	for _, item in folder:GetDescendants() do
		if item:IsA("ModuleScript") then
			table.insert(list, item)
		end
	end
	table.sort(list, function(a, b)
		return depthOf(a, folder) < depthOf(b, folder)
	end)
	table.move(list, 1, #list, #waiting + 1, waiting)
end

local function step()
	local from = os.clock()
	for _ = 1, MOST do
		local module = table.remove(waiting)
		if module then
			pcall(require :: any, module) -- Characters.part says what is wrong with it, once it is needed
		end
		if os.clock() - from > SECONDS then
			break
		end
	end
end

return {
	start = function()
		local home = PlugIns.folder()
		for _, folder in home:GetChildren() do
			want(folder)
		end
		Events.BodyAdded:Connect(function(body)
			local folder = home:FindFirstChild(body.Character.Id)
			if folder and #waiting > 0 then
				asked[folder.Name] = nil -- once more, on top of everybody else's
				want(folder)
			end
		end)
		local link: RBXScriptConnection
		link = RunService.Heartbeat:Connect(function()
			step()
			if #waiting == 0 then
				link:Disconnect()
			end
		end)
	end,
}

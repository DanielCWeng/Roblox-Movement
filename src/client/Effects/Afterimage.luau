--[[
	Afterimage: the i-frame tell. While a character is invulnerable it leaves translucent ghost copies behind
	and its silhouette desaturates (Config.Afterimage). Every invulnerable window in the game shows this.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local CombatClock = require(Shared.CombatClock)
local Vec = require(Shared.Util.Vec)

local Afterimage = {}

local windows: { [Model]: { { from: number, to: number } } } = {}
local lastSpawn: { [Model]: number } = {}
local highlights: { [Model]: Highlight } = {}
local folder: Folder

-- Show the tell on `model` between two combat-clock times.
function Afterimage.window(model: Model, from: number, to: number)
	if to <= from then
		return
	end
	windows[model] = windows[model] or {}
	table.insert(windows[model], { from = from, to = to })
end

function Afterimage.clear(model: Model)
	windows[model] = nil
end

local function spawnGhost(model: Model)
	local A = Config.Afterimage
	local color = Vec.color(A.Color)
	for _, part in model:GetChildren() do
		if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" and part.Transparency < 1 then
			local ghost = part:Clone()
			for _, c in ghost:GetChildren() do
				c:Destroy()
			end
			ghost.Anchored = true
			ghost.CanCollide = false
			ghost.CanQuery = false
			ghost.CanTouch = false
			ghost.CastShadow = false
			ghost.Material = Enum.Material.Neon
			ghost.Color = color
			ghost.Transparency = A.StartTransparency
			ghost.CFrame = part.CFrame
			if ghost:IsA("MeshPart") then
				ghost.TextureID = ""
			end
			ghost.Parent = folder
			TweenService:Create(ghost, TweenInfo.new(A.FadeSeconds), { Transparency = 1 }):Play()
			task.delay(A.FadeSeconds + 0.05, function()
				ghost:Destroy()
			end)
		end
	end
end

local function setHighlight(model: Model, on: boolean)
	local h = highlights[model]
	if on and not h then
		local A = Config.Afterimage
		local nh = Instance.new("Highlight")
		nh.Name = "IFrameTell"
		nh.FillColor = Vec.color(A.DesaturateColor)
		nh.FillTransparency = A.DesaturateFillTransparency
		nh.OutlineColor = Vec.color(A.Color)
		nh.OutlineTransparency = 0.4
		nh.DepthMode = Enum.HighlightDepthMode.Occluded
		nh.Adornee = model
		nh.Parent = model
		highlights[model] = nh
	elseif not on and h then
		h:Destroy()
		highlights[model] = nil
	end
end

local function step()
	local now = CombatClock.now()
	local real = os.clock()
	for model, list in windows do
		if model.Parent == nil then
			windows[model] = nil
			setHighlight(model, false)
			continue
		end
		local active = false
		for i = #list, 1, -1 do
			local w = list[i]
			if now >= w.to then
				table.remove(list, i)
			elseif now >= w.from then
				active = true
			end
		end
		setHighlight(model, active)
		if active and real - (lastSpawn[model] or 0) >= Config.Afterimage.SpawnIntervalSeconds then
			lastSpawn[model] = real
			spawnGhost(model)
		end
		if #list == 0 then
			windows[model] = nil
			setHighlight(model, false)
		end
	end
end

function Afterimage.init()
	folder = Instance.new("Folder")
	folder.Name = "Afterimages"
	folder.Parent = workspace
	RunService.RenderStepped:Connect(step)
end

return Afterimage

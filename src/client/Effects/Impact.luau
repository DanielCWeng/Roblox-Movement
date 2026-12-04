--[[
	Impact: hit sparks, the chessboard-square shockwave, FOV punch and screen flashes.
	Palette: gold, black and white (docs/mvp.md section 7).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Vec = require(Shared.Util.Vec)

local Impact = {}

local folder: Folder
local flashFrame: Frame

local GOLD = Vec.color(Config.Arena.Gold)
local WHITE = Vec.color(Config.Arena.White)
local BLACK = Vec.color(Config.Arena.Black)

local function tempPart(props: { [string]: any }): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	for k, v in props do
		(p :: any)[k] = v
	end
	p.Parent = folder
	return p
end

-- Burst of sparks. `heavy` makes it bigger and gold.
function Impact.sparks(position: Vector3, heavy: boolean?, color: Color3?)
	local holder = tempPart({ Size = Vector3.one * 0.2, Transparency = 1, Position = position })
	local att = Instance.new("Attachment")
	att.Parent = holder
	local pe = Instance.new("ParticleEmitter")
	pe.Color = ColorSequence.new(color or (if heavy then GOLD else WHITE))
	pe.LightEmission = 1
	pe.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, if heavy then 0.6 else 0.35),
		NumberSequenceKeypoint.new(1, 0),
	})
	pe.Speed = NumberRange.new(if heavy then 30 else 18, if heavy then 55 else 32)
	pe.SpreadAngle = Vector2.new(180, 180)
	pe.Lifetime = NumberRange.new(0.12, 0.28)
	pe.Drag = 6
	pe.Rate = 0
	pe.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	pe.Parent = att
	pe:Emit(if heavy then 40 else 16)
	-- A quick white flash sphere for weight.
	local ball = tempPart({
		Shape = Enum.PartType.Ball,
		Size = Vector3.one * (if heavy then 3 else 1.6),
		Position = position,
		Material = Enum.Material.Neon,
		Color = color or WHITE,
		Transparency = 0.2,
	})
	TweenService:Create(ball, TweenInfo.new(0.12), { Size = ball.Size * 2.2, Transparency = 1 }):Play()
	task.delay(0.6, function()
		holder:Destroy()
		ball:Destroy()
	end)
end

-- Ring of chessboard squares expanding across the floor.
function Impact.boardShockwave(position: Vector3, radius: number?, seconds: number?)
	local r = radius or 12
	local dur = seconds or 0.45
	local ground = Vector3.new(position.X, 0.06, position.Z)
	local count = 16
	for i = 1, count do
		local a = (i / count) * math.pi * 2
		local dir = Vector3.new(math.cos(a), 0, math.sin(a))
		local sq = tempPart({
			Size = Vector3.new(2, 0.1, 2),
			CFrame = CFrame.new(ground + dir * 1.5) * CFrame.Angles(0, -a, 0),
			Material = Enum.Material.Neon,
			Color = if i % 2 == 0 then GOLD else BLACK,
			Transparency = 0.05,
		})
		TweenService:Create(sq, TweenInfo.new(dur, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			CFrame = CFrame.new(ground + dir * r) * CFrame.Angles(0, -a, 0),
			Size = Vector3.new(3.2, 0.1, 3.2),
			Transparency = 1,
		}):Play()
		task.delay(dur + 0.05, function()
			sq:Destroy()
		end)
	end
end

-- Quick zoom-in punch on the local camera.
function Impact.fovPunch(degrees: number?)
	local cam = workspace.CurrentCamera
	if not cam then
		return
	end
	local C = Config.Camera
	local base = C.DefaultFOV
	cam.FieldOfView = base - (degrees or C.FovPunchDegrees)
	TweenService:Create(cam, TweenInfo.new(C.FovPunchSeconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		FieldOfView = base,
	}):Play()
end

-- Full-screen flash (white flash on the finisher).
function Impact.flash(color: Color3?, seconds: number?)
	if not flashFrame then
		return
	end
	flashFrame.BackgroundColor3 = color or Color3.new(1, 1, 1)
	flashFrame.BackgroundTransparency = 0
	TweenService:Create(flashFrame, TweenInfo.new(seconds or 0.35), { BackgroundTransparency = 1 }):Play()
end

function Impact.folder(): Folder
	return folder
end

function Impact.tempPart(props: { [string]: any }): Part
	return tempPart(props)
end

function Impact.init()
	folder = Instance.new("Folder")
	folder.Name = "Effects"
	folder.Parent = workspace
	local gui = Instance.new("ScreenGui")
	gui.Name = "Flash"
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 100
	flashFrame = Instance.new("Frame")
	flashFrame.Size = UDim2.fromScale(1, 1)
	flashFrame.BackgroundTransparency = 1
	flashFrame.BorderSizePixel = 0
	flashFrame.Parent = gui
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
end

return Impact

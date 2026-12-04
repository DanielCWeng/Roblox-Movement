--[[
	CutscenePlayer: the client half of the shared cutscene system. Plays the camera shots of a cutscene the
	server started, in sync with the server's start time on the combat clock, with letterbox bars when the
	cutscene asks for them. Only participants' cameras are taken over; everyone sees the world effects.

	Character visual modules register camera shots per cutscene:
	  CutscenePlayer.register("EnPassantCapture", {
	      SnapSide = function(ctx, alpha) return cameraCFrame, fov? end,
	      ...
	  }, { onStart = function(ctx) end, onShot = function(ctx, shotName) end, onEnd = function(ctx) end })
	ctx = { Id, Participants, Start, Duration, Data, Event }
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local CombatClock = require(Shared.CombatClock)

local Client = script.Parent.Parent
local ClientBus = require(Client.ClientBus)
local Fighters = require(Client.Fighters)

local CutscenePlayer = {}

local registry: { [string]: { shots: { [string]: any }, hooks: { [string]: any } } } = {}
local current: any = nil
local topBar: Frame
local bottomBar: Frame

function CutscenePlayer.register(id: string, shots: { [string]: any }, hooks: { [string]: any }?)
	registry[id] = { shots = shots, hooks = hooks or {} }
end

function CutscenePlayer.current(): any?
	return current
end

local function letterbox(on: boolean)
	local h = if on then Config.Cutscene.LetterboxHeightScale else 0
	local info = TweenInfo.new(Config.Cutscene.LetterboxTweenSeconds)
	TweenService:Create(topBar, info, { Size = UDim2.fromScale(1, h) }):Play()
	TweenService:Create(bottomBar, info, { Size = UDim2.fromScale(1, h) }):Play()
end

-- Default framing: look at the midpoint of the participants from the side.
function CutscenePlayer.midpoint(ctx: any): Vector3
	local sum, n = Vector3.zero, 0
	for _, m in ctx.Participants do
		local r = Fighters.root(m)
		if r then
			sum += r.Position
			n += 1
		end
	end
	return if n > 0 then sum / n else Vector3.zero
end

local function defaultShot(ctx: any, alpha: number): CFrame
	local mid = CutscenePlayer.midpoint(ctx)
	local angle = alpha * 0.6
	local offset = Vector3.new(math.cos(angle) * 14, 5, math.sin(angle) * 14)
	return CFrame.lookAt(mid + offset, mid + Vector3.new(0, 1.5, 0))
end

local function finish()
	if not current then
		return
	end
	local ctx = current
	current = nil
	local reg = registry[ctx.Id]
	if reg and reg.hooks.onEnd then
		reg.hooks.onEnd(ctx)
	end
	if ctx.ownsCamera then
		local cam = workspace.CurrentCamera
		cam.CameraType = Enum.CameraType.Custom
		cam.FieldOfView = Config.Camera.DefaultFOV
		local hum = Fighters.humanoid(Fighters.me())
		if hum then
			cam.CameraSubject = hum
		end
	end
	if ctx.Letterbox then
		letterbox(false)
	end
end

local function step()
	if not current then
		return
	end
	local ctx = current
	local now = CombatClock.now()
	local t = now - ctx.Start
	if t >= ctx.Duration then
		finish()
		return
	end
	-- Which shot are we in?
	local acc = 0
	local shotName, alpha = nil, 0
	for _, s in ctx.Shots do
		if t < acc + s.Seconds then
			shotName = s.Name
			alpha = math.clamp((t - acc) / s.Seconds, 0, 1)
			break
		end
		acc += s.Seconds
	end
	if not shotName then
		return
	end
	local reg = registry[ctx.Id]
	if shotName ~= ctx.shot then
		ctx.shot = shotName
		if reg and reg.hooks.onShot then
			task.spawn(reg.hooks.onShot, ctx, shotName)
		end
	end
	if ctx.ownsCamera then
		local fn = reg and reg.shots[shotName]
		local cf, fov
		if fn then
			cf, fov = fn(ctx, alpha)
		end
		if cf == nil and fn == nil then
			cf = defaultShot(ctx, alpha)
		end
		local cam = workspace.CurrentCamera
		if cf then
			cam.CFrame = cf
		end
		if fov then
			cam.FieldOfView = fov
		end
	end
end

local function onCutscene(e: any)
	if current then
		finish()
	end
	local isParticipant = false
	for _, m in e.Participants do
		if Fighters.isMe(m) then
			isParticipant = true
		end
	end
	local ctx = {
		Id = e.Id,
		Participants = e.Participants,
		Start = e.Start,
		Duration = e.Duration,
		Shots = e.Shots,
		Letterbox = e.Letterbox and isParticipant,
		Data = e.Data or {},
		Event = e,
		ownsCamera = isParticipant and e.Camera ~= false,
		shot = nil,
	}
	current = ctx
	if ctx.ownsCamera then
		workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable
	end
	if ctx.Letterbox then
		letterbox(true)
	end
	local reg = registry[e.Id]
	if reg and reg.hooks.onStart then
		task.spawn(reg.hooks.onStart, ctx)
	end
end

function CutscenePlayer.init()
	local gui = Instance.new("ScreenGui")
	gui.Name = "Letterbox"
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 40
	topBar = Instance.new("Frame")
	topBar.BackgroundColor3 = Color3.new(0, 0, 0)
	topBar.BorderSizePixel = 0
	topBar.Size = UDim2.fromScale(1, 0)
	topBar.Parent = gui
	bottomBar = topBar:Clone()
	bottomBar.AnchorPoint = Vector2.new(0, 1)
	bottomBar.Position = UDim2.fromScale(0, 1)
	bottomBar.Parent = gui
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

	ClientBus.on("Cutscene", onCutscene)
	-- A non-locking cutscene the server cut short (the domain wind-up when Gotham is hit).
	ClientBus.on("CutsceneStop", function(e)
		if current and current.Id == e.Id then
			finish()
		end
	end)
	-- The dummy menu's Reset ends any cutscene on the spot (the server unlocks everyone).
	ClientBus.on("Reset", function()
		finish()
	end)
	RunService:BindToRenderStep("ChessCutscene", Enum.RenderPriority.Camera.Value + 1, step)
end

return CutscenePlayer

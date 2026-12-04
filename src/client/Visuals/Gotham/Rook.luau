--[[
	THE ROOOOK! visuals: a gold rook forms from particles in Gotham's hand during the wind-up, flies tumbling,
	and on hit: board-square shockwave, FOV punch, and a green heal stream from the target back into Gotham.
	On a miss it cracks into pieces and Gotham facepalms.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local CombatClock = require(Shared.CombatClock)
local Vec = require(Shared.Util.Vec)

local Client = script.Parent.Parent.Parent
local ClientBus = require(Client.ClientBus)
local Fighters = require(Client.Fighters)
local AnimPlayer = require(Client.Animation.AnimPlayer)
local Impact = require(Client.Effects.Impact)
local Shake = require(Client.Effects.Shake)
local CutscenePlayer = require(Client.Cutscene.CutscenePlayer)
local ProjectileViews = require(script.Parent.Parent.Projectiles)
local MoveVisuals = require(script.Parent.Parent.MoveVisuals)
local Pieces = require(script.Parent.Pieces)

local Rook = { Ids = { "Rook" } }

local R = Config.Characters.Gotham.Rook
local FPS = Config.FPS
local RC = Config.Rook
local GOLD = Vec.color(RC.Color)
local THROWN_MATERIAL = (Enum.Material :: any)[RC.ThrownMaterial] or Enum.Material.Foil
local HEAL = Color3.fromRGB(90, 255, 120)
local PROJECTILE_SCALE = 1.2
local HAND_SCALE = 0.45

-- Wind-up: the rook forms in the right hand.
function Rook.onStart(ctx: any)
	local model = ctx.Model
	-- Turn to face where you're aiming (the server throws along the same direction).
	if ctx.IsOwn and ctx.Args and ctx.Args.Dir then
		local root = Fighters.root(model)
		if root then
			root.CFrame = CFrame.lookAt(root.Position, root.Position + Vec.flat(ctx.Args.Dir))
		end
	end
	local hand = model:FindFirstChild("RightHand") or model:FindFirstChild("Right Arm")
	if not hand or not hand:IsA("BasePart") then
		return
	end
	local rook = Pieces.rook(HAND_SCALE, GOLD, Enum.Material.Neon, 1)
	rook.Parent = Impact.folder()
	local emitterPart = Impact.tempPart({ Size = Vector3.one * 0.2, Transparency = 1 })
	local att = Instance.new("Attachment")
	att.Parent = emitterPart
	local pe = Instance.new("ParticleEmitter")
	pe.Color = ColorSequence.new(GOLD)
	pe.LightEmission = 1
	pe.Size = NumberSequence.new(0.25, 0)
	pe.Speed = NumberRange.new(-6, -3) -- particles stream inwards
	pe.SpreadAngle = Vector2.new(180, 180)
	pe.Lifetime = NumberRange.new(0.25)
	pe.Rate = 120
	pe.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	pe.Parent = att
	local startup = R.StartupFrames / FPS + (ctx.ExtraStartup or 0)
	for _, p in rook:GetDescendants() do
		if p:IsA("BasePart") then
			TweenService:Create(p, TweenInfo.new(CombatClock.toReal(startup)), { Transparency = 0 }):Play()
		end
	end
	ctx.handRook = rook
	ctx.handFx = emitterPart
	local conn
	conn = game:GetService("RunService").RenderStepped:Connect(function()
		if not rook.Parent or not hand.Parent then
			conn:Disconnect()
			return
		end
		local cf = (hand :: BasePart).CFrame * CFrame.new(0, -0.6, 0)
		rook:PivotTo(cf)
		emitterPart.CFrame = cf * CFrame.new(0, 0.8, 0)
	end)
	CombatClock.delay(startup, function()
		if rook.Parent then
			rook:Destroy()
		end
		if emitterPart.Parent then
			emitterPart:Destroy()
		end
	end)
end

function Rook.onCancel(ctx: any)
	if ctx.handRook then
		ctx.handRook:Destroy()
	end
	if ctx.handFx then
		ctx.handFx:Destroy()
	end
end

-- Shiny gold finish for the thrown rook (and anything else that should match it).
local function polish(m: Model)
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") then
			p.Reflectance = RC.ThrownReflectance
		end
	end
end

-- Projectile view.
ProjectileViews.registerVisual("Rook", {
	build = function(_e)
		local m = Pieces.rook(PROJECTILE_SCALE, GOLD, THROWN_MATERIAL, 0)
		polish(m)
		-- A soft gold glow + light so it reads against the dark arena.
		local hl = Instance.new("Highlight")
		hl.Adornee = m
		hl.FillColor = Vec.color(RC.HighlightColor)
		hl.FillTransparency = RC.HighlightFillTransparency
		hl.OutlineColor = Vec.color(RC.OutlineColor)
		hl.OutlineTransparency = RC.OutlineTransparency
		hl.DepthMode = Enum.HighlightDepthMode.Occluded
		hl.Parent = m
		local body = m:FindFirstChild("Body" .. math.ceil(RC.Shape.Body.Slices / 2))
		if body then
			local light = Instance.new("PointLight")
			light.Color = Vec.color(RC.LightColor)
			light.Brightness = RC.LightBrightness
			light.Range = RC.LightRange
			light.Shadows = false
			light.Parent = body
		end
		local trail = Instance.new("Trail")
		local a0 = Instance.new("Attachment")
		a0.Position = Vector3.new(0, 0.3, 0)
		local a1 = Instance.new("Attachment")
		a1.Position = Vector3.new(0, 0.3, 0) + Vector3.new(1.2, 0, 0)
		local base = m.PrimaryPart :: BasePart
		a0.Parent = base
		a1.Parent = base
		trail.Attachment0 = a0
		trail.Attachment1 = a1
		trail.Color = ColorSequence.new(GOLD)
		trail.LightEmission = 1
		trail.Lifetime = 0.2
		trail.Transparency = NumberSequence.new(0.2, 1)
		trail.Parent = base
		return m
	end,
	orient = function(cf: CFrame, v: any)
		-- Tumble end over end around its centre.
		local mid = Pieces.rookHeight() * PROJECTILE_SCALE / 2
		return cf * CFrame.new(0, mid, 0) * CFrame.Angles(v.spin, 0, 0) * CFrame.new(0, -mid, 0)
	end,
	onEnd = function(_v, e)
		if e.Reason == "Hit" or e.Reason == "Blocked" then
			Impact.sparks(e.Position, true, GOLD)
		end
	end,
})

local function shatter(position: Vector3)
	local ground = Vector3.new(position.X, 1, position.Z)
	Impact.sparks(ground, true, GOLD)
	for _ = 1, 10 do
		local shard = Instance.new("WedgePart")
		shard.Size = Vector3.new(0.3, math.random() * 0.8 + 0.4, math.random() * 0.8 + 0.4)
		shard.CFrame = CFrame.new(ground + Vector3.new(math.random() - 0.5, math.random(), math.random() - 0.5))
			* CFrame.Angles(math.random() * 6, math.random() * 6, math.random() * 6)
		shard.Color = GOLD
		shard.Material = THROWN_MATERIAL
		shard.Reflectance = RC.ThrownReflectance
		shard.CanCollide = true
		shard.CanQuery = false
		shard.CanTouch = false
		shard.CollisionGroup = "Default"
		shard.AssemblyLinearVelocity = Vector3.new(math.random(-14, 14), math.random(10, 24), math.random(-14, 14))
		shard.Parent = Impact.folder()
		task.delay(1.2, function()
			TweenService:Create(shard, TweenInfo.new(0.4), { Transparency = 1 }):Play()
		end)
		task.delay(1.7, function()
			shard:Destroy()
		end)
	end
end

local function healStream(from: Model?, to: Model?, refund: number)
	local a = Fighters.root(from)
	local b = Fighters.root(to)
	if not a or not b then
		return
	end
	local seconds = CombatClock.toReal(R.HealStreamSeconds)
	local orbs = 12
	for i = 1, orbs do
		task.delay((i - 1) / orbs * seconds * 0.5, function()
			if not a.Parent or not b.Parent then
				return
			end
			local orb = Impact.tempPart({
				Shape = Enum.PartType.Ball,
				Size = Vector3.one * 0.7,
				Material = Enum.Material.Neon,
				Color = HEAL,
				Position = a.Position,
			})
			local lateral = Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * 4
			local t0 = os.clock()
			local dur = seconds * 0.5
			local conn
			conn = game:GetService("RunService").RenderStepped:Connect(function()
				local t = math.clamp((os.clock() - t0) / dur, 0, 1)
				local p0, p2 = a.Position, b.Position
				local p1 = (p0 + p2) / 2 + Vector3.new(0, 6, 0) + lateral
				local pos = p0:Lerp(p1, t):Lerp(p1:Lerp(p2, t), t)
				orb.Position = pos
				if t >= 1 then
					conn:Disconnect()
					orb:Destroy()
				end
			end)
		end)
	end
	-- "+HP" over Gotham.
	local head = Fighters.head(to)
	if head and refund > 0 then
		local bb = Instance.new("BillboardGui")
		bb.Adornee = head
		bb.AlwaysOnTop = true
		bb.Size = UDim2.fromOffset(100, 36)
		bb.StudsOffsetWorldSpace = Vector3.new(-1.5, 2.5, 0)
		local l = Instance.new("TextLabel")
		l.Size = UDim2.fromScale(1, 1)
		l.BackgroundTransparency = 1
		l.Font = Enum.Font.GothamBlack
		l.TextScaled = true
		l.TextColor3 = HEAL
		l.TextStrokeTransparency = 0
		l.Text = string.format("+%.1f HP", refund)
		l.Parent = bb
		bb.Parent = head
		task.delay(seconds, function()
			TweenService:Create(l, TweenInfo.new(0.4), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
		end)
		task.delay(seconds + 0.5, function()
			bb:Destroy()
		end)
	end
end

function Rook.init()
	ClientBus.on("RookHit", function(e)
		Impact.boardShockwave(e.Position, 14, 0.5)
		if Fighters.isMe(e.Caster) or Fighters.isMe(e.Target) then
			Impact.fovPunch()
		end
		-- The heal stream starts after the hitstop.
		CombatClock.delay(R.HitstopFrames / FPS, function()
			healStream(e.Target, e.Caster, e.Refund or 0)
		end)
	end)
	ClientBus.on("RookBlocked", function(e)
		Shake.add("Light")
		Impact.sparks(e.Position, false, GOLD)
	end)
	ClientBus.on("RookMiss", function(e)
		shatter(e.Position)
		if e.Caster and not MoveVisuals.current(e.Caster) then
			AnimPlayer.play(e.Caster, "RookFacepalm", { Priority = AnimPlayer.Priority.Action })
		end
	end)
	-- Camera beat: the thrower's camera tracks the rook for 6 frames.
	CutscenePlayer.register("RookTrack", {
		TrackRook = function(ctx, _alpha)
			local caster = ctx.Participants[1]
			local root = Fighters.root(caster)
			local pos = ProjectileViews.position(ctx.Data.ProjectileId)
			if not root or not pos then
				return nil
			end
			local back = root.CFrame.LookVector
			local camPos = root.Position - back * 7 + Vector3.new(0, 4, 0)
			return CFrame.lookAt(camPos, pos)
		end,
	})
end

return Rook

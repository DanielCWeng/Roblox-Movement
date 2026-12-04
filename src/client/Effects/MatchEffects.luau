--[[
	MatchEffects: the client side of combat systems v2's chess layer.
	  - Time scramble: below Config.Clock.LowTimeSeconds your clock ticks and the music (Config.Sounds.Music, an
	    empty placeholder slot until a track is uploaded) plays faster.
	  - Awakening aura (gold outline + sparkles) on every awakened fighter; a Zugzwang tag over Zugzwanged ones.
	  - Pop-up text: TAKEBACK, ragdoll escape (clock spent), "Punishable!" on a blocked dash attack,
	    "Unescapable" knockdowns, "En passant is forced".
	  - Checkmate finishers: a king topples beside a K.O.'d fighter ("CHECKMATE"); a double K.O. stands two kings
	    side by side ("STALEMATE").
	  - Toasts: short feedback for refused inputs (touch-move, Zugzwang, escapes).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local CombatClock = require(Shared.CombatClock)
local Vec = require(Shared.Util.Vec)

local Client = script.Parent.Parent
local ClientBus = require(Client.ClientBus)
local Fighters = require(Client.Fighters)
local Sound = require(script.Parent.Sound)
local Shake = require(script.Parent.Shake)
local Impact = require(script.Parent.Impact)
local Theme = require(Client.UI.Theme)
local Pieces = require(Client.Visuals.Gotham.Pieces)

local MatchEffects = {}

local GOLD = Vec.color(Config.Awakening.AuraColor)
local ZUG = Vec.color(Config.Zugzwang.Color)

------------------------------------------------------------------------------------------------
-- Toasts and floating text
------------------------------------------------------------------------------------------------

local toastLabel: TextLabel
local toastToken = 0
local lastToast: { [string]: number } = {}

function MatchEffects.toast(text: string)
	if not toastLabel then
		return
	end
	local real = os.clock()
	if real - (lastToast[text] or -math.huge) < 1 then
		return
	end
	lastToast[text] = real
	toastLabel.Text = text
	toastLabel.TextTransparency = 0
	toastLabel.TextStrokeTransparency = 0.3
	toastToken += 1
	local token = toastToken
	task.delay(1.2, function()
		if toastToken == token then
			TweenService:Create(toastLabel, TweenInfo.new(0.3), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
		end
	end)
end

-- Text that rises and fades above a model's head.
local function floatText(model: Model?, text: string, color: Color3, seconds: number?, size: number?)
	local head = Fighters.head(model)
	if not head then
		return
	end
	local secs = seconds or 1.0
	local bb = Theme.make("BillboardGui", {
		Adornee = head,
		Size = UDim2.fromOffset(240, size or 30),
		StudsOffsetWorldSpace = Vector3.new(0, 4.2, 0),
		AlwaysOnTop = true,
		LightInfluence = 0,
		MaxDistance = 200,
		Parent = head,
	}) :: BillboardGui
	local l = Theme.label({
		Text = text,
		Size = UDim2.fromScale(1, 1),
		Font = Theme.FontHeavy,
		TextColor3 = color,
		TextStrokeTransparency = 0,
		Parent = bb,
	})
	TweenService:Create(bb, TweenInfo.new(secs, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		StudsOffsetWorldSpace = bb.StudsOffsetWorldSpace + Vector3.new(0, 2, 0),
	}):Play()
	TweenService:Create(l, TweenInfo.new(secs * 0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, secs * 0.6), {
		TextTransparency = 1,
		TextStrokeTransparency = 1,
	}):Play()
	task.delay(secs + 0.05, function()
		bb:Destroy()
	end)
end

local function pulse(model: Model?, color: Color3, seconds: number)
	if not model then
		return
	end
	local h = Instance.new("Highlight")
	h.FillColor = color
	h.FillTransparency = 0.35
	h.OutlineColor = color
	h.OutlineTransparency = 0
	h.DepthMode = Enum.HighlightDepthMode.Occluded
	h.Adornee = model
	h.Parent = model
	TweenService:Create(h, TweenInfo.new(seconds), { FillTransparency = 1, OutlineTransparency = 1 }):Play()
	task.delay(seconds + 0.05, function()
		h:Destroy()
	end)
end

------------------------------------------------------------------------------------------------
-- Awakening aura and Zugzwang tag (driven by replicated attributes, so late joiners see them too)
------------------------------------------------------------------------------------------------

local auras: { [Model]: { highlight: Highlight, sparkles: ParticleEmitter } } = {}
local tags: { [Model]: { bb: BillboardGui, label: TextLabel } } = {}

local function setAura(model: Model, on: boolean)
	local a = auras[model]
	if on and not a then
		local root = Fighters.root(model)
		if not root then
			return
		end
		local h = Instance.new("Highlight")
		h.Name = "AwakenAura"
		h.FillColor = GOLD
		h.FillTransparency = 0.9
		h.OutlineColor = GOLD
		h.OutlineTransparency = 0.15
		h.DepthMode = Enum.HighlightDepthMode.Occluded
		h.Adornee = model
		h.Parent = model
		local p = Instance.new("ParticleEmitter")
		p.Name = "AwakenSparkles"
		p.Color = ColorSequence.new(GOLD)
		p.LightEmission = 1
		p.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0) })
		p.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1) })
		p.Lifetime = NumberRange.new(0.5, 0.9)
		p.Rate = 22
		p.Speed = NumberRange.new(2, 4)
		p.SpreadAngle = Vector2.new(180, 180)
		p.Acceleration = Vector3.new(0, 6, 0)
		p.Parent = root
		auras[model] = { highlight = h, sparkles = p }
	elseif not on and a then
		a.highlight:Destroy()
		a.sparkles:Destroy()
		auras[model] = nil
	end
end

local function setTag(model: Model, left: number?)
	local t = tags[model]
	if left and not t then
		local head = Fighters.head(model)
		if not head then
			return
		end
		local bb = Theme.make("BillboardGui", {
			Name = "ZugzwangTag",
			Adornee = head,
			Size = UDim2.fromOffset(150, 22),
			StudsOffsetWorldSpace = Vector3.new(0, 2.6, 0),
			AlwaysOnTop = true,
			LightInfluence = 0,
			MaxDistance = 150,
			Parent = head,
		}) :: BillboardGui
		local label = Theme.label({
			Text = "",
			Size = UDim2.fromScale(1, 1),
			Font = Theme.FontHeavy,
			TextColor3 = ZUG,
			TextStrokeTransparency = 0,
			Parent = bb,
		})
		t = { bb = bb, label = label }
		tags[model] = t
	elseif not left and t then
		t.bb:Destroy()
		tags[model] = nil
		return
	end
	if t and left then
		t.label.Text = string.format("%s %.1f", Config.Zugzwang.Text, left)
	end
end

------------------------------------------------------------------------------------------------
-- Time scramble: ticking + faster music
------------------------------------------------------------------------------------------------

local music: Sound? = nil
local lastTick = -math.huge
local scrambling = false

local function setupMusic()
	local slot = Config.Sounds.Music
	if not slot or slot.Id == nil or slot.Id == "" then
		return -- empty placeholder: no music until a track id is pasted into Config.Sounds.Music
	end
	local s = Instance.new("Sound")
	s.Name = "Music"
	s.SoundId = slot.Id
	s.Volume = slot.Volume or 0.25
	s.PlaybackSpeed = slot.Pitch or 1
	s.Looped = true
	s.Parent = SoundService
	s:Play()
	music = s
end

local function updateScramble(me: Model?)
	local low = me ~= nil and me:GetAttribute("ClockLow") == true and not (me:GetAttribute("HP") == 0)
	if low ~= scrambling then
		scrambling = low
		if music then
			local base = Config.Sounds.Music.Pitch or 1
			local speed = if low then base * Config.Clock.ScrambleMusicSpeed else base
			TweenService:Create(music, TweenInfo.new(Config.Clock.MusicFadeSeconds), { PlaybackSpeed = speed }):Play()
		end
		if low then
			MatchEffects.toast("Time scramble! (no ragdoll escape until your clock refills)")
		end
	end
	if low then
		local real = os.clock()
		if real - lastTick >= Config.Clock.TickIntervalSeconds then
			lastTick = real
			Sound.play("ClockTick")
		end
	end
end

------------------------------------------------------------------------------------------------
-- Checkmate / stalemate
------------------------------------------------------------------------------------------------

local function bigLabel(at: Vector3, text: string, color: Color3, seconds: number)
	local anchor = Impact.tempPart({
		Size = Vector3.one * 0.2,
		CFrame = CFrame.new(at),
		Transparency = 1,
	})
	local bb = Theme.make("BillboardGui", {
		Adornee = anchor,
		Size = UDim2.fromOffset(360, 56),
		StudsOffsetWorldSpace = Vector3.new(0, 7, 0),
		AlwaysOnTop = true,
		LightInfluence = 0,
		MaxDistance = 250,
		Parent = anchor,
	}) :: BillboardGui
	local l = Theme.label({
		Text = text,
		Size = UDim2.fromScale(1, 1),
		Font = Theme.FontHeavy,
		TextColor3 = color,
		TextStrokeTransparency = 0,
		Parent = bb,
	})
	local scale = Instance.new("UIScale")
	scale.Scale = 0.3
	scale.Parent = bb
	TweenService:Create(scale, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	TweenService:Create(l, TweenInfo.new(0.3, Enum.EasingStyle.Linear, Enum.EasingDirection.In, 0, false, seconds - 0.3), {
		TextTransparency = 1,
		TextStrokeTransparency = 1,
	}):Play()
	task.delay(seconds, function()
		anchor:Destroy()
	end)
end

local function standKing(at: Vector3, color: Color3, facing: Vector3): Model
	local CM = Config.Checkmate
	local king = Pieces.king(CM.KingScale, color, Enum.Material.SmoothPlastic, 0)
	local flat = Vec.flat(facing)
	-- Stand it on the floor under `at`.
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { Impact.folder() }
	local floorY = at.Y - 3
	local hit = workspace:Raycast(at + Vector3.new(0, 2, 0), Vector3.new(0, -30, 0), params)
	if hit then
		floorY = hit.Position.Y
	end
	king:PivotTo(CFrame.lookAt(Vector3.new(at.X, floorY, at.Z), Vector3.new(at.X, floorY, at.Z) + flat))
	king.Parent = Impact.folder()
	return king
end

local function onCheckmate(e: any)
	local CM = Config.Checkmate
	local pos: Vector3 = e.Position or Vector3.zero
	local cam = workspace.CurrentCamera
	-- Beside the fallen fighter, on the camera's right so it's in view.
	local right = if cam then Vec.flat(cam.CFrame.RightVector) else Vector3.xAxis
	local at = pos + right * CM.KingOffsetStuds
	local king = standKing(at, Vec.color(CM.BlackColor), right)
	local pivot = king:GetPivot()
	-- Topple: rotate about the base edge on the side away from the fighter.
	local radius = 1.2 * CM.KingScale
	local edge = pivot * CFrame.new(radius, 0, 0)
	local axisOffset = CFrame.new(-radius, 0, 0)
	local start = os.clock()
	local seconds = CM.ToppleSeconds
	local conn
	conn = RunService.RenderStepped:Connect(function()
		local t = math.clamp((os.clock() - start) / seconds, 0, 1)
		-- Ease in (slow tip, fast fall) with a small bounce at the end.
		local a = t * t
		if t >= 1 then
			a = 1
		end
		local angle = math.rad(88) * a
		if king.Parent then
			king:PivotTo(edge * CFrame.Angles(0, 0, -angle) * axisOffset)
		end
		if t >= 1 then
			conn:Disconnect()
			Sound.play("KingTopple", nil)
		end
	end)
	bigLabel(at, CM.CheckmateText, Color3.fromRGB(255, 255, 255), CM.ShowSeconds)
	if Fighters.isMe(e.Model) then
		Shake.add("Medium")
	end
	task.delay(CM.ShowSeconds, function()
		Pieces.fadeOut(king, 0.4)
	end)
end

local function onStalemate(e: any)
	local CM = Config.Checkmate
	local positions: { Vector3 } = e.Positions or {}
	if #positions == 0 then
		return
	end
	local mid = Vector3.zero
	for _, p in positions do
		mid += p
	end
	mid /= #positions
	local cam = workspace.CurrentCamera
	local right = if cam then Vec.flat(cam.CFrame.RightVector) else Vector3.xAxis
	local white = standKing(mid - right * 1.6, Vec.color(CM.WhiteColor), right)
	local black = standKing(mid + right * 1.6, Vec.color(CM.BlackColor), -right)
	bigLabel(mid, CM.StalemateText, Color3.fromRGB(230, 230, 230), CM.ShowSeconds)
	Sound.play("KingTopple", nil, { PitchScale = 1.4 })
	task.delay(CM.ShowSeconds, function()
		Pieces.fadeOut(white, 0.4)
		Pieces.fadeOut(black, 0.4)
	end)
end

------------------------------------------------------------------------------------------------

local function step()
	local now = CombatClock.now()
	for _, model in Fighters.all() do
		local until_ = model:GetAttribute("AwakenedUntil") or 0
		setAura(model, now < until_ and (model:GetAttribute("HP") or 1) > 0)
		-- Dummies show Zugzwang on their name plate instead (DummyDisplay).
		local z = if model:GetAttribute("IsDummy") then 0 else model:GetAttribute("ZugzwangUntil") or 0
		setTag(model, if now < z then z - now else nil)
	end
	for model in auras do
		if model.Parent == nil then
			setAura(model, false)
		end
	end
	for model in tags do
		if model.Parent == nil then
			setTag(model, nil)
		end
	end
	updateScramble(Fighters.me())
end

function MatchEffects.init()
	local gui = Theme.make("ScreenGui", { Name = "Toasts", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 45 }) :: ScreenGui
	toastLabel = Theme.label({
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromScale(0.5, 0.71),
		Size = UDim2.fromScale(0.6, 0.04),
		Font = Theme.FontHeavy,
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextStrokeColor3 = Color3.new(0, 0, 0),
		TextTransparency = 1,
		TextStrokeTransparency = 1,
		Parent = gui,
	})
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	setupMusic()

	ClientBus.on("Takeback", function(e)
		floatText(e.Model, "TAKEBACK", Color3.fromRGB(170, 210, 255), 0.9)
		pulse(e.Model, Color3.fromRGB(170, 210, 255), 0.3)
	end)
	ClientBus.on("Awaken", function(e)
		pulse(e.Model, GOLD, 0.6)
		floatText(e.Model, "AWAKENED", GOLD, 1.4, 38)
		if Fighters.isMe(e.Model) then
			Impact.flash(GOLD, 0.25)
			Shake.add("Medium")
			MatchEffects.toast("Awakened! Press G again to open your domain")
		end
	end)
	ClientBus.on("RagdollEscape", function(e)
		floatText(e.Model, string.format("ESCAPE  -%.0fs", e.Cost or 0), Color3.fromRGB(230, 230, 230), 0.9)
		local root = Fighters.root(e.Model)
		if root then
			Impact.sparks(root.Position, false, Color3.fromRGB(230, 230, 240))
		end
	end)
	ClientBus.on("DashPunishable", function(e)
		floatText(e.Model, "PUNISHABLE!", Color3.fromRGB(255, 90, 80), math.max(0.6, e.Seconds or 0.6))
	end)
	ClientBus.on("EnPassantForced", function(e)
		floatText(e.Model, e.Text or "En passant is forced", Color3.fromRGB(240, 150, 50), 1.6, 26)
	end)
	ClientBus.on("DomainCancelled", function(e)
		if e.Reason ~= "Reset" then
			floatText(e.Caster, "DOMAIN INTERRUPTED", Color3.fromRGB(240, 150, 50), 1.2)
		end
	end)
	ClientBus.on("Hit", function(e)
		if e.Ragdoll and e.Unescapable then
			floatText(e.Target, "UNESCAPABLE", Color3.fromRGB(200, 200, 210), 1.0, 22)
		end
		if e.Zugzwang then
			pulse(e.Target, ZUG, 0.4)
		end
	end)
	ClientBus.on("Checkmate", onCheckmate)
	ClientBus.on("Stalemate", onStalemate)
	RunService.RenderStepped:Connect(step)
end

return MatchEffects

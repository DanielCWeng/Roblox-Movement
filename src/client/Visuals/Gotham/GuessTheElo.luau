--[[
	Guess the Elo visuals (Gotham's domain).

	Wind-up (cutscene "DomainCast", 1.25 s, combat systems v2; only Gotham's camera moves, nobody is locked):
	close-up as Gotham puts on a headset -> the glitch builds -> over his shoulder at the enemy. A hit on Gotham
	cancels it (DomainCancelled). When it completes, DomainStart dissolves the arena into his stream studio and
	"2000" appears over each enemy with a clock click.

	While it's up: a stream overlay for the caster and the trapped enemies (webcam of Gotham's face in the top-left
	corner, a fake chat column, a LIVE badge with the time left), a glowing ring marking the domain, and a rating
	over every trapped enemy's head that clicks and flashes on each drop. Chat reacts to big drops and whiffs.

	Finisher (cutscene "Finisher", ~3.7s): freeze -> Gotham's webcam: "IT'S THREE HUNDRED?!" -> the camera whips
	up to the sky -> a giant rook falls -> white flash, the board shatters like glass -> back to the arena.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local CombatClock = require(Shared.CombatClock)
local EloRating = require(Shared.Core.EloRating)
local Vec = require(Shared.Util.Vec)
local Chat = require(Shared.Characters.GothamStreamChat)

local Client = script.Parent.Parent.Parent
local ClientBus = require(Client.ClientBus)
local Fighters = require(Client.Fighters)
local Sound = require(Client.Effects.Sound)
local Shake = require(Client.Effects.Shake)
local Impact = require(Client.Effects.Impact)
local AnimPlayer = require(Client.Animation.AnimPlayer)
local CutscenePlayer = require(Client.Cutscene.CutscenePlayer)
local DummyDisplay = require(Client.UI.DummyDisplay)
local HUD = require(Client.UI.HUD)
local Theme = require(Client.UI.Theme)
local Pieces = require(script.Parent.Pieces)

local GuessTheElo = { Ids = { "GuessTheElo" } }

local D = Config.Characters.Gotham.Domain
local TINT = Vec.color(D.StudioTint)
local LIVE_RED = Color3.fromRGB(230, 40, 50)
local NAME_COLORS = {
	Color3.fromRGB(120, 200, 255),
	Color3.fromRGB(255, 170, 90),
	Color3.fromRGB(140, 235, 140),
	Color3.fromRGB(255, 130, 200),
	Color3.fromRGB(200, 170, 255),
	Color3.fromRGB(255, 230, 110),
}

-- State of the domain this client is showing (one at a time is plenty for the MVP).
local state: any = nil
local overlay: ScreenGui? = nil
local chatList: Frame? = nil
local timerLabel: TextLabel? = nil
local webcamConn: RBXScriptConnection? = nil
local headsets: { [Model]: Model } = {}
local playerBoards: { [Model]: BillboardGui } = {}
local tintCC: ColorCorrectionEffect? = nil
local studio: Folder? = nil
local chatLoop = 0
local chatCounter = 0

local function tierColor(rating: number): Color3
	for _, t in D.Tiers do
		if rating >= t.Min then
			return Vec.color(t.Color)
		end
	end
	return Color3.new(1, 1, 1)
end

local function pick(list: { string }): string
	return list[math.random(1, #list)]
end

local function playerGui(): PlayerGui
	return Players.LocalPlayer:WaitForChild("PlayerGui") :: PlayerGui
end

------------------------------------------------------------------------------------------------
-- Rating display (dummies use their own billboard; players get one here)
------------------------------------------------------------------------------------------------

local function setRating(model: Model, rating: number?, note: string?)
	local text = if rating then string.format("%d", rating) .. (note or "") else nil
	if model:GetAttribute("IsDummy") then
		DummyDisplay.setElo(model, if text then "Elo " .. text else nil, if rating then tierColor(rating) else nil)
		return
	end
	local bb = playerBoards[model]
	if not rating then
		if bb then
			bb:Destroy()
			playerBoards[model] = nil
		end
		return
	end
	if not bb then
		local head = Fighters.head(model)
		if not head then
			return
		end
		local newBoard = Theme.make("BillboardGui", {
			Name = "EloBoard",
			Adornee = head,
			Size = UDim2.fromOffset(160, 40),
			StudsOffsetWorldSpace = Vector3.new(0, 3, 0),
			AlwaysOnTop = true,
			LightInfluence = 0,
			Parent = head,
		}) :: BillboardGui
		Theme.label({ Name = "Text", Size = UDim2.fromScale(1, 1), Font = Theme.FontHeavy, TextStrokeTransparency = 0, Parent = newBoard })
		playerBoards[model] = newBoard
		bb = newBoard
	end
	local label = (bb :: BillboardGui):FindFirstChild("Text") :: TextLabel?
	if label then
		label.Text = "Elo " .. (text or "")
		label.TextColor3 = tierColor(rating)
	end
end

local function flashRating(model: Model, rating: number)
	if model:GetAttribute("IsDummy") then
		DummyDisplay.flashElo(model)
		task.delay(0.36, function()
			DummyDisplay.setElo(model, "Elo " .. string.format("%d", rating), tierColor(rating))
		end)
		return
	end
	local bb = playerBoards[model]
	local label = bb and bb:FindFirstChild("Text") :: TextLabel?
	if label then
		label.TextColor3 = Color3.fromRGB(255, 80, 80)
		TweenService:Create(label, TweenInfo.new(0.35), { TextColor3 = tierColor(rating) }):Play()
	end
end

------------------------------------------------------------------------------------------------
-- Stream overlay: webcam, chat, LIVE badge
------------------------------------------------------------------------------------------------

local function postChat(text: string, highlight: boolean?)
	local list = chatList
	if not list then
		return
	end
	chatCounter += 1
	local name = pick(Chat.Names)
	local line = Theme.label({
		RichText = true,
		Text = string.format(
			'<font color="#%s"><b>%s</b></font>: %s',
			NAME_COLORS[(#name % #NAME_COLORS) + 1]:ToHex(),
			name,
			text
		),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		TextScaled = false,
		TextSize = 15,
		Size = UDim2.new(1, -10, 0, 34),
		BackgroundTransparency = if highlight then 0.6 else 1,
		BackgroundColor3 = TINT,
		LayoutOrder = chatCounter,
		Parent = list,
	})
	_ = line
	local lines = {}
	for _, c in list:GetChildren() do
		if c:IsA("TextLabel") then
			table.insert(lines, c)
		end
	end
	table.sort(lines, function(a, b)
		return a.LayoutOrder < b.LayoutOrder
	end)
	for i = 1, #lines - D.ChatMaxLines do
		lines[i]:Destroy()
	end
	Sound.play("ChatPing")
end

-- A live copy of the caster inside a ViewportFrame, filmed from the front: the "webcam".
local function buildWebcam(parent: Instance, caster: Model)
	local vp = Theme.make("ViewportFrame", {
		Name = "Webcam",
		Size = UDim2.new(1, -8, 1, -30),
		Position = UDim2.fromOffset(4, 26),
		BackgroundColor3 = Color3.fromRGB(28, 24, 40),
		Ambient = Color3.fromRGB(200, 200, 210),
		LightColor = Color3.new(1, 1, 1),
		LightDirection = Vector3.new(-0.3, -0.6, -1),
		Parent = parent,
	}) :: ViewportFrame
	local was = caster.Archivable
	caster.Archivable = true
	local copy = caster:Clone()
	caster.Archivable = was
	if not copy then
		return
	end
	-- Pair every live part with its copy (clones keep child order).
	local pairsList: { { BasePart } } = {}
	local function walk(a: Instance, b: Instance)
		local ca, cb = a:GetChildren(), b:GetChildren()
		for i = 1, math.min(#ca, #cb) do
			if ca[i]:IsA("BasePart") and cb[i]:IsA("BasePart") then
				table.insert(pairsList, { ca[i] :: BasePart, cb[i] :: BasePart })
			end
			walk(ca[i], cb[i])
		end
	end
	walk(caster, copy)
	for _, d in copy:GetDescendants() do
		if d:IsA("LuaSourceContainer") or d:IsA("BillboardGui") or d:IsA("Sound") then
			d:Destroy()
		elseif d:IsA("BasePart") then
			d.Anchored = true
		end
	end
	local hum = copy:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	end
	copy.Parent = vp
	local cam = Instance.new("Camera")
	cam.FieldOfView = 30
	cam.Parent = vp
	vp.CurrentCamera = cam
	local copyHead = copy:FindFirstChild("Head") :: BasePart?
	webcamConn = RunService.RenderStepped:Connect(function()
		if caster.Parent == nil then
			return
		end
		for _, p in pairsList do
			p[2].CFrame = p[1].CFrame
		end
		if copyHead then
			local h = copyHead.CFrame
			cam.CFrame = CFrame.lookAt(h.Position + h.LookVector * 4 + Vector3.new(0, 0.2, 0), h.Position - Vector3.new(0, 0.3, 0))
		end
	end)
end

local function showOverlay(caster: Model)
	if overlay then
		return
	end
	local gui = Theme.make("ScreenGui", { Name = "GuessTheEloStream", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 20 }) :: ScreenGui
	-- Purple stream frame around the screen.
	local frame = Theme.make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = gui }) :: Frame
	Theme.stroke(frame, TINT, 6)

	-- Webcam (top-left).
	local cam = Theme.make("Frame", {
		Position = UDim2.fromOffset(16, 60),
		Size = UDim2.fromOffset(220, 170),
		BackgroundColor3 = Theme.Panel,
		BackgroundTransparency = 0.05,
		Parent = gui,
	}) :: Frame
	Theme.corner(cam, 8)
	Theme.stroke(cam, TINT, 3)
	Theme.label({ Text = "GUESS THE ELO", Size = UDim2.new(1, -8, 0, 22), Position = UDim2.fromOffset(4, 2), Font = Theme.FontHeavy, TextColor3 = Theme.Gold, Parent = cam })
	buildWebcam(cam, caster)

	-- LIVE badge + timer (top-centre).
	local live = Theme.make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 14),
		Size = UDim2.fromOffset(170, 34),
		BackgroundColor3 = LIVE_RED,
		Parent = gui,
	}) :: Frame
	Theme.corner(live, 6)
	timerLabel = Theme.label({ Text = "LIVE", Size = UDim2.fromScale(1, 1), Font = Theme.FontHeavy, TextColor3 = Color3.new(1, 1, 1), Parent = live })

	-- Chat column (right side, under the training panel).
	local chat = Theme.make("Frame", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -16, 0, 180),
		Size = UDim2.fromOffset(260, 340),
		BackgroundColor3 = Theme.Panel,
		BackgroundTransparency = 0.25,
		Parent = gui,
	}) :: Frame
	Theme.corner(chat, 8)
	Theme.stroke(chat, TINT, 2)
	Theme.label({ Text = "STREAM CHAT", Size = UDim2.new(1, -8, 0, 22), Position = UDim2.fromOffset(4, 2), Font = Theme.FontHeavy, TextColor3 = TINT, Parent = chat })
	local list = Theme.make("Frame", {
		Position = UDim2.fromOffset(6, 26),
		Size = UDim2.new(1, -12, 1, -32),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Parent = chat,
	}) :: Frame
	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.VerticalAlignment = Enum.VerticalAlignment.Bottom
	layout.Padding = UDim.new(0, 2)
	layout.Parent = list
	chatList = list

	gui.Parent = playerGui()
	overlay = gui

	-- Fade in.
	for _, d in gui:GetDescendants() do
		if d:IsA("GuiObject") and d.BackgroundTransparency < 1 then
			local target = d.BackgroundTransparency
			d.BackgroundTransparency = 1
			TweenService:Create(d, TweenInfo.new(0.3), { BackgroundTransparency = target }):Play()
		end
	end

	chatLoop += 1
	local myLoop = chatLoop
	task.spawn(function()
		postChat("welcome back to Guess the Elo!", true)
		while chatLoop == myLoop and overlay do
			task.wait(D.ChatIntervalSeconds * (0.7 + math.random() * 0.6))
			if chatLoop == myLoop and overlay then
				postChat(pick(Chat.Idle))
			end
		end
	end)
end

local function hideOverlay()
	chatLoop += 1
	if webcamConn then
		webcamConn:Disconnect()
		webcamConn = nil
	end
	if overlay then
		overlay:Destroy()
		overlay = nil
	end
	chatList = nil
	timerLabel = nil
end

------------------------------------------------------------------------------------------------
-- World: headset, glitch, studio ring + tint
------------------------------------------------------------------------------------------------

local function putOnHeadset(model: Model)
	local head = Fighters.head(model)
	if not head or headsets[model] then
		return
	end
	local color = Vec.color(D.HeadsetColor)
	local m = Instance.new("Model")
	m.Name = "Headset"
	local function part(name: string, size: Vector3, offset: CFrame, shape: Enum.PartType?, partColor: Color3?)
		local p = Instance.new("Part")
		p.Name = name
		p.Size = size
		p.Shape = shape or Enum.PartType.Block
		p.Color = partColor or color
		p.Material = Enum.Material.SmoothPlastic
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.Massless = true
		p.CFrame = head.CFrame * offset
		local w = Instance.new("WeldConstraint")
		w.Part0 = head
		w.Part1 = p
		w.Parent = p
		p.Parent = m
		return p
	end
	local hs = head.Size
	part("Band", Vector3.new(hs.X * 1.05, 0.15, 0.3), CFrame.new(0, hs.Y * 0.55, 0))
	part("EarL", Vector3.new(0.3, 0.6, 0.6), CFrame.new(-hs.X * 0.55, 0, 0), Enum.PartType.Cylinder)
	part("EarR", Vector3.new(0.3, 0.6, 0.6), CFrame.new(hs.X * 0.55, 0, 0), Enum.PartType.Cylinder)
	part("Mic", Vector3.new(0.08, 0.08, 0.6), CFrame.new(-hs.X * 0.45, -0.25, -0.35) * CFrame.Angles(0, -0.5, 0))
	part("MicTip", Vector3.new(0.16, 0.16, 0.16), CFrame.new(-hs.X * 0.3, -0.25, -0.62), Enum.PartType.Ball, LIVE_RED)
	m.Parent = model
	headsets[model] = m
end

local function removeHeadsets()
	for model, h in headsets do
		h:Destroy()
		headsets[model] = nil
	end
end

local function glitchScreen(seconds: number)
	local gui = Theme.make("ScreenGui", { Name = "Glitch", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 55, Parent = playerGui() }) :: ScreenGui
	local bars = {}
	for _ = 1, 14 do
		local f = Theme.make("Frame", {
			BorderSizePixel = 0,
			BackgroundColor3 = if math.random() < 0.5 then TINT else Color3.fromRGB(90, 255, 230),
			BackgroundTransparency = 0.35,
			Parent = gui,
		}) :: Frame
		table.insert(bars, f)
	end
	local t0 = os.clock()
	local conn
	conn = RunService.RenderStepped:Connect(function()
		local t = os.clock() - t0
		if t >= seconds then
			conn:Disconnect()
			gui:Destroy()
			return
		end
		for _, f in bars do
			f.Visible = math.random() < 0.7
			f.Position = UDim2.fromScale(math.random() * 0.2 - 0.1, math.random())
			f.Size = UDim2.new(0.6 + math.random() * 0.6, 0, 0, math.random(2, 18))
			f.BackgroundTransparency = 0.3 + 0.7 * (t / seconds)
		end
	end)
end

local function buildStudio(center: Vector3, radius: number)
	if studio then
		studio:Destroy()
	end
	local folder = Instance.new("Folder")
	folder.Name = "GuessTheEloStudio"
	local segments = D.WallSegments
	local segLen = 2 * math.pi * radius / segments + 0.5
	for i = 1, segments do
		local a = (i / segments) * math.pi * 2
		local pos = center + Vector3.new(math.cos(a) * radius, -2.2, math.sin(a) * radius)
		local p = Instance.new("Part")
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.Material = Enum.Material.Neon
		p.Color = TINT
		p.Size = Vector3.new(segLen, 0.4, 0.6)
		p.CFrame = CFrame.lookAt(pos, Vector3.new(center.X, pos.Y, center.Z))
		p.Transparency = 1
		p.Parent = folder
		TweenService:Create(p, TweenInfo.new(0.4), { Transparency = 0.1 }):Play()
		-- A faint light column every few segments.
		if i % 4 == 0 then
			local col = p:Clone()
			col.Size = Vector3.new(0.6, D.WallHeightStuds, 0.6)
			col.CFrame = CFrame.new(pos + Vector3.new(0, D.WallHeightStuds / 2, 0))
			col.Transparency = 1
			col.Parent = folder
			TweenService:Create(col, TweenInfo.new(0.4), { Transparency = 0.75 }):Play()
		end
	end
	folder.Parent = workspace
	studio = folder

	if not tintCC then
		local cc = Instance.new("ColorCorrectionEffect")
		cc.Name = "GuessTheEloTint"
		cc.TintColor = Color3.new(1, 1, 1)
		cc.Parent = Lighting
		tintCC = cc
	end
	local tint = Color3.new(1, 1, 1):Lerp(TINT, D.StudioTintStrength)
	TweenService:Create(tintCC :: ColorCorrectionEffect, TweenInfo.new(0.5), { TintColor = tint, Contrast = 0.08 }):Play()
end

local function clearStudio()
	if studio then
		local s = studio
		studio = nil
		for _, p in s:GetChildren() do
			if p:IsA("BasePart") then
				TweenService:Create(p, TweenInfo.new(0.4), { Transparency = 1 }):Play()
			end
		end
		task.delay(0.45, function()
			s:Destroy()
		end)
	end
	if tintCC then
		TweenService:Create(tintCC, TweenInfo.new(0.5), { TintColor = Color3.new(1, 1, 1), Contrast = 0 }):Play()
	end
end

------------------------------------------------------------------------------------------------
-- Domain lifecycle
------------------------------------------------------------------------------------------------

local function involvesMe(caster: Model?, targets: { Model }?): boolean
	if Fighters.isMe(caster) then
		return true
	end
	for _, m in ipairs(targets or {}) do
		if Fighters.isMe(m) then
			return true
		end
	end
	return false
end

local function endDomain()
	if not state then
		return
	end
	for _, m in state.targets do
		if m.Parent then
			setRating(m, nil)
		end
	end
	state = nil
	HUD.extraStats.Domain = nil
	hideOverlay()
	removeHeadsets()
	clearStudio()
end

local function onDomainStart(e: any)
	for _, m in e.Targets or {} do
		Sound.play("ClockClick", m)
	end
	state = {
		caster = e.Caster,
		center = e.Center,
		radius = e.Radius,
		ends = e.Ends,
		targets = e.Targets or {},
	}
	putOnHeadset(e.Caster)
	buildStudio(e.Center, e.Radius)
	for _, m in state.targets do
		setRating(m, e.StartRating)
	end
	if involvesMe(e.Caster, e.Targets) then
		showOverlay(e.Caster)
	end
	if #state.targets == 0 then
		postChat("...nobody's here. chat, you play!", true)
	end
end

local function onEloDrop(e: any)
	local m: Model = e.Model
	setRating(m, e.Rating)
	flashRating(m, e.Rating)
	Sound.play("ClockClick", m)
	if e.Reason == "Whiff" then
		if math.random() < 0.6 then
			postChat(pick(Chat.Whiff))
		end
	elseif e.Drop >= D.BigHitDrop then
		postChat(string.format(pick(Chat.BigDrop), e.Rating), true)
	end
	-- Tier change: tell the caster their damage just went up.
	local before = EloRating.multiplier(e.Rating + e.Drop, D)
	if e.Multiplier > before then
		postChat(string.format("damage x%.2f", e.Multiplier), true)
	end
end

local function onEloCapped(e: any)
	setRating(e.Model, e.Rating, " (cap)")
	task.delay(0.4, function()
		if state and e.Model.Parent then
			setRating(e.Model, e.Model:GetAttribute("Elo") or e.Rating)
		end
	end)
	if math.random() < 0.3 then
		postChat(pick(Chat.Capped))
	end
end

------------------------------------------------------------------------------------------------
-- Cast cutscene
------------------------------------------------------------------------------------------------

local function headShot(model: Model?, distance: number, height: number): CFrame?
	local h = Fighters.head(model)
	if not h then
		return nil
	end
	local face = h.CFrame.LookVector
	return CFrame.lookAt(h.Position + face * distance + Vector3.new(0, height, 0), h.Position)
end

local function firstEnemy(ctx: any): Model?
	local list = ctx.Data.Enemies
	return list and list[1]
end

local castShots = {
	Headset = function(ctx, alpha)
		return headShot(ctx.Data.Caster, 5 - alpha * 1.5, 0.4), 45
	end,
	Glitch = function(ctx, alpha)
		local r = Fighters.root(ctx.Data.Caster)
		if not r then
			return nil
		end
		local a = alpha * 1.2
		local offset = Vector3.new(math.sin(a) * (10 + alpha * 14), 4 + alpha * 10, math.cos(a) * (10 + alpha * 14))
		return CFrame.lookAt(r.Position + offset, r.Position), 60 + alpha * 10
	end,
	Rating = function(ctx, alpha)
		local g = Fighters.root(ctx.Data.Caster)
		local enemy = Fighters.root(firstEnemy(ctx))
		if not g then
			return nil
		end
		if not enemy then
			return headShot(ctx.Data.Caster, 7, 1), 55
		end
		local toEnemy = Vector3.new(enemy.Position.X - g.Position.X, 0, enemy.Position.Z - g.Position.Z)
		if toEnemy.Magnitude < 1e-3 then
			toEnemy = Vector3.new(0, 0, -1)
		end
		local back = -toEnemy.Unit
		local shoulder = g.Position + back * (5 - alpha) + back:Cross(Vector3.yAxis) * 2 + Vector3.new(0, 3, 0)
		return CFrame.lookAt(shoulder, enemy.Position + Vector3.new(0, 2.5, 0)), 50 - alpha * 6
	end,
}

local castHooks = {
	onShot = function(ctx, shot)
		if shot == "Headset" then
			putOnHeadset(ctx.Data.Caster)
		elseif shot == "Glitch" then
			-- The glitch builds; the studio itself only appears if the wind-up completes (DomainStart).
			Sound.play("Glitch")
			if ctx.ownsCamera then
				glitchScreen(CombatClock.toReal(0.45))
			end
			Impact.boardShockwave(ctx.Data.Center or Vector3.zero, ctx.Data.Radius, 0.6)
		elseif shot == "Rating" then
			for _, m in ctx.Data.Enemies or {} do
				Sound.play("ClockClick", m)
			end
		end
	end,
}

-- If the cast is cut short (Reset), tear down whatever the cutscene already showed.
function GuessTheElo.onCancel(_ctx: any)
	if not state then
		hideOverlay()
		removeHeadsets()
		clearStudio()
		for model in playerBoards do
			setRating(model, nil)
		end
		for _, m in Fighters.all() do
			if m:GetAttribute("IsDummy") then
				DummyDisplay.setElo(m, nil)
			end
		end
	end
end

------------------------------------------------------------------------------------------------
-- Finisher cutscene
------------------------------------------------------------------------------------------------

local finisherRook: Model? = nil

local function bigText(text: string, seconds: number)
	local gui = Theme.make("ScreenGui", { Name = "ThreeHundred", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 60, Parent = playerGui() }) :: ScreenGui
	local l = Theme.label({
		Text = text,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.78),
		Size = UDim2.fromScale(0.3, 0.08),
		Font = Theme.FontHeavy,
		TextColor3 = Color3.fromRGB(255, 70, 70),
		TextStrokeTransparency = 0,
		Rotation = -3,
		Parent = gui,
	})
	TweenService:Create(l, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = UDim2.fromScale(0.8, 0.16) }):Play()
	task.delay(seconds, function()
		gui:Destroy()
	end)
end

local function shatterScreen()
	local gui = Theme.make("ScreenGui", { Name = "Shatter", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 58, Parent = playerGui() }) :: ScreenGui
	for _ = 1, D.ShatterShards do
		local size = math.random(40, 140)
		local shard = Theme.make("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5 + (math.random() - 0.5) * 0.3, 0.5 + (math.random() - 0.5) * 0.3),
			Size = UDim2.fromOffset(size, size * (0.3 + math.random())),
			Rotation = math.random(0, 360),
			BackgroundColor3 = Color3.fromRGB(220, 240, 255),
			BackgroundTransparency = 0.25,
			BorderSizePixel = 0,
			Parent = gui,
		}) :: Frame
		Theme.stroke(shard, Color3.new(1, 1, 1), 2)
		local a = math.random() * math.pi * 2
		TweenService:Create(shard, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Position = UDim2.fromScale(0.5 + math.cos(a) * 0.8, 0.5 + math.sin(a) * 0.8),
			Rotation = shard.Rotation + math.random(-180, 180),
			BackgroundTransparency = 1,
		}):Play()
	end
	task.delay(0.8, function()
		gui:Destroy()
	end)
end

local function shatterBoard(position: Vector3)
	for _ = 1, D.ShatterShards do
		local p = Impact.tempPart({
			Size = Vector3.new(math.random() * 3 + 1, 0.2, math.random() * 3 + 1),
			CFrame = CFrame.new(position + Vector3.new(math.random(-6, 6), -2.4, math.random(-6, 6)))
				* CFrame.Angles(math.random() * 0.6, math.random() * 6, math.random() * 0.6),
			Material = Enum.Material.Glass,
			Color = if math.random() < 0.5 then Color3.fromRGB(235, 236, 208) else Color3.fromRGB(119, 149, 86),
			Transparency = 0.2,
			Anchored = false,
			CanCollide = false,
		})
		p.AssemblyLinearVelocity = Vector3.new(math.random(-30, 30), math.random(25, 55), math.random(-30, 30))
		p.AssemblyAngularVelocity = Vector3.new(math.random(-10, 10), math.random(-10, 10), math.random(-10, 10))
		task.delay(1.2, function()
			p:Destroy()
		end)
	end
end

-- Length of a named shot in the running cutscene.
local function shotSeconds(ctx: any, name: string): number
	for _, s in ctx.Shots do
		if s.Name == name then
			return s.Seconds
		end
	end
	return 0
end

local function dropRook(ctx: any)
	local enemy = Fighters.root(ctx.Data.Enemy)
	if not enemy then
		return
	end
	local ground = enemy.Position - Vector3.new(0, 3, 0)
	local rook = Pieces.rook(
		D.FinisherRookScale,
		Vec.color(Config.Rook.Color),
		(Enum.Material :: any)[Config.Rook.ThrownMaterial] or Enum.Material.Foil,
		0
	)
	rook:PivotTo(CFrame.new(ground + Vector3.new(0, D.FinisherRookDropStuds, 0)))
	rook.Parent = Impact.folder()
	finisherRook = rook
	local fall = shotSeconds(ctx, "RookFall") + shotSeconds(ctx, "SkyWhip") * 0.5
	local value = Instance.new("CFrameValue")
	value.Value = rook:GetPivot()
	value.Changed:Connect(function(cf)
		rook:PivotTo(cf)
	end)
	TweenService:Create(value, TweenInfo.new(CombatClock.toReal(fall), Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Value = CFrame.new(ground) }):Play()
	task.delay(CombatClock.toReal(fall) + 0.05, function()
		value:Destroy()
	end)
end

local finisherShots = {
	Freeze = function(ctx, alpha)
		local cf = headShot(ctx.Data.Enemy, 6 - alpha, 0.8)
		return cf, 50
	end,
	Webcam = function(ctx, alpha)
		local cf = headShot(ctx.Data.Caster, 3.2 - alpha * 0.8, 0.2)
		if cf then
			-- Handheld wobble while he loses it.
			cf *= CFrame.Angles(math.sin(alpha * 40) * 0.01, math.cos(alpha * 33) * 0.01, 0)
		end
		return cf, 38
	end,
	SkyWhip = function(ctx, alpha)
		local enemy = Fighters.root(ctx.Data.Enemy)
		if not enemy then
			return nil
		end
		local e = math.sin(alpha * math.pi / 2)
		local eye = enemy.Position + Vector3.new(8, 2, 8)
		local look = enemy.Position + Vector3.new(0, 2 + e * 120, 0)
		return CFrame.lookAt(eye, look), 70
	end,
	RookFall = function(ctx, alpha)
		local enemy = Fighters.root(ctx.Data.Enemy)
		if not enemy then
			return nil
		end
		local eye = enemy.Position + Vector3.new(20, 4 + alpha * 6, 20)
		local rookPos = if finisherRook then finisherRook:GetPivot().Position else enemy.Position
		local look = enemy.Position:Lerp(rookPos, 0.5 * (1 - alpha))
		return CFrame.lookAt(eye, look), 60
	end,
	Impact = function(ctx, alpha)
		local enemy = Fighters.root(ctx.Data.Enemy)
		if not enemy then
			return nil
		end
		local eye = enemy.Position + Vector3.new(16 + alpha * 6, 8 + alpha * 4, 16 + alpha * 6)
		return CFrame.lookAt(eye, enemy.Position), 65
	end,
	Return = function(ctx, alpha)
		local g = Fighters.root(ctx.Data.Caster)
		local enemy = Fighters.root(ctx.Data.Enemy)
		if not g or not enemy then
			return nil
		end
		local mid = (g.Position + enemy.Position) / 2
		return CFrame.lookAt(mid + Vector3.new(0, 10 + alpha * 4, 24), mid), Config.Camera.DefaultFOV
	end,
}

local finisherHooks = {
	onStart = function(_ctx)
		postChat(pick(Chat.Finisher), true)
	end,
	onShot = function(ctx, shot)
		local mine = ctx.ownsCamera
		if shot == "Freeze" then
			if tintCC then
				local cc = tintCC
				TweenService:Create(cc, TweenInfo.new(0.1), { Saturation = -0.8 }):Play()
				task.delay(CombatClock.toReal(0.3), function()
					TweenService:Create(cc, TweenInfo.new(0.15), { Saturation = 0 }):Play()
				end)
			end
		elseif shot == "Webcam" then
			Sound.play("VO_ThreeHundred", ctx.Data.Caster)
			AnimPlayer.play(ctx.Data.Caster, "FinisherReaction", { Priority = AnimPlayer.Priority.Reaction })
			if mine then
				bigText(D.FinisherText, CombatClock.toReal(1.1))
				Shake.add("Medium")
			end
			postChat(pick(Chat.Finisher), true)
		elseif shot == "SkyWhip" then
			dropRook(ctx)
		elseif shot == "Impact" then
			local enemy = Fighters.root(ctx.Data.Enemy)
			if enemy then
				Impact.boardShockwave(enemy.Position, 24, 0.7)
				Impact.sparks(enemy.Position, true, Color3.fromRGB(255, 220, 120))
				shatterBoard(enemy.Position)
			end
			Impact.flash(Color3.new(1, 1, 1), 0.35)
			Shake.add("Heavy")
			if mine then
				shatterScreen()
				Impact.fovPunch()
			end
			if finisherRook then
				Pieces.fadeOut(finisherRook, 0.6)
				finisherRook = nil
			end
		end
	end,
	onEnd = function(_ctx)
		AnimPlayer.stop(_ctx.Data.Caster, "FinisherReaction", 0.2)
	end,
}

------------------------------------------------------------------------------------------------

function GuessTheElo.onStart(ctx: any)
	Sound.play("Glitch", ctx.Model, { PitchScale = 0.6 })
end

function GuessTheElo.init()
	CutscenePlayer.register("DomainCast", castShots, castHooks)
	CutscenePlayer.register("Finisher", finisherShots, finisherHooks)
	ClientBus.on("DomainStart", onDomainStart)
	ClientBus.on("DomainEnd", endDomain)
	-- The wind-up was hit: take the headset off again.
	ClientBus.on("DomainCancelled", function(_e)
		if not state then
			removeHeadsets()
		end
	end)
	ClientBus.on("EloDrop", onEloDrop)
	ClientBus.on("EloCapped", onEloCapped)
	RunService.RenderStepped:Connect(function()
		if not state then
			return
		end
		local left = math.max(0, state.ends - CombatClock.now())
		local text = string.format("LIVE  %ds", math.ceil(left))
		if timerLabel then
			timerLabel.Text = text
		end
		if Fighters.isMe(state.caster) then
			HUD.extraStats.Domain = "Domain " .. string.format("%ds", math.ceil(left))
		end
	end)
end

return GuessTheElo

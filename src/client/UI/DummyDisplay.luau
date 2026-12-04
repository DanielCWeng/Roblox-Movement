--[[
	DummyDisplay: the name plate over each dummy (name, behaviour mode or sparring status, HP bar, guard meter, its
	chess clock and Eval, Elo rating when rated) and floating damage numbers for every fighter.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local CombatClock = require(Shared.CombatClock)
local ChessClock = require(Shared.Core.ChessClock)

local Client = script.Parent.Parent
local ClientBus = require(Client.ClientBus)
local Fighters = require(Client.Fighters)
local Theme = require(script.Parent.Theme)

local DummyDisplay = {}

local boards: { [Model]: any } = {}
local Vec = require(Shared.Util.Vec)
local SPARRING_RED = Vec.color(Config.Sparring.OutlineColor)

local MODE_NAMES = {
	Idle = "Idle",
	Block = "Block",
	Counter = "Counter on hit 3",
	DashSpam = "Dash spam",
	Repeat = "Repeat same move",
	Projectile = "Projectile",
}

local function build(model: Model)
	local head = Fighters.head(model)
	if not head then
		return
	end
	local bb = Theme.make("BillboardGui", {
		Name = "DummyBoard",
		Adornee = head,
		Size = UDim2.fromOffset(220, 112),
		StudsOffsetWorldSpace = Vector3.new(0, 3.4, 0),
		AlwaysOnTop = true,
		LightInfluence = 0,
		MaxDistance = 150,
		Parent = head,
	}) :: BillboardGui
	local title = Theme.label({ Text = model:GetAttribute("DummyTitle") or "Training dummy", Size = UDim2.new(1, 0, 0, 20), Font = Theme.FontHeavy, TextColor3 = Theme.Gold, Parent = bb })
	local mode = Theme.label({ Text = "", Size = UDim2.new(1, 0, 0, 14), Position = UDim2.fromOffset(0, 20), Parent = bb })
	local _, hpFill = Theme.bar(bb, UDim2.fromOffset(10, 38), UDim2.new(1, -20, 0, 14), Color3.fromRGB(220, 70, 60))
	local hpText = Theme.label({ Text = "", Size = UDim2.new(1, -20, 0, 14), Position = UDim2.fromOffset(10, 38), ZIndex = 3, Parent = bb })
	local _, guardFill = Theme.bar(bb, UDim2.fromOffset(10, 55), UDim2.new(1, -20, 0, 6), Color3.fromRGB(110, 170, 255))
	local chess = Theme.label({ Text = "", Size = UDim2.new(1, 0, 0, 14), Position = UDim2.fromOffset(0, 63), TextColor3 = Color3.fromRGB(220, 220, 220), Parent = bb })
	local elo = Theme.label({ Text = "", Size = UDim2.new(1, 0, 0, 30), Position = UDim2.fromOffset(0, 80), Font = Theme.FontHeavy, TextColor3 = Color3.fromRGB(255, 255, 255), TextStrokeTransparency = 0, Parent = bb })
	boards[model] = { bb = bb, title = title, mode = mode, hpFill = hpFill, hpText = hpText, guardFill = guardFill, elo = elo, chess = chess }
end

local function update()
	for _, model in Fighters.all() do
		if model:GetAttribute("IsDummy") and not boards[model] then
			build(model)
		end
	end
	for model, b in boards do
		if model.Parent == nil then
			boards[model] = nil
			continue
		end
		local hp = model:GetAttribute("HP") or 0
		local maxHp = model:GetAttribute("MaxHP") or 1
		b.hpFill.Size = UDim2.fromScale(math.clamp(hp / maxHp, 0, 1), 1)
		b.hpText.Text = string.format("%d / %d", math.floor(hp + 0.5), maxHp)
		b.guardFill.Size = UDim2.fromScale(math.clamp(model:GetAttribute("Guard") or 0, 0, 1), 1)
		local stunned = model:GetAttribute("Stunned") or ""
		if stunned == "Ragdoll" and model:GetAttribute("Unescapable") then
			stunned = "Ragdoll, unescapable"
		end
		local now = CombatClock.now()
		if now < (model:GetAttribute("ZugzwangUntil") or 0) then
			stunned = if stunned ~= "" then stunned .. ", " .. Config.Zugzwang.Text else Config.Zugzwang.Text
		end
		local suffix = if stunned ~= "" then "  [" .. stunned .. "]" else ""
		local clockLeft = model:GetAttribute("Clock") or Config.Clock.StartSeconds
		local evalText = if now < (model:GetAttribute("AwakenedUntil") or 0) then "AWAKENED" else tostring(model:GetAttribute("EvalText") or "0.0")
		b.chess.Text = string.format("Clock %s   Eval %s", ChessClock.format(clockLeft), evalText)
		b.chess.TextColor3 = if model:GetAttribute("ClockLow") then Color3.fromRGB(255, 110, 100) else Color3.fromRGB(220, 220, 220)
		if not b.ko then
			b.title.Text = model:GetAttribute("DummyTitle") or "Training dummy"
		end
		if model:GetAttribute("DummyRole") == "Sparring" then
			local difficulty = model:GetAttribute("SparringDifficulty") or ""
			if model:GetAttribute("SparringActive") then
				b.title.TextColor3 = SPARRING_RED
				b.mode.Text = string.format("%s  vs %s%s", difficulty, model:GetAttribute("SparringPartner") or "?", suffix)
			else
				b.title.TextColor3 = Theme.Gold
				b.mode.Text = string.format("Hold E to spar  (%s)%s", difficulty, suffix)
			end
		else
			local m = model:GetAttribute("DummyMode")
			b.mode.Text = "Mode: " .. (MODE_NAMES[m] or tostring(m)) .. suffix
		end
	end
end

-- Elo rating text (used by the domain visuals). nil hides it.
function DummyDisplay.setElo(model: Model, text: string?, color: Color3?)
	local b = boards[model]
	if b then
		b.elo.Text = text or ""
		if color then
			b.elo.TextColor3 = color
		end
	end
end

function DummyDisplay.flashElo(model: Model)
	local b = boards[model]
	if not b then
		return
	end
	b.elo.TextColor3 = Color3.fromRGB(255, 80, 80)
	b.elo.Size = UDim2.new(1, 0, 0, 40)
	TweenService:Create(b.elo, TweenInfo.new(0.35), { TextColor3 = Color3.new(1, 1, 1), Size = UDim2.new(1, 0, 0, 30) }):Play()
end

local function damageNumber(e: any)
	local target = e.Target
	if not target or (e.Damage or 0) <= 0 then
		return
	end
	local head = Fighters.head(target)
	if not head then
		return
	end
	local bb = Theme.make("BillboardGui", {
		Adornee = head,
		Size = UDim2.fromOffset(90, 40),
		StudsOffsetWorldSpace = Vector3.new(math.random() * 3 - 1.5, 1.5, 0),
		AlwaysOnTop = true,
		LightInfluence = 0,
		Parent = head,
	}) :: BillboardGui
	local color = if e.Outcome == "Hit" then Color3.fromRGB(255, 236, 150) else Color3.fromRGB(170, 200, 255)
	local l = Theme.label({ Text = string.format("%.1f", e.Damage), Size = UDim2.fromScale(1, 1), Font = Theme.FontHeavy, TextColor3 = color, TextStrokeTransparency = 0, Parent = bb })
	TweenService:Create(bb, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		StudsOffsetWorldSpace = bb.StudsOffsetWorldSpace + Vector3.new(0, 3, 0),
	}):Play()
	TweenService:Create(l, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
	task.delay(0.85, function()
		bb:Destroy()
	end)
end

function DummyDisplay.init()
	RunService.RenderStepped:Connect(update)
	ClientBus.on("Hit", damageNumber)
	ClientBus.on("KO", function(e)
		local b = e.Model and boards[e.Model]
		if b then
			b.ko = true
			b.title.Text = "K.O."
			task.delay(Config.Dummy.RespawnAfterKOSeconds, function()
				b.ko = false
			end)
		end
	end)
end

return DummyDisplay

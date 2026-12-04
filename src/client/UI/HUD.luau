--[[
	HUD: your HP and guard meter, your chess clock and Eval bar, cooldown icons for dashes, skills 1-4, the R
	special (Gotham: Takeback) and the G awakening, and the training read-outs (combo counter, damage per second on
	the dummy, En Passant captures).
	  Clock: what's left for ragdoll escapes; red when it's below Config.Clock.LowTimeSeconds (time scramble).
	  Eval bar: fills with damage you deal; at "M1" the G slot lights up: press G to awaken, G again for the domain.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local CombatClock = require(Shared.CombatClock)
local Characters = require(Shared.Characters)
local ComboMeter = require(Shared.Core.ComboMeter)
local ChessClock = require(Shared.Core.ChessClock)

local Client = script.Parent.Parent
local ClientBus = require(Client.ClientBus)
local Fighters = require(Client.Fighters)
local ActionController = require(Client.Controller.ActionController)
local Theme = require(script.Parent.Theme)

local HUD = {}

local gui: ScreenGui
local hpFill: Frame
local hpText: TextLabel
local guardFill: Frame
local nameLabel: TextLabel
local comboLabel: TextLabel
local dpsLabel: TextLabel
local statsLabel: TextLabel
local clockLabel: TextLabel
local clockBox: Frame
local evalFill: Frame
local evalText: TextLabel
local hintLabel: TextLabel
local slots: { { key: string, cdKey: string, frame: Frame, shade: Frame, text: TextLabel } } = {}
local awakenSlot: any = nil
local meter = ComboMeter.new()
local captures = 0

HUD.extraStats = {} :: { [string]: string }

local function slot(parent: Instance, index: number, keyText: string, title: string, cdKey: string)
	local frame = Theme.make("Frame", {
		Size = UDim2.fromOffset(74, 74),
		Position = UDim2.fromOffset((index - 1) * 80, 0),
		BackgroundColor3 = Theme.Panel,
		BackgroundTransparency = 0.1,
		Parent = parent,
	}) :: Frame
	Theme.corner(frame, 8)
	Theme.stroke(frame)
	Theme.label({ Text = keyText, Size = UDim2.new(1, -8, 0.3, 0), Position = UDim2.fromOffset(4, 2), TextColor3 = Theme.Gold, TextXAlignment = Enum.TextXAlignment.Left, Parent = frame })
	local titleLabel = Theme.label({ Text = title, Size = UDim2.new(1, -6, 0.42, 0), Position = UDim2.new(0, 3, 0.4, 0), Font = Theme.FontHeavy, Parent = frame })
	local shade = Theme.make("Frame", {
		Size = UDim2.fromScale(1, 0),
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = frame,
	}) :: Frame
	Theme.corner(shade, 8)
	local text = Theme.label({ Text = "", Size = UDim2.fromScale(1, 0.4), Position = UDim2.fromScale(0, 0.3), ZIndex = 4, Font = Theme.FontHeavy, Parent = frame })
	local s = { key = keyText, cdKey = cdKey, frame = frame, shade = shade, text = text, title = titleLabel, total = 1 }
	table.insert(slots, s :: any)
	return s
end

local function build()
	gui = Theme.make("ScreenGui", { Name = "HUD", ResetOnSpawn = false, IgnoreGuiInset = false }) :: ScreenGui

	-- Bottom-left: name, HP and guard.
	local status = Theme.make("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 16, 1, -16),
		Size = UDim2.fromOffset(320, 124),
		BackgroundColor3 = Theme.Panel,
		BackgroundTransparency = 0.15,
		Parent = gui,
	}) :: Frame
	Theme.corner(status, 8)
	Theme.stroke(status)
	nameLabel = Theme.label({ Text = "", Size = UDim2.new(1, -16, 0, 22), Position = UDim2.fromOffset(8, 4), Font = Theme.FontHeavy, TextColor3 = Theme.Gold, TextXAlignment = Enum.TextXAlignment.Left, Parent = status })
	local _, fill = Theme.bar(status, UDim2.fromOffset(8, 30), UDim2.new(1, -16, 0, 20), Color3.fromRGB(90, 200, 90))
	hpFill = fill
	hpText = Theme.label({ Text = "", Size = UDim2.new(1, -16, 0, 18), Position = UDim2.fromOffset(8, 31), ZIndex = 3, Parent = status })
	local _, gfill = Theme.bar(status, UDim2.fromOffset(8, 56), UDim2.new(1, -16, 0, 10), Color3.fromRGB(110, 170, 255))
	guardFill = gfill
	-- Chess clock (left) and Eval bar (right).
	clockBox = Theme.make("Frame", {
		Position = UDim2.fromOffset(8, 74),
		Size = UDim2.fromOffset(96, 42),
		BackgroundColor3 = Color3.fromRGB(235, 235, 235),
		Parent = status,
	}) :: Frame
	Theme.corner(clockBox, 6)
	Theme.label({ Text = "CLOCK", Size = UDim2.new(1, 0, 0, 12), Position = UDim2.fromOffset(0, 2), TextColor3 = Color3.fromRGB(60, 60, 60), Parent = clockBox })
	clockLabel = Theme.label({ Text = "0:10.0", Size = UDim2.new(1, 0, 0, 26), Position = UDim2.fromOffset(0, 14), Font = Theme.FontHeavy, TextColor3 = Color3.fromRGB(20, 20, 20), Parent = clockBox })
	Theme.label({ Text = "EVAL", Size = UDim2.fromOffset(60, 12), Position = UDim2.fromOffset(112, 76), TextColor3 = Theme.Gold, TextXAlignment = Enum.TextXAlignment.Left, Parent = status })
	local evalBg = Theme.make("Frame", {
		Position = UDim2.fromOffset(112, 92),
		Size = UDim2.new(1, -120, 0, 22),
		BackgroundColor3 = Color3.fromRGB(40, 40, 44),
		Parent = status,
	}) :: Frame
	Theme.corner(evalBg, 4)
	evalFill = Theme.make("Frame", {
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = Color3.fromRGB(240, 240, 240),
		BorderSizePixel = 0,
		Parent = evalBg,
	}) :: Frame
	Theme.corner(evalFill, 4)
	evalText = Theme.label({ Text = "0.0", Size = UDim2.fromScale(1, 1), ZIndex = 3, Font = Theme.FontHeavy, TextColor3 = Color3.fromRGB(255, 255, 255), TextStrokeTransparency = 0.2, Parent = evalBg })

	-- Bottom-centre: ability slots.
	local bar = Theme.make("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -16),
		Size = UDim2.fromOffset(80 * 9, 74),
		BackgroundTransparency = 1,
		Parent = gui,
	}) :: Frame
	slot(bar, 1, "Q+A/D", "SIDE", "DashSide")
	slot(bar, 2, "Q+S", "BACK", "DashBack")
	slot(bar, 3, "Q+W", "FRONT", "DashFront")
	local def = Characters.get("Gotham")
	local i = 4
	for n, s in { "Skill1", "Skill2", "Skill3", "Skill4" } do
		local id = def.Slots[s]
		local move = id and def.Moves[id]
		if move then
			slot(bar, i, tostring(n), move.Params.Title or id, move.CooldownKey or id)
			i += 1
		end
	end
	if def.Special then
		slot(bar, i, "R", string.upper(def.Special), def.Special)
		i += 1
	end
	if def.Awakening then
		awakenSlot = slot(bar, i, "G", def.Awakening.Title or "AWAKEN", "")
		awakenSlot.baseTitle = def.Awakening.Title or "AWAKEN"
	end
	-- Above the slots: what you can do right now (escape the knockdown, ...).
	hintLabel = Theme.label({
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -98),
		Size = UDim2.fromOffset(420, 24),
		Font = Theme.FontHeavy,
		Text = "",
		TextStrokeTransparency = 0.3,
		Parent = gui,
	})

	-- Top-right: training read-outs.
	local panel = Theme.make("Frame", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -16, 0, 16),
		Size = UDim2.fromOffset(230, 110),
		BackgroundColor3 = Theme.Panel,
		BackgroundTransparency = 0.15,
		Parent = gui,
	}) :: Frame
	Theme.corner(panel, 8)
	Theme.stroke(panel)
	comboLabel = Theme.label({ Text = "Combo 0", Size = UDim2.new(1, -16, 0, 34), Position = UDim2.fromOffset(8, 6), Font = Theme.FontHeavy, TextColor3 = Theme.Gold, TextXAlignment = Enum.TextXAlignment.Left, Parent = panel })
	dpsLabel = Theme.label({ Text = "DPS 0.0", Size = UDim2.new(1, -16, 0, 24), Position = UDim2.fromOffset(8, 42), TextXAlignment = Enum.TextXAlignment.Left, Parent = panel })
	statsLabel = Theme.label({ Text = "", Size = UDim2.new(1, -16, 0, 36), Position = UDim2.fromOffset(8, 68), TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, Parent = panel })

	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
end

local function update()
	local m = Fighters.me()
	if not m then
		return
	end
	local now = CombatClock.now()
	local hp = m:GetAttribute("HP") or 0
	local maxHp = m:GetAttribute("MaxHP") or 1
	hpFill.Size = UDim2.fromScale(math.clamp(hp / maxHp, 0, 1), 1)
	hpText.Text = string.format("%d / %d", math.floor(hp + 0.5), maxHp)
	guardFill.Size = UDim2.fromScale(math.clamp(m:GetAttribute("Guard") or 0, 0, 1), 1)
	nameLabel.Text = tostring(m:GetAttribute("DisplayName") or "")
	-- Clock and Eval.
	local C = Config.Clock
	local left = m:GetAttribute("Clock") or C.StartSeconds
	local low = m:GetAttribute("ClockLow") == true
	clockLabel.Text = ChessClock.format(left)
	clockBox.BackgroundColor3 = if low then Color3.fromRGB(220, 60, 50) else Color3.fromRGB(235, 235, 235)
	clockLabel.TextColor3 = if low then Color3.fromRGB(255, 255, 255) else Color3.fromRGB(20, 20, 20)
	local E = Config.Eval
	local eval = m:GetAttribute("Eval") or 0
	local mate = m:GetAttribute("EvalMate") == true
	local awakenedUntil = m:GetAttribute("AwakenedUntil") or 0
	local awakened = now < awakenedUntil
	evalFill.Size = UDim2.fromScale(math.clamp(eval / E.Max, 0, 1), 1)
	evalFill.BackgroundColor3 = if mate or awakened then Theme.Gold else Color3.fromRGB(240, 240, 240)
	evalText.Text = if awakened then "AWAKENED" else tostring(m:GetAttribute("EvalText") or "0.0")
	-- Knockdown hint.
	local stunned = m:GetAttribute("Stunned")
	if stunned == "Ragdoll" then
		if m:GetAttribute("Unescapable") then
			hintLabel.Text = "Unescapable knockdown"
			hintLabel.TextColor3 = Color3.fromRGB(200, 200, 210)
		elseif m:GetAttribute("CanEscape") then
			hintLabel.Text = string.format("Q + A/D: escape  (-%.0fs clock)", C.EscapeCostSeconds)
			hintLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
		elseif left < C.EscapeCostSeconds then
			hintLabel.Text = "No time to escape"
			hintLabel.TextColor3 = Color3.fromRGB(255, 110, 100)
		else
			hintLabel.Text = ""
		end
	else
		hintLabel.Text = ""
	end
	for _, s in slots :: { any } do
		if s == awakenSlot then
			continue
		end
		local readyAt = ActionController.readyAt[s.cdKey]
		local remaining = if readyAt then math.max(0, readyAt - now) else 0
		if remaining > 0 then
			s.total = math.max(s.total or 1, remaining)
			s.shade.Size = UDim2.fromScale(1, remaining / s.total)
			s.text.Text = string.format("%.1f", remaining)
		else
			s.total = 0
			s.shade.Size = UDim2.fromScale(1, 0)
			s.text.Text = ""
		end
	end
	if awakenSlot then
		local s = awakenSlot
		local A = Config.Awakening
		local stroke = s.frame:FindFirstChildOfClass("UIStroke")
		if awakened then
			local domainsLeft = m:GetAttribute("DomainsLeft") or 0
			local retryAt = m:GetAttribute("DomainRetryAt") or 0
			s.title.Text = if domainsLeft > 0 then "DOMAIN" else "AWAKENED"
			s.shade.Size = UDim2.fromScale(1, 1 - math.clamp((awakenedUntil - now) / A.DurationSeconds, 0, 1))
			if domainsLeft <= 0 then
				s.text.Text = "USED"
			elseif now < retryAt then
				s.text.Text = string.format("%.1f", retryAt - now)
			else
				s.text.Text = string.format("%ds", math.ceil(awakenedUntil - now))
			end
			s.text.TextColor3 = Theme.Gold
		else
			s.title.Text = s.baseTitle
			s.shade.Size = UDim2.fromScale(1, if mate then 0 else 1 - math.clamp(eval / E.Max, 0, 1))
			s.text.Text = if mate then E.MateText else ""
			s.text.TextColor3 = Theme.Gold
		end
		if stroke then
			stroke.Color = if mate or awakened then Color3.fromRGB(255, 240, 170) else Theme.Gold
			stroke.Thickness = if mate or awakened then 3 else 1.5
		end
	end
	local CM = Config.ComboMeter
	comboLabel.Text = string.format("Combo %d", ComboMeter.currentCount(meter, now, CM.ResetAfterSeconds))
	dpsLabel.Text = string.format("DPS %.1f  (last %ds)", ComboMeter.dps(meter, now, CM.DpsWindowSeconds), CM.DpsWindowSeconds)
	local lines = {}
	if captures > 0 then
		table.insert(lines, string.format("En Passant captures: %d", captures))
	end
	for _, v in HUD.extraStats do
		table.insert(lines, v)
	end
	statsLabel.Text = table.concat(lines, "\n")
end

function HUD.setCaptures(n: number)
	captures = n
end

function HUD.init()
	build()
	RunService.RenderStepped:Connect(update)
	ClientBus.on("Hit", function(e)
		if Fighters.isMe(e.Attacker) and (e.Damage or 0) > 0 then
			ComboMeter.record(meter, CombatClock.now(), e.Damage, Config.ComboMeter.ResetAfterSeconds)
		end
	end)
	ClientBus.on("Reset", function()
		ComboMeter.reset(meter)
		captures = 0
	end)
end

return HUD

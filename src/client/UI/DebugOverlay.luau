--[[
	DebugOverlay (developer only): frame-data bars and the hitbox/hurtbox visualiser.

	Frame bar colours (Config.Debug.FrameBarColors): startup green, active red, recovery dark blue,
	i-frames light blue (strip under the bar), hitstop white, passive tell (extra startup) yellow.
	A white cursor sweeps across as the move plays (slow-mo it with the dummy menu to read it frame by frame).
	Above the bars, one line per fighter with the combat systems v2 state: Clock, Eval, whether a ragdoll escape is
	allowed right now, Zugzwang and awakening time left.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local CombatClock = require(Shared.CombatClock)
local Characters = require(Shared.Characters)
local MoveTimeline = require(Shared.Core.MoveTimeline)
local ChessClock = require(Shared.Core.ChessClock)
local Vec = require(Shared.Util.Vec)

local Client = script.Parent.Parent
local ClientBus = require(Client.ClientBus)
local Fighters = require(Client.Fighters)
local Impact = require(Client.Effects.Impact)
local Theme = require(script.Parent.Theme)

local DebugOverlay = {}

local D = Config.Debug
local FPS = Config.FPS
local PX = D.FrameBarPixelsPerFrame
local ROW_HEIGHT = 46

local gui: ScreenGui
local container: Frame
local rows: { [Model]: any } = {}
local rowOrder = 0
local hurtboxes: { [Model]: BoxHandleAdornment } = {}
local stateLabel: TextLabel

local function color(name: string): Color3
	return Vec.color(D.FrameBarColors[name])
end

local function segment(parent: Instance, x: number, w: number, y: number, h: number, c: Color3, z: number?)
	local f = Instance.new("Frame")
	f.Position = UDim2.fromOffset(x, y)
	f.Size = UDim2.fromOffset(math.max(1, w), h)
	f.BackgroundColor3 = c
	f.BorderSizePixel = 0
	f.ZIndex = z or 2
	f.Parent = parent
	return f
end

local function rowFor(model: Model): any
	local r = rows[model]
	if r then
		return r
	end
	rowOrder += 1
	local frame = Theme.make("Frame", {
		Size = UDim2.new(1, 0, 0, ROW_HEIGHT),
		BackgroundTransparency = 1,
		LayoutOrder = if Fighters.isMe(model) then 0 else rowOrder,
		Parent = container,
	}) :: Frame
	local title = Theme.label({ Text = "", Size = UDim2.new(1, 0, 0, 16), TextXAlignment = Enum.TextXAlignment.Left, Parent = frame })
	local bar = Theme.make("Frame", { Position = UDim2.fromOffset(0, 18), Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1, Parent = frame }) :: Frame
	r = { frame = frame, title = title, bar = bar, timeline = nil, cursor = nil }
	rows[model] = r
	return r
end

local function onMoveStart(e: any)
	if not gui.Enabled or not e.Model then
		return
	end
	local def = Characters.get(e.CharacterId)
	local move = def and def.Moves[e.MoveId]
	if not move then
		return
	end
	local r = rowFor(e.Model)
	for _, c in r.bar:GetChildren() do
		c:Destroy()
	end
	local extraF = math.floor((e.ExtraStartup or 0) * FPS + 0.5)
	local x = 0
	local function seg(frames: number, name: string)
		if frames > 0 then
			segment(r.bar, x, frames * PX - 1, 0, 16, color(name))
			x += frames * PX
		end
	end
	seg(move.Startup, "Startup")
	seg(extraF, "Tell")
	seg(move.Active, "Active")
	seg(move.Recovery, "Recovery")
	local iframesText = "none"
	if move.IFrames then
		local shift = if move.Category == "Attack" and not move.AllowStartupIFrames then extraF else 0
		local from, to = move.IFrames.From + shift, move.IFrames.To + shift
		segment(r.bar, (from - 1) * PX, (to - from + 1) * PX - 1, 18, 7, color("IFrames"))
		iframesText = string.format("%d-%d", from, to)
	end
	-- Frame ticks every 5 frames.
	local total = move.Startup + extraF + move.Active + move.Recovery
	for f = 5, total, 5 do
		segment(r.bar, f * PX - 1, 1, 0, 4, Color3.new(0, 0, 0), 3)
	end
	r.cursor = segment(r.bar, 0, 2, -2, 28, Color3.new(1, 1, 1), 5)
	r.timeline = MoveTimeline.new(e.Start, move.Startup, move.Active, move.Recovery, FPS, e.ExtraStartup or 0)
	r.title.Text = string.format(
		"%s  %s   startup %d%s  active %d  recovery %d  (total %d)   i-frames %s",
		if Fighters.isMe(e.Model) then "YOU" else tostring(e.Model:GetAttribute("DisplayName") or e.Model.Name),
		e.MoveId,
		move.Startup,
		if extraF > 0 then string.format(" +%d tell", extraF) else "",
		move.Active,
		move.Recovery,
		total,
		iframesText
	)
end

local function onHit(e: any)
	local hs = e.Hitstop or 0
	if hs <= 0 then
		return
	end
	for _, m in { e.Attacker, e.Target } do
		local r = m and rows[m]
		if r and r.timeline then
			local now = CombatClock.now()
			local at = MoveTimeline.elapsed(r.timeline, now)
			MoveTimeline.addPause(r.timeline, now, hs)
			-- Hitstop shows as a white mark above the bar where the move froze (the cursor stops there).
			segment(r.bar, at * FPS * PX, hs * FPS * PX, -6, 5, color("Hitstop"), 4)
		end
	end
end

local function drawHitbox(e: any)
	if not workspace:GetAttribute("DebugHitboxes") then
		return
	end
	local c = Vec.color(D.HitboxColor)
	local p = Impact.tempPart({
		Shape = if e.Shape == "Sphere" then Enum.PartType.Ball else Enum.PartType.Block,
		Size = e.Size,
		CFrame = e.CFrame,
		Material = Enum.Material.ForceField,
		Color = c,
		Transparency = 0.3,
	})
	task.delay(CombatClock.toReal(e.Seconds), function()
		p:Destroy()
	end)
end

local function updateHurtboxes()
	local on = workspace:GetAttribute("DebugHitboxes") == true
	for _, m in Fighters.all() do
		local root = Fighters.root(m)
		local box = hurtboxes[m]
		if on and root and not box then
			local b = Instance.new("BoxHandleAdornment")
			b.Size = Vec.v3(Config.Fighter.HurtboxHalfSize) * 2
			b.Color3 = Vec.color(D.HurtboxColor)
			b.Transparency = 0.7
			b.AlwaysOnTop = false
			b.ZIndex = 1
			b.Adornee = root
			b.Parent = root
			hurtboxes[m] = b
		elseif not on and box then
			box:Destroy()
			hurtboxes[m] = nil
		end
	end
	for m, b in hurtboxes do
		if m.Parent == nil then
			b:Destroy()
			hurtboxes[m] = nil
		end
	end
end

local function step()
	updateHurtboxes()
	if not gui.Enabled then
		return
	end
	local now = CombatClock.now()
	local lines = {}
	for _, m in Fighters.all() do
		local name = if Fighters.isMe(m) then "You" else tostring(m:GetAttribute("DummyTitle") or m.Name)
		local parts = {
			string.format("%-16s Clock %s%s", name, ChessClock.format(m:GetAttribute("Clock") or 0), if m:GetAttribute("ClockLow") then " LOW" else ""),
			"Eval " .. tostring(m:GetAttribute("EvalText") or "?"),
		}
		local stunned = m:GetAttribute("Stunned") or ""
		if stunned == "Ragdoll" then
			table.insert(parts, if m:GetAttribute("Unescapable") then "Down (unescapable)" elseif m:GetAttribute("CanEscape") then "Down (can escape)" else "Down (no escape)")
		end
		local z = (m:GetAttribute("ZugzwangUntil") or 0) - now
		if z > 0 then
			table.insert(parts, string.format("Zugzwang %.1fs", z))
		end
		local a = (m:GetAttribute("AwakenedUntil") or 0) - now
		if a > 0 then
			table.insert(parts, string.format("Awakened %.0fs, domains left %d", a, m:GetAttribute("DomainsLeft") or 0))
		end
		table.insert(lines, table.concat(parts, "  |  "))
	end
	stateLabel.Text = table.concat(lines, "\n")
	stateLabel.Size = UDim2.new(1, 0, 0, 14 * math.max(1, #lines))
	for m, r in rows do
		if m.Parent == nil then
			r.frame:Destroy()
			rows[m] = nil
		elseif r.timeline and r.cursor then
			local e = MoveTimeline.elapsed(r.timeline, now)
			r.cursor.Position = UDim2.fromOffset(math.min(e, MoveTimeline.totalSeconds(r.timeline)) * FPS * PX, -2)
		end
	end
end

function DebugOverlay.setVisible(on: boolean)
	gui.Enabled = on
end

function DebugOverlay.init(visible: boolean)
	local allowed = Players.LocalPlayer:GetAttribute("DebugAllowed") == true
	gui = Theme.make("ScreenGui", { Name = "DebugOverlay", ResetOnSpawn = false, Enabled = visible and allowed }) :: ScreenGui
	container = Theme.make("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -110),
		Size = UDim2.fromOffset(620, 210),
		BackgroundColor3 = Theme.Panel,
		BackgroundTransparency = 0.25,
		Parent = gui,
	}) :: Frame
	Theme.corner(container, 6)
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 8)
	pad.PaddingTop = UDim.new(0, 6)
	pad.Parent = container
	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, 2)
	layout.Parent = container
	-- Legend.
	local legend = Theme.make("Frame", { Size = UDim2.new(1, 0, 0, 14), BackgroundTransparency = 1, LayoutOrder = -1, Parent = container }) :: Frame
	local lx = 0
	for _, name in { "Startup", "Active", "Recovery", "IFrames", "Hitstop", "Tell" } do
		segment(legend, lx, 10, 2, 10, color(name))
		Theme.label({ Text = if name == "IFrames" then "i-frames" else string.lower(name), Size = UDim2.fromOffset(70, 14), Position = UDim2.fromOffset(lx + 13, 0), TextXAlignment = Enum.TextXAlignment.Left, Parent = legend })
		lx += 90
	end
	stateLabel = Theme.label({
		Text = "",
		Size = UDim2.new(1, 0, 0, 14),
		LayoutOrder = -2,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		Font = Enum.Font.Code,
		TextScaled = false,
		TextSize = 13,
		TextColor3 = Color3.fromRGB(230, 230, 230),
		Parent = container,
	})
	if allowed then
		gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	end
	ClientBus.on("MoveStart", onMoveStart)
	ClientBus.on("Hit", onHit)
	ClientBus.on("HitboxDebug", drawHitbox)
	RunService.RenderStepped:Connect(step)
end

return DebugOverlay

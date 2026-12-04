--[[
	Knight Fork visuals: the L-shaped leap (your client moves your character) with a knight-shaped gold trail,
	and on landing forked lightning linking Gotham to each target and the two targets to each other.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local CombatClock = require(Shared.CombatClock)
local Motion = require(Shared.Util.Motion)
local Vec = require(Shared.Util.Vec)

local Client = script.Parent.Parent.Parent
local ClientBus = require(Client.ClientBus)
local Fighters = require(Client.Fighters)
local Sound = require(Client.Effects.Sound)
local Impact = require(Client.Effects.Impact)
local MoveVisuals = require(script.Parent.Parent.MoveVisuals)
local Pieces = require(script.Parent.Pieces)

local KnightFork = { Ids = { "KnightFork" } }

local K = Config.Characters.Gotham.KnightFork
local FPS = Config.FPS
local GOLD = Vec.color(Config.Arena.Gold)
local LIGHTNING = Color3.fromRGB(255, 240, 140)
local TRAIL_INTERVAL = 0.05
local LIGHTNING_SEGMENTS = 7
local LIGHTNING_JITTER = 1.2

function KnightFork.onStart(ctx: any)
	local model = ctx.Model
	local root = Fighters.root(model)
	if not root then
		return
	end
	local move = ctx.Move
	local p = move.Params
	if ctx.IsOwn then
		local hum = Fighters.humanoid(model)
		local look = root.CFrame.LookVector
		local forward = if ctx.Args and ctx.Args.Dir then Vec.flat(ctx.Args.Dir) else Vec.flat(look)
		local sideSign = if ctx.Args and (ctx.Args.Side or 1) < 0 then -1 else 1
		local side = forward:Cross(Vector3.yAxis) * sideSign
		root.CFrame = CFrame.lookAt(root.Position, root.Position + forward)
		if hum then
			hum.AutoRotate = false
			CombatClock.delay(MoveVisuals.totalSeconds(move), function()
				if hum.Parent then
					hum.AutoRotate = true
				end
			end)
		end
		Motion.knightLeap(
			root,
			forward,
			side,
			p.ForwardStuds,
			p.SideStuds,
			p.RiseStuds,
			CombatClock.toReal(p.RiseFrames / FPS),
			CombatClock.toReal(p.CutFrames / FPS)
		)
	end
	-- Knight-shaped trail for the whole leap.
	local leapSeconds = move.Startup / FPS + (ctx.ExtraStartup or 0)
	local untilT = CombatClock.now() + leapSeconds
	task.spawn(function()
		while CombatClock.now() < untilT and MoveVisuals.current(model) == ctx and root.Parent do
			local ghost = Pieces.knight(1.1, GOLD, Enum.Material.Neon, 0.4)
			ghost.Parent = Impact.folder()
			ghost:PivotTo(root.CFrame * CFrame.new(0, -2.5, 0))
			Pieces.fadeOut(ghost, 0.3)
			task.wait(TRAIL_INTERVAL)
		end
	end)
end

function KnightFork.onCancel(ctx: any)
	if ctx.IsOwn then
		local root = Fighters.root(ctx.Model)
		if root then
			Motion.stop(root)
		end
		local hum = Fighters.humanoid(ctx.Model)
		if hum then
			hum.AutoRotate = true
		end
	end
end

local function bolt(a: Vector3, b: Vector3, seconds: number)
	local points = { a }
	for i = 1, LIGHTNING_SEGMENTS - 1 do
		local t = i / LIGHTNING_SEGMENTS
		local jitter = Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 2 * LIGHTNING_JITTER
		table.insert(points, a:Lerp(b, t) + jitter)
	end
	table.insert(points, b)
	for i = 1, #points - 1 do
		local p0, p1 = points[i], points[i + 1]
		local len = (p1 - p0).Magnitude
		local seg = Impact.tempPart({
			Size = Vector3.new(0.25, 0.25, len),
			CFrame = CFrame.lookAt((p0 + p1) / 2, p1),
			Material = Enum.Material.Neon,
			Color = LIGHTNING,
		})
		TweenService:Create(seg, TweenInfo.new(seconds), { Transparency = 1, Size = Vector3.new(0.05, 0.05, len) }):Play()
		task.delay(seconds + 0.05, function()
			seg:Destroy()
		end)
	end
end

function KnightFork.init()
	ClientBus.on("KnightFork", function(e)
		Impact.boardShockwave(e.Position, K.RadiusStuds, 0.4)
		local caster = Fighters.root(e.Caster)
		local targets = {}
		for _, m in e.Targets or {} do
			local r = Fighters.root(m)
			if r then
				table.insert(targets, r)
			end
		end
		if #targets == 0 or not caster then
			return
		end
		Sound.play("Lightning", e.Caster)
		local seconds = CombatClock.toReal(K.LightningSeconds)
		-- Flicker: redraw the bolts a few times while they fade.
		for flick = 0, 2 do
			task.delay(flick * seconds / 4, function()
				for _, t in targets do
					bolt(caster.Position, t.Position, seconds / 2)
				end
				if #targets >= 2 then
					bolt(targets[1].Position, targets[2].Position, seconds / 2)
				end
			end)
		end
	end)
end

return KnightFork

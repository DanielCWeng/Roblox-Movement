--[[
	DummyService: spawns the training dummies, owns the dummy menu and the debug tools (slow motion, hitboxes,
	reset), and runs each dummy's brain.

	Behaviour modes (docs/mvp.md section 5): Idle, Block, Counter, DashSpam, Repeat, Projectile.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Net = require(Shared.Net)
local CombatClock = require(Shared.CombatClock)
local Vec = require(Shared.Util.Vec)
local FighterState = require(Shared.Core.FighterState)

local Services = require(script.Parent.Parent.Services)
local CombatFolder = script.Parent.Parent.Combat
local Registry = require(CombatFolder.Registry)
local Hooks = require(CombatFolder.Hooks)
local Broadcast = require(CombatFolder.Broadcast)
local Hitbox = require(CombatFolder.Hitbox)
local Brain = require(script.Parent.Brain)

local DummyService = {}

DummyService.MODES = { "Idle", "Block", "Counter", "DashSpam", "Repeat", "Projectile" }
DummyService.mode = "Idle"

local dummies: { any } = {}
local slowMoOn = false
local arenaCenter = Vector3.zero

local function debugAllowed(player: Player): boolean
	return RunService:IsStudio() or Config.Debug.AllowInLiveGame or player.UserId == game.CreatorId
end

local function buildModel(name: string): Model
	local desc = Instance.new("HumanoidDescription")
	-- Straw-and-wood practice dummy colours.
	local wood = Color3.fromRGB(176, 132, 82)
	local straw = Color3.fromRGB(214, 190, 120)
	desc.HeadColor = straw
	desc.TorsoColor = wood
	desc.LeftArmColor = straw
	desc.RightArmColor = straw
	desc.LeftLegColor = wood
	desc.RightLegColor = wood
	local model = Players:CreateHumanoidModelFromDescription(desc, Enum.HumanoidRigType.R15)
	model.Name = name
	-- The client animates the dummy's joints itself; remove the default animation script.
	for _, d in model:GetDescendants() do
		if d.Name == "Animate" and (d:IsA("LocalScript") or d:IsA("Script")) then
			d:Destroy()
		end
	end
	local hum = model:FindFirstChildOfClass("Humanoid") :: Humanoid
	hum.RequiresNeck = false
	hum.BreakJointsOnDeath = false
	hum.MaxHealth = math.huge
	hum.Health = math.huge
	hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	hum.WalkSpeed = Config.Dummy.WalkSpeed
	return model
end

local function spawnPoint(index: number): CFrame
	local offset = if index == 1 then Config.Dummy.SpawnOffset else Config.Dummy.SecondDummyOffset
	local pos = arenaCenter + Vec.v3(offset) + Vector3.new(0, 3, 0)
	-- Face the player spawn.
	return CFrame.lookAt(pos, Vector3.new(arenaCenter.X, pos.Y, arenaCenter.Z + 40))
end

local function placeDummy(f: any)
	local cf = spawnPoint(f.extra.dummyIndex)
	f.model:PivotTo(cf)
	f.root.AssemblyLinearVelocity = Vector3.zero
end

local function spawnDummy(index: number): any
	local model = buildModel(if index == 1 then "TrainingDummy" else "TrainingDummy2")
	model:PivotTo(spawnPoint(index))
	model.Parent = workspace
	local root = model:FindFirstChild("HumanoidRootPart") :: BasePart
	pcall(function()
		root:SetNetworkOwner(nil)
	end)
	local f = Registry.add(model, "TrainingDummy", nil)
	f.extra.dummyIndex = index
	f.extra.lastHit = -math.huge
	f.extra.brain = Brain.new(f)
	model:SetAttribute("DummyMode", DummyService.mode)
	table.insert(dummies, f)
	return f
end

local function removeDummy(index: number)
	for i = #dummies, 1, -1 do
		local f = dummies[i]
		if f.extra.dummyIndex == index then
			table.remove(dummies, i)
			f.model:Destroy()
		end
	end
end

function DummyService.all(): { any }
	return dummies
end

function DummyService.setMode(mode: string)
	if not table.find(DummyService.MODES, mode) then
		return
	end
	DummyService.mode = mode
	for _, f in dummies do
		f.model:SetAttribute("DummyMode", mode)
		Brain.reset(f.extra.brain)
		if mode ~= "Block" then
			Services.Combat.handle(f, { Type = "Block", Down = false })
		end
		f.humanoid:MoveTo(f.root.Position)
	end
	workspace:SetAttribute("DummyMode", mode)
end

function DummyService.resetAll()
	Services.Projectiles.clear()
	for _, f in Registry.all() do
		Services.Combat.resetFighter(f)
		if f.isDummy then
			placeDummy(f)
			Brain.reset(f.extra.brain)
			f.extra.lastHit = -math.huge
		end
	end
	Hooks.fire("Reset")
	Broadcast.all({ Type = "Reset" })
end

function DummyService.onKO(f: any)
	Broadcast.all({ Type = "KO", Model = f.model })
	task.delay(Config.Dummy.RespawnAfterKOSeconds, function()
		if f.model.Parent then
			Services.Combat.resetFighter(f)
			placeDummy(f)
			Brain.reset(f.extra.brain)
			Broadcast.all({ Type = "DummyRespawn", Model = f.model })
		end
	end)
end

local function setSlowMo(on: boolean)
	slowMoOn = on
	CombatClock.setSource("DebugSlowMo", if on then Config.SlowMo.DebugScale else nil)
	workspace:SetAttribute("DebugSlowMo", on)
end

local function onDummyRemote(player: Player, cmd: any, value: any)
	if type(cmd) ~= "string" then
		return
	end
	if cmd == "SetMode" and type(value) == "string" then
		DummyService.setMode(value)
	elseif cmd == "Reset" then
		DummyService.resetAll()
	elseif cmd == "SecondDummy" then
		if value == true and #dummies < 2 then
			spawnDummy(2)
		elseif value == false then
			removeDummy(2)
		end
		workspace:SetAttribute("SecondDummy", #dummies >= 2)
	elseif debugAllowed(player) then
		if cmd == "SlowMo" then
			setSlowMo(value == true)
		elseif cmd == "Hitboxes" then
			Hitbox.debugEnabled = value == true
			workspace:SetAttribute("DebugHitboxes", Hitbox.debugEnabled)
		end
	end
end

local function nearestPlayerFighter(from: Vector3): any?
	local best, bestD = nil, math.huge
	for _, f in Registry.all() do
		if not f.isDummy and f:alive() then
			local d = (f.root.Position - from).Magnitude
			if d < bestD then
				best, bestD = f, d
			end
		end
	end
	return best
end

local function tick(now: number, dt: number)
	for _, f in dummies do
		if f:alive() then
			-- Auto-heal when left alone.
			local heal = Config.Dummy.AutoHealAfterSeconds
			if heal > 0 and now - f.extra.lastHit > heal and f.state.hp < f.state.maxHp then
				FighterState.heal(f.state, f.state.maxHp)
				f:sync(now)
			end
			Brain.step(f.extra.brain, DummyService.mode, nearestPlayerFighter(f.root.Position), now, dt)
		end
	end
end

function DummyService.init(center: Vector3)
	arenaCenter = center
	Services.Dummy = DummyService
	Net.get("Dummy").OnServerEvent:Connect(onDummyRemote)
	Players.PlayerAdded:Connect(function(p)
		p:SetAttribute("DebugAllowed", debugAllowed(p))
	end)
	for _, p in Players:GetPlayers() do
		p:SetAttribute("DebugAllowed", debugAllowed(p))
	end
	workspace:SetAttribute("DummyMode", DummyService.mode)
	workspace:SetAttribute("DebugHitboxes", Hitbox.debugEnabled)
	workspace:SetAttribute("DebugSlowMo", slowMoOn)
	workspace:SetAttribute("SecondDummy", false)

	Hooks.on("HitApplied", function(_attacker, target, _move, _result, now)
		if target.isDummy then
			target.extra.lastHit = now
		end
	end)
	Hooks.on("Tick", tick)
	Brain.init()
	spawnDummy(1)
end

return DummyService

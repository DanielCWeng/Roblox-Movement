--[[
	DummyService: spawns the two practice dummies, owns the dummy menu and the debug tools (slow motion, hitboxes,
	reset), and runs each dummy's brain.

	  Training dummy (left)  stands still and takes hits. The dummy menu's behaviour modes drive it
	                         (docs/mvp.md section 5): Idle, Block, Counter, DashSpam, Repeat, Projectile.
	  Sparring dummy (right) off by default; hold E on it to make it fight you (Sparring.luau + SparringBrain).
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
local ChessClock = require(Shared.Core.ChessClock)

local Services = require(script.Parent.Parent.Services)
local CombatFolder = script.Parent.Parent.Combat
local Registry = require(CombatFolder.Registry)
local Hooks = require(CombatFolder.Hooks)
local Broadcast = require(CombatFolder.Broadcast)
local Hitbox = require(CombatFolder.Hitbox)
local Brain = require(script.Parent.Brain)
local Sparring = require(script.Parent.Sparring)

local DummyService = {}

DummyService.MODES = { "Idle", "Block", "Counter", "DashSpam", "Repeat", "Projectile" }
DummyService.mode = "Idle"
DummyService.difficulty = Config.Sparring.DefaultDifficulty

local dummies: { any } = {}
local training: any = nil
local sparring: any = nil -- the Sparring controller
local slowMoOn = false
local arenaCenter = Vector3.zero

local function debugAllowed(player: Player): boolean
	return RunService:IsStudio() or Config.Debug.AllowInLiveGame or player.UserId == game.CreatorId
end

local function buildModel(name: string, body: Color3, limbs: Color3): Model
	local desc = Instance.new("HumanoidDescription")
	desc.HeadColor = limbs
	desc.TorsoColor = body
	desc.LeftArmColor = limbs
	desc.RightArmColor = limbs
	desc.LeftLegColor = body
	desc.RightLegColor = body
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

local function spawnPoint(role: string): CFrame
	local offset = if role == "Training" then Config.Dummy.TrainingSpawnOffset else Config.Dummy.SparringSpawnOffset
	local pos = arenaCenter + Vec.v3(offset) + Vector3.new(0, 3, 0)
	-- Face the player spawn.
	return CFrame.lookAt(pos, Vector3.new(arenaCenter.X, pos.Y, arenaCenter.Z + 40))
end

local function placeDummy(f: any)
	f.model:PivotTo(spawnPoint(f.extra.role))
	f.root.AssemblyLinearVelocity = Vector3.zero
	f.humanoid:MoveTo(f.root.Position)
end

local function spawnDummy(role: string): any
	local model
	if role == "Training" then
		-- Straw-and-wood practice dummy colours.
		model = buildModel("TrainingDummy", Color3.fromRGB(176, 132, 82), Color3.fromRGB(214, 190, 120))
	else
		local S = Config.Sparring
		model = buildModel("SparringDummy", Vec.color(S.BodyColor), Vec.color(S.LimbColor))
	end
	model:PivotTo(spawnPoint(role))
	model.Parent = workspace
	local root = model:FindFirstChild("HumanoidRootPart") :: BasePart
	pcall(function()
		root:SetNetworkOwner(nil)
	end)
	local f = Registry.add(model, "TrainingDummy", nil)
	f.extra.role = role
	f.extra.lastHit = -math.huge
	model:SetAttribute("DummyRole", role)
	if role == "Training" then
		f.extra.brain = Brain.new(f)
		model:SetAttribute("DummyTitle", "Training dummy")
		model:SetAttribute("DummyMode", DummyService.mode)
		training = f
	else
		sparring = Sparring.new(f, spawnPoint(role), DummyService.difficulty)
	end
	table.insert(dummies, f)
	return f
end

-- Puts a dummy back on its spot and restarts its brain (Reset button, KO respawn).
local function restartDummy(f: any)
	placeDummy(f)
	f.extra.lastHit = -math.huge
	if f.extra.role == "Training" then
		Brain.reset(f.extra.brain)
	elseif sparring then
		Sparring.restart(sparring)
	end
end

function DummyService.all(): { any }
	return dummies
end

function DummyService.training(): any?
	return training
end

function DummyService.sparring(): any?
	return sparring
end

-- Behaviour modes only drive the training dummy.
function DummyService.setMode(mode: string)
	if not table.find(DummyService.MODES, mode) then
		return
	end
	DummyService.mode = mode
	local f = training
	if f then
		f.model:SetAttribute("DummyMode", mode)
		Brain.reset(f.extra.brain)
		if mode ~= "Block" then
			Services.Combat.handle(f, { Type = "Block", Down = false })
		end
		f.humanoid:MoveTo(f.root.Position)
	end
	workspace:SetAttribute("DummyMode", mode)
end

function DummyService.setDifficulty(name: string)
	if not Config.Sparring.Difficulties[name] then
		return
	end
	DummyService.difficulty = name
	if sparring then
		Sparring.setDifficulty(sparring, name)
	end
	workspace:SetAttribute("SparringDifficulty", name)
end

function DummyService.resetAll()
	Services.Projectiles.clear()
	for _, f in Registry.all() do
		Services.Combat.resetFighter(f)
		if f.isDummy then
			restartDummy(f)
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
			restartDummy(f)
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
	elseif cmd == "SetDifficulty" and type(value) == "string" then
		DummyService.setDifficulty(value)
	elseif debugAllowed(player) then
		if cmd == "SlowMo" then
			setSlowMo(value == true)
		elseif cmd == "Hitboxes" then
			Hitbox.debugEnabled = value == true
			workspace:SetAttribute("DebugHitboxes", Hitbox.debugEnabled)
		elseif cmd == "FillEval" or cmd == "EmptyClock" or cmd == "DoubleKO" then
			DummyService.devTool(player, cmd)
		end
	end
end

-- Developer shortcuts for testing combat systems v2 without playing a whole fight first.
--   FillEval    your Eval bar to "M1" (then press G to awaken)
--   EmptyClock  your Clock to 0:00 (time scramble; ragdoll escapes are refused until it refills)
--   DoubleKO    you and the training dummy K.O. each other at once (shows "Stalemate")
function DummyService.devTool(player: Player, cmd: string)
	local pf = Registry.fromPlayer(player)
	if not pf or not pf:alive() then
		return
	end
	local now = CombatClock.now()
	if cmd == "FillEval" then
		pf.eval.value = Config.Eval.Max
	elseif cmd == "EmptyClock" then
		ChessClock.spend(pf.clock, Config.Clock, now, ChessClock.remaining(pf.clock, Config.Clock, now))
	elseif cmd == "DoubleKO" then
		local d = training
		if not d or not d:alive() then
			return
		end
		FighterState.takeDamage(d.state, d.state.hp)
		FighterState.takeDamage(pf.state, pf.state.hp)
		d:sync(now)
		pf:sync(now)
		Services.Combat.onKO(d, pf)
		Services.Combat.onKO(pf, d)
	end
	pf:sync(now)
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
	local heal = Config.Dummy.AutoHealAfterSeconds
	for _, f in dummies do
		if f:alive() then
			-- Auto-heal when left alone (not while sparring: its HP is the fight's score).
			local fighting = f.extra.role == "Sparring" and sparring and Sparring.isActive(sparring)
			if heal > 0 and not fighting and now - f.extra.lastHit > heal and f.state.hp < f.state.maxHp then
				FighterState.heal(f.state, f.state.maxHp)
				f:sync(now)
			end
		end
	end
	if training and training:alive() then
		Brain.step(training.extra.brain, DummyService.mode, nearestPlayerFighter(training.root.Position), now, dt)
	end
	if sparring then
		Sparring.step(sparring, now)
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
	workspace:SetAttribute("SparringDifficulty", DummyService.difficulty)

	Hooks.on("HitApplied", function(_attacker, target, _move, _result, now)
		if target.isDummy then
			target.extra.lastHit = now
		end
	end)
	Hooks.on("Tick", tick)
	Brain.init()
	spawnDummy("Training")
	spawnDummy("Sparring")
end

return DummyService

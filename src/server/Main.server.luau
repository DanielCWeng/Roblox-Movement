--[[
	Server entry point. Builds the arena, wires the combat services together, makes every player GothamChess,
	and spawns the training dummy.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Net = require(Shared.Net)
local CombatClock = require(Shared.CombatClock)
local FighterState = require(Shared.Core.FighterState)

local Server = script.Parent
local Services = require(Server.Services)
local Registry = require(Server.Combat.Registry)
local MoveRunner = require(Server.Combat.MoveRunner)
local HitService = require(Server.Combat.HitService)
local Combat = require(Server.Combat.Combat)
local Projectiles = require(Server.Combat.Projectiles)
local CutsceneService = require(Server.Combat.CutsceneService)
local Broadcast = require(Server.Combat.Broadcast)
local ArenaBuilder = require(Server.Arena.ArenaBuilder)
local DummyService = require(Server.Dummy.DummyService)

Net.init()
CombatClock.init()

Services.Registry = Registry
Services.MoveRunner = MoveRunner
Services.HitService = HitService
Services.Combat = Combat
Services.Projectiles = Projectiles
Services.Cutscene = CutsceneService
Services.Broadcast = Broadcast

-- Move behaviours: core kinds plus every character folder.
local characterFolder = Server:FindFirstChild("Characters") or Instance.new("Folder")
MoveRunner.registerKinds(Server.MoveKinds)
MoveRunner.registerKinds(characterFolder)

-- Character modules with an init(Services) (passives, domains) hook themselves up.
for _, d in characterFolder:GetDescendants() do
	if d:IsA("ModuleScript") then
		local mod = require(d) :: any
		if type(mod) == "table" and type(mod.init) == "function" then
			mod.init(Services)
		end
	end
end

local center = ArenaBuilder.build()

Combat.init()
CutsceneService.init()
RunService.Heartbeat:Connect(function()
	Projectiles.tick()
end)

-- Every player plays GothamChess in this build.
local PLAYER_CHARACTER = "Gotham"

local function setupCharacter(player: Player, character: Model)
	local humanoid = character:WaitForChild("Humanoid", 10) :: Humanoid?
	local root = character:WaitForChild("HumanoidRootPart", 10)
	if not humanoid or not root then
		return
	end
	-- The generated animations drive R15 joints. If the place lets a player spawn as R6, rebuild them as R15
	-- with the same look (this fires CharacterAdded again for the new body).
	if humanoid.RigType ~= Enum.HumanoidRigType.R15 then
		local ok, r15 = pcall(function()
			local desc = humanoid:GetAppliedDescription()
			return Players:CreateHumanoidModelFromDescription(desc, Enum.HumanoidRigType.R15)
		end)
		if ok and r15 then
			r15.Name = player.Name
			r15:PivotTo((root :: BasePart).CFrame)
			player.Character = r15
			r15.Parent = workspace
			character:Destroy()
		else
			warn("[ChessShenanigans] could not convert", player.Name, "to R15; set Game Settings > Avatar to R15")
		end
		return
	end
	-- The combat system owns HP: remove the default regen script.
	local regen = character:FindFirstChild("Health")
	if regen and regen:IsA("Script") then
		regen:Destroy()
	end
	humanoid.RequiresNeck = false
	humanoid.BreakJointsOnDeath = false
	humanoid.WalkSpeed = Config.Fighter.WalkSpeed
	local fighter = Registry.add(character, PLAYER_CHARACTER, player)
	humanoid.Died:Connect(function()
		fighter.state.dead = true
		MoveRunner.cancel(fighter, "Dead")
	end)
	-- Falling out of the world etc.
	humanoid.HealthChanged:Connect(function(h)
		if h <= 0 and not fighter.state.dead then
			fighter.state.dead = true
		end
	end)
	FighterState.reset(fighter.state)
	fighter:sync(CombatClock.now())
	MoveRunner.sendCooldowns(fighter)
end

local function onPlayer(player: Player)
	player.CharacterAdded:Connect(function(c)
		setupCharacter(player, c)
	end)
	if player.Character then
		task.spawn(setupCharacter, player, player.Character)
	end
end

Players.PlayerAdded:Connect(onPlayer)
for _, p in Players:GetPlayers() do
	onPlayer(p)
end

DummyService.init(center)

print("[ChessShenanigans] server ready")

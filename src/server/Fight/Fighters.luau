--!strict
--[[
	Fighters: who is in the fight. Owner: CORE_KIT. Spawning is asked for by Modes and Sparring, never done by them.
	The bodies are complete; what CORE_KIT adds is protection, regeneration, statuses and messages.
]]

local Players = game:GetService("Players")

local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local ChessClock = require("@game/ReplicatedStorage/Shared/Core/ChessClock")
local ComboChain = require("@game/ReplicatedStorage/Shared/Core/ComboChain")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Cooldowns = require("@game/ReplicatedStorage/Shared/Core/Cooldowns")
local EvalBar = require("@game/ReplicatedStorage/Shared/Core/EvalBar")
local Events = require("../Events")
local FightTypes = require("./FightTypes")
local FighterState = require("@game/ReplicatedStorage/Shared/Core/FighterState")
local Guard = require("@game/ReplicatedStorage/Shared/Core/Guard")
local Kits = require("../Characters")
local MoveBudget = require("../Body/MoveBudget")
local Names = require("@game/ReplicatedStorage/Shared/Names")
local Rules = require("./Rules")
local SlowMotion = require("../Body/SlowMotion")
local Trove = require("@game/ReplicatedStorage/Shared/Vendor/Trove")

type Fighter = FightTypes.Fighter

export type Spawn = {
	Character: string,
	At: CFrame, -- the feet
	Player: Player?,
	Name: string?, -- for dummies
	Arena: string?, -- default "Town"
	Team: string?,
	SafeSeconds: number?, -- spawn protection; ends early when the fighter attacks
}

local MAPLE = Color3.fromRGB(unpack(Config.Art.Colors.Maple))

local Fighters = {}

local byId: { [number]: Fighter } = {}
local times: { [Fighter]: number } = {}
local lastId = 0

local folder = Instance.new("Folder")
folder.Name = "Fighters"
folder.Parent = workspace

-- A standard body. Costumes are put on by each client. Humanoid.Health is not ours: health is in fighter.State.
local function buildBody(scale: number): (Model, Humanoid, BasePart)
	-- An empty description paints everything black. Maple is what a body wears until its Costume is on.
	local plain = Instance.new("HumanoidDescription")
	for _, part in { "Head", "Torso", "LeftArm", "RightArm", "LeftLeg", "RightLeg" } do
		(plain :: any)[part .. "Color"] = MAPLE
	end
	local model = Players:CreateHumanoidModelFromDescription(plain, Enum.HumanoidRigType.R15)
	local humanoid = model:FindFirstChildOfClass("Humanoid") :: Humanoid
	humanoid.BreakJointsOnDeath = false
	humanoid.RequiresNeck = false
	humanoid.AutoRotate = false
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	humanoid.WalkSpeed = Config.Feel.Walk.Speed -- from then on the owner's client decides, see Control/Movement
	if scale ~= 1 then
		model:ScaleTo(scale)
	end
	return model, humanoid, model:FindFirstChild("HumanoidRootPart") :: BasePart
end

local function rootAt(root: BasePart, humanoid: Humanoid, feet: CFrame): CFrame
	return feet * CFrame.new(0, humanoid.HipHeight + root.Size.Y / 2, 0)
end

-- Builds the body, loads the character's plug-in and puts it on the map. Replaces the player's old body.
function Fighters.spawn(spawn: Spawn): Fighter
	local player = spawn.Player
	local old = player and Fighters.ofPlayer(player)
	if old then
		Fighters.remove(old)
	end

	local character = Characters.get(spawn.Character)
	local health = character.Health * Rules.HealthShare
	local model, humanoid, root = buildBody(character.Scale or 1)
	lastId += 1
	local name = if player then player.DisplayName else spawn.Name or Names.text(character.Name)
	model.Name = name

	local fighter: Fighter = {
		Id = lastId,
		Name = name,
		Player = player,
		Character = character,
		Kit = Kits.kit(character.Id),
		Model = model,
		Root = root,
		Humanoid = humanoid,
		Arena = spawn.Arena or "Town",
		Team = spawn.Team,
		Safe = false,
		State = FighterState.new(health),
		Guard = Guard.new(),
		Chain = ComboChain.new(),
		Clock = ChessClock.new(Config.Feel.Clock, 0),
		Eval = EvalBar.new(),
		Score = 0,
		Cooldowns = Cooldowns.new(),
		Slots = table.clone(character.Slots),
		Special = character.Special,
		Style = nil,
		Cast = nil,
		Aim = {
			Look = spawn.At.LookVector,
			Point = spawn.At.Position,
			Move = Vector3.zero,
			Locked = false,
			Target = nil,
		},
		Training = {},
		Memory = {},
		Maid = Trove.new() :: any,
	}
	byId[fighter.Id] = fighter
	times[fighter] = 0

	for attribute, value in
		{
			FighterId = fighter.Id,
			Character = character.Id,
			Arena = fighter.Arena,
			Safe = fighter.Safe,
			Health = health,
			MaxHealth = health,
			Eval = 0,
			Awake = false,
		} :: { [string]: any }
	do
		model:SetAttribute(attribute, value)
	end

	if player then
		player.Character = model
	end
	root.CFrame = rootAt(root, humanoid, spawn.At)
	model.Parent = folder
	if not player then
		root:SetNetworkOwner(nil)
	end
	MoveBudget.forgive(fighter, 1)

	if fighter.Kit.Spawned then
		fighter.Kit.Spawned(fighter)
	end
	Events.FighterSpawned:Fire(fighter)
	return fighter
end

function Fighters.remove(fighter: Fighter)
	if byId[fighter.Id] ~= fighter then
		return
	end
	byId[fighter.Id] = nil
	Events.FighterRemoved:Fire(fighter)
	times[fighter] = nil
	fighter.Maid:Clean()
	fighter.Model:Destroy()
end

function Fighters.get(id: number): Fighter?
	return byId[id]
end

function Fighters.ofPlayer(player: Player): Fighter?
	for _, fighter in byId do
		if fighter.Player == player then
			return fighter
		end
	end
	return nil
end

-- Any part of a body, or the model itself.
function Fighters.ofInstance(instance: Instance): Fighter?
	local at: Instance? = instance
	while at do
		local id = at:GetAttribute("FighterId")
		if type(id) == "number" then
			return byId[id]
		end
		at = at.Parent
	end
	return nil
end

function Fighters.all(): { [number]: Fighter }
	return byId
end

-- Everybody standing within the radius in the same arena, nearest first.
function Fighters.near(arena: string, at: Vector3, radius: number): { Fighter }
	local found, distances = {}, {}
	for _, fighter in byId do
		local distance = (fighter.Root.Position - at).Magnitude
		if fighter.Arena == arena and not fighter.State.dead and distance <= radius then
			table.insert(found, fighter)
			distances[fighter] = distance
		end
	end
	table.sort(found, function(a, b)
		return distances[a] < distances[b]
	end)
	return found
end

-- Same arena, not the same team, neither of them safe, both alive, and Modes has nothing against it.
function Fighters.canHurt(attacker: Fighter, victim: Fighter): boolean
	return attacker ~= victim
		and attacker.Arena == victim.Arena
		and (attacker.Team == nil or attacker.Team ~= victim.Team)
		and not attacker.Safe
		and not victim.Safe
		and not attacker.State.dead
		and not victim.State.dead
		and (Rules.MayFight == nil or Rules.MayFight(attacker, victim))
end

-- Moves a fighter for good (duels, domains, getting up from a scene) and tells the movement check that it was us.
-- at: the feet.
function Fighters.place(fighter: Fighter, at: CFrame)
	MoveBudget.forgive(fighter, 1)
	fighter.Root.CFrame = rootAt(fighter.Root, fighter.Humanoid, at)
end

function Fighters.setArena(fighter: Fighter, arena: string)
	fighter.Arena = arena
	fighter.Model:SetAttribute("Arena", arena)
end

function Fighters.setSafe(fighter: Fighter, safe: boolean)
	fighter.Safe = safe
	fighter.Model:SetAttribute("Safe", safe)
end

-- The fighter's own time in seconds. Runs slower for the two fighters in a perfect dodge, and not at all in hitstop.
-- Everything a fighter's body does is timed with this, never with os.clock.
function Fighters.time(fighter: Fighter): number
	return times[fighter] or 0
end

-- 60 per second, called by FightSystem: own time, then the plug-in's Step.
function Fighters.step(dt: number)
	for _, fighter in byId do
		local passed = dt * SlowMotion.rateOf(fighter)
		times[fighter] += passed
		if passed > 0 and fighter.Kit.Step then
			fighter.Kit.Step(fighter, passed)
		end
	end
end

Players.PlayerRemoving:Connect(function(player)
	local fighter = Fighters.ofPlayer(player)
	if fighter then
		Fighters.remove(fighter)
	end
end)

return Fighters

--!strict
--[[
	Fighters: who is in the fight. Spawning is asked for by Modes and Sparring, never done by them.
	Here are the bodies, the arenas, everybody's own time and the protection of whoever has just arrived.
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
local Tell = require("./Tell")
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

local Network = Config.Feel.Network
local MAPLE = Color3.fromRGB(unpack(Config.Art.Colors.Maple))

local Fighters = {}

local byId = Tell.Everybody
local times = Tell.Times
local protectedUntil: { [Fighter]: number } = {} -- os.clock
local truces: { [Fighter]: { With: Fighter, EndsAt: number } } = setmetatable({}, { __mode = "k" }) :: any
type Placed = { From: Vector3, To: CFrame, At: number, NewsBy: number } -- the root; the times are os.clock
local placed: { [Fighter]: Placed } = setmetatable({}, { __mode = "k" }) :: any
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

-- Where the root has to be for the feet to stand here, and the other way round.
function Fighters.rootAt(fighter: Fighter, feet: CFrame): CFrame
	return rootAt(fighter.Root, fighter.Humanoid, feet)
end

function Fighters.feet(fighter: Fighter): CFrame
	local at, look = fighter.Root.Position, fighter.Root.CFrame.LookVector
	local low = at - Vector3.new(0, fighter.Humanoid.HipHeight + fighter.Root.Size.Y / 2, 0)
	local level = Vector3.new(look.X, 0, look.Z)
	return CFrame.lookAt(low, low + (if level.Magnitude > 0.01 then level else Vector3.new(0, 0, -1)))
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
		Held = {},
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
		model:SetAttribute("UserId", player.UserId) -- clients may see the model before they see player.Character
		player.Character = model
	end
	root.CFrame = rootAt(root, humanoid, spawn.At)
	model.Parent = folder
	if not player then
		root:SetNetworkOwner(nil)
	end
	MoveBudget.forgive(fighter, 1)
	if spawn.SafeSeconds and spawn.SafeSeconds > 0 then
		Fighters.protect(fighter, spawn.SafeSeconds)
	end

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
	if fighter.Cast then
		fighter.Cast:Stop("Removed")
	end
	Events.FighterRemoved:Fire(fighter)
	byId[fighter.Id] = nil
	times[fighter] = nil
	protectedUntil[fighter] = nil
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

-- These two can't hurt each other for so long.
function Fighters.truce(a: Fighter, b: Fighter, seconds: number)
	local ends = os.clock() + seconds
	truces[a] = { With = b, EndsAt = ends }
	truces[b] = { With = a, EndsAt = ends }
end

local function haveTruce(a: Fighter, b: Fighter): boolean
	local truce = truces[a]
	return truce ~= nil and truce.With == b and os.clock() < truce.EndsAt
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
		and not haveTruce(attacker, victim)
		and (Rules.MayFight == nil or Rules.MayFight(attacker, victim))
end

-- How long the body of a player we have moved is still heard of from the old place: until their screen knows, and we know
-- that it does.
local function newsSeconds(fighter: Fighter): number
	local player = fighter.Player
	return if player
		then math.min(player:GetNetworkPing(), Network.MaxRewindSeconds) + Network.PlacedSlackSeconds
		else 0
end

-- Moves a fighter for good (duels, domains, getting up from a scene) and tells the movement check that it was us.
-- at: the feet.
function Fighters.place(fighter: Fighter, at: CFrame)
	MoveBudget.forgive(fighter, 1)
	local from = fighter.Root.Position
	fighter.Root.CFrame = rootAt(fighter.Root, fighter.Humanoid, at)
	local now = os.clock()
	placed[fighter] = { From = from, To = fighter.Root.CFrame, At = now, NewsBy = now + newsSeconds(fighter) }
	Tell.body(fighter, { Kind = "Place", At = fighter.Root.CFrame })
end

-- Where their root really is, for blows by them and on them. The body of a player is where their own screen last said, and
-- just after a teleport that is still the old place: they would strike from there, and be struck there.
function Fighters.stand(fighter: Fighter): CFrame
	local here, last = fighter.Root.CFrame, placed[fighter]
	if
		last
		and os.clock() < last.NewsBy
		and (here.Position - last.From).Magnitude < (here.Position - last.To.Position).Magnitude
	then
		return last.To
	end
	return here
end

-- When they were last put somewhere, by os.clock.
function Fighters.placedAt(fighter: Fighter): number
	local last = placed[fighter]
	return if last then last.At else 0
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

-- Safe for so long, or until they attack.
function Fighters.protect(fighter: Fighter, seconds: number)
	protectedUntil[fighter] = os.clock() + seconds
	Fighters.setSafe(fighter, true)
	Tell.body(fighter, { Kind = "Protected", Seconds = seconds })
end

function Fighters.endProtection(fighter: Fighter)
	if protectedUntil[fighter] then
		protectedUntil[fighter] = nil
		Fighters.setSafe(fighter, false)
	end
end

-- 60 per second, called by FightSystem: everybody's own time goes on. The rest of the step is in Upkeep.
function Fighters.step(dt: number)
	local now = os.clock()
	for _, fighter in byId do
		times[fighter] += dt * SlowMotion.rateOf(fighter)
		local safeUntil = protectedUntil[fighter]
		if safeUntil and now >= safeUntil then
			Fighters.endProtection(fighter)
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

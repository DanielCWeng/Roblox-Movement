--[[
	Movement: applies server combat state to your own character, which your client physically owns:
	walk speed while stunned/blocking/attacking, no jumping while busy, hitstop freezes, knockback, ragdoll,
	cutscene locks and slow motion.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local CombatClock = require(Shared.CombatClock)
local Motion = require(Shared.Util.Motion)

local Client = script.Parent.Parent
local ClientBus = require(Client.ClientBus)
local Fighters = require(Client.Fighters)

local Movement = {}

local anchoredUntil = 0 -- real time (os.clock)

local function freezeFor(realSeconds: number)
	local root = Fighters.root(Fighters.me())
	if not root then
		return
	end
	anchoredUntil = math.max(anchoredUntil, os.clock() + realSeconds)
	root.Anchored = true
end

local function step()
	local model = Fighters.me()
	local hum = Fighters.humanoid(model)
	local root = Fighters.root(model)
	if not model or not hum or not root then
		return
	end
	if root.Anchored and os.clock() >= anchoredUntil then
		root.Anchored = false
	end
	local F = Config.Fighter
	local stunned = model:GetAttribute("Stunned") or ""
	local locked = model:GetAttribute("Locked") == true
	local blocking = model:GetAttribute("Blocking") == true
	local action = model:GetAttribute("Action") or ""
	local speed = F.WalkSpeed
	local canJump = true
	if locked or stunned == "Ragdoll" or stunned == "GetUp" then
		speed, canJump = 0, false
	elseif stunned ~= "" then
		speed, canJump = F.StunWalkSpeed, false
	elseif blocking then
		speed, canJump = F.BlockWalkSpeed, false
	elseif action ~= "" and string.sub(action, 1, 4) ~= "Dash" then
		speed, canJump = F.AttackWalkSpeed, false
	end
	hum.WalkSpeed = speed * CombatClock.scale()
	hum.UseJumpPower = true
	hum.JumpPower = if canJump then F.JumpPower else 0
end

function Movement.init()
	RunService.RenderStepped:Connect(step)
	ClientBus.on("Hit", function(e)
		local hs = e.Hitstop or 0
		if hs > 0 and (Fighters.isMe(e.Attacker) or Fighters.isMe(e.Target)) and not e.Ragdoll then
			freezeFor(CombatClock.toReal(hs))
		end
	end)
	ClientBus.on("Knockback", function(e)
		local root = Fighters.root(Fighters.me())
		if root then
			root.Anchored = false
			anchoredUntil = 0
			Motion.knockback(root, e.Velocity, e.Seconds)
		end
	end)
	ClientBus.on("RagdollState", function(e)
		local hum = Fighters.humanoid(Fighters.me())
		if not hum then
			return
		end
		if e.On then
			hum:SetStateEnabled(Enum.HumanoidStateType.GettingUp, false)
			hum:ChangeState(Enum.HumanoidStateType.Physics)
		else
			hum:SetStateEnabled(Enum.HumanoidStateType.GettingUp, true)
			hum:ChangeState(Enum.HumanoidStateType.GettingUp)
		end
	end)
	ClientBus.on("Reset", function()
		anchoredUntil = 0
	end)
	ClientBus.on("Cutscene", function(e)
		if not e.Locks then
			return
		end
		for _, m in e.Participants do
			if Fighters.isMe(m) then
				freezeFor(CombatClock.toReal(e.Duration))
			end
		end
	end)
end

return Movement

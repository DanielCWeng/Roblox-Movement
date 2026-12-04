--[[
	Physics: knockback, ragdoll, hitstop freezes and dummy motion, routed to whoever owns the character's
	physics (the player's client for players, the server for dummies).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Motion = require(Shared.Util.Motion)
local CombatClock = require(Shared.CombatClock)

local Broadcast = require(script.Parent.Broadcast)

local Physics = {}

-- Velocity burst. `seconds` is combat time.
function Physics.knockback(fighter: any, velocity: Vector3, seconds: number)
	if velocity.Magnitude < 1e-3 or seconds <= 0 then
		return
	end
	local scale = CombatClock.scale()
	if fighter.player then
		Broadcast.to(fighter.player, {
			Type = "Knockback",
			Velocity = velocity * scale,
			Seconds = CombatClock.toReal(seconds),
		})
	else
		Motion.knockback(fighter.root, velocity * scale, CombatClock.toReal(seconds))
	end
end

-- Freeze a server-owned fighter in place for the hitstop (players freeze themselves on their client).
function Physics.freeze(fighter: any, seconds: number)
	if fighter.player or seconds <= 0 then
		return
	end
	local root = fighter.root
	local token = (fighter.extra.freezeToken or 0) + 1
	fighter.extra.freezeToken = token
	root.Anchored = true
	CombatClock.delay(seconds, function()
		if fighter.extra.freezeToken == token and root.Parent then
			root.Anchored = false
		end
	end)
end

------------------------------------------------------------------------------------------------
-- Ragdoll: disable the joints (except Root) and swap in ball-socket constraints.
------------------------------------------------------------------------------------------------

local RAGDOLL_TAG = "RagdollSocket"

local function setRagdollJoints(model: Model, on: boolean)
	for _, d in model:GetDescendants() do
		if d:IsA("Motor6D") and d.Name ~= "Root" then
			local motor = d :: Motor6D
			if on then
				if motor.Part0 and motor.Part1 and not motor.Parent:FindFirstChild(RAGDOLL_TAG .. motor.Name) then
					local a0 = Instance.new("Attachment")
					a0.Name = RAGDOLL_TAG .. "A0"
					a0.CFrame = motor.C0
					a0.Parent = motor.Part0
					local a1 = Instance.new("Attachment")
					a1.Name = RAGDOLL_TAG .. "A1"
					a1.CFrame = motor.C1
					a1.Parent = motor.Part1
					local socket = Instance.new("BallSocketConstraint")
					socket.Name = RAGDOLL_TAG .. motor.Name
					socket.Attachment0 = a0
					socket.Attachment1 = a1
					socket.LimitsEnabled = true
					socket.UpperAngle = 50
					socket.TwistLimitsEnabled = true
					socket.TwistLowerAngle = -30
					socket.TwistUpperAngle = 30
					socket.Parent = motor.Parent
				end
				motor.Enabled = false
			else
				motor.Enabled = true
			end
		end
	end
	if not on then
		for _, d in model:GetDescendants() do
			if string.sub(d.Name, 1, #RAGDOLL_TAG) == RAGDOLL_TAG then
				d:Destroy()
			end
		end
	end
	-- Limbs collide with the floor while ragdolled so they don't sink through it.
	for _, d in model:GetChildren() do
		if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" then
			if on then
				if d:GetAttribute("RagdollOrigCollide") == nil then
					d:SetAttribute("RagdollOrigCollide", d.CanCollide)
				end
				d.CanCollide = true
			else
				local orig = d:GetAttribute("RagdollOrigCollide")
				if orig ~= nil then
					d.CanCollide = orig
					d:SetAttribute("RagdollOrigCollide", nil)
				end
			end
		end
	end
end

function Physics.ragdoll(fighter: any, on: boolean)
	setRagdollJoints(fighter.model, on)
	fighter.model:SetAttribute("Ragdolled", on)
	if fighter.player then
		Broadcast.to(fighter.player, { Type = "RagdollState", On = on })
	else
		local hum = fighter.humanoid
		if on then
			hum:SetStateEnabled(Enum.HumanoidStateType.GettingUp, false)
			hum:ChangeState(Enum.HumanoidStateType.Physics)
		else
			hum:SetStateEnabled(Enum.HumanoidStateType.GettingUp, true)
			hum:ChangeState(Enum.HumanoidStateType.GettingUp)
			-- Stand the dummy back up straight.
			local root = fighter.root
			local look = root.CFrame.LookVector
			local flat = Vector3.new(look.X, 0, look.Z)
			if flat.Magnitude < 1e-3 then
				flat = Vector3.new(0, 0, -1)
			end
			root.CFrame = CFrame.lookAt(root.Position + Vector3.new(0, 1.5, 0), root.Position + Vector3.new(0, 1.5, 0) + flat)
		end
	end
end

-- Dummy-only motion helpers (players move themselves).
-- Carry a server-owned fighter along `velocity` (studs/s, may point up) for `seconds` of combat time.
function Physics.lift(fighter: any, velocity: Vector3, seconds: number)
	if fighter.player or velocity.Magnitude < 1e-3 or seconds <= 0 then
		return
	end
	Motion.push(fighter.root, velocity * CombatClock.scale(), CombatClock.toReal(seconds))
end

function Physics.dash(fighter: any, direction: Vector3, distance: number, seconds: number)
	if fighter.player then
		return
	end
	Motion.dash(fighter.root, direction, distance, CombatClock.toReal(seconds))
end

return Physics

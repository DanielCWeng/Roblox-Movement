--[[
	Motion: velocity-driven movement used for dashes, lunges, knockback and leaps.
	Runs on whichever machine owns the character's physics: the player's client for player characters,
	the server for the dummy. Both call the same functions, so movement is identical.
]]

local Debris = game:GetService("Debris")

local Motion = {}

local ATTACH_NAME = "MotionAttachment"
local VEL_NAME = "MotionVelocity"

local function attachment(root: BasePart): Attachment
	local a = root:FindFirstChild(ATTACH_NAME) :: Attachment?
	if not a then
		local newA = Instance.new("Attachment")
		newA.Name = ATTACH_NAME
		newA.Parent = root
		a = newA
	end
	return a :: Attachment
end

-- Stop any running motion on this root (also drops a leap's pending second phase).
function Motion.stop(root: BasePart)
	root:SetAttribute("MotionToken", ((root:GetAttribute("MotionToken") or 0) :: number) + 1)
	for _, child in root:GetChildren() do
		if child.Name == VEL_NAME then
			child:Destroy()
		end
	end
end

-- Hold a constant velocity for `seconds` (real seconds). Horizontal-only keeps gravity working.
function Motion.push(root: BasePart, velocity: Vector3, seconds: number, horizontalOnly: boolean?): LinearVelocity
	Motion.stop(root)
	local lv = Instance.new("LinearVelocity")
	lv.Name = VEL_NAME
	lv.Attachment0 = attachment(root)
	lv.RelativeTo = Enum.ActuatorRelativeTo.World
	if horizontalOnly then
		lv.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
		lv.PrimaryTangentAxis = Vector3.xAxis
		lv.SecondaryTangentAxis = Vector3.zAxis
		lv.PlaneVelocity = Vector2.new(velocity.X, velocity.Z)
	else
		lv.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
		lv.VectorVelocity = velocity
	end
	lv.MaxForce = math.huge
	lv.Parent = root
	Debris:AddItem(lv, seconds)
	return lv
end

-- Dash `distance` studs along `direction` over `seconds`.
function Motion.dash(root: BasePart, direction: Vector3, distance: number, seconds: number)
	local dir = Vector3.new(direction.X, 0, direction.Z)
	if dir.Magnitude < 1e-3 then
		return
	end
	Motion.push(root, dir.Unit * (distance / math.max(seconds, 1e-3)), seconds, true)
end

-- Knockback: a short burst of velocity. Upward speed launches.
function Motion.knockback(root: BasePart, velocity: Vector3, seconds: number)
	if velocity.Y > 0 then
		Motion.push(root, velocity, seconds, false)
	else
		Motion.push(root, velocity, seconds, true)
	end
end

-- Knight Fork: up-and-forward, then a sharp sideways cut. Times are real seconds.
function Motion.knightLeap(
	root: BasePart,
	forward: Vector3,
	side: Vector3,
	forwardStuds: number,
	sideStuds: number,
	riseStuds: number,
	riseSeconds: number,
	cutSeconds: number
)
	local f = Vector3.new(forward.X, 0, forward.Z).Unit
	local s = Vector3.new(side.X, 0, side.Z).Unit
	-- Phase 1: forward + up (peak at the end of the rise, then the cut drops back down).
	local up = riseStuds / math.max(riseSeconds, 1e-3)
	Motion.push(root, f * (forwardStuds / math.max(riseSeconds, 1e-3)) + Vector3.new(0, up, 0), riseSeconds, false)
	local token = root:GetAttribute("MotionToken")
	task.delay(riseSeconds, function()
		-- Skipped if the leap was stopped meanwhile (hit, Takeback).
		if root.Parent and root:GetAttribute("MotionToken") == token then
			local down = -riseStuds / math.max(cutSeconds, 1e-3)
			Motion.push(root, s * (sideStuds / math.max(cutSeconds, 1e-3)) + Vector3.new(0, down, 0), cutSeconds, false)
		end
	end)
end

return Motion

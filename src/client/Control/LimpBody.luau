--!strict
--[[
	LimpBody: puts the points of Core/Limp onto the joints of a real R15 body. Owner: CORE_FEEL.
	The body starts from exactly the pose it has, so nothing jumps when it falls; when it gets up the limp pose is blended
	into whatever the animation is doing by then. Works on Motor6D and on AnimationConstraint.
]]

local ClientTypes = require("../ClientTypes")
local Limp = require("@game/ReplicatedStorage/Shared/Core/Limp")

export type Joint = { Instance: any, Part0: BasePart, Part1: BasePart, C0: CFrame, C1: CFrame }

-- A part that turns with a bone: from one point to another. The torso has two frames of its own.
type Bone = { Part: string, From: string, To: string }
type Follow = {
	Joint: Joint,
	Bone: Bone?,
	Turn: CFrame,
	Direction: Vector3, -- both as they were last
	Pose: CFrame, -- what the animation wants of this joint
	Written: CFrame?, -- what we wrote there last
}

export type LimpBody = {
	kick: (LimpBody, push: Vector3) -> (),
	getUp: (LimpBody, seconds: number) -> (),
	apply: (
		LimpBody,
		dt: number,
		middle: Vector3,
		flying: boolean,
		floor: number,
		walls: { Limp.Wall },
		shake: Vector3
	) -> boolean,
}

-- Part and joint names of R15, parents first.
local JOINTS = {
	{ "LowerTorso", "Root" },
	{ "UpperTorso", "Waist" },
	{ "Head", "Neck" },
	{ "LeftUpperArm", "LeftShoulder" },
	{ "LeftLowerArm", "LeftElbow" },
	{ "LeftHand", "LeftWrist" },
	{ "RightUpperArm", "RightShoulder" },
	{ "RightLowerArm", "RightElbow" },
	{ "RightHand", "RightWrist" },
	{ "LeftUpperLeg", "LeftHip" },
	{ "LeftLowerLeg", "LeftKnee" },
	{ "LeftFoot", "LeftAnkle" },
	{ "RightUpperLeg", "RightHip" },
	{ "RightLowerLeg", "RightKnee" },
	{ "RightFoot", "RightAnkle" },
}

local BONES: { [string]: Bone } = {
	LeftUpperArm = { Part = "LeftUpperArm", From = "ShoulderL", To = "ElbowL" },
	LeftLowerArm = { Part = "LeftLowerArm", From = "ElbowL", To = "HandL" },
	LeftHand = { Part = "LeftHand", From = "ElbowL", To = "HandL" },
	RightUpperArm = { Part = "RightUpperArm", From = "ShoulderR", To = "ElbowR" },
	RightLowerArm = { Part = "RightLowerArm", From = "ElbowR", To = "HandR" },
	RightHand = { Part = "RightHand", From = "ElbowR", To = "HandR" },
	LeftUpperLeg = { Part = "LeftUpperLeg", From = "HipL", To = "KneeL" },
	LeftLowerLeg = { Part = "LeftLowerLeg", From = "KneeL", To = "FootL" },
	LeftFoot = { Part = "LeftFoot", From = "KneeL", To = "FootL" },
	RightUpperLeg = { Part = "RightUpperLeg", From = "HipR", To = "KneeR" },
	RightLowerLeg = { Part = "RightLowerLeg", From = "KneeR", To = "FootR" },
	RightFoot = { Part = "RightFoot", From = "KneeR", To = "FootR" },
}

local LimpBody = {}
LimpBody.__index = LimpBody

-- The joint of that name in a part, with its two frames, whichever kind it is.
function LimpBody.joint(model: Model, part: string, name: string): Joint?
	local holder = model:FindFirstChild(part)
	local found: any = holder and holder:FindFirstChild(name)
	if not found then
		return nil
	elseif found:IsA("Motor6D") then
		if not (found.Part0 and found.Part1) then
			return nil
		end
		return { Instance = found, Part0 = found.Part0, Part1 = found.Part1, C0 = found.C0, C1 = found.C1 }
	elseif found:IsA("AnimationConstraint") then
		local a, b = found.Attachment0, found.Attachment1
		if not (a and b) then
			return nil
		end
		return { Instance = found, Part0 = a.Parent, Part1 = b.Parent, C0 = a.CFrame, C1 = b.CFrame }
	end
	return nil
end

local function toVector(v: Vector3): vector
	return vector.create(v.X, v.Y, v.Z)
end

local function toVector3(v: vector): Vector3
	return Vector3.new(v.x, v.y, v.z)
end

-- The smallest turn that takes one direction to another.
local function between(from: Vector3, to: Vector3): CFrame
	local axis = from:Cross(to)
	if axis.Magnitude < 1e-5 then
		return CFrame.identity
	end
	return CFrame.fromAxisAngle(axis.Unit, math.atan2(axis.Magnitude, from:Dot(to)))
end

local function torsoTurn(points: Limp.Points): CFrame
	local hips = toVector3((points.HipL + points.HipR) / 2)
	local shoulders = toVector3((points.ShoulderL + points.ShoulderR) / 2)
	local up = (shoulders - hips).Unit
	local across = toVector3(points.ShoulderR + points.HipR - points.ShoulderL - points.HipL)
	local right = (across - up * across:Dot(up)).Unit
	return CFrame.fromMatrix(Vector3.zero, right, up, right:Cross(up))
end

function LimpBody.new(body: ClientTypes.Body): LimpBody?
	local model = body.Model
	local joints: { [string]: Joint } = {}
	for _, names in JOINTS do
		local joint = LimpBody.joint(model, names[1], names[2])
		if not joint then
			return nil
		end
		joints[names[1]] = joint
	end
	local function at(part: string): vector
		local joint = joints[part]
		return toVector((joint.Part0.CFrame * joint.C0).Position)
	end
	local function middleOf(part: string): vector
		return toVector(joints[part].Part1.Position)
	end
	local points: Limp.Points = {
		HipL = at("LeftUpperLeg"),
		HipR = at("RightUpperLeg"),
		ShoulderL = at("LeftUpperArm"),
		ShoulderR = at("RightUpperArm"),
		Head = middleOf("Head"),
		ElbowL = at("LeftLowerArm"),
		ElbowR = at("RightLowerArm"),
		HandL = middleOf("LeftHand"),
		HandR = middleOf("RightHand"),
		KneeL = at("LeftLowerLeg"),
		KneeR = at("RightLowerLeg"),
		FootL = middleOf("LeftFoot"),
		FootR = middleOf("RightFoot"),
	}
	local torso = torsoTurn(points)
	local follows: { Follow } = {}
	for _, names in JOINTS do
		local joint = joints[names[1]]
		local bone = BONES[names[1]]
		local turn = joint.Part1.CFrame.Rotation
		table.insert(follows, {
			Joint = joint,
			Bone = bone,
			-- Limbs remember their own direction; torso and head how they are turned against the torso.
			Turn = if bone then turn else torso:Inverse() * turn,
			Direction = if bone then toVector3(points[bone.To] - points[bone.From]).Unit else Vector3.yAxis,
			Pose = joint.Instance.Transform,
			Written = nil,
		})
	end
	return (
		setmetatable({
			limp = Limp.new(points, toVector(body.Root.AssemblyLinearVelocity)),
			follows = follows,
			seconds = 0, -- of getting up; 0 = still down
			left = 0,
		}, LimpBody) :: any
	) :: LimpBody
end

function LimpBody.kick(self: any, push: Vector3)
	Limp.kick(self.limp, toVector(push))
end

function LimpBody.getUp(self: any, seconds: number)
	self.seconds, self.left = math.max(seconds, 1 / 60), math.max(seconds, 1 / 60)
end

-- The animation's own Transform. If nobody has written the joint since we did, it is still the one we found then.
local function poseOf(follow: Follow): CFrame
	local now = follow.Joint.Instance.Transform
	if now ~= follow.Written then
		follow.Pose = now
	end
	return follow.Pose
end

-- Writes the joints. middle: where the box has its middle. True: it stands again, and this body is no longer needed.
function LimpBody.apply(
	self: any,
	dt: number,
	middle: Vector3,
	flying: boolean,
	floor: number,
	walls: { Limp.Wall },
	shake: Vector3
): boolean
	local share = 1
	if self.seconds > 0 then
		self.left -= dt
		if self.left <= 0 then
			for _, follow in self.follows do
				follow.Joint.Instance.Transform = poseOf(follow)
			end
			return true
		end
		local u = self.left / self.seconds
		share = u * u * (3 - 2 * u)
	end
	local limp = self.limp
	Limp.step(limp, dt, toVector(middle), flying, floor, walls)
	local points = limp.At
	local torso = torsoTurn(points)
	local hips = toVector3((points.HipL + points.HipR) / 2) + shake
	local placed: { [BasePart]: CFrame } = {}
	for i, follow in self.follows do
		local joint = follow.Joint
		local turn: CFrame
		local bone = follow.Bone
		if bone then
			local direction = toVector3(points[bone.To] - points[bone.From])
			direction = if direction.Magnitude > 1e-3 then direction.Unit else follow.Direction
			follow.Turn = between(follow.Direction, direction) * follow.Turn
			follow.Direction = direction
			turn = follow.Turn
		else
			turn = torso * follow.Turn
		end
		local start = (placed[joint.Part0] or joint.Part0.CFrame) * joint.C0
		local transform = start.Rotation:Inverse() * turn * joint.C1.Rotation
		if i == 1 then
			-- The whole body hangs from this joint: it alone may move, the others only turn.
			local pelvis = turn + hips
			transform = start:Inverse() * pelvis * joint.C1
		end
		placed[joint.Part1] = start * transform * joint.C1:Inverse()
		local pose = poseOf(follow)
		joint.Instance.Transform = if share < 1 then pose:Lerp(transform, share) else transform
		follow.Written = joint.Instance.Transform
	end
	return false
end

return LimpBody

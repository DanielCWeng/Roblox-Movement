--!strict
--[[
	Rig: finds the joints of a body and writes poses on them. Owner: CORE_KIT. Used by the Animator only.
	R15 bodies come with Motor6Ds or, since 2026, with AnimationConstraints. Both have a Transform; C0 and C1 stay alone.
]]

local KeyframeSampler = require("@game/ReplicatedStorage/Shared/Core/KeyframeSampler")

type Pose = KeyframeSampler.Pose

export type Rig = { Model: Model, Joints: { [string]: any } }

local Rig = {}

function Rig.find(model: Model): Rig
	local joints = {}
	for _, item in model:GetDescendants() do
		if
			(item:IsA("Motor6D") or item:IsA("AnimationConstraint"))
			and table.find(KeyframeSampler.Joints, item.Name)
		then
			joints[item.Name] = item
		end
	end
	return { Model = model, Joints = joints }
end

function Rig.write(rig: Rig, pose: Pose)
	for name, joint in rig.Joints do
		local j = pose[name]
		joint.Transform = if j
			then CFrame.new(j[4] or 0, j[5] or 0, j[6] or 0) * CFrame.Angles(
				math.rad(j[1] or 0),
				math.rad(j[2] or 0),
				math.rad(j[3] or 0)
			)
			else CFrame.identity
	end
end

-- The pose the body is in now, whoever put it there: read off the limbs, for getting up out of a ragdoll.
function Rig.read(rig: Rig): Pose
	local pose: Pose = {}
	for name, joint in rig.Joints do
		local transform: CFrame
		if joint:IsA("Motor6D") then
			if not (joint.Part0 and joint.Part1) then
				continue
			end
			transform = (joint.Part0.CFrame * joint.C0):ToObjectSpace(joint.Part1.CFrame * joint.C1)
		else
			if not (joint.Attachment0 and joint.Attachment1) then
				continue
			end
			transform = joint.Attachment0.WorldCFrame:ToObjectSpace(joint.Attachment1.WorldCFrame)
		end
		local rx, ry, rz = transform:ToEulerAnglesXYZ()
		-- A torn joint would throw the limb across the map; the turn is what matters.
		pose[name] = { math.deg(rx), math.deg(ry), math.deg(rz), 0, 0, 0 }
	end
	return pose
end

return Rig

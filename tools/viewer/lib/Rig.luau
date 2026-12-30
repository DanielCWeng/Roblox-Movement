--[[
	Rig: builds the standard blocky R15 character: part sizes, rig attachments and joints of the default body that
	Players:CreateHumanoidModelFromDescription returns. Joints are what the engine has made since the Avatar Joint
	Upgrade (May 2026): an AnimationConstraint and a BallSocketConstraint per limb. World option joints = "motor6d"
	builds the old Motor6D chain, for models saved before that. The feet are 3 studs below the root's
	centre (HipHeight 2 plus half of the 2-stud root).
]]

local roblox = require("@lune/roblox")

local Instances = require("./Instances")

local Rig = {}

local Vector3, CFrame, Color3 = roblox.Vector3, roblox.CFrame, roblox.Color3
local Enum = roblox.Enum

-- name = { size, { attachment = position } }
local PARTS = {
	{ "HumanoidRootPart", { 2, 2, 1 }, { RootRigAttachment = { 0, -1, 0 }, RootAttachment = { 0, 0, 0 } } },
	{
		"LowerTorso",
		{ 2, 0.4, 1 },
		{
			RootRigAttachment = { 0, -0.2, 0 },
			WaistRigAttachment = { 0, 0.2, 0 },
			LeftHipRigAttachment = { -0.5, -0.2, 0 },
			RightHipRigAttachment = { 0.5, -0.2, 0 },
			WaistCenterAttachment = { 0, -0.2, 0 },
			WaistFrontAttachment = { 0, -0.2, -0.5 },
			WaistBackAttachment = { 0, -0.2, 0.5 },
		},
	},
	{
		"UpperTorso",
		{ 2, 1.6, 1 },
		{
			WaistRigAttachment = { 0, -0.8, 0 },
			NeckRigAttachment = { 0, 0.8, 0 },
			LeftShoulderRigAttachment = { -1, 0.563, 0 },
			RightShoulderRigAttachment = { 1, 0.563, 0 },
			BodyFrontAttachment = { 0, -0.2, -0.5 },
			BodyBackAttachment = { 0, -0.2, 0.5 },
			NeckAttachment = { 0, 0.8, 0 },
			LeftCollarAttachment = { -1, 0.8, 0 },
			RightCollarAttachment = { 1, 0.8, 0 },
		},
	},
	{
		"Head",
		{ 1.198, 1.202, 1.198 },
		{
			NeckRigAttachment = { 0, -0.491, 0 },
			HatAttachment = { 0, 0.601, 0 },
			HairAttachment = { 0, 0.601, 0 },
			FaceFrontAttachment = { 0, 0, -0.6 },
			FaceCenterAttachment = { 0, 0, 0 },
		},
	},
	{
		"LeftUpperArm",
		{ 1, 1.169, 1 },
		{
			LeftShoulderRigAttachment = { 0.5, 0.394, 0 },
			LeftElbowRigAttachment = { 0, -0.334, 0 },
			LeftShoulderAttachment = { 0, 0.583, 0 },
		},
	},
	{
		"RightUpperArm",
		{ 1, 1.169, 1 },
		{
			RightShoulderRigAttachment = { -0.5, 0.394, 0 },
			RightElbowRigAttachment = { 0, -0.334, 0 },
			RightShoulderAttachment = { 0, 0.583, 0 },
		},
	},
	{
		"LeftLowerArm",
		{ 1, 1.052, 1 },
		{ LeftElbowRigAttachment = { 0, 0.259, 0 }, LeftWristRigAttachment = { 0, -0.501, 0 } },
	},
	{
		"RightLowerArm",
		{ 1, 1.052, 1 },
		{ RightElbowRigAttachment = { 0, 0.259, 0 }, RightWristRigAttachment = { 0, -0.501, 0 } },
	},
	{ "LeftHand", { 1, 0.3, 1 }, { LeftWristRigAttachment = { 0, 0.125, 0 }, LeftGripAttachment = { 0, -0.15, 0 } } },
	{
		"RightHand",
		{ 1, 0.3, 1 },
		{ RightWristRigAttachment = { 0, 0.125, 0 }, RightGripAttachment = { 0, -0.15, 0 } },
	},
	{
		"LeftUpperLeg",
		{ 1, 1.217, 1 },
		{ LeftHipRigAttachment = { 0, 0.421, 0 }, LeftKneeRigAttachment = { 0, -0.401, 0 } },
	},
	{
		"RightUpperLeg",
		{ 1, 1.217, 1 },
		{ RightHipRigAttachment = { 0, 0.421, 0 }, RightKneeRigAttachment = { 0, -0.401, 0 } },
	},
	{
		"LeftLowerLeg",
		{ 1, 1.193, 1 },
		{ LeftKneeRigAttachment = { 0, 0.379, 0 }, LeftAnkleRigAttachment = { 0, -0.547, 0 } },
	},
	{
		"RightLowerLeg",
		{ 1, 1.193, 1 },
		{ RightKneeRigAttachment = { 0, 0.379, 0 }, RightAnkleRigAttachment = { 0, -0.547, 0 } },
	},
	{ "LeftFoot", { 1, 0.3, 1 }, { LeftAnkleRigAttachment = { 0, 0.102, 0 }, LeftFootAttachment = { 0, -0.15, 0 } } },
	{
		"RightFoot",
		{ 1, 0.3, 1 },
		{ RightAnkleRigAttachment = { 0, 0.102, 0 }, RightFootAttachment = { 0, -0.15, 0 } },
	},
}

-- joint = { parent part, child part }; the joint lives in the child part.
local JOINTS = {
	{ "Root", "HumanoidRootPart", "LowerTorso" },
	{ "Waist", "LowerTorso", "UpperTorso" },
	{ "Neck", "UpperTorso", "Head" },
	{ "LeftShoulder", "UpperTorso", "LeftUpperArm" },
	{ "RightShoulder", "UpperTorso", "RightUpperArm" },
	{ "LeftElbow", "LeftUpperArm", "LeftLowerArm" },
	{ "RightElbow", "RightUpperArm", "RightLowerArm" },
	{ "LeftWrist", "LeftLowerArm", "LeftHand" },
	{ "RightWrist", "RightLowerArm", "RightHand" },
	{ "LeftHip", "LowerTorso", "LeftUpperLeg" },
	{ "RightHip", "LowerTorso", "RightUpperLeg" },
	{ "LeftKnee", "LeftUpperLeg", "LeftLowerLeg" },
	{ "RightKnee", "RightUpperLeg", "RightLowerLeg" },
	{ "LeftAnkle", "LeftLowerLeg", "LeftFoot" },
	{ "RightAnkle", "RightLowerLeg", "RightFoot" },
}

local REGION = {
	Head = "Head",
	UpperTorso = "Torso",
	LowerTorso = "Torso",
	HumanoidRootPart = "Torso",
	LeftUpperArm = "LeftArm",
	LeftLowerArm = "LeftArm",
	LeftHand = "LeftArm",
	RightUpperArm = "RightArm",
	RightLowerArm = "RightArm",
	RightHand = "RightArm",
	LeftUpperLeg = "LeftLeg",
	LeftLowerLeg = "LeftLeg",
	LeftFoot = "LeftLeg",
	RightUpperLeg = "RightLeg",
	RightLowerLeg = "RightLeg",
	RightFoot = "RightLeg",
}

-- What a player who joins looks like when nothing dresses them: a plain skin, blue shirt, dark trousers.
Rig.PlayerLook = {
	Head = Color3.fromRGB(234, 184, 146),
	Torso = Color3.fromRGB(62, 98, 160),
	LeftArm = Color3.fromRGB(234, 184, 146),
	RightArm = Color3.fromRGB(234, 184, 146),
	LeftLeg = Color3.fromRGB(52, 56, 70),
	RightLeg = Color3.fromRGB(52, 56, 70),
}

local function v3(t: { number }): any
	return Vector3.new(t[1], t[2], t[3])
end

-- colors: { Head, Torso, LeftArm, RightArm, LeftLeg, RightLeg } = Color3. scale: overall size.
function Rig.build(machine: any, name: string, colors: { [string]: any }, scale: number?): any
	local new = machine.Instance.new
	local s = scale or 1
	local model = new("Model")
	model.Name = name
	local parts: { [string]: any } = {}
	local offsets: { [string]: { [string]: any } } = {}
	for _, spec in PARTS do
		local partName = spec[1] :: string
		local p = new(if partName == "HumanoidRootPart" then "Part" else "MeshPart")
		p.Name = partName
		p.Size = v3(spec[2] :: any) * s
		p.Color = colors[REGION[partName]] or Color3.fromRGB(163, 162, 165)
		p.Material = Enum.Material.Plastic
		p.CanCollide = partName == "HumanoidRootPart"
			or partName == "UpperTorso"
			or partName == "LowerTorso"
			or partName == "Head"
		if partName == "HumanoidRootPart" then
			p.Transparency = 1
		end
		offsets[partName] = {}
		for attachment, position in spec[3] :: any do
			local a = new("Attachment")
			a.Name = attachment
			a.CFrame = CFrame.new(v3(position) * s)
			a.Parent = p
			offsets[partName][attachment] = a.CFrame
		end
		p.Parent = model
		parts[partName] = p
	end
	for _, joint in JOINTS do
		local part0, part1 = parts[joint[2]], parts[joint[3]]
		local attachment = joint[1] .. "RigAttachment"
		local c0, c1 = offsets[joint[2]][attachment], offsets[joint[3]][attachment]
		part1.CFrame = part0.CFrame * c0 * c1:Inverse()
		if machine.world.options.joints == "motor6d" then
			local motor = new("Motor6D")
			motor.Name = joint[1]
			motor.Part0, motor.Part1, motor.C0, motor.C1 = part0, part1, c0, c1
			motor.Parent = part1
		else
			for i, class in
				if joint[1] == "Root"
					then { "AnimationConstraint" }
					else { "AnimationConstraint", "BallSocketConstraint" }
			do
				local constraint = new(class)
				constraint.Name = if i == 1 then joint[1] else joint[1] .. "BallSocket"
				constraint.Attachment0, constraint.Attachment1 = part0[attachment], part1[attachment]
				constraint.Parent = part1
			end
		end
	end
	local face = new("Decal")
	face.Name = "face"
	face.Texture = "rbxasset://textures/face.png"
	face.Face = Enum.NormalId.Front
	face.Parent = parts.Head

	local humanoid = new("Humanoid")
	humanoid.RigType = Enum.HumanoidRigType.R15
	humanoid.HipHeight = 2 * s
	humanoid.Parent = model
	new("Animator", humanoid)
	model.PrimaryPart = parts.HumanoidRootPart
	Instances.fire(model, "\1built")
	return model
end

-- Colours from a HumanoidDescription.
function Rig.look(description: any): { [string]: any }
	return {
		Head = description.HeadColor,
		Torso = description.TorsoColor,
		LeftArm = description.LeftArmColor,
		RightArm = description.RightArmColor,
		LeftLeg = description.LeftLegColor,
		RightLeg = description.RightLegColor,
	}
end

return Rig

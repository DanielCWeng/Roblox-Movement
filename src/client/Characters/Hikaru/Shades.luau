--!strict
--[[
	Shades: flat shapes of a body in any of its poses, anywhere, made of a few blocks: the ghost of a Premove, the six places
	of Hyperbullet, what a Mouse Slip leaves behind. The joints are worked out here, so that no second body is needed.
]]

local Animator = require("../../Anim/Animator")
local ClientTypes = require("../../ClientTypes")
local KeyframeSampler = require("@game/ReplicatedStorage/Shared/Core/KeyframeSampler")
local Pool = require("../../Fx/Pool")
local Quality = require("../../Fx/Quality")
local Timeline = require("../../Fx/Timeline")

type Body = ClientTypes.Body
type Bone = { Name: string, From: BasePart, To: BasePart, C0: CFrame, C1: CFrame }
type Block = { Part: BasePart, Limb: BasePart, Offset: CFrame }

export type Shade = {
	-- root: where the middle of the body would be. Without a pose: as he stood when the shade was taken.
	Show: (root: CFrame, pose: string?, seconds: number?) -> (),
	Fade: (transparency: number) -> (),
	Give: () -> (),
}

local NEAR_EYE = 10 -- studs
local SIMPLE_UNDER = 0.5 -- detail: from here on without the small limbs
local SMALL = { "LowerTorso", "UpperArm", "Hand", "Foot" }
-- What makes the shape his: two cups over the ears and the band.
local PHONES = {
	{ Size = Vector3.new(1.62, 0.6, 0.6), At = CFrame.new(0, 0.04, 0.05) },
	{ Size = Vector3.new(1.3, 0.16, 0.3), At = CFrame.new(0, 0.74, 0.05) },
}

local Shades = {}

local known: { [Model]: { Bone } } = setmetatable({}, { __mode = "k" }) :: any

local function ends(joint: any): (BasePart?, BasePart?, CFrame, CFrame)
	if joint:IsA("Motor6D") then
		return joint.Part0, joint.Part1, joint.C0, joint.C1
	end
	local a, b = joint.Attachment0, joint.Attachment1
	if a and b then
		return a.Parent, b.Parent, a.CFrame, b.CFrame
	end
	return nil, nil, CFrame.identity, CFrame.identity
end

-- Joints from the hips outward, so that every limb comes after the one it hangs on.
local function bonesOf(model: Model): { Bone }
	local bones = known[model]
	if bones then
		return bones
	end
	local byName: { [string]: any } = {}
	for _, item in model:GetDescendants() do
		if item:IsA("Motor6D") or item:IsA("AnimationConstraint") then
			byName[item.Name] = item
		end
	end
	local list: { Bone } = {}
	for _, name in KeyframeSampler.Joints do
		if byName[name] then
			local from, to, c0, c1 = ends(byName[name])
			if from and to then
				table.insert(list, { Name = name, From = from, To = to, C0 = c0, C1 = c1 })
			end
		end
	end
	known[model] = list
	return list
end

local function limbsIn(body: Body, pose: string, seconds: number): { [BasePart]: CFrame }
	local places: { [BasePart]: CFrame } = { [body.Root] = CFrame.identity }
	local anim = Animator.find(body.Character.Id, pose)
	local angles = if anim then Animator.sample(anim, seconds) else {}
	for _, bone in bonesOf(body.Model) do
		local j = (angles :: any)[bone.Name]
		local turned = if j
			then CFrame.new(j[4] or 0, j[5] or 0, j[6] or 0) * CFrame.Angles(
				math.rad(j[1] or 0),
				math.rad(j[2] or 0),
				math.rad(j[3] or 0)
			)
			else CFrame.identity
		local from = places[bone.From] or CFrame.identity
		places[bone.To] = from * bone.C0 * turned * bone.C1:Inverse()
	end
	return places
end

local function isSmall(limb: BasePart): boolean
	for _, ending in SMALL do
		if string.sub(limb.Name, -#ending) == ending then
			return true
		end
	end
	return false
end

function Shades.take(body: Body, color: Color3, transparency: number?): Shade
	local detail = Quality.at(body.Root.Position)
	local look = { Color = color, Material = Enum.Material.Neon, Transparency = transparency or 0 }
	local blocks: { Block } = {}
	local now: { [BasePart]: CFrame } = {}
	local head: BasePart?
	for _, limb in body.Model:GetChildren() do
		if limb:IsA("BasePart") and limb ~= body.Root then
			local isLimb = string.find(limb.Name, "Arm")
				or string.find(limb.Name, "Leg")
				or string.find(limb.Name, "Torso")
				or string.find(limb.Name, "Hand$")
				or string.find(limb.Name, "Foot$")
				or limb.Name == "Head"
			if isLimb and not (detail < SIMPLE_UNDER and isSmall(limb)) then
				now[limb] = body.Root.CFrame:ToObjectSpace(limb.CFrame)
				local part = Pool.take("Block", limb.Size * 0.97, Pool.Away, look)
				table.insert(blocks, { Part = part, Limb = limb, Offset = CFrame.identity })
				head = if limb.Name == "Head" then limb else head
			end
		end
	end
	if head and body.Character.Id == "Hikaru" then
		for _, phone in PHONES do
			local part = Pool.take("Block", phone.Size, Pool.Away, look)
			table.insert(blocks, { Part = part, Limb = head, Offset = phone.At })
		end
	end
	local parts: { BasePart } = {}
	for i, block in blocks do
		parts[i] = block.Part
	end
	Pool.join(parts) -- by itself every hand and ear would stay solid that no line of sight of ClearView happens to meet
	local given = false
	return {
		Show = function(root, pose, seconds)
			local places = if pose then limbsIn(body, pose, seconds or 0) else now
			for _, block in blocks do
				block.Part.CFrame = root * (places[block.Limb] or CFrame.identity) * block.Offset
			end
		end,
		Fade = function(share)
			for _, block in blocks do
				block.Part.Transparency = share
			end
		end,
		Give = function()
			if not given then
				given = true
				for _, block in blocks do
					Pool.give(block.Part)
				end
			end
		end,
	}
end

-- One that stands there for a moment and goes out in two steps, like the picture of a display.
function Shades.leave(
	body: Body,
	root: CFrame,
	color: Color3,
	seconds: number,
	pose: string?,
	poseSeconds: number?
): () -> ()
	local shade = Shades.take(body, color, 0.35)
	shade.Show(root, pose, poseSeconds)
	return Timeline.add(seconds, function(t)
		local share = if t < 0.6 then 0.35 elseif t < 0.8 then 0.65 else 0.85
		-- What he leaves behind himself stands right before his own camera.
		local isInTheWay = body.IsLocal
			and (workspace.CurrentCamera.CFrame.Position - root.Position).Magnitude < NEAR_EYE
		shade.Fade(if isInTheWay then math.max(share, 0.86) else share)
	end, shade.Give)
end

return Shades

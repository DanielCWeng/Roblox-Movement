--!strict
--[[
	PoseLayers: puts poses on top of each other. Used by client/Anim/Animator. Poses as in Core/KeyframeSampler.
	Pure module.
]]

local KeyframeSampler = require("./KeyframeSampler")

type Pose = KeyframeSampler.Pose

local PoseLayers = {}

local LOWER = {
	Root = true,
	LeftHip = true,
	LeftKnee = true,
	LeftAnkle = true,
	RightHip = true,
	RightKnee = true,
	RightAnkle = true,
}

local function comp(joint: { number }?, i: number): number
	return if joint then joint[i] or 0 else 0
end

-- The same angle, written so that it is less than half a turn away from `near`.
local function closest(angle: number, near: number): number
	return near + (angle - near + 180) % 360 - 180
end

-- `over` covers `under` by share (0 to 1) on the arms, head and torso and by `lower` on hips and legs. Angles go the short
-- way round, so that leaving a spin doesn't unwind it.
function PoseLayers.cover(under: Pose, over: Pose, share: number, lower: number): Pose
	local out: Pose = {}
	for _, name in KeyframeSampler.Joints do
		local a, b = under[name], over[name]
		if a or b then
			local t = if LOWER[name] then lower else share
			local joint = table.create(6, 0)
			for i = 1, 6 do
				local x, y = comp(a, i), comp(b, i)
				if i <= 3 then
					x = closest(x, y)
				end
				joint[i] = x + (y - x) * t
			end
			out[name] = joint
		end
	end
	-- Legs that keep walking also keep the hips. What the hips would have turned, the waist does instead.
	local lost = share - lower
	local root = over.Root
	if root and lost > 0.001 then
		local waist = out.Waist or table.create(6, 0)
		for i = 1, 3 do
			waist[i] = comp(waist, i) + comp(root, i) * lost
		end
		out.Waist = waist
	end
	return out
end

-- Adds small turns and offsets to a pose, in place.
function PoseLayers.add(pose: Pose, name: string, rx: number, ry: number, rz: number, py: number?)
	local joint = pose[name]
	local out = table.create(6, 0)
	for i = 1, 6 do
		out[i] = comp(joint, i)
	end
	out[1] += rx
	out[2] += ry
	out[3] += rz
	out[5] += py or 0
	pose[name] = out
end

--[[
	Legs that walk where the body goes, whatever way it looks. forward and right: speed in the body's own directions.
	Returns how far the hips turn (degrees, the waist turns back by as much) and whether the steps run backwards.
]]
function PoseLayers.stride(forward: number, right: number): (number, boolean)
	if math.abs(forward) + math.abs(right) < 0.1 then
		return 0, false
	end
	local degrees = math.deg(math.atan2(-right, forward)) -- positive: to the left, as with Root ry
	local backwards = math.abs(degrees) > 100
	if backwards then
		degrees = closest(degrees + 180, 0)
	end
	return math.clamp(degrees, -65, 65), backwards
end

-- Time inside an animation whose contact lies at `contact`, for a move that hits after `startup` and is over after `total`.
function PoseLayers.bendTime(t: number, startup: number, total: number, contact: number, length: number): number
	if t < startup then
		return t / startup * contact
	elseif total <= startup then
		return contact
	end
	return contact + math.min((t - startup) / (total - startup), 1) * (length - contact)
end

return PoseLayers

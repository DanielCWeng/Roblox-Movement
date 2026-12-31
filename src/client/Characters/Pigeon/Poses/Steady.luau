--!nonstrict
--[[
	Steady: the oldest trick of every pigeon: the body moves and the head doesn't. Clips here are written like all the others
	(Anim/Clip), and then the neck gives way for the head, which is put where it belongs.

		clip     as Clip.new, and a description may say Neck = { x, y, z }: how far the head is stretched out, in studs
		walk     a gait whose head waits for the body and then catches up in one thrust, twice a loop
		hold     the head stays on one spot, whatever the body does
		steps    so many frames of a gait as a clip of their own, from one pose to another: a walk that is a move
]]

local Clip = require("../../../Anim/Clip")

local HIPS = CFrame.new(0, -1, 0)
local MOST = 0.62 -- studs: further than this one would see that there is no neck

local Steady = {}

local function turned(joint): CFrame
	local j = joint or {}
	return CFrame.Angles(math.rad(j[1] or 0), math.rad(j[2] or 0), math.rad(j[3] or 0))
end

-- Where the neck begins in this pose, seen from the root part.
local function neckOf(pose): CFrame
	local root = pose.Root or {}
	return HIPS
		* CFrame.new(root[4] or 0, root[5] or 0, root[6] or 0)
		* turned(root)
		* CFrame.new(0, 0.4, 0)
		* turned(pose.Waist)
		* CFrame.new(0, 0.8, 0)
end

local function stretch(pose, offset: Vector3)
	if offset.Magnitude > MOST then
		offset = offset.Unit * MOST
	end
	local neck = pose.Neck or { 0, 0, 0 }
	pose.Neck = { neck[1], neck[2], neck[3], offset.X, offset.Y, offset.Z }
end

function Steady.clip(frames: number, keys: { { any } }, extra)
	local anim = Clip.new(frames, keys, extra)
	for i, key in keys do
		local neck = key[2].Neck
		if neck then
			stretch(anim.Keyframes[i].Pose, Vector3.new(neck[1], neck[2], neck[3]))
		end
	end
	return anim
end

-- thrust: studs the head goes back and forth, seen from the body.
function Steady.walk(anim, thrust: number)
	local height, count = 0, #anim.Keyframes
	for _, key in anim.Keyframes do
		height += neckOf(key.Pose).Y / count
	end
	local ahead = 0
	for _, key in anim.Keyframes do
		ahead += neckOf(key.Pose).Z / count
	end
	for _, key in anim.Keyframes do
		local step = key.T / anim.Length * 2 % 1 -- two steps a loop
		-- Falls back evenly while the body walks on under it, and is in front again within a quarter of the step.
		local back = if step < 0.76 then step / 0.76 else 1 - (step - 0.76) / 0.24
		local neck = neckOf(key.Pose)
		local spot = Vector3.new(0, height, ahead + (back - 0.55) * thrust)
		stretch(key.Pose, neck:PointToObjectSpace(spot))
	end
	return anim
end

-- spot: where the neck should be, seen from the root part; the first keyframe's own if nothing is said.
function Steady.hold(anim, spot: Vector3?)
	local at = spot or neckOf(anim.Keyframes[1].Pose).Position
	for _, key in anim.Keyframes do
		stretch(key.Pose, neckOf(key.Pose):PointToObjectSpace(at))
	end
	return anim
end

function Steady.steps(anim, frames: number, before, after, extra)
	local list = Clip.new(frames, { { 0, before }, { frames, after, "InOut" } }, extra)
	local keys = { list.Keyframes[1] }
	local loop, blend = anim.Length, 6 / 60
	local last = frames / 60 - blend
	for round = 0, math.floor(last / loop) do
		for _, key in anim.Keyframes do
			local t = round * loop + key.T
			if t >= blend and t <= last then
				table.insert(keys, { T = t, Pose = key.Pose, Ease = "Spline" })
			end
		end
	end
	table.insert(keys, list.Keyframes[2])
	list.Keyframes = keys
	return list
end

return Steady

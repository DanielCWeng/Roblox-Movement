--!strict
--[[
	KeyframeSampler: samples code-generated keyframe animations.

	A pose maps an R15 joint name (the Motor6D name: "Root", "Waist", "Neck", "RightShoulder", ...) to
	{ rx, ry, rz, px, py, pz }: rotation in degrees and offset in studs, applied as the Motor6D's Transform.
	Missing joints are at rest. Missing components are 0.

	Axis conventions for the standard R15 rig (all joints are axis-aligned):
	  Shoulder/hip rx +90  = limb points forward.     Elbow rx + = forearm bends forward/up.
	  Knee rx -            = shin bends backward.     Root/Waist rx - = lean forward.
	  Waist ry +           = torso turns left.        Root rz + = body tilts left.
	  Right shoulder rz +  = right arm raises out to the side (left shoulder uses rz -).

	An animation is { Name, Length, Looped, Keyframes = { { T = seconds, Pose = pose, Ease = "Out" } } }.
	The easing on a keyframe describes how the motion arrives at that keyframe:
	  Linear, In (starts slowly, arrives at full speed: a blow), Out (starts at full speed, settles), InOut,
	  Over (goes a little past the pose and comes back), Spline (passes through without stopping: walks, idles),
	  Constant (the pose before stands still, then this one is there).
	Pure module.
]]

local KeyframeSampler = {}

export type JointPose = { number }
export type Pose = { [string]: JointPose }
export type Keyframe = { T: number, Pose: Pose, Ease: string? }
export type Anim = {
	Name: string,
	Length: number,
	Looped: boolean,
	Keyframes: { Keyframe },
	Contact: number?, -- seconds: the moment it hits. The player bends time so that this falls on the move's own frame
	Faces: { { any } }?, -- { seconds, expression }, in order
	Stride: number?, -- walks: studs per loop
}

KeyframeSampler.Joints = {
	"Root",
	"Waist",
	"Neck",
	"LeftShoulder",
	"LeftElbow",
	"LeftWrist",
	"RightShoulder",
	"RightElbow",
	"RightWrist",
	"LeftHip",
	"LeftKnee",
	"LeftAnkle",
	"RightHip",
	"RightKnee",
	"RightAnkle",
}

local function ease(style: string?, a: number): number
	if style == "In" then
		return a * a * a
	elseif style == "Out" then
		local b = 1 - a
		return 1 - b * b * b
	elseif style == "InOut" then
		if a < 0.5 then
			return 4 * a * a * a
		end
		local b = -2 * a + 2
		return 1 - b * b * b / 2
	elseif style == "Over" then
		local b = a - 1
		return 1 + 2.2 * b * b * b + 1.2 * b * b
	elseif style == "Constant" then
		return 0
	end
	return a
end
KeyframeSampler.ease = ease

local ZERO: JointPose = { 0, 0, 0, 0, 0, 0 }

local function comp(j: JointPose?, i: number): number
	if j == nil then
		return 0
	end
	return j[i] or 0
end

local function lerpJoint(a: JointPose?, b: JointPose?, t: number): JointPose
	local out = table.create(6, 0)
	for i = 1, 6 do
		local x, y = comp(a, i), comp(b, i)
		out[i] = x + (y - x) * t
	end
	return out
end

-- Through b and c without stopping; a and d are the neighbours that give the direction.
local function spline(a: Pose, b: Pose, c: Pose, d: Pose, t: number): Pose
	local out: Pose = {}
	local t2, t3 = t * t, t * t * t
	for _, name in KeyframeSampler.Joints do
		local ja, jb, jc, jd = a[name], b[name], c[name], d[name]
		if ja or jb or jc or jd then
			local joint = table.create(6, 0)
			for i = 1, 6 do
				local p0, p1, p2, p3 = comp(ja, i), comp(jb, i), comp(jc, i), comp(jd, i)
				joint[i] = 0.5
					* (2 * p1 + (p2 - p0) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t2 + (3 * p1 - p0 - 3 * p2 + p3) * t3)
			end
			out[name] = joint
		end
	end
	return out
end

local function between(anim: Anim, i: number, alpha: number): Pose
	local kfs = anim.Keyframes
	local n = #kfs
	local last = i == n
	local a, b = kfs[i], if last then kfs[1] else kfs[i + 1]
	if b.Ease ~= "Spline" then
		return KeyframeSampler.blend(a.Pose, b.Pose, ease(b.Ease, alpha))
	end
	local before = if i > 1 then kfs[i - 1] elseif anim.Looped then kfs[n] else a
	local after = if i + 2 <= n then kfs[i + 2] elseif anim.Looped then kfs[(i + 1) % n + 1] else b
	return spline(before.Pose, a.Pose, b.Pose, after.Pose, alpha)
end

-- Pose of `anim` at `t` seconds. Looping animations wrap; others clamp to the last keyframe.
function KeyframeSampler.sample(anim: Anim, t: number): Pose
	local kfs = anim.Keyframes
	local n = #kfs
	if n == 0 then
		return {}
	end
	if anim.Looped and anim.Length > 0 then
		t = t % anim.Length
	end
	if t <= kfs[1].T then
		return kfs[1].Pose
	end
	if t >= kfs[n].T then
		if anim.Looped and anim.Length > kfs[n].T then
			-- Blend from the last keyframe back to the first for seamless loops.
			local span = anim.Length - kfs[n].T
			return between(anim, n, (t - kfs[n].T) / span)
		end
		return kfs[n].Pose
	end
	local i = 1
	while i < n and kfs[i + 1].T <= t do
		i += 1
	end
	local a, b = kfs[i], kfs[i + 1]
	local span = b.T - a.T
	local alpha = if span > 0 then (t - a.T) / span else 1
	return between(anim, i, alpha)
end

-- Component-wise blend of two poses (a at 0, b at 1).
function KeyframeSampler.blend(a: Pose, b: Pose, t: number): Pose
	local out: Pose = {}
	for name, j in a do
		out[name] = lerpJoint(j, b[name], t)
	end
	for name, j in b do
		if out[name] == nil then
			out[name] = lerpJoint(nil, j, t)
		end
	end
	return out
end

local MIRROR_NAME: { [string]: string } = {}
for _, name in KeyframeSampler.Joints do
	if string.sub(name, 1, 4) == "Left" then
		MIRROR_NAME[name] = "Right" .. string.sub(name, 5)
	elseif string.sub(name, 1, 5) == "Right" then
		MIRROR_NAME[name] = "Left" .. string.sub(name, 6)
	else
		MIRROR_NAME[name] = name
	end
end

-- Left/right mirror of a pose: swap sides, negate yaw, roll and sideways offset.
function KeyframeSampler.mirrorPose(p: Pose): Pose
	local out: Pose = {}
	for name, j in p do
		local m = MIRROR_NAME[name] or name
		out[m] = { comp(j, 1), -comp(j, 2), -comp(j, 3), -comp(j, 4), comp(j, 5), comp(j, 6) }
	end
	return out
end

function KeyframeSampler.mirror(anim: Anim, name: string): Anim
	local kfs = {}
	for _, k in anim.Keyframes do
		table.insert(kfs, { T = k.T, Pose = KeyframeSampler.mirrorPose(k.Pose), Ease = k.Ease })
	end
	return { Name = name, Length = anim.Length, Looped = anim.Looped, Keyframes = kfs }
end

-- Time of the first keyframe whose pose is `pose` (by identity). Used by tests to check strike timing.
function KeyframeSampler.timeOfPose(anim: Anim, pose: Pose): number?
	for _, k in anim.Keyframes do
		if k.Pose == pose then
			return k.T
		end
	end
	return nil
end

KeyframeSampler.ZERO = ZERO

return KeyframeSampler

--!strict
--[[
	Posture: writes a pose down the way one would describe it: where the hands and feet are, how the body leans, where he
	looks. Owner: CORE_KIT. The angles of all joints follow from that, so feet stand on the floor and heads stay on the
	opponent. Everything in studs and degrees, seen from the body: x to its right, y up from the floor, z behind it (so -z is
	in front).

		Posture.new({
			Root = { lean, turn, tilt, x, y, z },      -- hips. lean forward is negative, turn left is positive, y -0.3 = lower
			Waist = { lean, turn, tilt },              -- chest on top of that
			Look = { pitch, turn, tilt },              -- the head, seen from straight ahead, whatever the body does
			LeftHand = { x, y, z, ex, ey, ez },        -- middle of the hand; e: which way the elbow points (optional)
			LeftFoot = { x, z, lift, pitch, turn },    -- pitch negative = up on the toes
			LeftArm = { shoulder rx, ry, rz, elbow },  -- or by angles, when a hand has no particular place
			LeftWrist = { rx, ry, rz },
		})

	Joint lengths are those of the standard R15 body at scale 1. Taller characters scale by themselves.
]]

local KeyframeSampler = require("@game/ReplicatedStorage/Shared/Core/KeyframeSampler")

type Pose = KeyframeSampler.Pose

export type Description = { [string]: { number } }

local FLOOR = -3 -- of the root part's middle
local HIPS = CFrame.new(0, -1, 0)
local LEG = { Upper = 0.822, Lower = 0.926, Side = 0 }
local ARM = { Upper = 0.728, Lower = 0.885, Side = 0.5 } -- to the middle of the hand
local ANKLE_HEIGHT, TOES = 0.252, 0.45

local Posture = {}

local function turned(angles: { number }?): CFrame
	local a = angles or {}
	return CFrame.Angles(math.rad(a[1] or 0), math.rad(a[2] or 0), math.rad(a[3] or 0))
end

local function joint(rotation: CFrame, offset: Vector3?): { number }
	local rx, ry, rz = rotation:ToEulerAnglesXYZ()
	local o = offset or Vector3.zero
	return { math.deg(rx), math.deg(ry), math.deg(rz), o.X, o.Y, o.Z }
end

-- A frame whose z is `main` and whose y is as close to `second` as it can be.
local function frame(main: Vector3, second: Vector3): CFrame
	local z = main.Unit
	local y = second - z * second:Dot(z)
	y = if y.Magnitude > 1e-3 then y.Unit else z:Cross(Vector3.xAxis).Unit
	return CFrame.fromMatrix(Vector3.zero, y:Cross(z), y, z)
end

--[[
	Two bones from `from` to `to`. bend: which way the middle joint folds the lower one (a direction); folds: -1 for knees,
	1 for elbows. Returns the turn of the upper bone in the space of from/to, and the angle of the middle joint.
]]
local function reach(
	from: Vector3,
	to: Vector3,
	bone: typeof(LEG),
	side: number,
	bend: Vector3,
	folds: number
): (CFrame, number)
	local a, b, s = bone.Upper, bone.Lower, bone.Side * side
	local way = to - from
	local longest = math.sqrt(s * s + (a + b) ^ 2) - 0.002
	local distance = math.clamp(way.Magnitude, math.abs(a - b) + math.abs(s) + 0.05, longest)
	local cos = math.clamp((distance ^ 2 - s ^ 2 - a ^ 2 - b ^ 2) / (2 * a * b), -1, 1)
	local angle = math.acos(cos) * folds
	-- Where the end is when the upper bone hangs straight down, and which way the lower one folds there.
	local rest = Vector3.new(s, -a - b * math.cos(angle), -b * math.sin(angle))
	local fold = Vector3.new(0, 0, -folds)
	local rotation = frame(way, bend) * frame(rest, fold):Inverse()
	return rotation, math.deg(angle)
end

local function leg(pose: Pose, hips: CFrame, name: string, side: number, foot: { number })
	local x, z = foot[1], foot[2]
	local turn = turned({ 0, foot[5] or 0, 0 })
	local flat = turn * turned({ foot[4] or 0, 0, 0 })
	-- Up on the toes, the ankle swings around them.
	local toes = Vector3.new(x, FLOOR + (foot[3] or 0), z) + turn * Vector3.new(0, 0, -TOES)
	local ankle = toes + flat * Vector3.new(0, ANKLE_HEIGHT, TOES)
	local from = hips * Vector3.new(0.5 * side, 0, 0)
	local ahead = turn * Vector3.new(0, 0, 1) -- a knee points forward, so the shin folds back
	local rotation, angle = reach(from, ankle, LEG, side, ahead, -1)
	pose[name .. "Hip"] = joint(hips.Rotation:Inverse() * rotation)
	pose[name .. "Knee"] = { angle, 0, 0, 0, 0, 0 }
	pose[name .. "Ankle"] = joint((rotation * turned({ angle, 0, 0 })):Inverse() * flat)
end

local function arm(pose: Pose, chest: CFrame, name: string, side: number, hand: { number })
	local to = Vector3.new(hand[1], FLOOR + hand[2], hand[3])
	local from = chest * Vector3.new(side, 0.563, 0)
	local elbow = if hand[4] then Vector3.new(hand[4], hand[5], hand[6]) else Vector3.new(0.55 * side, -0.8, 0.25)
	local rotation, angle = reach(from, to, ARM, side, -elbow, 1)
	pose[name .. "Shoulder"] = joint(chest.Rotation:Inverse() * rotation)
	pose[name .. "Elbow"] = { angle, 0, 0, 0, 0, 0 }
end

function Posture.new(d: Description): Pose
	local pose: Pose = {}
	local root: { number } = d.Root or {}
	local offset = Vector3.new(root[4] or 0, root[5] or 0, root[6] or 0)
	local hips = HIPS * CFrame.new(offset) * turned(root)
	pose.Root = joint(turned(root), offset)
	pose.Waist = joint(turned(d.Waist))
	local chest = hips * CFrame.new(0, 0.4, 0) * turned(d.Waist) * CFrame.new(0, 0.8, 0)
	pose.Neck = joint(chest.Rotation:Inverse() * turned(d.Look))
	for name, side in { Left = -1, Right = 1 } :: { [string]: number } do
		-- Without a foot the leg stands where it stands when nobody does anything.
		local foot = d[name .. "Foot"]
		local angles = d[name .. "Leg"]
		if angles then
			pose[name .. "Hip"] = joint(turned(angles))
			pose[name .. "Knee"] = { angles[4] or 0, 0, 0, 0, 0, 0 }
			pose[name .. "Ankle"] = { angles[5] or 0, 0, 0, 0, 0, 0 }
		else
			leg(pose, hips, name, side, foot or { 0.5 * side, 0 })
		end
		local hand = d[name .. "Hand"]
		local arms = d[name .. "Arm"]
		if hand then
			arm(pose, chest, name, side, hand)
		elseif arms then
			pose[name .. "Shoulder"] = joint(turned(arms))
			pose[name .. "Elbow"] = { arms[4] or 0, 0, 0, 0, 0, 0 }
		end
		local wrist = d[name .. "Wrist"]
		if wrist then
			pose[name .. "Wrist"] = joint(turned(wrist))
		end
	end
	return pose
end

-- The same description with some entries replaced.
function Posture.with(base: Description, changes: Description): Description
	local out = table.clone(base)
	for name, value in changes do
		out[name] = value
		-- A new hand replaces an arm that was given by angles, and the other way round.
		local limb, kind = string.match(name, "^(%a-)(Hand)$")
		if not limb then
			limb, kind = string.match(name, "^(%a-)(Arm)$")
		end
		if limb and kind then
			out[limb .. (if kind == "Hand" then "Arm" else "Hand")] = nil
		end
	end
	return out
end

-- Left becomes right.
function Posture.mirror(base: Description): Description
	local out: Description = {}
	for name, v in base do
		local other = if string.sub(name, 1, 4) == "Left"
			then "Right" .. string.sub(name, 5)
			elseif string.sub(name, 1, 5) == "Right" then "Left" .. string.sub(name, 6)
			else name
		if string.find(name, "Hand$") then
			out[other] = { -v[1], v[2], v[3], if v[4] then -v[4] else nil :: any, v[5], v[6] }
		elseif string.find(name, "Foot$") then
			out[other] = { -v[1], v[2], v[3] or 0, v[4] or 0, -(v[5] or 0) }
		elseif string.find(name, "Arm$") or string.find(name, "Leg$") then
			out[other] = { v[1], -(v[2] or 0), -(v[3] or 0), v[4] or 0, v[5] or 0 }
		else
			out[other] = { v[1] or 0, -(v[2] or 0), -(v[3] or 0), -(v[4] or 0), v[5] or 0, v[6] or 0 }
		end
	end
	return out
end

return Posture

--!nonstrict
--[[
	Hold: turns the wrists so that what the hands carry points where the pose says, whatever the arms do.
		Hold.blade(description, { x, y, z })            where the piece in the right hand points, seen from the body
		Hold.both(description, right, left)             awake he has one in each
		Hold.case(description, down, face)              the briefcase: which way it hangs, and which way its broad side looks
]]

local Posture = require("../../../Anim/Posture")
local Weapons = require("../Weapons")

local POINTS = Weapons.Grip:VectorToWorldSpace(-Vector3.yAxis)

local Hold = {}

local function rotation(joint: { number }?): CFrame
	local j = joint or { 0, 0, 0 }
	return CFrame.Angles(math.rad(j[1]), math.rad(j[2]), math.rad(j[3]))
end

-- The forearm of this side, seen from the body. pose: joints, as Posture.new gives them.
local function forearm(pose, side: string): CFrame
	return rotation(pose.Root)
		* rotation(pose.Waist)
		* rotation(pose[side .. "Shoulder"])
		* rotation(pose[side .. "Elbow"])
end

local function vector(v: { number }): Vector3
	return Vector3.new(v[1], v[2], v[3]).Unit
end

-- The shortest turn from one direction to another.
local function between(from: Vector3, to: Vector3): CFrame
	local axis = from:Cross(to)
	local angle = math.atan2(axis.Magnitude, from:Dot(to))
	if axis.Magnitude < 1e-4 then
		return if angle < 1 then CFrame.identity else CFrame.Angles(math.pi, 0, 0)
	end
	return CFrame.fromAxisAngle(axis.Unit, angle)
end

local function wrist(turn: CFrame): { number }
	local x, y, z = turn:ToEulerAnglesXYZ()
	return { math.deg(x), math.deg(y), math.deg(z) }
end

local function pointing(pose, side: string, direction: { number }): { number }
	return wrist(between(POINTS, forearm(pose, side):VectorToObjectSpace(vector(direction))))
end

local function point(description, side: string, direction: { number })
	return Posture.with(description, { [side .. "Wrist"] = pointing(Posture.new(description), side, direction) })
end

function Hold.blade(description, direction: { number })
	return point(description, "Right", direction)
end

function Hold.both(description, right: { number }, left: { number })
	return point(point(description, "Right", right), "Left", left)
end

local function frame(down: Vector3, face: Vector3): CFrame
	local x = (face - down * face:Dot(down)).Unit
	return CFrame.fromMatrix(Vector3.zero, x, -down, x:Cross(-down))
end

local function hanging(pose, down: { number }, face: { number }): { number }
	return wrist(forearm(pose, "Left"):Inverse() * frame(vector(down), vector(face)))
end

function Hold.case(description, down: { number }, face: { number })
	return Posture.with(description, { LeftWrist = hanging(Posture.new(description), down, face) })
end

-- The same for a finished walk or run (Anim/Gait): the blade stays behind him, the case hangs, whatever the arms do.
function Hold.steady(anim, direction: { number }, down: { number })
	local before = {}
	local function set(pose, joint: string, turn: { number })
		local old = before[joint] or turn
		for i = 1, 3 do
			turn[i] = old[i] + (turn[i] - old[i] + 180) % 360 - 180 -- the short way round from the key before
		end
		before[joint] = turn
		pose[joint] = { turn[1], turn[2], turn[3], 0, 0, 0 }
	end
	for _, key in anim.Keyframes do
		set(key.Pose, "RightWrist", pointing(key.Pose, "Right", direction))
		set(key.Pose, "LeftWrist", hanging(key.Pose, down, { 1, 0, 0 }))
	end
	return anim
end

return Hold

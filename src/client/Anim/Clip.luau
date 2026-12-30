--!nonstrict
--[[
	Clip: a short way to write animations down. Owner: CORE_KIT. Every Poses module uses it.

		Jab = Clip.new(24, { { 0, GUARD }, { 7, WINDUP, "Out" }, { 11, HIT, "In" }, { 24, GUARD, "InOut" } }, { Contact = 11 })

	Times are frames, 60 a second. A frame is { frame, pose, ease }; the ease says how the motion arrives there
	(Core/KeyframeSampler). Poses are descriptions for Anim/Posture.
]]

local KeyframeSampler = require("@game/ReplicatedStorage/Shared/Core/KeyframeSampler")
local Posture = require("./Posture")

type Pose = KeyframeSampler.Pose
type Anim = KeyframeSampler.Anim

export type Extra = {
	Looped: boolean?,
	Contact: number?, -- frame of the hit
	Face: string?, -- one expression all along, or
	Faces: { { any } }?, -- { frame, expression }
	Stride: number?, -- studs per loop, for walks
}

local FPS = 60

local Clip = {}

-- The same turn, written so that each joint goes the short way from the frame before.
local function follow(before: Pose, pose: Pose)
	for name, joint in pose do
		local old = before[name]
		if old then
			for i = 1, 3 do
				joint[i] = old[i] + (joint[i] - old[i] + 180) % 360 - 180
			end
		end
	end
end

function Clip.new(frames: number, keys: { { any } }, extra: Extra?): Anim
	local e: Extra = extra or {}
	local keyframes = {}
	for i, key in keys do
		local pose = Posture.new(key[2])
		-- Whole turns have to be said: Spin = { round, over } in degrees is added to the hips.
		if i > 1 then
			follow(keyframes[i - 1].Pose, pose)
		end
		local spin = key[2].Spin
		if spin then
			pose.Root[2] += spin[1] or 0
			pose.Root[1] += spin[2] or 0
		end
		table.insert(keyframes, { T = key[1] / FPS, Pose = pose, Ease = key[3] })
	end
	local faces: { { any } }?
	if e.Face then
		faces = { { 0, e.Face } }
	elseif e.Faces then
		local list = {}
		for _, face in e.Faces do
			table.insert(list, { face[1] / FPS, face[2] })
		end
		faces = list
	end
	return {
		Name = "",
		Length = frames / FPS,
		Looped = e.Looped == true,
		Keyframes = keyframes,
		Contact = if e.Contact then e.Contact / FPS else nil,
		Faces = faces,
		Stride = e.Stride,
	}
end

-- The other way round: left becomes right.
function Clip.mirror(anim: Anim): Anim
	local out = table.clone(anim)
	out.Keyframes = KeyframeSampler.mirror(anim, anim.Name).Keyframes
	return out
end

return Clip

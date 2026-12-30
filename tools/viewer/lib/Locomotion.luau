--[[
	Locomotion: what the engine's own animation code does to a character before game code sees it.
	  - A stand-in for the default Animate script (idle, walk, run, jump, fall). The real clips are Roblox assets the
	    viewer cannot load, so these are close look-alikes written as joint angles.
	  - Playback of KeyframeSequences registered through KeyframeSequenceProvider.
]]

local roblox = require("@lune/roblox")

local Instances = require("./Instances")

local Locomotion = {}

local F = Instances.Fields
local PROPS, DATA, PARENT, INFO = F.props, F.data, F.parent, F.info
local CFrame, Enum = roblox.CFrame, roblox.Enum
local State = Enum.HumanoidStateType

local JOINTS = {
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

local function motorsOf(model: any): { [string]: any }
	local motors = {}
	Instances.eachDescendant(model, function(d)
		if d[INFO].name == "Motor6D" or d[INFO].name == "AnimationConstraint" then
			motors[d[PROPS].Name] = d
		end
	end)
	return motors
end

-- Joint angles in degrees: { pitch, yaw, roll, lift }.
local function idle(t: number): { [string]: { number } }
	local b = math.sin(t * 2.2)
	return {
		Root = { 0, 0, 0, -0.02 + b * 0.015 },
		Waist = { -1 + b, 0, 0 },
		Neck = { 1 - b, 0, 0 },
		LeftShoulder = { 2, 0, -5 - b },
		RightShoulder = { 2, 0, 5 + b },
		LeftElbow = { 10, 0, 0 },
		RightElbow = { 10, 0, 0 },
	}
end

local function run(phase: number, amount: number): { [string]: { number } }
	local s, c = math.sin(phase), math.cos(phase)
	local a = amount
	return {
		Root = { -8 * a, -6 * s * a, 0, -0.12 * a + math.abs(c) * 0.16 * a },
		Waist = { -4 * a, 10 * s * a, 0 },
		Neck = { 8 * a, -4 * s * a, 0 },
		LeftHip = { 48 * s * a, 0, 0 },
		RightHip = { -48 * s * a, 0, 0 },
		LeftKnee = { -(18 + 45 * math.max(0, c)) * a, 0, 0 },
		RightKnee = { -(18 + 45 * math.max(0, -c)) * a, 0, 0 },
		LeftAnkle = { 10 * c * a, 0, 0 },
		RightAnkle = { -10 * c * a, 0, 0 },
		LeftShoulder = { -42 * s * a, 0, -6 },
		RightShoulder = { 42 * s * a, 0, 6 },
		LeftElbow = { 35 + 25 * a, 0, 0 },
		RightElbow = { 35 + 25 * a, 0, 0 },
	}
end

local JUMP = {
	Root = { 0, 0, 0, 0 },
	LeftShoulder = { 150, 0, -12 },
	RightShoulder = { 150, 0, 12 },
	LeftElbow = { 20, 0, 0 },
	RightElbow = { 20, 0, 0 },
	LeftHip = { 20, 0, 0 },
	LeftKnee = { -35, 0, 0 },
	RightHip = { -8, 0, 0 },
	RightKnee = { -12, 0, 0 },
}
local FALL = {
	Root = { 0, 0, 0, 0 },
	LeftShoulder = { 60, 0, -70 },
	RightShoulder = { 60, 0, 70 },
	LeftElbow = { 25, 0, 0 },
	RightElbow = { 25, 0, 0 },
	LeftHip = { 12, 0, -4 },
	LeftKnee = { -22, 0, 0 },
	RightHip = { 4, 0, 4 },
	RightKnee = { -14, 0, 0 },
}

local function toCFrame(j: { number }?): any
	if not j then
		return CFrame.identity
	end
	return CFrame.new(0, j[4] or 0, 0) * CFrame.Angles(math.rad(j[1]), math.rad(j[2]), math.rad(j[3]))
end

-- Eased alpha of a keyframe pose (the engine eases towards the next key with this key's style).
local function poseEase(style: string, direction: string, t: number): number
	if style == "Constant" then
		return 0
	elseif style == "Linear" then
		return t
	end
	if direction == "In" then
		return t * t * t
	elseif direction == "Out" then
		return 1 - (1 - t) ^ 3
	end
	return if t < 0.5 then 4 * t * t * t else 1 - (-2 * t + 2) ^ 3 / 2
end

local function clipPose(clip: any, t: number): { [string]: { cf: any, weight: number } }
	local out = {}
	local keys = clip.keys
	for i = 1, #keys do
		local a, b = keys[i], keys[i + 1]
		if t >= a.t and (not b or t < b.t) then
			for name, pose in a.poses do
				local nextPose = b and b.poses[name]
				local cf = pose.cf
				if nextPose then
					cf = cf:Lerp(
						nextPose.cf,
						poseEase(pose.style, pose.direction, (t - a.t) / math.max(b.t - a.t, 1e-6))
					)
				end
				out[name] = { cf = cf, weight = pose.weight }
			end
			break
		end
	end
	return out
end

local function stepTracks(machine: any, dt: number)
	local byModel: { [any]: { any } } = {}
	for track in table.clone(machine.tracks) do
		local d = track[DATA]
		local rate = if d.fade > 0 then dt / d.fade else 1
		d.weight = if d.weight < d.target
			then math.min(d.target, d.weight + rate)
			else math.max(d.target, d.weight - rate)
		if d.playing then
			local before = d.time
			d.time += dt * d.speed
			local clip = d.clip
			if clip then
				for _, k in clip.keys do
					if k.t > before and k.t <= d.time and k.name ~= "Keyframe" then
						Instances.fire(track, "KeyframeReached", k.name)
						Instances.fire(track, "\1marker:" .. k.name)
					end
				end
				if d.time >= d.length then
					if track.Looped and d.length > 0 then
						d.time %= d.length
						Instances.fire(track, "DidLoop")
					else
						d.time = d.length
						track:Stop()
					end
				end
			end
		elseif d.weight <= 0 then
			machine.tracks[track] = nil
			Instances.fire(track, "Ended")
		end
		local humanoid = d.animator[PARENT]
		local model = humanoid and humanoid[PARENT]
		if model and d.clip then
			byModel[model] = byModel[model] or {}
			table.insert(byModel[model], track)
		end
	end
	for model, tracks in byModel do
		table.sort(tracks, function(a, b)
			return a.Priority.Value % 1000 < b.Priority.Value % 1000
		end)
		local byPart = {}
		for _, motor in motorsOf(model) do
			if motor[PROPS].Part1 then
				byPart[motor[PROPS].Part1[PROPS].Name] = motor
			end
		end
		for _, track in tracks do
			local d = track[DATA]
			for part, pose in clipPose(d.clip, d.time) do
				local motor = byPart[part]
				if motor and pose.weight > 0 then
					motor[PROPS].Transform = (motor[PROPS].Transform or CFrame.identity):Lerp(
						pose.cf,
						d.weight * pose.weight
					)
				end
			end
		end
	end
end

function Locomotion.step(machine: any, dt: number)
	for humanoid in machine.humanoids do
		local model = humanoid[PARENT]
		local animate = model and Instances.findChild(model, "Animate")
		local data = humanoid[DATA]
		-- Without the Animate script nothing writes the joints, exactly as in the engine.
		if animate and animate.Enabled ~= false and data.state ~= State.Physics and data.state ~= State.Dead then
			local root = Instances.findChild(model, "HumanoidRootPart")
			local motors = motorsOf(model)
			local v = root.AssemblyLinearVelocity
			local speed = math.sqrt(v.X * v.X + v.Z * v.Z)
			data.phase = (data.phase or 0) + dt * math.min(speed, 40) * 0.62
			data.walk = (data.walk or 0) + (math.min(1, speed / 14) - (data.walk or 0)) * math.min(1, dt * 10)
			local airborne = data.floor == nil
			data.air = (data.air or 0) + ((if airborne then 1 else 0) - (data.air or 0)) * math.min(1, dt * 12)
			local stand, stride = idle(machine.clock()), run(data.phase, data.walk)
			local leap = if v.Y > 0 then JUMP else FALL
			for _, name in JOINTS do
				local motor = motors[name]
				if motor then
					local cf = toCFrame(stand[name]):Lerp(toCFrame(stride[name]), math.min(1, data.walk * 1.5))
					motor[PROPS].Transform = if data.air > 0.02 then cf:Lerp(toCFrame(leap[name]), data.air) else cf
				end
			end
		end
	end
	stepTracks(machine, dt)
end

return Locomotion

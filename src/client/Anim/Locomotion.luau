--!strict
--[[
	Locomotion: the lowest layer of the Animator: standing, walking, sprinting, jumping, landing.
	Steps follow the ground that was really covered, so feet don't slide. The hips turn towards where the body goes while the
	chest keeps looking where it looks.
]]

local ClientTypes = require("../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local KeyframeSampler = require("@game/ReplicatedStorage/Shared/Core/KeyframeSampler")
local Movement = require("../Control/Movement")
local PoseLayers = require("@game/ReplicatedStorage/Shared/Core/PoseLayers")

type Pose = KeyframeSampler.Pose
type Anim = KeyframeSampler.Anim
type Find = (name: string) -> Anim?

export type State = {
	Speed: number, -- on the ground, smoothed
	Phase: number, -- of the step, 0 to 1
	Idle: number, -- seconds of standing
	Turn: number, -- degrees the hips are turned
	Pitch: number, -- lean from speeding up and braking
	Roll: number, -- lean into curves
	Velocity: Vector3,
	Air: number, -- 0 on the ground, 1 in the air
	Sinking: number, -- 0 while the jump rises, 1 on the way down
	Fall: number, -- fastest fall since leaving the ground
	Dip: number, -- how far a landing wants the knees to give way
	Dipped: number, -- and how far they have
	Level: number, -- seconds without going up or down
	AirFor: number,
	JumpFor: number, -- seconds into the rise, and into the fall. They stand still after a landing, while the picture fades
	FallFor: number,
}

local WALK, SPRINT = Config.Feel.Walk.Speed, Config.Feel.Walk.SprintSpeed
local SMOOTH = 14 -- per second
local LEAN_PER_ACCELERATION = 0.09 -- degrees for each stud/s²
local MAX_LEAN = 13
local AIR_SPEED = 7 -- up or down: slower than this, other people's bodies stand on something ...
local TOP_SECONDS = 0.15 -- ... unless they are at the top of a jump, which takes half as long
local TOP_SPEED = 14 -- up or down: slower than this is the top of a jump, where rising turns into falling
local SINK_SMOOTH = 16 -- per second
local DIP_SMOOTH = 20
local UNSEEN = 0.05 -- a share this small doesn't show
local ON_FLOOR = 0.8 -- studs from the feet to the floor that still count as standing

local down = RaycastParams.new()
down.FilterType = Enum.RaycastFilterType.Exclude
down.RespectCanCollide = true

local Locomotion = {}

function Locomotion.new(): State
	return {
		Speed = 0,
		Phase = 0,
		Idle = 0,
		Turn = 0,
		Pitch = 0,
		Roll = 0,
		Velocity = Vector3.zero,
		Air = 0,
		Sinking = 0,
		Fall = 0,
		Dip = 0,
		Dipped = 0,
		Level = 0,
		AirFor = 0,
		JumpFor = 0,
		FallFor = 0,
	}
end

local function approach(from: number, to: number, share: number): number
	return from + (to - from) * share
end

local function hasFloor(body: ClientTypes.Body): boolean
	down.FilterDescendantsInstances = { body.Model.Parent :: Instance }
	local reach = body.Humanoid.HipHeight + body.Root.Size.Y / 2 + ON_FLOOR
	return workspace:Raycast(body.Root.Position, Vector3.new(0, -reach, 0), down) ~= nil
end

-- Whoever runs up or down a staircase moves fast enough upwards to look like a jump: only the floor tells.
local function inAir(state: State, body: ClientTypes.Body, vertical: number, dt: number): boolean
	if body.IsLocal then
		return Movement.isAirborne()
	end
	state.Level = if math.abs(vertical) > AIR_SPEED then 0 else state.Level + dt
	local mayFly = state.Level == 0 or (state.AirFor > 0 and state.Level < TOP_SECONDS)
	return mayFly and not hasFloor(body)
end

-- Rising turns into falling round the top of the jump. Each of the two begins anew only while nothing of it can be seen.
local function fly(state: State, vertical: number, dt: number)
	local sinking = math.clamp((TOP_SPEED - vertical) / (2 * TOP_SPEED), 0, 1)
	if state.AirFor == 0 then
		state.JumpFor = 0
		if state.Air < UNSEEN then
			state.Sinking = sinking
		end
	end
	if state.Sinking < UNSEEN then
		state.FallFor = 0
	end
	state.AirFor += dt
	state.JumpFor += dt
	state.FallFor += dt
	state.Sinking = approach(state.Sinking, sinking, 1 - math.exp(-SINK_SMOOTH * dt))
end

local function follow(state: State, body: ClientTypes.Body, dt: number): (number, number)
	local velocity = body.Root.AssemblyLinearVelocity
	local flat = Vector3.new(velocity.X, 0, velocity.Z)
	local k = 1 - math.exp(-SMOOTH * dt)
	local acceleration = (flat - state.Velocity) / math.max(dt, 1 / 240)
	state.Velocity = state.Velocity:Lerp(flat, k)
	state.Speed = state.Velocity.Magnitude

	local frame = body.Root.CFrame
	local forward, right = state.Velocity:Dot(frame.LookVector), state.Velocity:Dot(frame.RightVector)
	local pitch = -acceleration:Dot(frame.LookVector) * LEAN_PER_ACCELERATION * k
	local roll = -acceleration:Dot(frame.RightVector) * LEAN_PER_ACCELERATION * k
	state.Pitch = approach(state.Pitch, math.clamp(pitch, -MAX_LEAN, MAX_LEAN), k * 0.6)
	state.Roll = approach(state.Roll, math.clamp(roll, -MAX_LEAN, MAX_LEAN), k * 0.6)

	local air = inAir(state, body, velocity.Y, dt)
	if air then
		state.Fall = if velocity.Y > AIR_SPEED then 0 else math.max(state.Fall, -velocity.Y) -- a second jump ends a fall
		fly(state, velocity.Y, dt)
	else
		if state.AirFor > 0.12 then
			state.Dip = math.clamp(state.Fall / 60, 0.25, 1)
		end
		state.Fall, state.AirFor = 0, 0
	end
	state.Air = approach(state.Air, if air then 1 else 0, 1 - math.exp(-18 * dt))
	state.Dip *= math.exp(-7 * dt)
	state.Dipped = approach(state.Dipped, state.Dip, 1 - math.exp(-DIP_SMOOTH * dt))
	return forward, right
end

function Locomotion.pose(state: State, body: ClientTypes.Body, dt: number, find: Find): Pose
	if dt <= 0 then
		dt = 0 -- hitstop: the same picture again
	end
	local forward, right = 0, 0
	if dt > 0 then
		forward, right = follow(state, body, dt)
	end
	local walk, sprint, idle = find("Walk") :: Anim, find("Sprint") :: Anim, find("Idle") :: Anim
	local speed = state.Speed
	local running = math.clamp((speed - WALK * 1.1) / (SPRINT * 0.92 - WALK * 1.1), 0, 1)
	local moving = math.clamp(speed / (WALK * 0.45), 0, 1)

	if dt > 0 then
		local turn, backwards = PoseLayers.stride(forward, right)
		state.Turn = approach(state.Turn, if moving > 0.15 then turn else 0, 1 - math.exp(-12 * dt))
		local stride = (walk.Stride or 9) + ((sprint.Stride or 14) - (walk.Stride or 9)) * running
		state.Phase = (state.Phase + speed * dt / stride * (if backwards then -1 else 1)) % 1
		state.Idle += dt
	end

	local pose = KeyframeSampler.sample(idle, state.Idle)
	if moving > 0.01 then
		local steps = KeyframeSampler.sample(walk, state.Phase * walk.Length)
		if running > 0.01 then
			local run = KeyframeSampler.sample(sprint, state.Phase * sprint.Length)
			steps = PoseLayers.cover(steps, run, running, running)
		end
		pose = PoseLayers.cover(pose, steps, moving, moving)
		PoseLayers.add(pose, "Root", 0, state.Turn, 0)
		PoseLayers.add(pose, "Waist", 0, -state.Turn, 0)
	end
	if state.Air > 0.01 then
		local jump, fall = find("Jump") :: Anim, find("Fall") :: Anim
		local s = state.Sinking
		local air = PoseLayers.cover(
			KeyframeSampler.sample(jump, state.JumpFor),
			KeyframeSampler.sample(fall, state.FallFor),
			s,
			s
		)
		pose = PoseLayers.cover(pose, air, state.Air, state.Air)
	end
	if state.Dipped > 0.02 then
		local dip = state.Dipped
		PoseLayers.add(pose, "Root", -8 * dip, 0, 0, -0.55 * dip)
		for _, side in { "Left", "Right" } do
			PoseLayers.add(pose, side .. "Hip", 48 * dip, 0, 0)
			PoseLayers.add(pose, side .. "Knee", -84 * dip, 0, 0)
			PoseLayers.add(pose, side .. "Ankle", 36 * dip, 0, 0)
		end
	end
	PoseLayers.add(pose, "Root", state.Pitch, 0, state.Roll)
	return pose
end

return Locomotion

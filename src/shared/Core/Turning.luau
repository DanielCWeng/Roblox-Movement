--!strict
--[[
	Turning: one angle that follows another without ever jumping. Owner: CORE_FEEL. Used for the direction of a body, on
	the player's client (Control/Facing) and on the server for dummies (Body/Puppets). Pure module; angles are radians.
]]

local Turning = {}

export type State = {
	Yaw: number, -- where the body is told to point
	Offset: number, -- what is left of the difference when the rule changed
	EaseLeft: number, -- seconds until that is gone
	EaseFrom: number,
}

local TWO_PI = 2 * math.pi

-- The short way from a to b.
function Turning.delta(a: number, b: number): number
	return (b - a + math.pi) % TWO_PI - math.pi
end

function Turning.new(yaw: number): State
	return { Yaw = yaw, Offset = 0, EaseLeft = 0, EaseFrom = 1 }
end

-- The goal is about to be a different one: keep pointing where we point and ease over from there.
function Turning.ease(state: State, goal: number, seconds: number)
	state.Offset = Turning.delta(goal, state.Yaw)
	state.EaseLeft = seconds
	state.EaseFrom = math.max(seconds, 1e-3)
end

-- Follows the goal exactly, apart from what is still being eased away.
function Turning.follow(state: State, goal: number, dt: number): number
	state.EaseLeft = math.max(0, state.EaseLeft - dt)
	local u = state.EaseLeft / state.EaseFrom
	state.Yaw = goal + state.Offset * u * u * (3 - 2 * u)
	return state.Yaw
end

-- Turns towards the goal, at most so many degrees per second.
function Turning.limited(state: State, goal: number, degreesPerSecond: number, dt: number): number
	local limit = math.rad(degreesPerSecond) * dt
	state.Yaw += math.clamp(Turning.delta(state.Yaw, goal), -limit, limit)
	state.EaseLeft = 0
	return state.Yaw
end

-- 0 looks along negative z, as in CFrame.Angles(0, yaw, 0).
function Turning.of(x: number, z: number): number
	return math.atan2(-x, -z)
end

function Turning.direction(yaw: number): (number, number)
	return -math.sin(yaw), -math.cos(yaw)
end

return Turning

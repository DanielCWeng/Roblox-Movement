--!strict
--[[
	Gait: how a body walks, sprints, brakes, turns round and keeps its momentum in the air.
	The player's client runs it for its own body, the server for dummies, so both walk alike. It knows the wish and the
	rules and answers with a velocity; what carries the body there is Control/Movement and Body/Puppets.
	Flat vectors are x and z. Numbers: Config.Feel.Walk. Pure module.
]]

local Feel = require("../Config/Feel")

local Walk = Feel.Walk

local Gait = {}

export type State = {
	X: number,
	Z: number, -- velocity in studs per second, before Share
	Share: number, -- what is left of it under slowdowns, eased
	WalkedFor: number, -- seconds of walking forward, until the sprint starts
	Sprinting: boolean,
	BrakeRate: number, -- studs per second squared while sliding to a stop, 0 = not sliding
}

export type Wish = {
	X: number,
	Z: number, -- stick in the world, length 0 to 1
	Grounded: boolean,
	Share: number, -- product of all slowdowns; 0 = can't walk
	SprintAllowed: boolean,
	FullSprint: boolean?, -- asked for by hand: no waiting
	ForwardX: number?,
	ForwardZ: number?, -- where the body looks, when the walk doesn't decide that itself (lock on)
	Walk: number,
	Sprint: number,
	SteerDegrees: number?, -- a second: how fast its way may bend, for a body that turns wide
}

local REVERSE_COS = -0.5 -- the stick has turned by more than 120 degrees
local CREEP = 1 -- studs per second; slower than this a body has no direction worth keeping
local STEER_DEGREES = 1440 -- how fast the path of a walking body bends, unless the wish says otherwise; the speed is kept
local BACKWARDS_COS = math.cos(math.rad(110))

function Gait.new(): State
	return { X = 0, Z = 0, Share = 1, WalkedFor = 0, Sprinting = false, BrakeRate = 0 }
end

local function length(x: number, z: number): number
	return math.sqrt(x * x + z * z)
end

-- Turns the flat vector towards (toX, toZ), both of length 1, by at most `limit` radians.
local function rotateTowards(x: number, z: number, toX: number, toZ: number, limit: number): (number, number)
	local angle = math.atan2(x * toZ - z * toX, x * toX + z * toZ)
	local turn = math.clamp(angle, -limit, limit)
	local c, s = math.cos(turn), math.sin(turn)
	return x * c - z * s, x * s + z * c
end

local function approach(value: number, goal: number, step: number): number
	return if value < goal then math.min(goal, value + step) else math.max(goal, value - step)
end

function Gait.step(state: State, wish: Wish, dt: number): (number, number)
	-- Slowdowns ease in and out.
	local shareStep = dt / (if wish.Share < state.Share then Walk.SlowInSeconds else Walk.SlowOutSeconds)
	state.Share = approach(state.Share, wish.Share, shareStep)

	local push = math.min(1, length(wish.X, wish.Z))
	local wants = push > 0.05 and wish.Share > 0
	local wx, wz = 0, 0
	if wants then
		wx, wz = wish.X / length(wish.X, wish.Z), wish.Z / length(wish.X, wish.Z)
	end

	-- Which way is that, seen from the body?
	local forward = 1
	if wants and wish.ForwardX and wish.ForwardZ then
		forward = wx * wish.ForwardX + wz * wish.ForwardZ
	end

	local fresh = wish.Share >= 0.99
	if wants and fresh and wish.SprintAllowed and forward >= math.cos(math.rad(Walk.SprintConeDegrees)) then
		state.WalkedFor = if wish.FullSprint then Walk.SprintDelaySeconds else state.WalkedFor + dt
	else
		state.WalkedFor = 0
	end
	state.Sprinting = state.WalkedFor >= Walk.SprintDelaySeconds

	local top = if state.Sprinting
		then wish.Sprint
		elseif forward < BACKWARDS_COS then math.min(Walk.BackwardsSpeed, wish.Walk)
		else wish.Walk

	local speed = length(state.X, state.Z)
	if not wish.Grounded then
		-- Momentum: the stick only nudges.
		if wants then
			local dx, dz = wx * math.max(top, speed) * push - state.X, wz * math.max(top, speed) * push - state.Z
			local far = length(dx, dz)
			local step = math.min(far, Walk.AirAcceleration * dt)
			if far > 1e-6 then
				state.X += dx / far * step
				state.Z += dz / far * step
			end
		end
	elseif not wants then
		if speed > wish.Walk + 1 and state.BrakeRate == 0 then
			state.BrakeRate = speed / Walk.BrakeSeconds
		end
		local rate = if state.BrakeRate > 0 then state.BrakeRate else Walk.Deceleration
		local left = math.max(0, speed - rate * dt)
		if left == 0 then
			state.X, state.Z, state.BrakeRate = 0, 0, 0
		else
			state.X *= left / speed
			state.Z *= left / speed
		end
	else
		state.BrakeRate = 0
		if speed > CREEP and (state.X * wx + state.Z * wz) / speed < REVERSE_COS then
			-- Turning round: part of the speed stays, going the old way for a few frames, and is worn off by the feet.
			if speed > wish.Walk * Walk.ReverseKeep then
				local keep = wish.Walk * Walk.ReverseKeep / speed
				state.X *= math.min(1, keep)
				state.Z *= math.min(1, keep)
			end
			state.X += wx * Walk.Deceleration * dt
			state.Z += wz * Walk.Deceleration * dt
		else
			local goal = top * push
			if speed > CREEP then
				local steer = math.rad(wish.SteerDegrees or STEER_DEGREES) * dt
				state.X, state.Z = rotateTowards(state.X / speed, state.Z / speed, wx, wz, steer)
			else
				state.X, state.Z = wx, wz
			end
			local rate = if speed > goal
				then Walk.Deceleration / 2
				elseif speed >= wish.Walk - 0.01 then Walk.SprintAcceleration
				else Walk.Acceleration
			-- Up to walking speed at once, from there on slower.
			local now = if speed < wish.Walk and goal > wish.Walk
				then math.min(wish.Walk, speed + rate * dt)
				else approach(speed, goal, rate * dt)
			state.X *= now
			state.Z *= now
		end
	end
	return state.X * state.Share, state.Z * state.Share
end

-- Something else moved the body (a dash, a push, a wall): go on from the speed it really has.
function Gait.take(state: State, x: number, z: number, sprinting: boolean)
	state.X, state.Z = x, z
	state.BrakeRate = 0
	state.Sprinting = sprinting
	state.WalkedFor = if sprinting then Walk.SprintDelaySeconds else 0
end

return Gait

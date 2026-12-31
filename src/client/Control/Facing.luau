--!strict
--[[
	Facing: the only owner of where the local body points. AutoRotate is always off.
	The rules and the full table for shift lock on and off are in docs/v3/FEEL.md, section 7. Every frame one rule
	counts; when it changes the body eases over, it never snaps.
]]

local Aim = require("./Aim")
local Camera = require("../View/Camera")
local ClientTypes = require("../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Motion = require("./Motion")
local MovePhase = require("@game/ReplicatedStorage/Shared/Core/MovePhase")
local Movement = require("./Movement")
local Overlay = require("./Overlay")
local Own = require("./Own")
local ShiftLock = require("./ShiftLock")
local Stature = require("@game/ReplicatedStorage/Shared/Core/Stature")
local Turner = require("@game/ReplicatedStorage/Shared/Turner")
local Turning = require("@game/ReplicatedStorage/Shared/Core/Turning")
local Types = require("@game/ReplicatedStorage/Shared/Types")

type Body = ClientTypes.Body

-- What the body does in this frame. Hold: stays as it is. Attack: where the punch goes. Drift: turns with the camera, but
-- from the direction it has, and not faster than the limit.
type Mode = "Hold" | "Camera" | "Attack" | "Drift" | "Target" | "Path" | "Travel" | "Free"

local Feel = Config.Feel
local FPS = Feel.FPS
local EASE = 6 / FPS
local FREE_TURN = 14 / FPS
local WINDUP = Feel.Aim.WindupTurnFrames / FPS

local Facing = {}

local turner: Turner.Turner?
local state = Turning.new(0)
local current = "" -- the rule of the last frame, with the phase it belongs to
local drift = { From = 0, Camera = 0 } -- where Drift started
local holdUntil = 0 -- own time: after an attack with the lock off
local given: { { Reason: string, Rule: Types.FacingRule, Target: Body?, Towards: Vector3? } } = {}

function Facing.pop(reason: string)
	for i = #given, 1, -1 do
		if given[i].Reason == reason then
			table.remove(given, i)
		end
	end
end

-- For what isn't a move: emotes, scenes, carried props. The last one pushed counts. towards: with the rule Free, turn that way
-- first.
function Facing.push(reason: string, rule: Types.FacingRule, target: Body?, towards: Vector3?)
	Facing.pop(reason)
	table.insert(given, { Reason = reason, Rule = rule, Target = target, Towards = towards })
end

-- Where an attack goes now: the camera, or with the lock off the best enemy near the stick or the camera.
function Facing.attackDirection(range: number?): (Vector3, Body?)
	return Aim.punch(Movement.wish(), range)
end

-- An attack is over: with the lock off, stay on target for a moment.
function Facing.hold()
	holdUntil = Own.time() + Feel.Aim.HoldAfterAttackSeconds
end

-- Which way the body is told to point, flat. The server's attacks go this way, see Predict.
function Facing.direction(): Vector3
	local x, z = Turning.direction(state.Yaw)
	return Vector3.new(x, 0, z)
end

------------------------------------------------------------------------------------------------
-- Which rule counts
------------------------------------------------------------------------------------------------

local OF_RULE: { [string]: Mode } =
	{ Camera = "Camera", Locked = "Drift", Target = "Target", Travel = "Travel", Free = "Free" }

local function castMode(cast: Own.Cast, lock: boolean): (Mode, string)
	local frame = Own.castFrame()
	local phase = MovePhase.at(cast.Move, frame)
	if phase == "Done" then
		return "Hold", "Over"
	end
	local own = cast.Move.Facing and (cast.Move.Facing :: any)[phase] :: Types.FacingRule?
	if phase == "Recovery" and (own == nil or own == "Locked") then
		return if lock then "Camera" else "Hold", phase
	end
	local mode: Mode = OF_RULE[own or MovePhase.facing(cast.Move, frame) or "Locked"]
	if mode == "Target" and not cast.Target then
		mode = "Drift"
	elseif mode == "Camera" and phase == "Startup" and cast.Move.Kind == "M1" then
		mode = "Attack"
	end
	return mode, `{cast.Seq}{cast.MoveId}{phase}`
end

local function choose(): (Mode, string, Body?)
	local lock = ShiftLock.facesCamera()
	local can, why = Own.canAct()
	local last = given[#given]
	if last then
		return OF_RULE[last.Rule], last.Reason, last.Target
	elseif Movement.Halted or (not can and why ~= "Blockstun" and why ~= "GettingUp") then
		return "Hold", "Helpless", nil
	elseif why == "GettingUp" then
		return if lock then "Camera" else "Hold", "GettingUp", nil
	end
	local cast = Own.Cast
	if cast then
		local mode, phase = castMode(cast, lock)
		return mode :: Mode, phase, cast.Target
	end
	local dash = Own.Dash
	if dash then
		local straight = dash.Kind == "Front" or dash.Kind == "Chase"
		return (if straight then "Path" else "Camera") :: Mode, "Dash", nil
	elseif Motion.kind() == "Vault" then
		return "Path", "Vault", nil -- hands on the edge
	elseif Own.Blocking then
		return "Camera", "Block", nil
	elseif lock then
		return "Camera", "Lock", nil
	elseif Own.time() < holdUntil then
		return "Hold", "After", nil
	end
	return "Travel", "Walk", nil
end

------------------------------------------------------------------------------------------------
-- And what it means
------------------------------------------------------------------------------------------------

local function yawOf(direction: Vector3): number?
	local flat = Vector3.new(direction.X, 0, direction.Z)
	return if flat.Magnitude > 0.05 then Turning.of(flat.X, flat.Z) else nil
end

local function follow(goal: number, limit: number?, dt: number)
	if limit then
		Turning.limited(state, goal, limit, dt)
	else
		Turning.follow(state, goal, dt)
	end
end

function Facing.step(dt: number)
	local own = Own.Body
	if not own or not turner or Own.Held then
		return
	end
	dt *= Own.rate()
	local mode, reason, target = choose()
	local cameraYaw = yawOf(Camera.look()) or state.Yaw
	local key = mode .. reason
	local fresh = key ~= current
	current = key

	if mode == "Free" then
		local last = given[#given]
		local goal = last and last.Towards and yawOf(last.Towards)
		if goal then
			if fresh then
				Turning.ease(state, goal, FREE_TURN)
			end
			follow(goal, nil, dt)
		else
			state = Turning.new(yawOf(own.Root.CFrame.LookVector) or state.Yaw)
		end
	elseif mode == "Camera" or mode == "Attack" or mode == "Target" or mode == "Path" then
		local goal: number? = cameraYaw
		if mode == "Attack" then
			goal = yawOf((Facing.attackDirection()))
		elseif mode == "Target" and target then
			goal = yawOf(Overlay.position(target) - Overlay.position(own))
		elseif mode == "Camera" and Own.Cast and MovePhase.at(Own.Cast.Move, Own.castFrame()) == "Startup" then
			goal = yawOf((Aim.skill())) -- the same as the camera, apart from help on touch and gamepad
		elseif mode == "Path" then
			goal = yawOf(Motion.direction())
		end
		if fresh then
			Turning.ease(state, goal or state.Yaw, if Own.Cast then WINDUP else EASE)
		end
		local cast = Own.Cast
		local limit: number? = nil
		if cast and cast.Move.Params and MovePhase.at(cast.Move, Own.castFrame()) ~= "Startup" then
			limit = cast.Move.Params.TurnDegreesPerSecond
		end
		follow(goal or state.Yaw, limit, dt)
	elseif mode == "Drift" then
		if fresh then
			drift.From, drift.Camera = state.Yaw, cameraYaw
		end
		local goal = drift.From + Turning.delta(drift.Camera, cameraYaw)
		follow(goal, Feel.Aim.ActiveTurnDegreesPerSecond, dt)
	elseif mode == "Travel" then
		local wish = Movement.wish()
		local goal = yawOf(wish)
		if goal then
			local turn = Stature.of(own.Character, own.Model:GetAttribute("Style")).TurnDegrees
				or Feel.Walk.TurnDegreesPerSecond
			follow(goal, turn * (if Movement.isAirborne() then 0.5 else 1), dt)
		end
	end
	turner:point(state.Yaw)
end

-- The body was put somewhere else, or is a new one: point where it points.
function Facing.adopt()
	local own = Own.Body
	if own then
		state = Turning.new(yawOf(own.Root.CFrame.LookVector) or 0)
		current = ""
	end
end

function Facing.become(body: Body?)
	if turner then
		turner:destroy()
		turner = nil
	end
	table.clear(given)
	holdUntil = 0
	if body then
		turner = Turner.new(body.Root, body.Humanoid)
		Facing.adopt()
	end
end

return Facing

--!strict
--[[
	Predict: starts the local player's moves at once and settles them with the server's answer. Owner: CORE_FEEL.
	What it starts right away: pose, motion, facing, slowdown, the first effect cue, the swing sound.
	What it never does: hits, damage, stun, cooldowns that stay. Those come from the server.

	A press goes to the server when it is made and is tried here in every frame until it works or the buffer runs out,
	exactly as the server does with it (Body/InputIntake). What a press may do is asked in Control/Tries.
]]

local Aim = require("./Aim")
local Camera = require("../View/Camera")
local Clocks = require("./Clocks")
local ComboChain = require("@game/ReplicatedStorage/Shared/Core/ComboChain")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Cooldowns = require("@game/ReplicatedStorage/Shared/Core/Cooldowns")
local DashChoice = require("@game/ReplicatedStorage/Shared/Core/DashChoice")
local Events = require("../Events")
local Facing = require("./Facing")
local FighterState = require("@game/ReplicatedStorage/Shared/Core/FighterState")
local MovePhase = require("@game/ReplicatedStorage/Shared/Core/MovePhase")
local Motion = require("./Motion")
local Movement = require("./Movement")
local Net = require("@game/ReplicatedStorage/Shared/Net")
local Own = require("./Own")
local Players = game:GetService("Players")
local Settings = require("../Modes/Settings")
local ShiftLock = require("./ShiftLock")
local Tries = require("./Tries")

type Press = { Button: string, Seq: number, Until: number }

local Feel = Config.Feel
local FPS = Feel.FPS
local ANSWER_SECONDS = 0.5 -- on top of the ping: a cast nobody has confirmed by then is given up
local AIM_SECONDS = 0.05 -- between two messages about where we look
local AIM_DEGREES = 0.5

local Predict = {}

-- Moves/MovePlayer (CORE_KIT) puts its functions here; Predict calls them and never the other way round.
Predict.Start = nil :: ((moveId: string, castId: number) -> ())?
Predict.Undo = nil :: ((castId: number) -> ())?
Predict.Dash = nil :: ((kind: string, direction: Vector3, castId: number) -> ())?
Predict.Expected = nil :: ((castId: number, moveId: string, victim: any, at: Vector3) -> ())?

local waiting: Press?
local held: { [string]: boolean } = {}
local lastSeq = 0
local startedSeq = 0 -- the newest press that has done something here
local dashesUnanswered = 0
local told = { At = 0, Look = Vector3.zero, Locked = false }

------------------------------------------------------------------------------------------------
-- Talking to the server
------------------------------------------------------------------------------------------------

-- Where the server should think our attacks go: the direction the body is turning to, with the camera's up and down.
local function lookNow(): Vector3
	local camera = Camera.look()
	local cast = Own.Cast
	local phase = if cast then MovePhase.at(cast.Move, Own.castFrame()) else "Done"
	if not cast or phase == "Recovery" or phase == "Done" then
		return camera
	elseif phase == "Startup" and cast.Move.Kind ~= "M1" then
		return (Aim.skill())
	end
	local flat = Facing.direction()
	local level = math.sqrt(math.max(0, 1 - camera.Y * camera.Y))
	return Vector3.new(flat.X * level, camera.Y, flat.Z * level).Unit
end

local function send(button: string, down: boolean, seq: number, look: Vector3?, target: number?)
	Net.ask("Input", {
		Seq = seq,
		Button = button,
		Down = down,
		At = workspace:GetServerTimeNow() % 1e6,
		Look = look or Camera.look(),
		Point = Aim.point(),
		Move = Movement.wish(),
		Target = target,
	})
end

local function tellAim()
	local active = Own.Cast ~= nil or Own.Dash ~= nil or Own.Blocking
	local locked = ShiftLock.facesCamera()
	local now = os.clock()
	if (active or locked ~= told.Locked) and now - told.At >= AIM_SECONDS then
		local look = lookNow()
		if locked ~= told.Locked or math.deg(look:Angle(told.Look)) > AIM_DEGREES then
			told.At, told.Look, told.Locked = now, look, locked
			Net.ask("Aim", { Look = look, Locked = locked })
		end
	end
end

------------------------------------------------------------------------------------------------
-- Casts
------------------------------------------------------------------------------------------------

local function dropCast()
	local cast = Own.Cast
	if cast then
		Own.Cast = nil
		Motion.stop(cast.Id)
		if cast.Id < 0 and Predict.Undo then
			Predict.Undo(cast.Id)
		end
	end
end

local function endCast()
	Own.Cast = nil
	Facing.hold()
end

local function begin(plan: Tries.Plan, seq: number, castId: number)
	dropCast()
	Own.Blocking = false
	local now, move = Own.time(), plan.Move
	Own.Cast = {
		Id = castId,
		Seq = seq,
		MoveId = plan.MoveId,
		Move = move,
		StartedAt = now,
		Extra = 0,
		NextMotion = 1,
		Struck = false,
		HasHit = false,
		Target = plan.Target,
	}
	if move.Kind == "M1" then
		local seconds = MovePhase.length(move) / FPS
		ComboChain.onSwingStart(Own.Chain, (move.Params :: any).Index, now, seconds, Feel.M1 :: any, FPS)
	end
end

local function start(plan: Tries.Plan, seq: number)
	begin(plan, seq, -seq)
	if plan.CooldownKey and plan.Move.Cooldown then
		-- Only until the server tells the real one.
		Cooldowns.start(Own.Cooldowns, plan.CooldownKey, Own.time(), ANSWER_SECONDS)
	end
	if Predict.Start then
		Predict.Start(plan.MoveId, -seq)
	end
end

local function motions(cast: Own.Cast, frame: number)
	local list = cast.Move.Motion
	while list and list[cast.NextMotion] and frame >= list[cast.NextMotion].At do
		local motion = list[cast.NextMotion]
		cast.NextMotion += 1
		if motion.Kind == "Leap" and motion.Side then
			motion = table.clone(motion)
			motion.Side = (motion.Side :: number) * Tries.sideOf(cast)
		end
		Motion.play(motion, Tries.lookOf(cast), cast.Id)
	end
end

-- The first active frame: does it touch somebody on this screen? Then stop for a moment and show a small flash.
local function strike(cast: Own.Cast)
	cast.Struck = true
	local own, victim = Own.Body, Tries.touched(cast)
	if own and victim then
		local stop = Tries.stopFrames(cast, victim.Body)
		Clocks.expectStop(own.Id, stop / FPS)
		if Predict.Expected then
			Predict.Expected(cast.Id, cast.MoveId, victim.Body, victim.At)
		end
	elseif cast.Move.Kind == "FrontDash" then
		cast.Extra = Feel.Dash.Front.Strike.WhiffRecovery - cast.Move.Recovery
	end
end

local function goOn(cast: Own.Cast)
	local move, frame = cast.Move, Own.castFrame()
	motions(cast, frame)
	if frame > move.Startup and not cast.Struck then
		strike(cast)
	end
	if frame > MovePhase.length(move) + cast.Extra then
		endCast()
	elseif move.Kind == "M1" and Own.Chain.chainDeadline == math.huge and frame > move.Startup + move.Active then
		ComboChain.onActiveEnd(Own.Chain, Own.time(), Feel.M1 :: any, FPS)
	elseif cast.Id < 0 and Own.time() - cast.StartedAt > ANSWER_SECONDS + Players.LocalPlayer:GetNetworkPing() then
		dropCast()
	end
end

------------------------------------------------------------------------------------------------
-- Dashes
------------------------------------------------------------------------------------------------

local function dash(kind: string, direction: Vector3, seq: number)
	dropCast()
	Own.Blocking = false
	if Movement.isAirborne() then
		Own.AirDashes += 1
	end
	if Feel.Dash[kind].IFrames then
		Own.defend(seq)
	end
	local own: Own.Dash = { Kind = kind, Seq = seq, StartedAt = Own.time(), Arrived = false }
	Own.Dash = own
	local numbers = Feel.Dash[kind]
	local path = Tries.dashPath(kind)
	Motion.carry(path, direction, {
		Ended = function(reason)
			own.Arrived = true
			if reason == "Replaced" and Own.Dash == own then
				Own.Dash = nil
			end
		end,
	})
	Camera.kick(
		if kind == "Side" or kind == "Back" then Feel.Camera.SideDashFov else Feel.Camera.FrontDashFov,
		numbers.Frames / FPS
	)
	if Predict.Dash then
		Predict.Dash(kind, direction, -seq)
	end
end

local function goOnDashing(own: Own.Dash)
	local frame = (Own.time() - own.StartedAt) * FPS + 1
	if own.Kind == "Front" then
		if own.Arrived and frame >= Feel.Dash.Front.MinFrames then
			Own.Dash = nil
			start(Tries.dashStrike(), own.Seq)
		end
	elseif own.Arrived then
		Own.Dash = nil
	end
end

------------------------------------------------------------------------------------------------
-- Presses
------------------------------------------------------------------------------------------------

-- One attempt. True: nothing is left to wait for.
local function attempt(press: Press): boolean
	local button, seq = press.Button, press.Seq
	if button == "Dash" or button == "Escape" then
		local kind, direction, escapes = Tries.dash()
		if kind and direction then
			dashesUnanswered += 1
			if escapes then
				FighterState.escapeRagdoll(Own.State, Own.time())
				FighterState.clearStun(Own.State)
				Own.Burst = 0
			else
				Cooldowns.start(Own.Cooldowns, DashChoice.cooldown(kind), Own.time(), ANSWER_SECONDS)
			end
			dash(kind, direction, seq)
			return true
		end
		return false
	elseif button == "Awaken" then
		return false -- the server decides, and it is a scene anyway
	end
	local plan, known = Tries.move(button)
	if plan then
		start(plan, seq)
		return true
	end
	return known == true
end

local function try()
	local press = waiting
	if press then
		if attempt(press) then
			startedSeq = press.Seq
			waiting = nil
		elseif Own.time() > press.Until then
			waiting = nil
		end
	end
end

function Predict.press(button: string, down: boolean)
	if button == "Jump" then
		Movement.jump(down)
	end
	held[button] = down
	if not down or button == "Jump" or button == "Block" then
		lastSeq += 1
		if button == "Block" and down then
			Own.defend(lastSeq)
		end
		send(button, down, lastSeq)
		return
	end
	-- Hammering a button that is still waiting repeats the same press, so the server doesn't count it twice.
	local seq = if waiting and waiting.Button == button then waiting.Seq else lastSeq + 1
	lastSeq = math.max(lastSeq, seq)
	waiting = { Button = button, Seq = seq, Until = Own.time() + Feel.Buffer.Frames / FPS }
	local look, target = Tries.aimOf(button)
	send(button, true, seq, look, target and target.Id)
	try()
end

function Predict.isHeld(button: string): boolean
	return held[button] == true
end

-- Could this button do something now, as far as this client knows? Used for the look of the HUD as well.
function Predict.canPress(button: string): boolean
	if button == "Dash" or button == "Escape" then
		return (Tries.dash()) ~= nil
	elseif button == "Block" then
		return Tries.mayBlock()
	end
	local plan, known = Tries.move(button)
	return plan ~= nil or known == true
end

function Predict.isBlocking(): boolean
	return Own.Blocking
end

-- The own move and how far it is, for the HUD.
function Predict.casting(): (string?, number)
	return if Own.Cast then Own.Cast.MoveId else nil, Own.castFrame()
end

------------------------------------------------------------------------------------------------
-- What the server says about us
------------------------------------------------------------------------------------------------

local function started(message: any)
	local cast = Own.Cast
	if waiting and message.Seq == waiting.Seq then
		waiting = nil
	end
	if cast and cast.Seq == message.Seq and cast.MoveId == message.Move then
		Motion.rename(cast.Id, message.Cast)
		cast.Id = message.Cast
		if message.Startup then
			cast.Move.Startup = message.Startup
		end
	elseif not (message.Seq and message.Seq <= startedSeq and cast and cast.Seq > message.Seq) then
		-- Something we hadn't expected. It begins here and now; MovePlayer sees the same message.
		begin(Tries.known(message.Move, message.Startup, message.Target), message.Seq or lastSeq, message.Cast)
	end
end

local onFight: { [string]: (any) -> () } = {
	Start = started,
	Turn = function(message)
		local cast = Own.Cast
		if cast and cast.Id == message.Cast then
			local plan = Tries.known(message.Move, nil, message.Target)
			cast.MoveId, cast.Move, cast.Target = plan.MoveId, plan.Move, plan.Target or cast.Target
			cast.StartedAt, cast.NextMotion, cast.Struck, cast.Extra = Own.time(), 1, false, 0
		end
	end,
	End = function(message)
		local cast = Own.Cast
		if cast and cast.Id == message.Cast then
			if message.Reason == "Done" then
				endCast()
			else
				dropCast()
			end
		end
	end,
	Dash = function(message)
		if dashesUnanswered > 0 then
			dashesUnanswered -= 1
		else
			dash(message.Dash, message.Direction, lastSeq)
		end
	end,
}

local function onHit(message: any)
	local own, cast = Own.Body, Own.Cast
	if not own then
		return
	elseif message.Victim == own.Id then
		ShiftLock.wasHit()
	elseif message.Attacker == own.Id and cast and cast.Id == message.Cast then
		if message.Outcome == "Hit" or message.Outcome == "GuardBreak" then
			cast.HasHit = true
			cast.Extra = 0
		elseif message.Outcome == "Blocked" then
			cast.Extra = Tries.blockedExtra(cast)
		end
	end
end

local function refused(message: any)
	local cast, dashing = Own.Cast, Own.Dash
	if waiting and waiting.Seq == message.Seq then
		waiting = nil
	end
	if cast and cast.Seq == message.Seq and cast.Id < 0 then
		dropCast()
	elseif dashing and dashing.Seq == message.Seq then
		dashesUnanswered = math.max(0, dashesUnanswered - 1)
		Cooldowns.clear(Own.Cooldowns, DashChoice.cooldown(dashing.Kind))
		Own.Dash = nil
		Motion.stop()
	end
	if message.Reason ~= "Replaced" then
		Events.Refused:Fire(message.Button, message.Reason)
	end
end

-- Called once, by ControlSystem.
function Predict.listen()
	Net.listen("Fight", function(message: any)
		if message.Kind == "Hit" then
			onHit(message)
		elseif Own.Body and message.Fighter == Own.Body.Id then
			local handler = onFight[message.Kind]
			if handler then
				handler(message)
			end
		end
	end)
	Net.listen("Vitals", function(message: any)
		if message.Kind == "Refuse" then
			refused(message)
		elseif message.Kind == "Confirm" and waiting and waiting.Seq == message.Seq then
			waiting = nil
		end
	end)
end

function Predict.become()
	waiting = nil
	dashesUnanswered = 0
end

------------------------------------------------------------------------------------------------
-- Every frame
------------------------------------------------------------------------------------------------

function Predict.step()
	if not Own.Body then
		return
	end
	Own.settle()
	local can, why = Own.canAct()
	if not can and why ~= "Blockstun" then
		dropCast()
		if Own.Dash then
			if not Own.Dash.Arrived then
				Motion.stop()
			end
			Own.Dash = nil
		end
	end
	if Own.Cast then
		goOn(Own.Cast)
	end
	if Own.Dash then
		goOnDashing(Own.Dash)
	end
	if not Own.Dash and not Movement.isAirborne() then
		Own.AirDashes = 0
	end
	try()
	Own.Blocking = held.Block == true and Tries.mayBlock()
	if held.M1 and not held.Block and not waiting and Settings.get("HoldM1") and Tries.move("M1") then
		Predict.press("M1", true)
	end
	tellAim()
end

return Predict

--!strict
--[[
	Predict: starts the local player's moves at once and settles them with the server's answer.
	What it starts right away: pose, motion, facing, slowdown, the first effect cue, the swing sound.
	What it never does: hits, damage, stun, cooldowns that stay. Those come from the server.

	A press goes to the server when it is made and is tried here in every frame until it works or the buffer runs out,
	exactly as the server does with it (Body/InputIntake). What a press may do is asked in Control/Tries and DashTries.
	One that can't work within the buffer is not sent at all: the player hears why at once, and nothing comes of it later.
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")
local Cooldowns = require("@game/ReplicatedStorage/Shared/Core/Cooldowns")
local DashChoice = require("@game/ReplicatedStorage/Shared/Core/DashChoice")
local DashTries = require("./DashTries")
local Events = require("../Events")
local FighterState = require("@game/ReplicatedStorage/Shared/Core/FighterState")
local Grapple = require("./Grapple")
local Motion = require("./Motion")
local Movement = require("./Movement")
local Net = require("@game/ReplicatedStorage/Shared/Net")
local Own = require("./Own")
local OwnCast = require("./OwnCast")
local OwnDash = require("./OwnDash")
local OwnMail = require("./OwnMail")
local Refusals = require("./Refusals")
local Report = require("./Report")
local Settings = require("../Modes/Settings")
local ShiftLock = require("./ShiftLock")
local Tries = require("./Tries")

-- Stick: as it was when the button went down, seen from the camera. The server goes by the same moment.
-- Point: where it was aimed; for a cord, where that would catch.
type Press = { Button: string, Seq: number, Until: number, Stick: Vector3, Point: Vector3? }

local Feel = Config.Feel
local FPS = Feel.FPS
local BUFFER_SECONDS = Feel.Buffer.Frames / FPS
local ALMOST = 2 / FPS -- a press that misses the buffer by this little is kept all the same
-- Heard at once, but the server is asked all the same: trying is what uses them up.
local TRICKS: { [string]: boolean } = { Misfire = true, Zugzwang = true }
local ANSWER_SECONDS = 0.5 -- how long a cooldown started here lasts without the server's own

local Predict = {}

-- Moves/MovePlayer puts its functions here; Predict calls them and never the other way round.
Predict.Start = nil :: ((moveId: string, castId: number) -> ())?
Predict.Undo = nil :: ((castId: number) -> ())?
Predict.Turn = nil :: ((castId: number, moveId: string, target: any) -> ())?
Predict.Leave = nil :: ((castId: number) -> ())?
Predict.Dash = nil :: ((kind: string, direction: Vector3, castId: number) -> ())?
Predict.AirJump = nil :: ((direction: Vector3) -> ())?
Predict.Expected = nil :: ((castId: number, moveId: string, victim: any, at: Vector3) -> ())?

local waiting: Press?
local lastSeq = 0
local startedSeq = 0 -- the newest press that has done something here
local toldSeq = 0 -- the newest press whose refusal the player has heard before the server's
local dashesUnanswered = 0

OwnCast.Undone = function(castId)
	if Predict.Undo then
		Predict.Undo(castId)
	end
end
OwnCast.Turned = function(castId, moveId, target)
	if Predict.Turn then
		Predict.Turn(castId, moveId, target)
	end
end
OwnCast.Left = function(castId)
	if Predict.Leave then
		Predict.Leave(castId)
	end
end
OwnCast.Touched = function(castId, moveId, victim, at)
	if Predict.Expected then
		Predict.Expected(castId, moveId, victim, at)
	end
end

local function start(plan: Tries.Plan, seq: number, point: Vector3?)
	OwnCast.begin(plan, seq, -seq, point)
	local cast = Own.Cast
	if cast and plan.CooldownKey and plan.Move.Cooldown then
		-- Only until the server tells the real one.
		cast.CooldownKey = plan.CooldownKey
		Cooldowns.start(Own.Cooldowns, plan.CooldownKey, Own.time(), ANSWER_SECONDS)
	end
	if Predict.Start then
		Predict.Start(plan.MoveId, -seq)
	end
end

local function dash(kind: string, direction: Vector3, seq: number)
	OwnDash.start(kind, direction, seq)
	if Predict.Dash then
		Predict.Dash(kind, direction, -seq)
	end
end

local function strike(seq: number)
	start(Tries.dashStrike(), seq)
end

------------------------------------------------------------------------------------------------
-- Presses
------------------------------------------------------------------------------------------------

-- One attempt. True: nothing is left to wait for.
local function attempt(press: Press): boolean
	local button, seq = press.Button, press.Seq
	if button == "Dash" or button == "Escape" then
		local choice = DashTries.dash(press.Stick)
		if choice then
			dashesUnanswered += 1
			if choice.Escapes then
				FighterState.escapeRagdoll(Own.State, Own.time())
				FighterState.clearStun(Own.State)
				Own.Burst = 0
			else
				Cooldowns.start(Own.Cooldowns, DashChoice.cooldown(choice.Kind), Own.time(), ANSWER_SECONDS)
			end
			dash(choice.Kind, choice.Direction, seq)
			return true
		end
		return false
	elseif button == "Awaken" then
		return false -- the server decides, and it is a scene anyway
	end
	local plan, no = Tries.move(button)
	if plan then
		start(plan, seq, press.Point)
	end
	return no == nil
end

-- What stands in its way, or the move it will begin.
local function obstacle(button: string, stick: Vector3): (Refusals.No?, string?)
	local no: Refusals.No?
	local meant: string? = nil
	if button == "Dash" or button == "Escape" then
		local _, why = DashTries.dash(stick)
		no = why
	elseif button == "Awaken" then
		no = Refusals.awaken()
	else
		local plan, why = Tries.move(button)
		no, meant = why, if plan then plan.MoveId else nil
	end
	return no, meant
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
		Movement.jump(down, down and Grapple.jump())
	end
	Own.Down[button] = down
	if not down or button == "Jump" or button == "Block" then
		lastSeq += 1
		if button == "Block" and down then
			Own.defend(lastSeq)
			if DashTries.hasNoBlock() then
				Events.Refused:Fire(button, "InSaddle")
			end
		end
		Report.button(button, down, lastSeq)
		return
	end
	local stick = Movement.stick()
	local no, meant = obstacle(button, stick)
	if no and no.In > BUFFER_SECONDS + ALMOST then
		Events.Refused:Fire(button, no.Why)
		return
	end
	-- Hammering a button that is still waiting repeats the same press, so the server doesn't count it twice.
	local seq = if waiting and waiting.Button == button then waiting.Seq else lastSeq + 1
	lastSeq = math.max(lastSeq, seq)
	local point = Grapple.aim(button)
	waiting = {
		Button = button,
		Seq = seq,
		Until = Own.time() + BUFFER_SECONDS + ALMOST,
		Stick = stick,
		Point = point,
	}
	local look, target = Tries.aimOf(button)
	Report.button(button, true, seq, look, target and target.Id, meant, point)
	if no and TRICKS[no.Why] then
		-- It doesn't wait: once the server has used the trick up, the same press would begin here after all.
		waiting = nil
		toldSeq = seq
		Events.Refused:Fire(button, no.Why)
	end
	try()
end

function Predict.isHeld(button: string): boolean
	return Own.Down[button] == true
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
	local cast, dashing = Own.Cast, Own.Dash
	if dashing and dashing.Seq == message.Seq then
		OwnDash.drop() -- there it has arrived already, and this is its strike
	end
	if waiting and message.Seq == waiting.Seq then
		waiting = nil
	end
	if cast and cast.Seq == message.Seq and cast.Began == message.Move then
		Motion.rename(cast.Id, message.Cast)
		cast.Id = message.Cast
		if message.Startup then
			cast.Move.Startup = message.Startup
		end
	elseif not (message.Seq and message.Seq <= startedSeq and cast and cast.Seq > message.Seq) then
		-- Something we hadn't expected. It begins here and now; MovePlayer sees the same message.
		OwnCast.begin(Tries.known(message.Move, message.Startup, message.Target), message.Seq or lastSeq, message.Cast)
	end
end

local onFight: { [string]: (any) -> () } = {
	Start = started,
	Turn = function(message)
		local cast = Own.Cast
		if cast and cast.Id == message.Cast then
			if Grapple.guessed(cast, message.Move) then
				return -- it did so here long ago
			end
			OwnCast.turn(Tries.known(message.Move, nil, message.Target))
		end
	end,
	End = function(message)
		local cast = Own.Cast
		if cast and cast.Id == message.Cast then
			if message.Reason == "Done" then
				OwnCast.finish()
			else
				OwnCast.drop()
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

-- Knocked out: the body is gone from the screen and stays where it fell until the next one comes.
local function onKnockout(message: any)
	if Own.Body and message.Victim == Own.Body.Id then
		Own.State.dead = true
		waiting = nil
		Motion.stop()
	end
end

local function onHit(message: any)
	local own, cast = Own.Body, Own.Cast
	local landed = message.Outcome == "Hit" or message.Outcome == "GuardBreak"
	if not own then
		return
	elseif message.Victim == own.Id then
		if landed then
			ShiftLock.wasHit()
		end
	elseif message.Attacker == own.Id and cast and cast.Id == message.Cast then
		if landed then
			cast.HasHit = true
			cast.Extra = 0
		elseif message.Outcome == "Blocked" and not cast.HasHit then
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
		OwnCast.drop()
	elseif dashing and dashing.Seq == message.Seq then
		dashesUnanswered = math.max(0, dashesUnanswered - 1)
		Cooldowns.clear(Own.Cooldowns, DashChoice.cooldown(dashing.Kind))
		OwnDash.drop()
	end
	if message.Reason ~= "Replaced" and message.Seq ~= toldSeq then
		Events.Refused:Fire(message.Button, message.Reason)
	end
end

-- The feet have just jumped in the air. The server counts it and tells the others.
local function jumpedAgain(direction: Vector3)
	lastSeq += 1
	Report.button("AirJump", true, lastSeq)
	if Predict.AirJump then
		Predict.AirJump(direction)
	end
end

-- Called once, by ControlSystem.
function Predict.listen()
	Movement.JumpedAgain:Connect(jumpedAgain)
	Net.listen("Fight", function(message: any)
		if message.Kind == "Hit" then
			onHit(message)
		elseif message.Kind == "Knockout" then
			onKnockout(message)
		elseif Own.Body and message.Fighter == Own.Body.Id then
			local handler = onFight[message.Kind]
			if handler then
				handler(message)
			end
		end
	end)
	OwnMail.listen("Vitals", function(message: any)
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
		OwnCast.drop()
		OwnDash.drop()
	end
	Grapple.step(Predict.isHeld)
	OwnCast.step()
	OwnDash.step(strike)
	try()
	Own.Blocking = Own.Down.Block == true and DashTries.mayBlock()
	if Own.Down.M1 and not Own.Down.Block and not waiting and Settings.get("HoldM1") and Tries.move("M1") then
		Predict.press("M1", true)
	end
	Report.aim()
end

return Predict

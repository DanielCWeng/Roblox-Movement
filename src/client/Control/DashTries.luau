--!strict
--[[
	DashTries: what the dash button would do right now, by the same rules as the server (Body/Dashes, Body/Escapes), and
	whether the block may go up. It only answers questions, like Control/Tries; Predict and OwnDash act on the answers.
]]

local Aim = require("./Aim")
local Bodies = require("../Bodies")
local Camera = require("../View/Camera")
local ChessClock = require("@game/ReplicatedStorage/Shared/Core/ChessClock")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Cooldowns = require("@game/ReplicatedStorage/Shared/Core/Cooldowns")
local DashChoice = require("@game/ReplicatedStorage/Shared/Core/DashChoice")
local Facing = require("./Facing")
local FighterState = require("@game/ReplicatedStorage/Shared/Core/FighterState")
local Movement = require("./Movement")
local Own = require("./Own")
local Paths = require("@game/ReplicatedStorage/Shared/Core/Paths")
local Refusals = require("./Refusals")
local SoftTarget = require("@game/ReplicatedStorage/Shared/Core/SoftTarget")
local Stature = require("@game/ReplicatedStorage/Shared/Core/Stature")
local Types = require("@game/ReplicatedStorage/Shared/Types")
local Vitals = require("../Vitals")

-- Escapes: it is a way out of a stun or a fall.
export type Choice = { Kind: string, Direction: Vector3, Escapes: boolean }

local Feel = Config.Feel
local FPS = Feel.FPS
local NOTHING: Types.Move = { Name = "", Kind = "", Startup = 0, Active = 0, Recovery = 0 } :: any -- a dash cuts into nothing

local DashTries = {}

-- kept: the speed the body has that way already.
function DashTries.dashPath(kind: string, kept: number?): Paths.Path
	return Paths.dash(
		kind,
		(Feel.Dash :: any)[kind],
		(Feel.Dash.SteerDegreesPerSecond :: any)[kind],
		Feel.Dash.SteerUntil,
		kept
	)
end

local function awayFrom(wish: Vector3): Vector3
	return if wish.Magnitude > 0.1 then wish.Unit else -Facing.direction()
end

-- Somebody ahead who runs from us, so that the front dash may be a chase.
local function runner(look: Vector3): boolean
	local rule = Feel.Dash.Chase
	local running = {}
	for _, one in Aim.enemies(rule.Range) do
		local body = Bodies.get(one.Id)
		local away = Vector3.new(one.X, 0, one.Z)
		if body and body.Root.AssemblyLinearVelocity:Dot(away.Unit) > rule.RunnerSpeed then
			table.insert(running, one)
		end
	end
	return SoftTarget.inCone(running, look.X, look.Z, rule.Range, rule.ConeDegrees) ~= nil
end

-- Own wind-ups can be left early by a side or back dash.
local function mayLeaveCast(kind: string): boolean
	return Own.Cast ~= nil and Own.castFrame() <= Feel.Dash.CancelStartupFrames and (kind == "Side" or kind == "Back")
end

-- Down on the floor: the clock pays for getting up.
local function escape(wish: Vector3): (Choice?, Refusals.No?)
	local state, now = Own.State, Own.time()
	local can, why = ChessClock.canEscape(Own.Clock, Feel.Clock, now, {
		ragdolled = true,
		unescapable = state.ragdollUnescapable,
		since = state.ragdollStart,
	}, FPS)
	if can then
		return { Kind = "Side", Direction = awayFrom(wish), Escapes = true }, nil
	end
	local free = FighterState.freeIn(state, now)
	local early = state.ragdollStart + Feel.Clock.EscapeEarliestFrames / FPS - now
	return nil, Refusals.no(why or "NotNow", if why == "TooEarly" then math.min(early, free) else free)
end

-- What the dash button would do now. stick: as it was when the button went down.
function DashTries.dash(stick: Vector3): (Choice?, Refusals.No?)
	local state, now = Own.State, Own.time()
	if not Own.Body or Own.Held or FighterState.isLocked(state, now) or state.dead then
		return nil, Refusals.no("Stunned")
	end
	local wish = Movement.inWorld(stick)
	local down = FighterState.isRagdolled(state, now)
	if (down or FighterState.isStunned(state, now)) and now < Own.Burst then
		return { Kind = "Side", Direction = awayFrom(wish), Escapes = true }, nil
	elseif down then
		return escape(wish)
	end
	local why = Refusals.body()
	if why then
		return nil, why
	elseif Vitals.has("Pinned") then
		return nil, Refusals.no("Pinned")
	end
	local look = Camera.look() * Vector3.new(1, 0, 1)
	look = if look.Magnitude > 0.01 then look.Unit else Facing.direction()
	local kind, x, z, meant = DashChoice.choose({
		StickX = wish.X,
		StickZ = wish.Z,
		LookX = look.X,
		LookZ = look.Z,
		SideReady = Cooldowns.isReady(Own.Cooldowns, "Dash", now),
		FrontReady = Cooldowns.isReady(Own.Cooldowns, "FrontDash", now),
		ChaseReady = Cooldowns.isReady(Own.Cooldowns, "ChaseDash", now),
		Runner = runner(look),
	})
	why = Refusals.cooldown(DashChoice.cooldown(meant))
	if not kind then
		return nil, why or Refusals.no("Cooldown")
	elseif not mayLeaveCast(kind) then
		why = Refusals.busy(NOTHING, "Dash")
		if why then
			return nil, why
		end
	end
	if Movement.isAirborne() and Own.AirDashes >= Feel.Dash.PerJump then
		return nil, Refusals.airborne()
	elseif Vitals.has("Zugzwang") then
		return nil, Refusals.no("Zugzwang", 0)
	end
	return { Kind = kind, Direction = Vector3.new(x, 0, z), Escapes = false }, nil
end

-- Some have no hands for it: in the saddle, for one.
function DashTries.hasNoBlock(): boolean
	local body = Own.Body
	return body ~= nil and Stature.of(body.Character, body.Model:GetAttribute("Style")).NoBlock
end

function DashTries.mayBlock(): boolean
	if DashTries.hasNoBlock() then
		return false
	end
	local can, why = Own.canAct()
	return (can or why == "Blockstun") and Own.Cast == nil and Own.Dash == nil
end

return DashTries

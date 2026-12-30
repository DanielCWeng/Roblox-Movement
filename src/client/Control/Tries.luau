--!strict
--[[
	Tries: what a press would do for the own fighter right now, by the same rules as the server (Fight/Moves, Body/Dashes).
	Owner: CORE_FEEL. It only answers questions; Predict acts on the answers.
]]

local Aim = require("./Aim")
local Bodies = require("../Bodies")
local Buttons = require("@game/ReplicatedStorage/Shared/Core/Buttons")
local Camera = require("../View/Camera")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local ChessClock = require("@game/ReplicatedStorage/Shared/Core/ChessClock")
local ClientTypes = require("../ClientTypes")
local ComboChain = require("@game/ReplicatedStorage/Shared/Core/ComboChain")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Cooldowns = require("@game/ReplicatedStorage/Shared/Core/Cooldowns")
local DashChoice = require("@game/ReplicatedStorage/Shared/Core/DashChoice")
local Facing = require("./Facing")
local FighterState = require("@game/ReplicatedStorage/Shared/Core/FighterState")
local M1Variant = require("@game/ReplicatedStorage/Shared/Core/M1Variant")
local MoveClass = require("@game/ReplicatedStorage/Shared/Core/MoveClass")
local MovePhase = require("@game/ReplicatedStorage/Shared/Core/MovePhase")
local Movement = require("./Movement")
local Overlay = require("./Overlay")
local Own = require("./Own")
local Paths = require("@game/ReplicatedStorage/Shared/Core/Paths")
local Shapes = require("@game/ReplicatedStorage/Shared/Core/Shapes")
local SoftTarget = require("@game/ReplicatedStorage/Shared/Core/SoftTarget")
local Types = require("@game/ReplicatedStorage/Shared/Types")

type Body = ClientTypes.Body

export type Plan = { MoveId: string, Move: Types.Move, Target: Body?, CooldownKey: string? }

local Feel = Config.Feel
local FPS = Feel.FPS
local HALF = Config.Fight.Health.HurtboxHalfSize
local RADIUS = (HALF[1] + HALF[3]) / 2
local TARGET_RANGE, TARGET_DEGREES = 14, 60 -- as in Fight/Moves
local MOST_STOP = 3 -- frames of hitstop we dare to show before the server has decided

local Tries = {}

local function flat(v: Vector3): Vector3
	local level = Vector3.new(v.X, 0, v.Z)
	return if level.Magnitude > 0.01 then level.Unit else Facing.direction()
end

local function characterId(): string
	return (Own.Body :: Body).Character.Id
end

------------------------------------------------------------------------------------------------
-- Moves
------------------------------------------------------------------------------------------------

local function planOf(moveId: string, target: Body?): Plan
	return { MoveId = moveId, Move = table.clone(Characters.move(characterId(), moveId)), Target = target }
end

-- A move the server has started, by its message.
function Tries.known(moveId: string, startup: number?, target: number?): Plan
	local plan = planOf(moveId, if target then Bodies.get(target) else nil)
	plan.Move.Startup = startup or plan.Move.Startup
	return plan
end

local function punch(): string
	local index = ComboChain.nextIndex(Own.Chain, Own.time(), Feel.M1 :: any)
	local rising = (Own.Body :: Body).Root.AssemblyLinearVelocity.Y
	local air: M1Variant.AirState = M1Variant.now(Movement.isAirborne(), rising, Movement.isJumpHeld(), Feel.M1 :: any)
	local id = M1Variant.moveId(index, #Feel.M1.Hits, air)
	return if Own.Style then `{id}:{Own.Style}` else id
end

function Tries.dashStrike(): Plan
	local id = if Own.Style then `DashStrike:{Own.Style}` else "DashStrike"
	local reach = Feel.Dash.Front.StopShort + Feel.Dash.Front.ReachSlack
	local ahead = Facing.direction()
	local met = SoftTarget.inCone(Aim.enemies(reach), ahead.X, ahead.Z, reach, 40)
	return planOf(id, if met then Bodies.get(met.Id) else nil)
end

local function targetOf(move: Types.Move): (Body?, boolean)
	local params = move.Params or {} :: any
	local needed = move.Labels ~= nil and table.find(move.Labels, "TARGET") ~= nil
	local target = Aim.sighted(params.Range or TARGET_RANGE, params.AimDegrees or TARGET_DEGREES)
	return target, needed
end

local function mayReplace(cast: Own.Cast, move: Types.Move, class: string): boolean
	local frame = Own.castFrame()
	return MoveClass.chains(cast.Move, frame, cast.HasHit, class)
		or MoveClass.cutsIn(move, cast.Move, frame, cast.HasHit)
end

-- What this button would start now. Second result: nothing starts, but the running move takes the press.
function Tries.move(button: string): (Plan?, boolean?)
	local body = Own.Body
	if not body or Own.Dash then
		return nil, false
	end
	local id: string
	if button == "M1" then
		id = punch()
	else
		local situation: Buttons.Situation = {
			Slots = Own.Slots,
			Special = Own.Special,
			Airborne = Movement.isAirborne(),
			Casting = if Own.Cast then Own.Cast.MoveId else nil,
			Frame = Own.castFrame(),
		}
		if Own.Cast and Own.Cast.Move.Again and Buttons.isOwn(body.Character, situation, button) then
			return nil, true
		end
		local meaning = Buttons.meaning(body.Character, situation, button)
		if not meaning then
			return nil, false
		elseif meaning.How == "With" then
			return planOf(meaning.Move, Own.Cast and Own.Cast.Target), true
		end
		id = meaning.Move
	end
	if not Own.canAct() then
		return nil, false
	end
	local now, class = Own.time(), MoveClass.of(id)
	local plan = planOf(id)
	local key = MoveClass.cooldownKey(body.Character, id)
	if
		(Own.Cast and not mayReplace(Own.Cast, plan.Move, class))
		or Own.Locked[key] ~= nil
		or not Cooldowns.isReady(Own.Cooldowns, key, now)
		or (class == "M1" and ComboChain.isLocked(Own.Chain, now))
	then
		return nil, false
	end
	plan.CooldownKey = key
	if class == "M1" then
		local _, target = Aim.punch(Movement.wish())
		plan.Target = target
	else
		local target, needed = targetOf(plan.Move)
		if needed and not target then
			return nil, false
		end
		plan.Target = target
	end
	return plan, false
end

-- What goes to the server with a press: where it is aimed and at whom.
function Tries.aimOf(button: string): (Vector3, Body?)
	if button == "M1" then
		local direction, target = Aim.punch(Movement.wish())
		local camera = Camera.look()
		local level = math.sqrt(math.max(0, 1 - camera.Y * camera.Y))
		return Vector3.new(direction.X * level, camera.Y, direction.Z * level), target
	elseif string.sub(button, 1, 5) == "Skill" or button == "Special" then
		local look, pulled = Aim.skill()
		local plan = Tries.move(button)
		return look, pulled or (plan and plan.Target)
	end
	return Camera.look(), nil
end

-- Which way a running move goes now: the wind-up may still be aimed, afterwards the body's own direction counts.
function Tries.lookOf(cast: Own.Cast): Vector3
	if MovePhase.at(cast.Move, Own.castFrame()) ~= "Startup" then
		return Facing.direction()
	elseif cast.Move.Kind == "M1" then
		return (Aim.punch(Movement.wish()))
	end
	local rule = cast.Move.Facing and cast.Move.Facing.Startup
	if rule == "Target" and cast.Target and Own.Body then
		return flat(Overlay.position(cast.Target) - Overlay.position(Own.Body))
	end
	return flat((Aim.skill()))
end

-- The side a leap goes to: the one the stick asks for, otherwise the nearer way round the target. As in Fight/Casts.
function Tries.sideOf(cast: Own.Cast): number
	local right = Tries.lookOf(cast):Cross(Vector3.yAxis)
	local wish = Movement.wish():Dot(right)
	if math.abs(wish) > 0.3 then
		return math.sign(wish)
	elseif cast.Target and Own.Body then
		return if (cast.Target.Root.Position - Own.Body.Root.Position):Dot(right) >= 0 then 1 else -1
	end
	return 1
end

-- How far the target is along the way the body looks.
function Tries.aheadOf(cast: Own.Cast): number?
	if cast.Target and Own.Body then
		return (cast.Target.Root.Position - Own.Body.Root.Position):Dot(Tries.lookOf(cast))
	end
	return nil
end

------------------------------------------------------------------------------------------------
-- The expected hit
------------------------------------------------------------------------------------------------

-- The nearest body that the attack touches on this screen, and where.
function Tries.touched(cast: Own.Cast): { Body: Body, At: Vector3 }?
	local move, own = cast.Move, Own.Body
	local hit = move.Hit or (move.Hits and move.Hits[1])
	local shape = hit and hit.Shape
	if not shape or not own or move.Family == "Projectile" then
		return nil
	end
	local from = own.Root.Position
	local at = CFrame.lookAt(from, from + Facing.direction())
	local nearest, best = nil, math.huge
	for _, body in Bodies.all() do
		if not Aim.mayHurt(body) or (body.Model:GetAttribute("Downed") and not (hit :: Types.Hit).Grounded) then
			continue
		end
		local there = Overlay.position(body)
		local p = at:PointToObjectSpace(there)
		local scale = body.Character.Scale or 1
		local distance = (there - from).Magnitude
		if distance < best and Shapes.touches(shape, p.X, p.Y, p.Z, RADIUS * scale, HALF[2] * scale) then
			nearest, best = body, distance
		end
	end
	if not nearest then
		return nil
	end
	local there = Overlay.position(nearest)
	return { Body = nearest, At = there + (from - there).Unit * 0.9 + Vector3.new(0, 0.4, 0) }
end

function Tries.stopFrames(cast: Own.Cast, victim: Body): number
	local hit = cast.Move.Hit or (cast.Move.Hits and cast.Move.Hits[1])
	local frames = (hit and hit.Stop) or 0
	if victim.Model:GetAttribute("Blocking") then
		frames *= Feel.Hitstop.BlockedMultiplier
	end
	return math.min(math.floor(frames + 0.5), MOST_STOP)
end

-- How much longer a blocked punch or strike leaves us open.
function Tries.blockedExtra(cast: Own.Cast): number
	if cast.Move.Kind == "FrontDash" then
		return Feel.Dash.Front.Strike.BlockedStun - cast.Move.Recovery
	elseif cast.Move.Kind == "M1" then
		return cast.Move.Recovery * (Feel.M1.BlockedRecoveryMultiplier - 1)
	end
	return 0
end

------------------------------------------------------------------------------------------------
-- Dashes and blocking
------------------------------------------------------------------------------------------------

function Tries.dashPath(kind: string): Paths.Path
	return Paths.dash(
		kind,
		(Feel.Dash :: any)[kind],
		(Feel.Dash.SteerDegreesPerSecond :: any)[kind],
		Feel.Dash.SteerUntil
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

local function mayLeaveCast(kind: string): boolean
	local cast = Own.Cast
	if not cast then
		return true
	end
	local frame = Own.castFrame()
	return MoveClass.chains(cast.Move, frame, cast.HasHit, "Dash")
		or (frame <= Feel.Dash.CancelStartupFrames and (kind == "Side" or kind == "Back"))
end

-- What the dash button would do now: the kind and the direction. Third result: it is a way out of a stun or a fall.
function Tries.dash(): (string?, Vector3?, boolean?)
	local state, now = Own.State, Own.time()
	if not Own.Body or Own.Held or FighterState.isLocked(state, now) or state.dead then
		return nil, nil, nil
	end
	local wish = Movement.wish()
	local down = FighterState.isRagdolled(state, now)
	local stunned = FighterState.isStunned(state, now)
	if (down or stunned) and now < Own.Burst then
		return "Side", awayFrom(wish), true
	elseif down then
		local can = ChessClock.canEscape(Own.Clock, Feel.Clock, now, {
			ragdolled = true,
			unescapable = state.ragdollUnescapable,
			since = state.ragdollStart,
		}, FPS)
		if can then
			return "Side", awayFrom(wish), true
		end
		return nil, nil, nil
	elseif not Own.canAct() or Own.Dash then
		return nil, nil, nil
	elseif Movement.isAirborne() and Own.AirDashes >= Feel.Dash.PerJump then
		return nil, nil, nil
	end
	local look = flat(Camera.look())
	local kind, x, z = DashChoice.choose({
		StickX = wish.X,
		StickZ = wish.Z,
		LookX = look.X,
		LookZ = look.Z,
		SideReady = Cooldowns.isReady(Own.Cooldowns, "Dash", now),
		FrontReady = Cooldowns.isReady(Own.Cooldowns, "FrontDash", now),
		ChaseReady = Cooldowns.isReady(Own.Cooldowns, "ChaseDash", now),
		Runner = runner(look),
	})
	if not kind or not mayLeaveCast(kind) then
		return nil, nil, nil
	end
	return kind, Vector3.new(x, 0, z), false
end

function Tries.mayBlock(): boolean
	local can, why = Own.canAct()
	return (can or why == "Blockstun") and Own.Cast == nil and Own.Dash == nil
end

return Tries

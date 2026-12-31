--!strict
--[[
	Tries: what a press would do for the own fighter right now, by the same rules as the server (Fight/Moves, Body/Dashes).
	It only answers questions; Predict acts on the answers. Dashes: Control/DashTries.
]]

local Aim = require("./Aim")
local Bodies = require("../Bodies")
local Buttons = require("@game/ReplicatedStorage/Shared/Core/Buttons")
local Camera = require("../View/Camera")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local ClientTypes = require("../ClientTypes")
local ComboChain = require("@game/ReplicatedStorage/Shared/Core/ComboChain")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Facing = require("./Facing")
local M1Variant = require("@game/ReplicatedStorage/Shared/Core/M1Variant")
local MoveClass = require("@game/ReplicatedStorage/Shared/Core/MoveClass")
local MovePhase = require("@game/ReplicatedStorage/Shared/Core/MovePhase")
local Movement = require("./Movement")
local Overlay = require("./Overlay")
local Own = require("./Own")
local Refusals = require("./Refusals")
local SoftTarget = require("@game/ReplicatedStorage/Shared/Core/SoftTarget")
local Types = require("@game/ReplicatedStorage/Shared/Types")
local Vitals = require("../Vitals")

type Body = ClientTypes.Body

export type Plan = { MoveId: string, Move: Types.Move, Target: Body?, CooldownKey: string? }

local Feel = Config.Feel
local TARGET_RANGE, TARGET_DEGREES = 14, 60 -- as in Fight/Moves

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

-- What makes a move go wrong the moment it is tried. Nothing starts here then (Predict).
local function trick(class: string): string?
	if class == "Skill" and Vitals.has("Misfire") then
		return "Misfire"
	end
	return if Vitals.has("Zugzwang") then "Zugzwang" else nil
end

local function judged(id: string): (Plan?, Refusals.No?)
	local class, plan = MoveClass.of(id), planOf(id)
	local key = MoveClass.cooldownKey((Own.Body :: Body).Character, id)
	local locked = Own.Locked[key] or Own.Locked[id]
	if locked then
		return nil, Refusals.no(locked)
	elseif plan.Move.Kind == "Takeback" then
		local cast = Own.Cast
		if not MoveClass.canTakeBack(cast and cast.Move, Own.castFrame(), cast ~= nil and cast.HasHit) then
			return nil, Refusals.no("NotNow")
		end
	end
	local why = Refusals.body() or Refusals.cooldown(key, class) or Refusals.busy(plan.Move, class)
	if why then
		return nil, why
	end
	plan.CooldownKey = key
	if class == "M1" then
		local _, target = Aim.punch(Movement.wish())
		plan.Target = target
	else
		local target, needed = targetOf(plan.Move)
		if needed and not target then
			return nil, Refusals.no("NoTarget")
		end
		plan.Target = target
	end
	local wrong = trick(class)
	if wrong then
		return nil, Refusals.no(wrong, 0)
	end
	return plan, nil
end

-- What this button would start now. Nothing and no refusal: the running move takes the press.
function Tries.move(button: string): (Plan?, Refusals.No?)
	local body = Own.Body
	if not body then
		return nil, Refusals.no("Locked")
	end
	local id: string
	if button == "M1" then
		id = punch()
	else
		local situation: Buttons.Situation = {
			Slots = Own.Slots,
			Special = Own.Special,
			Order = Own.Order,
			Airborne = Movement.isAirborne(),
			Casting = if Own.Cast then Own.Cast.MoveId else nil,
			Frame = Own.castFrame(),
		}
		if Own.Cast and Own.Cast.Move.Again and Buttons.isOwn(body.Character, situation, button) then
			return nil, nil
		end
		local meaning = Buttons.meaning(body.Character, situation, button)
		if not meaning then
			return nil, Refusals.no("Nothing")
		elseif meaning.How == "With" and not Own.Locked[meaning.Move] then
			return planOf(meaning.Move, Own.Cast and Own.Cast.Target), nil
		end
		id = if meaning.How == "With" then Buttons.slotMove(situation, button) :: string else meaning.Move
	end
	return judged(id)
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

-- How much longer a blocked move leaves us open.
function Tries.blockedExtra(cast: Own.Cast): number
	if cast.Move.Kind == "FrontDash" then
		return Feel.Dash.Front.Strike.BlockedStun - cast.Move.Recovery
	elseif cast.Move.Kind == "M1" then
		return cast.Move.Recovery * (Feel.M1.BlockedRecoveryMultiplier - 1)
	end
	return MoveClass.missed(cast.MoveId, cast.Move)
end

return Tries

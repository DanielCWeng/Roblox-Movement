--!strict
--[[
	Moves: starts, runs and stops moves.
	A behaviour is looked up by Move.Kind: first in the character's Kit.Moves, then in the shared ones (Behaviours/).
	What a behaviour can do is in Casts; what a button means is in shared/Core/Buttons, ComboChain and M1Variant.
]]

local Buttons = require("@game/ReplicatedStorage/Shared/Core/Buttons")
local Casts = require("./Casts")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local ComboChain = require("@game/ReplicatedStorage/Shared/Core/ComboChain")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Cooldowns = require("@game/ReplicatedStorage/Shared/Core/Cooldowns")
local EvalBar = require("@game/ReplicatedStorage/Shared/Core/EvalBar")
local Events = require("../Events")
local FightTypes = require("./FightTypes")
local FighterState = require("@game/ReplicatedStorage/Shared/Core/FighterState")
local Fighters = require("./Fighters")
local Hitbox = require("./Hitbox")
local Ground = require("../Body/Ground")
local M1Variant = require("@game/ReplicatedStorage/Shared/Core/M1Variant")
local MoveClass = require("@game/ReplicatedStorage/Shared/Core/MoveClass")
local Rules = require("./Rules")
local Statuses = require("./Statuses")
local Tell = require("./Tell")
local Types = require("@game/ReplicatedStorage/Shared/Types")

type Fighter = FightTypes.Fighter
type Cast = FightTypes.Cast

local TARGET_RANGE = 14 -- for moves that turn to somebody without needing them
local TARGET_DEGREES = 60

local Moves = {}

local shared: { [string]: FightTypes.Behaviour } = {}
local missing: { [string]: boolean } = {} -- warned about

-- Set by Clash: a reason, if this fighter may not use this move where they are now.
Moves.Forbidden = nil :: ((fighter: Fighter, moveId: string) -> string?)?

-- Adds a shared behaviour. Body/ uses it for the M1s and the front dash strike.
function Moves.register(kind: string, behaviour: FightTypes.Behaviour)
	shared[kind] = behaviour
end

-- Loaded on first use: behaviours may need modules that need this one.
local function find(fighter: Fighter, kind: string): FightTypes.Behaviour?
	local own = fighter.Kit.Moves[kind]
	if own then
		return own
	elseif not shared[kind] then
		local module = script.Parent.Behaviours:FindFirstChild(kind)
		if not module then
			return nil
		end
		shared[kind] = (require :: any)(module)
	end
	return shared[kind]
end

local function behaviourOf(fighter: Fighter, kind: string): FightTypes.Behaviour
	local found = find(fighter, kind)
	assert(found, `nobody knows how to do a move of the kind {kind}`)
	return found
end

local function moveOf(fighter: Fighter, moveId: string): Types.Move
	return Characters.move(fighter.Character.Id, moveId)
end

Casts.behaviourOf = behaviourOf
Casts.moveOf = function(fighter: Fighter, moveId: string): Types.Move
	return table.clone(moveOf(fighter, moveId))
end

------------------------------------------------------------------------------------------------
-- What a button means
------------------------------------------------------------------------------------------------

function Moves.isAirborne(fighter: Fighter): boolean
	return Ground.isAirborne(fighter)
end

function Moves.canAct(fighter: Fighter): (boolean, string?)
	return FighterState.canAct(fighter.State, Fighters.time(fighter))
end

function Moves.frame(fighter: Fighter): number
	return if fighter.Cast then fighter.Cast:Frame() else 0
end

local function situation(fighter: Fighter): Buttons.Situation
	return {
		Slots = fighter.Slots,
		Special = fighter.Special,
		Order = Statuses.order(fighter),
		Airborne = Moves.isAirborne(fighter),
		Casting = if fighter.Cast then fighter.Cast.MoveId else nil,
		Frame = Moves.frame(fighter),
	}
end

local function punch(fighter: Fighter): string
	local hits = Config.Feel.M1.Hits
	local index = ComboChain.nextIndex(fighter.Chain, Fighters.time(fighter), Config.Feel.M1 :: any)
	local rising = Ground.rise(fighter)
	local held = fighter.Memory.JumpHeld == true
	local air: any = M1Variant.now(Moves.isAirborne(fighter), rising, held, Config.Feel.M1 :: any)
	local id = M1Variant.moveId(index, #hits, air)
	return if fighter.Style then `{id}:{fighter.Style}` else id
end

-- What this button means for this fighter now. Skills: Core/Buttons. Punches: Core/ComboChain and M1Variant.
function Moves.onButton(fighter: Fighter, button: string): string?
	if button == "M1" then
		return punch(fighter)
	end
	local meaning = Buttons.meaning(fighter.Character, situation(fighter), button)
	return if meaning then meaning.Move else nil
end

------------------------------------------------------------------------------------------------
-- May it start?
------------------------------------------------------------------------------------------------

-- From where on the running cast may be left for something else. into: "M1", "Skill", "Dash".
function Moves.mayCancel(fighter: Fighter, into: string): boolean
	local cast = fighter.Cast
	if not cast then
		return true
	end
	return MoveClass.chains(cast.Move, cast:Frame(), next(cast.Landed) ~= nil, into)
end

local function hasLabel(move: Types.Move, label: string): boolean
	return move.Labels ~= nil and table.find(move.Labels, label) ~= nil
end

local function aimAt(fighter: Fighter, move: Types.Move, aim: FightTypes.Aim): Fighter?
	local params = move.Params or {} :: any
	return Hitbox.aimedAt(
		fighter,
		aim.Look,
		params.Range or TARGET_RANGE,
		params.AimDegrees or TARGET_DEGREES,
		aim.Target
	)
end

-- Why this button is no use for the moment, whatever its owner does. Upkeep tells the player before they press it.
function Moves.closed(fighter: Fighter, moveId: string): string?
	if Statuses.lockedSlot(fighter, MoveClass.cooldownKey(fighter.Character, moveId)) then
		return "Traded"
	elseif Statuses.isResting(fighter) and table.find(fighter.Slots, moveId) then
		return "Shuffled"
	end
	return (Moves.Forbidden and Moves.Forbidden(fighter, moveId))
		or (fighter.Kit.Closed and fighter.Kit.Closed(fighter, moveId))
end

-- instead: this move takes the place of the running one, whatever that one says.
local function refusal(fighter: Fighter, moveId: string, move: Types.Move, instead: boolean?): string?
	local now = Fighters.time(fighter)
	local can, why = FighterState.canAct(fighter.State, now)
	if not can then
		return if why == "Locked" or why == "Dead" then why else "Stunned"
	elseif fighter.Cast and not instead and not Moves.mayCancel(fighter, MoveClass.of(moveId)) then
		local cast = fighter.Cast :: Cast
		if not MoveClass.cutsIn(move, cast.Move, cast:Frame(), next(cast.Landed) ~= nil) then
			return "Busy"
		end
	end
	local key = MoveClass.cooldownKey(fighter.Character, moveId)
	local closed = Moves.closed(fighter, moveId)
	if closed then
		return closed
	elseif not Cooldowns.isReady(fighter.Cooldowns, key, now) then
		return "Cooldown"
	elseif MoveClass.of(moveId) == "M1" and ComboChain.isLocked(fighter.Chain, now) then
		return "Cooldown"
	end
	if fighter.Kit.CanStart then
		local ok, reason = fighter.Kit.CanStart(fighter, moveId)
		if not ok then
			return reason or "NotNow"
		end
	end
	return nil
end

------------------------------------------------------------------------------------------------
-- Starting
------------------------------------------------------------------------------------------------

-- Starts a cooldown by hand, scaled like every other one. 0 makes the move ready.
function Moves.cooldown(fighter: Fighter, moveId: string, seconds: number)
	local key = MoveClass.cooldownKey(fighter.Character, moveId)
	local now = Fighters.time(fighter)
	Cooldowns.clear(fighter.Cooldowns, key)
	if seconds > 0 and not fighter.Training.NoCooldowns then
		local scale = EvalBar.cooldownScale(fighter.Eval, now, Config.Fight.Awakening)
		seconds *= scale / Rules.CooldownRate
		Cooldowns.start(fighter.Cooldowns, key, now, seconds)
	else
		seconds = 0
	end
	Tell.vitals(fighter, { Kind = "Cooldown", Move = key, EndsAt = Tell.now() + seconds, Seconds = seconds })
end

-- Whom three punches have just set up and still hold.
local function setUp(fighter: Fighter): Fighter?
	local chain = fighter.Chain
	local victim = chain.target
	if victim and chain.hitsLanded >= Config.Fight.SetUp.Punches then
		return if FighterState.isStunned(victim.State, Fighters.time(victim)) then victim else nil
	end
	return nil
end

-- Every blow comes by here. The first one of a skill on somebody who was set up for it brings that skill back sooner.
function Moves.landed(blow: FightTypes.Blow)
	local cast = blow.Cast
	if not cast or blow.Outcome ~= "Hit" or cast.SetUp ~= blow.Victim then
		return
	end
	cast.SetUp = nil
	local fighter = cast.Fighter
	local key, now = MoveClass.cooldownKey(fighter.Character, cast.Began), Fighters.time(fighter)
	local left = Cooldowns.remaining(fighter.Cooldowns, key, now) * Config.Fight.SetUp.CooldownLeft
	if left > 0 then
		Cooldowns.clear(fighter.Cooldowns, key)
		Cooldowns.start(fighter.Cooldowns, key, now, left)
		Tell.vitals(fighter, { Kind = "Cooldown", Move = key, EndsAt = Tell.now() + left, Seconds = left })
	end
end

local function pay(fighter: Fighter, cast: Cast)
	local cost = cast.Move.Cost
	if not cost then
		return
	end
	if cost.HealthShare then
		local state = fighter.State
		cast.Paid.Health = FighterState.payHealth(state, state.maxHp * cost.HealthShare, 1)
		fighter.Model:SetAttribute("Health", state.hp)
	end
	if cost.Eval then
		cast.Paid.Eval = EvalBar.spend(fighter.Eval, cost.Eval)
		fighter.Model:SetAttribute("Eval", fighter.Eval.value)
		Tell.vitals(fighter, { Kind = "Meter", Eval = fighter.Eval.value, Score = fighter.Score })
	end
end

-- Refusals are short codes the interface turns into a hint: "Cooldown", "Stunned", "NoTarget", "Traded", "Busy" ...
function Moves.start(fighter: Fighter, moveId: string, aim: FightTypes.Aim): (boolean, string?)
	local seq = fighter.Memory.KeepSeq
	fighter.Memory.KeepSeq = nil
	local move = moveOf(fighter, moveId)
	if not find(fighter, move.Kind) then
		if not missing[move.Kind] then
			missing[move.Kind] = true
			warn(`[Moves] {fighter.Character.Id} has no behaviour for {moveId} (Kind {move.Kind})`)
		end
		return false, "Missing"
	end
	local why = refusal(fighter, moveId, move)
	if why then
		return false, why
	end
	local target = aimAt(fighter, move, aim)
	if hasLabel(move, "TARGET") and not target then
		return false, "NoTarget"
	end
	local class = MoveClass.of(moveId)
	local allowed, reason = Statuses.act(fighter, class, moveId)
	if not allowed then
		return false, reason
	end

	local old = fighter.Cast
	if old then
		old:Stop("Chain")
	end
	Fighters.endProtection(fighter)
	FighterState.clearIFrames(fighter.State, "WakeUp")
	local victim = nil
	if MoveClass.startsAfresh(moveId, move) then
		victim = setUp(fighter)
		ComboChain.startOver(fighter.Chain)
	end

	local cast = Casts.start(fighter, moveId, move, aim, function(cast: Cast)
		cast.Target = target
		cast.Instead = old
		cast.SetUp = victim
		if fighter.Kit.Starting then
			fighter.Kit.Starting(fighter, cast)
		end
	end)
	local base = Characters.move(fighter.Character.Id, MoveClass.cooldownKey(fighter.Character, moveId))
	local seconds = cast.Move.Cooldown or base.Cooldown
	if seconds then
		Moves.cooldown(fighter, moveId, seconds)
	end
	pay(fighter, cast)

	local message = {
		Kind = "Start" :: "Start",
		Fighter = fighter.Id,
		Cast = cast.Id,
		Move = moveId,
		At = Tell.now(),
		Air = cast.Air,
		Look = aim.Look,
		Target = if target then target.Id else nil,
		Seq = seq,
		Startup = if cast.Move.Startup ~= move.Startup then cast.Move.Startup else nil,
	}
	Tell.near(fighter, message)
	Events.MoveStarted:Fire(cast)
	Casts.run(cast, behaviourOf(fighter, cast.Move.Kind))
	return true, nil
end

-- Stops the current move. reason: "Hit", "Dash", "Takeback", "Scene", "Knockout", "Removed".
function Moves.interrupt(fighter: Fighter, reason: string)
	if fighter.Cast then
		fighter.Cast:Stop(reason)
	end
end

-- A second press belongs to the running move: true if it took it, and then nothing else may happen to the press.
function Moves.press(fighter: Fighter, button: string): boolean
	local cast = fighter.Cast
	if not cast then
		return false
	end
	local own = Buttons.isOwn(fighter.Character, situation(fighter), button)
	if own and cast.Move.Again then
		Casts.pressAgain(cast)
		return true
	end
	local meaning = Buttons.meaning(fighter.Character, situation(fighter), button)
	if not meaning or meaning.How ~= "With" then
		return false
	elseif refusal(fighter, meaning.Move, moveOf(fighter, meaning.Move), true) then
		return false -- the first one goes on
	end
	cast:Stop("With")
	Moves.start(fighter, meaning.Move, fighter.Aim)
	return true
end

function Moves.step(dt: number)
	Casts.step(dt)
end

return Moves

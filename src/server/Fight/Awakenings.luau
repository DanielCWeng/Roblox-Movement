--!strict
--[[
	Awakenings: the meter, the second kit, Fischer's score. Pure rules: Core/EvalBar.
	The second kit is nothing but other names in fighter.Slots; Upkeep notices and tells the player.
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")
local EvalBar = require("@game/ReplicatedStorage/Shared/Core/EvalBar")
local Events = require("../Events")
local FightTypes = require("./FightTypes")
local Fighters = require("./Fighters")
local Health = require("./Health")
local MoveClass = require("@game/ReplicatedStorage/Shared/Core/MoveClass")
local Moves = require("./Moves")
local Push = require("../Body/Push")
local Scenes = require("./Scenes")
local Tell = require("./Tell")

type Fighter = FightTypes.Fighter

local RULES = Config.Fight.Awakening
local EVAL = Config.Fight.Eval
local PUSH_STUDS, PUSH_FRAMES = 6, 10

local Awakenings = {}

local awake: { [Fighter]: boolean } = {}
local lastMoves: { [Fighter]: FightTypes.Cast } = {} -- running when the time was up
local held: { [Fighter]: number } = {} -- whose clock stands still, and the seconds that are left on it

-- Set by Domains: why this fighter can't open one now.
Awakenings.DomainRefusal = nil :: ((Fighter) -> string?)?

local function openDomain(fighter: Fighter, moveId: string): (boolean, string?)
	local reason = if moveId == "Domain" and Awakenings.DomainRefusal then Awakenings.DomainRefusal(fighter) else nil
	if reason then
		return false, reason
	end
	return Moves.start(fighter, moveId, fighter.Aim)
end

function Awakenings.isAwake(fighter: Fighter): boolean
	return awake[fighter] == true
end

local function secondsOf(fighter: Fighter): number
	return fighter.Character.Awakening.Seconds or RULES.DurationSeconds
end

-- What opens with the second G: the domain, or Fischer's Empty Chair.
local function second(fighter: Fighter): string?
	return fighter.Character.Ultimate or (if fighter.Character.Domain then "Domain" else nil)
end

local function tellAwake(fighter: Fighter)
	local now = Fighters.time(fighter)
	local left = math.max(0, fighter.Eval.awakenedUntil - now)
	Tell.vitals(fighter, {
		Kind = "Awake",
		Awake = Awakenings.isAwake(fighter),
		EndsAt = Tell.now() + left,
		Paused = held[fighter] ~= nil,
		DomainReady = Awakenings.isAwake(fighter)
			and second(fighter) ~= nil
			and fighter.Eval.domainsOpened < RULES.DomainsPerAwakening,
	})
	Tell.vitals(fighter, { Kind = "Meter", Eval = fighter.Eval.value, Score = fighter.Score })
	fighter.Model:SetAttribute("Eval", fighter.Eval.value)
end
Awakenings.tell = tellAwake

local function clearSpace(fighter: Fighter)
	local at = fighter.Root.Position
	for _, other in Fighters.near(fighter.Arena, at, RULES.PushRadius) do
		if other ~= fighter and Fighters.canHurt(other, fighter) then
			local away = other.Root.Position - at
			away = Vector3.new(away.X, 0, away.Z)
			Push.slide(other, if away.Magnitude > 0.1 then away.Unit else Vector3.xAxis, PUSH_STUDS, PUSH_FRAMES)
		end
	end
end

-- The awakening itself, without its scene. share scales the time.
function Awakenings.give(fighter: Fighter, share: number?)
	local character = fighter.Character
	local seconds = secondsOf(fighter) * (share or 1)
	awake[fighter], held[fighter] = true, nil
	EvalBar.awaken(fighter.Eval, Fighters.time(fighter), {
		DurationSeconds = seconds,
		CooldownMultiplier = RULES.CooldownMultiplier,
		DomainsPerAwakening = RULES.DomainsPerAwakening,
		DomainRetrySeconds = RULES.DomainRetrySeconds,
	})
	fighter.Score = 0
	fighter.Slots = table.clone(character.Awakening.Slots)
	fighter.Special = character.Awakening.Special or character.Special
	fighter.Model:SetAttribute("Awake", true)
	Health.heal(fighter, RULES.Heal)
	Tell.near(fighter, { Kind = "Awaken", Fighter = fighter.Id, On = true, Seconds = seconds })
	tellAwake(fighter)
	if fighter.Kit.Awakened then
		fighter.Kit.Awakened(fighter)
	end
	Events.Awakened:Fire(fighter)
end

function Awakenings.stop(fighter: Fighter)
	if not awake[fighter] then
		return
	end
	awake[fighter], held[fighter], lastMoves[fighter] = nil, nil, nil
	EvalBar.endAwakening(fighter.Eval, Fighters.time(fighter))
	fighter.Slots = table.clone(fighter.Character.Slots)
	fighter.Special = fighter.Character.Special
	fighter.Model:SetAttribute("Awake", false)
	Tell.near(fighter, { Kind = "Awaken", Fighter = fighter.Id, On = false, Seconds = 0 })
	tellAwake(fighter)
	if fighter.Kit.Calmed then
		fighter.Kit.Calmed(fighter)
	end
end

local function awaken(fighter: Fighter): boolean
	local scene = Scenes.play(fighter.Character.Id, "Awakening", { fighter }, Fighters.feet(fighter))
	if not scene then
		return false
	end
	clearSpace(fighter)
	-- Awake from the first picture on, but the forty seconds only run once the scene is over.
	Awakenings.give(fighter, (secondsOf(fighter) + scene.EndsAt - Tell.now()) / secondsOf(fighter))
	return true
end

-- Practice and the lesson set the bar as they need it. Fischer has points instead.
function Awakenings.setMeter(fighter: Fighter, eval: number, score: number?)
	fighter.Eval.value, fighter.Score = eval, score or 0
	fighter.Model:SetAttribute("Eval", eval)
	Tell.vitals(fighter, { Kind = "Meter", Eval = eval, Score = fighter.Score })
end

local function meterFull(fighter: Fighter): boolean
	if fighter.Training.FullMeter then
		return true
	elseif fighter.Character.Meter == "Score" then
		local needed = fighter.Character.Passive.Params.PointsToAwaken or math.huge
		return fighter.Score >= needed
	end
	return EvalBar.isMate(fighter.Eval, EVAL)
end

-- G was pressed. The first one awakens, the second one opens the domain or the ultimate. False and why, if nothing happens.
function Awakenings.press(fighter: Fighter): (boolean, string?)
	local cast = fighter.Cast
	if cast and not Awakenings.isAwake(fighter) and not MoveClass.yieldsToAwakening(cast.MoveId) then
		return false, "Busy"
	elseif Moves.isAirborne(fighter) then
		return false, "Airborne"
	end
	local now = Fighters.time(fighter)
	if Awakenings.isAwake(fighter) then
		local move = second(fighter)
		if not move then
			return false, "NoDomain"
		elseif fighter.Eval.domainsOpened >= RULES.DomainsPerAwakening then
			return false, "DomainUsed"
		elseif now < fighter.Eval.domainRetryAt then
			return false, "Cooldown"
		end
		return openDomain(fighter, move)
	elseif not meterFull(fighter) then
		return false, "Meter"
	end
	local can, why = Moves.canAct(fighter)
	if not can then
		return false, why
	end
	Moves.interrupt(fighter, "Awaken")
	local begun = awaken(fighter)
	return begun, if begun then nil else "NotNow"
end

-- The clock of the awakening stands still until `release`: from the gesture of a domain to the way home, however long that is.
function Awakenings.hold(fighter: Fighter)
	if awake[fighter] and not held[fighter] then
		held[fighter] = math.max(0, fighter.Eval.awakenedUntil - Fighters.time(fighter))
		tellAwake(fighter)
	end
end

function Awakenings.isHeld(fighter: Fighter): boolean
	return held[fighter] ~= nil
end

function Awakenings.release(fighter: Fighter)
	if held[fighter] then
		held[fighter] = nil
		tellAwake(fighter)
	end
end

function Awakenings.lengthen(fighter: Fighter, seconds: number)
	if awake[fighter] then
		fighter.Eval.awakenedUntil += seconds
		held[fighter] = held[fighter] and held[fighter] + seconds
		tellAwake(fighter)
	end
end

-- The move that is running when the time is up is still finished awakened. Only that one.
local function isOver(fighter: Fighter): boolean
	if Fighters.time(fighter) < fighter.Eval.awakenedUntil then
		lastMoves[fighter] = nil
		return false
	end
	local cast = fighter.Cast
	if cast and not lastMoves[fighter] then
		lastMoves[fighter] = cast
	end
	return cast == nil or lastMoves[fighter] ~= cast
end

function Awakenings.step()
	for fighter in awake do
		if held[fighter] then
			fighter.Eval.awakenedUntil = Fighters.time(fighter) + held[fighter]
		elseif fighter.Training.EndlessAwakening then
			fighter.Eval.awakenedUntil = math.max(fighter.Eval.awakenedUntil, Fighters.time(fighter) + 1)
		elseif isOver(fighter) then
			Awakenings.stop(fighter)
		end
	end
end

Events.KnockedOut:Connect(function(victim)
	Awakenings.stop(victim)
end)
Events.FighterRemoved:Connect(function(fighter)
	awake[fighter], held[fighter], lastMoves[fighter] = nil, nil, nil
end)

return Awakenings

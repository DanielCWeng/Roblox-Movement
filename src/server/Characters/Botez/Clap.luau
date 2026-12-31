--!strict
--[[
	Clap: the heart of the two. Hands together, and the other one is the fighter, with the punch count and all; and she stands
	where the one in her sights stood, and they where she did. Close by that is one moment. From afar rings under both of them
	say so first, and a dodge at the end of it stays where it is. With nobody in sight the sisters change places.
]]

local Awakenings = require("../../Fight/Awakenings")
local Events = require("../../Events")
local FightTypes = require("../../Fight/FightTypes")
local FighterState = require("@game/ReplicatedStorage/Shared/Core/FighterState")
local Fighters = require("../../Fight/Fighters")
local Hitbox = require("../../Fight/Hitbox")
local Lives = require("./Lives")
local Moves = require("../../Fight/Moves")
local Out = require("./Out")
local Puppets = require("../../Body/Puppets")
local Sister = require("./Sister")

type Fighter = FightTypes.Fighter
type Cast = FightTypes.Cast

-- Until the player's screen has heard that they stand somewhere else, it goes on saying where they looked before.
local TURN_SECONDS = 0.35

local SLACK = 6 -- studs they may have run while the rings closed

local Clap = {}

local function lookAt(fighter: Fighter, victim: Fighter)
	local way = victim.Root.Position - fighter.Root.Position
	if way.Magnitude > 0.5 then
		fighter.Aim.Look, fighter.Aim.Point = way.Unit, victim.Root.Position
		Puppets.face(fighter, way)
	end
end

local function turnTo(fighter: Fighter, victim: Fighter?)
	if victim then
		lookAt(fighter, victim)
		fighter.Memory.TurnedTo = if fighter.Player then victim else nil
		fighter.Memory.TurnedUntil = Fighters.time(fighter) + TURN_SECONDS
	end
end

-- Corrects what a player's screen says who hasn't seen the clap yet.
function Clap.look(fighter: Fighter): Fighter?
	local victim: Fighter? = fighter.Memory.TurnedTo
	if not victim then
		return nil
	elseif Fighters.time(fighter) > fighter.Memory.TurnedUntil or not Fighters.canHurt(fighter, victim) then
		fighter.Memory.TurnedTo = nil
		return nil
	end
	lookAt(fighter, victim)
	return victim
end

-- The other one is the fighter now. alone: they change places with each other, for want of anybody else.
local function change(cast: Cast, alone: boolean)
	local fighter = cast.Fighter
	local sister, from = Sister.of(fighter), Fighters.feet(fighter)
	local enemy = Sister.enemy(fighter)
	Out.hold(fighter, Out.resting(fighter))
	local moved = alone and sister ~= nil and Sister.trade(fighter, sister)
	if moved then
		turnTo(fighter, enemy)
	end
	cast:Show("Changed", { From = from, To = Fighters.feet(fighter), Who = fighter.Style, Moved = moved })
	Lives.show(fighter)
end

local function canTake(cast: Cast, victim: Fighter): boolean
	local fighter = cast.Fighter
	return Fighters.canHurt(fighter, victim)
		and not FighterState.isInvulnerable(victim.State, Fighters.time(victim))
		and (victim.Root.Position - fighter.Root.Position).Magnitude <= cast.Params.Range + SLACK
		and Hitbox.clear(fighter.Root.Position, victim.Root.Position)
end

local function framesTo(params: any, distance: number): number
	local share = math.clamp((distance - params.Near) / (params.Range - params.Near), 0, 1)
	return math.floor(params.NearFrames + (params.FarFrames - params.NearFrames) * share + 0.5)
end

local function trade(cast: Cast, victim: Fighter)
	local fighter = cast.Fighter
	local mine, theirs = Fighters.feet(fighter), Fighters.feet(victim)
	local function facing(at: Vector3, to: Vector3): CFrame
		local toward = Vector3.new(to.X, at.Y, to.Z)
		return if (toward - at).Magnitude > 0.1 then CFrame.lookAt(at, toward) else CFrame.new(at)
	end
	Fighters.place(fighter, facing(theirs.Position, mine.Position))
	Fighters.place(victim, facing(mine.Position, theirs.Position))
	turnTo(fighter, victim)
	local sister = Sister.of(fighter)
	if sister and not Lives.isSisterDown(fighter) then
		Sister.comeAlong(fighter, sister, victim)
	end
	Puppets.face(victim, victim.Root.CFrame.LookVector)
	cast:Show("ClapTraded", { Victim = victim.Id, From = mine, To = theirs })
	Events.Deed:Fire(fighter, "TradingPlaces", 1)
end

function Clap.run(cast: Cast)
	local fighter, params = cast.Fighter, cast.Params
	cast:Startup()
	-- The hands meet now, whatever comes of it.
	local victim = cast.Target
	if not victim or not canTake(cast, victim) then
		Moves.cooldown(fighter, cast.Began, params.AloneCooldown)
		change(cast, true)
		cast:Wait(cast.Move.Recovery)
		return
	end
	change(cast, false)
	local frames = framesTo(params, (victim.Root.Position - fighter.Root.Position).Magnitude)
	cast:Show("ClapRings", { Victim = victim.Id, Frames = frames })
	cast:Wait(frames)
	if canTake(cast, victim) then
		trade(cast, victim)
	else
		cast:Show("ClapMissed", { Victim = victim.Id })
	end
	cast:Wait(cast.Move.Recovery)
end

-- Is the other one there to change with?
function Clap.closed(fighter: Fighter): string?
	return if Awakenings.isAwake(fighter) and Lives.isSisterDown(fighter) then "SisterDown" else nil
end

return Clap

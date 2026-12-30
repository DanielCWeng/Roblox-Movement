--!strict
--[[
	PawnStorm: six knee-high pawns that run at somebody, jump on the ankles and hang on. Each bites once. They slow and never
	interrupt: while the victim is in the middle of something, a pawn only holds on. Any hit pops one.
]]

local Aiming = require("./Aiming")
local FightTypes = require("../../Fight/FightTypes")
local FighterState = require("@game/ReplicatedStorage/Shared/Core/FighterState")
local Fighters = require("../../Fight/Fighters")
local Minions = require("../../Fight/Minions")
local Statuses = require("../../Fight/Statuses")
local Summons = require("./Summons")

type Fighter = FightTypes.Fighter
type Cast = FightTypes.Cast
type Minion = Minions.Minion

-- Where they start, seen from him: a wedge.
local WEDGE = {
	Vector3.new(0, 0, -5),
	Vector3.new(-1.7, 0, -3.4),
	Vector3.new(1.7, 0, -3.4),
	Vector3.new(-3.4, 0, -1.8),
	Vector3.new(0, 0, -2),
	Vector3.new(3.4, 0, -1.8),
}
local RING = 1.5 -- how close around the ankles they hang
local HOME = 3
local LOOK_EVERY = 0.1 -- seconds between two looks at the floor
local TURN_SPEED = 9 -- of the running direction, share per second

local function face(minion: Minion, at: Vector3, look: Vector3)
	minion.At = CFrame.lookAt(at, at + look)
end

-- One step towards a point. True when it is there.
local function run(minion: Minion, goal: Vector3, speed: number, dt: number): boolean
	local memory, at = minion.Memory, minion.At.Position
	local way = Vector3.new(goal.X - at.X, 0, goal.Z - at.Z)
	local studs = speed * dt
	memory.LookIn = (memory.LookIn or 0) - dt
	if memory.LookIn <= 0 then
		memory.LookIn = LOOK_EVERY
		memory.Floor = Aiming.floor(at, at.Y).Y
	end
	local y = at.Y + (memory.Floor - at.Y) * math.min(1, dt * 12)
	if way.Magnitude <= studs then
		face(minion, Vector3.new(goal.X, y, goal.Z), minion.At.LookVector)
		return true
	end
	local look = Aiming.flat(minion.At.LookVector:Lerp(way.Unit, math.min(1, dt * TURN_SPEED)), way.Unit)
	local to = at + way.Unit * studs
	face(minion, Vector3.new(to.X, y, to.Z), look)
	return false
end

local function goHome(minion: Minion)
	minion.Memory.State = "Home"
	minion:Say("PawnSalute")
end

local function bite(cast: Cast, minion: Minion, victim: Fighter)
	local hit = cast.Move.Hit :: any
	local outcome = Summons.deal(cast, victim, hit, minion.At.Position)
	if outcome == "Parried" or outcome == "Blocked" then
		minion:Remove(outcome)
	elseif outcome ~= "Dodged" then
		minion.Memory.State = "Hang"
		minion.Memory.Left = cast.Params.HangSeconds
	end
end

-- On the ankles: it holds on until the victim has a moment for it.
local function hold(cast: Cast, minion: Minion, victim: Fighter, dt: number)
	local memory = minion.Memory
	local feet = Fighters.feet(victim)
	local around = CFrame.Angles(0, memory.Place, 0) * Vector3.new(0, 0, RING)
	face(minion, feet.Position + around, Aiming.flat(-around))
	memory.Left -= dt
	if memory.State == "Hang" then
		if memory.Left <= 0 then
			goHome(minion)
		end
	elseif memory.Left <= 0 and not victim.Cast then
		memory.Left = 0.2
		bite(cast, minion, victim)
	end
end

local function reachable(minion: Minion, victim: Fighter?): boolean
	return victim ~= nil
		and Fighters.canHurt(minion.Owner, victim)
		and not FighterState.isInvulnerable(victim.State, Fighters.time(victim))
end

local function think(cast: Cast, minion: Minion, dt: number)
	local memory, params, owner = minion.Memory, cast.Params, minion.Owner
	if owner.Arena ~= memory.Arena then
		minion:Remove("Owner")
		return
	end
	local victim: Fighter? = memory.Victim
	if memory.State == "Home" then
		if
			run(minion, Fighters.feet(owner).Position, params.Speed, dt)
			or (minion.At.Position - owner.Root.Position).Magnitude < HOME + 3
		then
			minion:Remove("Home")
		end
		return
	end
	if not (victim and Fighters.get(victim.Id) == victim and Fighters.canHurt(owner, victim)) then
		victim = Aiming.nearest(owner, minion.At.Position, params.Range / 2)
		memory.Victim, memory.State = victim, "Run"
	end
	if not victim then
		if run(minion, memory.Ahead, params.Speed, dt) then
			goHome(minion)
		end
	elseif memory.State == "Run" then
		local feet = Fighters.feet(victim).Position
		run(minion, feet, params.Speed, dt)
		if (minion.At.Position - feet).Magnitude <= params.BiteWithin and reachable(minion, victim) then
			memory.State, memory.Left = "Hold", memory.Index * params.BiteEverySeconds
			minion:Say("PawnJump")
			Statuses.give(victim, "Slowed", (cast.Move.Hit :: any).Status.Seconds + memory.Left, nil, owner)
		end
	elseif memory.State == "Hold" and not reachable(minion, victim) then
		memory.State = "Run" -- dodged away from under it
	else
		hold(cast, minion, victim, dt)
	end
end

return function(cast: Cast)
	cast:Startup()
	local owner, params = cast.Fighter, cast.Params
	local feet, look = Fighters.feet(owner), cast:Here().LookVector
	local start = CFrame.lookAt(feet.Position, feet.Position + look)
	local target = cast.Target or Aiming.nearest(owner, feet.Position + look * params.Range / 2, params.Range / 2)
	for i = 1, params.Pawns do
		local at = start * CFrame.new(WEDGE[i])
		local minion = Minions.add(owner, {
			Look = "StormPawn",
			At = at,
			Health = params.PawnHealth,
			Radius = 1,
			Height = 2.4,
			Seconds = params.LiveSeconds + i * 0.05,
			Think = function(self, dt)
				think(cast, self, dt)
			end,
		})
		if minion then
			local memory = minion.Memory
			memory.State, memory.Index, memory.Arena, memory.Victim = "Run", i, owner.Arena, target
			memory.Place = i / params.Pawns * math.pi * 2
			memory.Ahead = (at * CFrame.new(0, 0, -params.Range)).Position
			memory.Floor = feet.Y
		end
	end
	cast:Recover()
end

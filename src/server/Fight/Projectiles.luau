--!strict
--[[
	Projectiles: things that fly. Owner: CORE_KIT. Flown on the server as math, drawn by every client from the same start.
	They follow their owner's time: a shot from somebody in slow motion is slow.
]]

local Blows = require("../World/Blows")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local FightTypes = require("./FightTypes")
local Fighters = require("./Fighters")
local History = require("../Body/History")
local Hits = require("./Hits")
local Tell = require("./Tell")
local Things = require("./Things")

type Fighter = FightTypes.Fighter
type Shot = FightTypes.Shot

type Flight = {
	Id: number,
	Cast: FightTypes.Cast,
	MoveId: string,
	Move: any,
	Owner: Fighter,
	Shot: Shot,
	At: Vector3,
	Velocity: Vector3,
	Travelled: number,
	LastTime: number, -- of the owner
	Touched: { [any]: boolean },
	Bounces: number,
	Over: boolean,
}

local HALF = Config.Fight.Health.HurtboxHalfSize
local BODY_RADIUS = (HALF[1] + HALF[3]) / 2
local STEER_EVERY = 1 / 15 -- how often a steered shot tells the clients where it goes now
local WALL_GAP = 0.05
local WALL_REACH = 1 -- studs beyond its own radius in which a shot breaks what it ends on

local Projectiles = {}

local flights: { [Flight]: number } = {} -- when it last told its direction
local lastId = 0

local walls = RaycastParams.new()
walls.FilterType = Enum.RaycastFilterType.Exclude
walls.RespectCanCollide = true

local function poseOf(flight: Flight): CFrame
	local direction = if flight.Velocity.Magnitude > 0.01 then flight.Velocity.Unit else flight.Shot.From.LookVector
	return CFrame.lookAt(flight.At, flight.At + direction)
end

local function finish(flight: Flight, victim: Fighter?)
	if flight.Over then
		return
	end
	flight.Over = true
	flights[flight] = nil
	local at = poseOf(flight)
	Tell.near(flight.Owner, {
		Kind = "ShotEnd",
		Shot = flight.Id,
		At = at,
		Victim = if victim then victim.Id else nil,
	})
	if flight.Shot.Touched then
		task.spawn(flight.Shot.Touched, victim, at, flight.Shot)
	end
end

local function tellTurn(flight: Flight)
	Tell.near(flight.Owner, {
		Kind = "ShotTurn",
		Shot = flight.Id,
		Fighter = flight.Owner.Id,
		From = poseOf(flight),
		At = Tell.now(),
	})
end

function Projectiles.shoot(cast: FightTypes.Cast, shot: Shot)
	lastId += 1
	local flight: Flight = {
		Id = lastId,
		Cast = cast,
		MoveId = cast.MoveId,
		Move = cast.Move,
		Owner = cast.Fighter,
		Shot = shot,
		At = shot.From.Position,
		Velocity = shot.From.LookVector * shot.Speed,
		Travelled = 0,
		LastTime = Fighters.time(cast.Fighter),
		Touched = {},
		Bounces = shot.Bounces or 0,
		Over = false,
	}
	flights[flight] = Tell.now()
	Tell.near(cast.Fighter, {
		Kind = "Shot",
		Shot = flight.Id,
		Fighter = cast.Fighter.Id,
		Cast = cast.Id,
		Look = shot.Look,
		From = shot.From,
		Speed = shot.Speed,
		Range = shot.Range,
		Gravity = shot.Gravity or 0,
		At = Tell.now(),
	})
end

local function turn(flight: Flight, by: Fighter, direction: Vector3)
	flight.Owner = by
	flight.Velocity = direction.Unit * flight.Shot.Speed
	flight.Travelled = 0
	flight.LastTime = Fighters.time(by)
	flight.Touched = { [by] = true }
	tellTurn(flight)
end

-- Sends a shot back: new owner, new direction, damage as before.
function Projectiles.reflect(shot: Shot, by: Fighter, direction: Vector3)
	for flight in flights do
		if flight.Shot == shot then
			turn(flight, by, direction)
		end
	end
end

-- How near a segment passes to an upright body.
local function passes(from: Vector3, to: Vector3, body: Vector3, radius: number): boolean
	local way = to - from
	local length = way:Dot(way)
	local t = if length > 0 then math.clamp((body - from):Dot(way) / length, 0, 1) else 0
	local gap = from + way * t - body
	local up = math.max(0, math.abs(gap.Y) - HALF[2])
	return Vector3.new(gap.X, up, gap.Z).Magnitude <= radius + BODY_RADIUS
end

local function sendsBack(victim: Fighter): boolean
	local cast = victim.Cast
	if not (cast and cast.Params.SendsProjectilesBack) then
		return false
	end
	local frame = cast:Frame()
	return frame > cast.Move.Startup and frame <= cast.Move.Startup + cast.Move.Active
end

local function strike(flight: Flight, victim: Fighter): boolean
	if sendsBack(victim) then
		local shooter = flight.Owner
		local back = shooter.Root.Position - flight.At
		if victim.Cast then
			victim.Cast.Caught, victim.Cast.CaughtFamily = shooter, "Projectile"
		end
		turn(flight, victim, if back.Magnitude > 0.1 then back else -flight.Velocity)
		return false
	end
	flight.Touched[victim] = true
	local hit = flight.Shot.Hit or flight.Move.Hit
	local outcome = Hits.deal(flight.Owner, victim, hit, {
		Cast = if flight.Owner == flight.Cast.Fighter then flight.Cast else nil,
		MoveId = flight.MoveId,
		Family = "Projectile",
		From = flight.At - flight.Velocity.Unit * 4,
	})
	flight.Cast.Landed[victim] = outcome
	if outcome == "Dodged" then
		return false -- flies on past them
	end
	if not flight.Shot.Pierces then
		finish(flight, victim)
	elseif flight.Shot.Touched then
		task.spawn(flight.Shot.Touched, victim, poseOf(flight), flight.Shot)
	end
	return true
end

local function touchBodies(flight: Flight, to: Vector3)
	local radius = flight.Shot.Radius
	local near = {}
	for _, victim in Fighters.all() do
		if not flight.Touched[victim] and Fighters.canHurt(flight.Owner, victim) then
			local scale = victim.Character.Scale or 1
			if
				passes(flight.At, to, victim.Root.Position, radius * scale)
				or passes(flight.At, to, History.seenBy(flight.Owner, victim).Position, radius * scale)
			then
				table.insert(near, victim)
			end
		end
	end
	table.sort(near, function(a, b)
		return (a.Root.Position - flight.At).Magnitude < (b.Root.Position - flight.At).Magnitude
	end)
	for _, victim in near do
		strike(flight, victim)
		if flight.Over then
			return
		end
	end
	for thing in Things.all() do
		if not flight.Touched[thing] and Things.mayStrike(flight.Owner, thing) then
			local middle = thing.At.Position + Vector3.new(0, thing.Height / 2, 0)
			if passes(flight.At, to, middle, radius + thing.Radius) then
				flight.Touched[thing] = true
				local hit = flight.Shot.Hit or flight.Move.Hit
				thing.Struck(flight.Owner, hit and hit.Damage or 0, flight.At)
				if not flight.Shot.Pierces then
					finish(flight)
					return
				end
			end
		end
	end
end

local function steer(flight: Flight, dt: number)
	local limit = flight.Shot.SteerDegreesPerSecond
	if not limit then
		return
	end
	local now, wanted = flight.Velocity.Unit, flight.Owner.Aim.Look
	local angle = now:Angle(wanted)
	if angle > 0.001 then
		local turned = now:Lerp(wanted, math.min(1, math.rad(limit) * dt / angle))
		flight.Velocity = turned.Unit * flight.Shot.Speed
	end
	if Tell.now() - flights[flight] >= STEER_EVERY then
		flights[flight] = Tell.now()
		tellTurn(flight)
	end
end

local function fly(flight: Flight)
	local time = Fighters.time(flight.Owner)
	local dt = time - flight.LastTime
	flight.LastTime = time
	if dt <= 0 then
		return
	end
	steer(flight, dt)
	flight.Velocity -= Vector3.new(0, (flight.Shot.Gravity or 0) * dt, 0)
	local way = flight.Velocity * dt
	walls.FilterDescendantsInstances = { workspace:FindFirstChild("Fighters") :: any }
	local wall = workspace:Raycast(flight.At, way, walls)
	local to = if wall then wall.Position - way.Unit * WALL_GAP else flight.At + way
	touchBodies(flight, to)
	if flight.Over then
		return
	end
	flight.At = to
	flight.Travelled += way.Magnitude
	if wall then
		local power = Blows.powerOf(flight.Owner, flight.Shot.Hit or flight.Move.Hit)
		Blows.breakAt(to, flight.Shot.Radius + WALL_REACH, power, flight.Owner)
		if flight.Bounces <= 0 then
			finish(flight)
			return
		end
		flight.Bounces -= 1
		flight.Velocity -= 2 * flight.Velocity:Dot(wall.Normal) * wall.Normal
		flight.Touched = {}
		tellTurn(flight)
	end
	if flight.Travelled >= flight.Shot.Range then
		finish(flight)
	end
end

function Projectiles.step(_dt: number)
	for flight in table.clone(flights) do
		if Fighters.get(flight.Owner.Id) ~= flight.Owner then
			finish(flight)
		elseif not flight.Over then
			fly(flight)
		end
	end
end

return Projectiles

--!strict
--[[
	Hitbox: who is inside a shape, as the attacker saw it. It asks Body/History where everybody
	was. Bodies are judged as upright boxes of Config.Fight.Health.HurtboxHalfSize, never by their limbs.
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")
local FightTypes = require("./FightTypes")
local Fighters = require("./Fighters")
local History = require("../Body/History")
local Shapes = require("@game/ReplicatedStorage/Shared/Core/Shapes")
local Stature = require("@game/ReplicatedStorage/Shared/Core/Stature")
local Things = require("./Things")
local Types = require("@game/ReplicatedStorage/Shared/Types")

type Fighter = FightTypes.Fighter

local HALF = Config.Fight.Health.HurtboxHalfSize
local RADIUS = (HALF[1] + HALF[3]) / 2
local NAMED_STUDS, NAMED_DEGREES = 4, 10 -- how far the one a player named may have moved meanwhile
local RIGHT_ABOVE = 3 -- studs over the floor from which a direction means something

local Hitbox = {}

local sight = RaycastParams.new()
sight.FilterType = Enum.RaycastFilterType.Exclude
sight.RespectCanCollide = true

-- Is there no wall between these two points? Fighters never block the view.
function Hitbox.clear(from: Vector3, to: Vector3): boolean
	sight.FilterDescendantsInstances = { workspace:FindFirstChild("Fighters") :: any }
	return workspace:Raycast(from, to - from, sight) == nil
end

local function touches(shape: Types.Shape, at: CFrame, body: Vector3, scale: number): boolean
	local p = at:PointToObjectSpace(body)
	return Shapes.touches(shape, p.X, p.Y, p.Z, RADIUS * scale, HALF[2] * scale)
end

--[[
	Walls in between protect, unless the shape is a Sphere of an explosion marked ThroughWalls. Nearest first.
	asTheyAre: something that everybody sees coming and that nobody is aiming any more. Only where they are counts then, not where
	the attacker saw them: whoever has stepped aside in time has stepped aside.
]]
function Hitbox.find(
	attacker: Fighter,
	shape: Types.Shape,
	at: CFrame,
	throughWalls: boolean?,
	asTheyAre: boolean?
): { Fighter }
	local found, distances = {}, {}
	local from = Fighters.stand(attacker).Position
	for _, victim in Fighters.all() do
		if not Fighters.canHurt(attacker, victim) then
			continue
		end
		local scale = Stature.girth(victim.Character, victim.Style)
		local now, seen = Fighters.stand(victim).Position, History.seenBy(attacker, victim).Position
		if
			(touches(shape, at, now, scale) or not asTheyAre and touches(shape, at, seen, scale))
			and (throughWalls or Hitbox.clear(from, now))
		then
			table.insert(found, victim)
			distances[victim] = (now - at.Position).Magnitude
		end
	end
	table.sort(found, function(a, b)
		return distances[a] < distances[b]
	end)
	return found
end

-- Minions and shells inside the shape.
function Hitbox.things(attacker: Fighter, shape: Types.Shape, at: CFrame): { Things.Thing }
	local found = {}
	for thing in Things.all() do
		if Things.mayStrike(attacker, thing) then
			local p = at:PointToObjectSpace(thing.At.Position + Vector3.new(0, thing.Height / 2, 0))
			if Shapes.touches(shape, p.X, p.Y, p.Z, thing.Radius, thing.Height / 2) then
				table.insert(found, thing)
			end
		end
	end
	return found
end

local function level(v: Vector3, otherwise: Vector3): Vector3
	local flat = Vector3.new(v.X, 0, v.Z)
	return if flat.Magnitude > 0.01 then flat else otherwise
end

--[[
	The best target in a cone around a look direction, measured over the floor as the player's own screen does it
	(client Control/Aim): somebody high in the air in front of you is in front of you. named: whom that screen had in its
	sights a moment ago; that one wins if it is still about true.
]]
function Hitbox.aimedAt(attacker: Fighter, look: Vector3, range: number, degrees: number, named: Fighter?): Fighter?
	local from, ahead = Fighters.stand(attacker).Position, level(look, attacker.Root.CFrame.LookVector)
	local best, bestAngle = nil, degrees
	for _, victim in Fighters.near(attacker.Arena, from, range + NAMED_STUDS) do
		if not Fighters.canHurt(attacker, victim) then
			continue
		end
		local way = History.seenBy(attacker, victim).Position - from
		local floor = Vector3.new(way.X, 0, way.Z)
		local angle = if floor.Magnitude < RIGHT_ABOVE then 0 else math.deg(ahead:Angle(floor))
		if victim == named and angle <= degrees + NAMED_DEGREES then
			return victim
		elseif
			angle <= bestAngle
			and way.Magnitude <= range
			and victim.Model:GetAttribute("Hidden") ~= true
			and Hitbox.clear(from, Fighters.stand(victim).Position)
		then
			best, bestAngle = victim, angle
		end
	end
	return best
end

return Hitbox

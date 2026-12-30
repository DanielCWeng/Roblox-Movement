--!strict
--[[
	Hitbox: who is inside a shape, as the attacker saw it. Owner: CORE_KIT; it asks Body/History (CORE_FEEL) where
	everybody was. Bodies are judged as upright boxes of Config.Fight.Health.HurtboxHalfSize, never by their limbs.
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")
local FightTypes = require("./FightTypes")
local Fighters = require("./Fighters")
local History = require("../Body/History")
local Shapes = require("@game/ReplicatedStorage/Shared/Core/Shapes")
local Things = require("./Things")
local Types = require("@game/ReplicatedStorage/Shared/Types")

type Fighter = FightTypes.Fighter

local HALF = Config.Fight.Health.HurtboxHalfSize
local RADIUS = (HALF[1] + HALF[3]) / 2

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

-- Walls in between protect, unless the shape is a Sphere of an explosion marked ThroughWalls. Nearest first.
function Hitbox.find(attacker: Fighter, shape: Types.Shape, at: CFrame, throughWalls: boolean?): { Fighter }
	local found, distances = {}, {}
	for _, victim in Fighters.all() do
		if not Fighters.canHurt(attacker, victim) then
			continue
		end
		local scale = victim.Character.Scale or 1
		local now, seen = victim.Root.Position, History.seenBy(attacker, victim).Position
		if
			(touches(shape, at, seen, scale) or touches(shape, at, now, scale))
			and (throughWalls or Hitbox.clear(attacker.Root.Position, now))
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

-- The best target in a cone around a look direction: the one nearest to the middle of the view.
function Hitbox.aimedAt(attacker: Fighter, look: Vector3, range: number, degrees: number): Fighter?
	local best, bestAngle = nil, math.rad(degrees)
	local from = attacker.Root.Position
	for _, victim in Fighters.near(attacker.Arena, from, range) do
		if Fighters.canHurt(attacker, victim) then
			local to = History.seenBy(attacker, victim).Position - from
			local angle = if to.Magnitude > 0.1 then look:Angle(to) else 0
			if angle <= bestAngle and Hitbox.clear(from, victim.Root.Position) then
				best, bestAngle = victim, angle
			end
		end
	end
	return best
end

return Hitbox

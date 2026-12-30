--!strict
--[[
	Blinks: he is somewhere else, without having gone there. Never through a wall and never into the floor: the spot is
	looked for on the ground that is really there.
]]

local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Ground = require("../../Body/Ground")
local Hitbox = require("../../Fight/Hitbox")

type Fighter = FightTypes.Fighter

local STEP_UP = 3.5 -- studs higher or lower that still count as the same floor
local PROBE = 1 -- studs between two spots that are tried
local SHOULDER = 1.2 -- room he keeps to a wall

local Blinks = {}

-- The same spot, but with the feet on the floor if there is one about as high.
function Blinks.settle(spot: Vector3): Vector3
	local floor = Ground.under(spot + Vector3.new(0, STEP_UP, 0), STEP_UP * 2)
	return if floor then floor else spot
end

-- Is there nothing between a point at chest height and somebody standing on that spot?
local function free(fighter: Fighter, from: Vector3, spot: Vector3): boolean
	local chest = Fighters.rootAt(fighter, CFrame.new(spot)).Position
	local way = Vector3.new(chest.X - from.X, 0, chest.Z - from.Z)
	local beyond = if way.Magnitude > 0.1 then way.Unit * SHOULDER else Vector3.zero
	return Hitbox.clear(from, chest + beyond)
end

-- Puts him there, looking at `toward`. from: a point that is certainly on this side of every wall.
function Blinks.to(fighter: Fighter, spot: Vector3, toward: Vector3, from: Vector3): boolean
	local settled = Blinks.settle(spot)
	if not free(fighter, from, settled) then
		return false
	end
	local level = Vector3.new(toward.X, settled.Y, toward.Z)
	local look = if (level - settled).Magnitude > 0.1 then level else settled + fighter.Root.CFrame.LookVector
	Fighters.place(fighter, CFrame.lookAt(settled, look))
	return true
end

-- As far as possible in this direction, up to so many studs. Returns how far it went.
function Blinks.along(fighter: Fighter, direction: Vector3, studs: number): number
	local feet, from = Fighters.feet(fighter).Position, fighter.Root.Position
	for distance = studs, PROBE, -PROBE do
		local spot = feet + direction * distance
		if Blinks.to(fighter, spot, spot + direction, from) then
			return distance
		end
	end
	return 0
end

return Blinks

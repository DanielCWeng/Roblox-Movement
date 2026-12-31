--!strict
--[[
	Neighbours: whom a body can bump into, as they are drawn on this screen. Fighters don't collide; steps and
	dashes stop short of these, and feet that stand too close drift apart.
]]

local Bodies = require("../Bodies")
local ClientTypes = require("../ClientTypes")
local Overlay = require("./Overlay")
local RoomAhead = require("@game/ReplicatedStorage/Shared/Core/RoomAhead")

type Body = ClientTypes.Body

local NEAR = 40

local Neighbours = {}

-- Alive, on their feet, and in the same place: figures in a menu have no arena.
local function stands(other: Body, arena: any): boolean
	local model = other.Model
	return model:GetAttribute("Arena") == arena
		and ((model:GetAttribute("Health") :: number?) or 1) > 0
		and model:GetAttribute("Downed") ~= true
end

-- Everybody on the same level, flat, seen from the body.
function Neighbours.around(body: Body, level: number?): { { X: number, Z: number } }
	local list = {}
	-- The own body counts where it really is, not where a correction is still being worn off.
	local here = if body.IsLocal then body.Root.Position else Overlay.position(body)
	local arena = body.Model:GetAttribute("Arena")
	for _, other in Bodies.all() do
		if other ~= body and stands(other, arena) then
			local way = Overlay.position(other) - here
			if way.Magnitude < NEAR and math.abs(way.Y) < (level or RoomAhead.SAME_LEVEL) then
				table.insert(list, { X = way.X, Z = way.Z })
			end
		end
	end
	return list
end

-- Studs the body may go that way until it is `gap` from the first one.
function Neighbours.room(body: Body, direction: Vector3, gap: number): number
	return RoomAhead.studs(direction.X, direction.Z, Neighbours.around(body, RoomAhead.FROM_A_JUMP), gap)
end

return Neighbours

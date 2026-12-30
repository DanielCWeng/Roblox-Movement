--!strict
--[[
	Hitbox: who is inside a shape, as the attacker saw it. Owner: CORE_KIT; it asks Body/History (CORE_FEEL) where
	everybody was. Bodies are judged as upright boxes of Config.Fight.Health.HurtboxHalfSize, never by their limbs.
]]

local FightTypes = require("./FightTypes")
local Types = require("@game/ReplicatedStorage/Shared/Types")

type Fighter = FightTypes.Fighter

local Hitbox = {}

-- Walls in between protect, unless the shape is a Sphere of an explosion marked ThroughWalls.
function Hitbox.find(_attacker: Fighter, _shape: Types.Shape, _at: CFrame, _throughWalls: boolean?): { Fighter }
	return {}
end

-- The best target in a cone around a look direction. Used by moves labelled TARGET.
function Hitbox.aimedAt(_attacker: Fighter, _look: Vector3, _range: number, _degrees: number): Fighter?
	return nil
end

return Hitbox

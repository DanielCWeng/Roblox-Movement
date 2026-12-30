--!strict
--[[
	Motion: the only owner of the local body's velocity: dashes, move motions, knockback, corrections.
	Owner: CORE_FEEL. A new motion replaces the old one; there is never more than one.
]]

local Types = require("@game/ReplicatedStorage/Shared/Types")

local Motion = {}

function Motion.play(_motion: Types.Motion, _direction: Vector3, _castId: number?) end

function Motion.stop(_castId: number?) end

function Motion.isMoving(): boolean
	return false
end

return Motion

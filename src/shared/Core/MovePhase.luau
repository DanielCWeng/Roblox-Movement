--!strict
--[[
	MovePhase: in which phase a move is at a frame, and what that means for walking and turning. Both sides ask it, so the
	client's own body and the server's idea of it follow the same rules. Owner: CORE_FEEL. Pure module.
]]

local Feel = require("../Config/Feel")
local Types = require("../Types")

export type Phase = "Startup" | "Active" | "Recovery" | "Done"

local MovePhase = {}

-- Frames count from 1. Startup 11 means that frame 12 is the first active one.
function MovePhase.at(move: Types.Move, frame: number): Phase
	if frame <= move.Startup then
		return "Startup"
	elseif frame <= move.Startup + move.Active then
		return "Active"
	elseif frame <= move.Startup + move.Active + move.Recovery then
		return "Recovery"
	end
	return "Done"
end

function MovePhase.length(move: Types.Move): number
	return move.Startup + move.Active + move.Recovery
end

-- Share of the walking speed that is left.
function MovePhase.share(move: Types.Move, frame: number): number
	local phase = MovePhase.at(move, frame)
	if phase == "Done" then
		return 1
	end
	local own = move.Speed and (move.Speed :: any)[phase]
	if own then
		return own
	end
	return if phase == "Recovery" then Feel.SpeedDuring.Recovery else Feel.SpeedDuring.Skill
end

local FACING: { [string]: Types.FacingRule } = { Startup = "Camera", Active = "Locked", Recovery = "Locked" }

function MovePhase.facing(move: Types.Move, frame: number): Types.FacingRule?
	local phase = MovePhase.at(move, frame)
	if phase == "Done" then
		return nil
	end
	return (move.Facing and (move.Facing :: any)[phase]) or FACING[phase]
end

-- Rooted, leaping or diving: the whole body belongs to the move, not only the upper half.
function MovePhase.isRooted(move: Types.Move, frame: number): boolean
	return MovePhase.share(move, frame) == 0
end

return MovePhase

--!strict
--[[
	FrameSums: the arithmetic of the frame bar. Pure.
	A move is a strip of frames: wind-up, hits, recovery. Somebody it hits can't move for a while; whoever is free first
	may go on. That difference is what one trains.
]]

local FrameSums = {}

export type Part = { Kind: "Startup" | "Active" | "Recovery", From: number, Length: number }

function FrameSums.parts(move: { Startup: number, Active: number, Recovery: number }): { Part }
	local parts: { Part } = {}
	local at = 0
	for _, kind in { "Startup", "Active", "Recovery" } do
		local length = (move :: any)[kind]
		if length > 0 then
			table.insert(parts, { Kind = kind :: any, From = at, Length = length })
		end
		at += length
	end
	return parts
end

-- frame: of the move when it hit, from 1. stun: frames the other one can't move. Positive: you are free first.
function FrameSums.gain(length: number, frame: number, stun: number): number
	return stun - math.max(length - frame, 0)
end

return FrameSums

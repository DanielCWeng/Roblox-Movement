--!strict
--[[
	MoveReach: about how far in front a move still hits, in studs. For whoever has to decide whether it is worth a try: the
	sparring partner. Owner: CORE_KIT. Pure module.
]]

local Shapes = require("./Shapes")
local Types = require("../Types")

local MoveReach = {}

local TOUCH = 5 -- a move whose shape is not in the data
local STEPS_BY = 0.9 -- nobody lands every stud of a leap

local function carries(move: Types.Move): number
	local sum = 0
	local motions: { any } = move.Motion or {}
	for _, motion in motions do
		local distance = motion.Distance
		if distance and motion.Kind ~= "Blink" then
			sum += distance
		end
	end
	return sum
end

local function shapeOf(move: Types.Move): number
	local reach = 0
	local hits = table.clone(move.Hits or {})
	if move.Hit then
		table.insert(hits, move.Hit)
	end
	for _, hit in hits do
		if hit.Shape then
			reach = math.max(reach, Shapes.reach(hit.Shape))
		end
	end
	return if reach > 0 then reach else TOUCH
end

-- 0 for moves that are not attacks: counters, stances.
function MoveReach.of(move: Types.Move): number
	if move.Counter then
		return 0
	end
	local params = move.Params
	local range = params and params.Range
	if type(range) == "number" then
		return range
	end
	return carries(move) * STEPS_BY + shapeOf(move)
end

return MoveReach

--!strict
--[[
	ShotTime: the two times of a shot. The clock always runs; what the shot shows follows its own time, which stands still in
	a hold and creeps in a slow part. Every `At` is own time. docs/v3/CUTSCENES.md, section 10. Pure module.
]]

export type Part = { At: number, Seconds: number, Rate: number } -- Seconds on the clock, Rate 0: a hold

local ShotTime = {}

function ShotTime.add(parts: { Part }, part: Part)
	table.insert(parts, part)
	table.sort(parts, function(a, b)
		return if a.At == b.At then a.Rate < b.Rate else a.At < b.At -- first it stops, then it creeps
	end)
end

-- How much own time the part costs.
function ShotTime.loss(part: Part): number
	return part.Seconds * (1 - part.Rate)
end

-- Own time at this moment of the clock; and the part it is in, with the seconds since that began.
function ShotTime.own(parts: { Part }, clock: number): (number, Part?, number)
	local t = clock
	for _, part in parts do
		if t >= part.At + part.Seconds then
			t -= ShotTime.loss(part)
		elseif t >= part.At then
			return part.At + (t - part.At) * part.Rate, part, t - part.At
		end
	end
	return t, nil, 0
end

-- When, on the clock, the shot is that far. What happens at a hold happens as it begins.
function ShotTime.clock(parts: { Part }, own: number): number
	local clock = own
	for _, part in parts do
		local since = own - part.At
		if since > 0 then
			clock += if since >= part.Seconds * part.Rate then ShotTime.loss(part) else since / part.Rate - since
		end
	end
	return clock
end

return ShotTime

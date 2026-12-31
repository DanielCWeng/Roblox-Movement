--!strict
--[[
	Beat: a pulse that starts at one moment and goes on for good. Server and clients count the same one from the same start, so
	nothing has to be sent in between: the start is all there is to know. Pure module.
]]

local Beat = {}

-- 0 on a beat, 0.5 half-way to the next one.
function Beat.phase(now: number, start: number, every: number): number
	return ((now - start) / every) % 1
end

-- Seconds to the nearest beat; below 0: it has just been.
function Beat.off(now: number, start: number, every: number): number
	local phase = Beat.phase(now, start, every)
	return (if phase > 0.5 then 1 - phase else -phase) * every
end

function Beat.isOn(now: number, start: number, every: number, window: number): boolean
	return math.abs(Beat.off(now, start, every)) <= window + 1e-6
end

-- When the count-th beat from now comes. One that is only a moment away is too soon to count: `least` seconds.
function Beat.after(now: number, start: number, every: number, count: number, least: number?): number
	local first = start + math.ceil((now + (least or 0) - start) / every - 1e-6) * every
	return first + (count - 1) * every
end

return Beat

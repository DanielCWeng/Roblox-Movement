--!strict
--[[
	DashCurve: how fast a dash moves at each moment. Owner: CORE_FEEL. Pure module; the client moves by it, the server's movement check
	and the tests use the same formula. Explained in docs/v3/FEEL.md, section 3.
]]

export type Dash = { Distance: number, Frames: number, ExitSpeed: number, Sharpness: number }

local DashCurve = {}

-- Studs per second at `seconds` into the dash; 0 afterwards.
function DashCurve.speed(dash: Dash, fps: number, seconds: number): number
	local total = dash.Frames / fps
	if seconds < 0 or seconds >= total then
		return 0
	end
	local average = dash.Distance / total
	local k = dash.Sharpness
	return (average - dash.ExitSpeed) * (k + 1) * (1 - seconds / total) ^ k + dash.ExitSpeed
end

-- Studs covered after `seconds`. Exact, so that nobody's frame rate changes the distance.
function DashCurve.travelled(dash: Dash, fps: number, seconds: number): number
	local total = dash.Frames / fps
	local t = math.clamp(seconds, 0, total)
	local average = dash.Distance / total
	return (average - dash.ExitSpeed) * total * (1 - (1 - t / total) ^ (dash.Sharpness + 1)) + dash.ExitSpeed * t
end

-- Which dash a direction asks for. forward and right: the wish relative to where the camera looks, each -1 to 1.
function DashCurve.kind(forward: number, right: number, coneDegrees: number, default: string): string
	if forward * forward + right * right < 0.01 then
		return default
	end
	local angle = math.deg(math.atan2(math.abs(right), forward)) -- 0 forward, 180 back
	if angle <= coneDegrees then
		return "Front"
	elseif angle >= 180 - coneDegrees then
		return "Back"
	end
	return "Side"
end

return DashCurve

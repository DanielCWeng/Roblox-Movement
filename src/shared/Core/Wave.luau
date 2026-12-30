--!strict
--[[
	Wave: a shock that runs along the ground from somebody's feet. It is there at once as far as StartsAt, then it runs.
	Pure module: the server asks it whom the front passes in a frame, the clients draw the front where it is.
]]

export type Params = { WaveSpeed: number, StartsAt: number } -- studs per second, studs

local Wave = {}

-- How far the front has come; frame 0 is the moment of the slam.
function Wave.reach(frame: number, radius: number, params: Params): number
	return math.min(radius, params.StartsAt + params.WaveSpeed * math.max(0, frame) / 60)
end

-- Frames until it has run all the way.
function Wave.frames(radius: number, params: Params): number
	return math.max(0, math.ceil((radius - params.StartsAt) / params.WaveSpeed * 60))
end

-- Has the front passed somebody at this distance between the frame before and this one? slack: half a body.
function Wave.passes(distance: number, frame: number, radius: number, params: Params, slack: number): boolean
	local front = Wave.reach(frame, radius, params)
	local behind = if frame <= 0 then 0 else Wave.reach(frame - 1, radius, params)
	return distance <= front + slack and distance >= behind - slack
end

return Wave

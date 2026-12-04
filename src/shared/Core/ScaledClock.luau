--!strict
--[[
	ScaledClock: the combat clock. Runs at `scale` x real time so slow-motion slows every combat timer
	(frame data, stuns, cooldowns) consistently on the server and every client.

	Continuous: changing the scale never makes the clock jump.
	Pure module: the caller supplies the real time (workspace:GetServerTimeNow() in Roblox).
]]

local ScaledClock = {}

export type Clock = {
	realAnchor: number,
	gameAnchor: number,
	scale: number,
}

function ScaledClock.new(realNow: number): Clock
	return { realAnchor = realNow, gameAnchor = realNow, scale = 1 }
end

function ScaledClock.now(c: Clock, realNow: number): number
	return c.gameAnchor + (realNow - c.realAnchor) * c.scale
end

function ScaledClock.setScale(c: Clock, realNow: number, scale: number)
	c.gameAnchor = ScaledClock.now(c, realNow)
	c.realAnchor = realNow
	c.scale = scale
end

-- Apply a snapshot received from the server.
function ScaledClock.apply(c: Clock, realAnchor: number, gameAnchor: number, scale: number)
	c.realAnchor = realAnchor
	c.gameAnchor = gameAnchor
	c.scale = scale
end

-- Which scale wins when several slow-mo sources overlap: the slowest one.
function ScaledClock.combine(scales: { number }): number
	local s = 1
	for _, v in scales do
		s = math.min(s, v)
	end
	return s
end

return ScaledClock

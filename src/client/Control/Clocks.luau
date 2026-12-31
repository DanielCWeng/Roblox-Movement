--!strict
--[[
	Clocks: every body's own time, as this client shows it. It stands still in hitstop and runs slow in
	slow motion; poses, effects, motions and buffers follow it. The server tells who is slowed (`Time`), and Predict
	stops the own body a moment earlier when a punch lands on this screen.
]]

local Net = require("@game/ReplicatedStorage/Shared/Net")

type Slow = { Rate: number, EndsAt: number }

local HALF_FRAME = 1 / 120
local MEMORY = 1 -- seconds after which a predicted hitstop that nobody confirmed is forgotten

local Clocks = {}

local times: { [number]: number } = {}
local rates: { [number]: number } = {}
local slows: { [number]: { Slow } } = {}
local expected = { Id = 0, Seconds = 0, At = 0 }

function Clocks.time(id: number): number
	return times[id] or 0
end

function Clocks.rate(id: number): number
	return rates[id] or 1
end

local function rateNow(id: number, now: number): number
	local list = slows[id]
	if not list then
		return 1
	end
	local rate = 1
	for i = #list, 1, -1 do
		if list[i].EndsAt < now - HALF_FRAME then
			table.remove(list, i)
		else
			rate = math.min(rate, list[i].Rate)
		end
	end
	if #list == 0 then
		slows[id] = nil
	end
	return rate
end

function Clocks.slow(id: number, rate: number, seconds: number)
	if seconds > 0 then
		local list = slows[id] or {}
		slows[id] = list
		table.insert(list, { Rate = rate, EndsAt = os.clock() + seconds })
	end
end

-- The own punch touches somebody on this screen: stop now. The server's hitstop for it will be that much shorter.
function Clocks.expectStop(id: number, seconds: number)
	expected = { Id = id, Seconds = seconds, At = os.clock() }
	Clocks.slow(id, 0, seconds)
end

-- Once a frame, before anything asks. known: every body there is.
function Clocks.step(dt: number, known: { [number]: any })
	local now = os.clock()
	for id in known do
		local rate = rateNow(id, now)
		rates[id] = rate
		times[id] = (times[id] or 0) + dt * rate
	end
end

function Clocks.forget(id: number)
	times[id], rates[id], slows[id] = nil, nil, nil
end

-- Called once, by ControlSystem.
function Clocks.listen()
	Net.listen("Fight", function(message: any)
		if message.Kind ~= "Time" then
			return
		end
		for _, id in message.Fighters do
			local seconds = message.Seconds
			if seconds == 0 then
				slows[id] = nil
				continue
			end
			if message.Rate == 0 and expected.Id == id and expected.Seconds > 0 then
				if os.clock() - expected.At < MEMORY then
					seconds -= expected.Seconds
				end
				expected.Seconds = 0
			end
			Clocks.slow(id, message.Rate, seconds)
		end
	end)
end

return Clocks

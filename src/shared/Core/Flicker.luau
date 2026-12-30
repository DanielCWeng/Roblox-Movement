--!strict
--[[
	Flicker: how many bright pictures may follow each other. Owner: SCENES. Pure module.
	Three flashes in a second are the limit above which pictures can cause seizures. Everything that covers the whole screen
	asks here first: Fx.flash and the impact frames of scenes share one list.
]]

export type Flicker = {
	-- May the screen turn bright at `now` (seconds)? If so it is counted.
	allows: (Flicker, now: number) -> boolean,
}

local WINDOW = 1

local Flicker = {}

function Flicker.new(most: number): Flicker
	local times: { number } = {}
	return {
		allows = function(_, now)
			while times[1] and now - times[1] >= WINDOW do
				table.remove(times, 1)
			end
			if #times >= most then
				return false
			end
			table.insert(times, now)
			return true
		end,
	}
end

-- 0 to 1: how bright a colour looks (red, green, blue from 0 to 1).
function Flicker.brightness(r: number, g: number, b: number): number
	return 0.2126 * r ^ 2.2 + 0.7152 * g ^ 2.2 + 0.0722 * b ^ 2.2
end

return Flicker

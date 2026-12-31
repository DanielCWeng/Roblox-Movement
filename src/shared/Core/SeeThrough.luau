--!strict
--!native
--[[
	SeeThrough: by how much things in front of somebody have to be thinned so that enough of them can be seen.
	A body is a list of places; each place has a list of how opaque the things in front of it are, 0 to 1.
]]

local HALVINGS = 7

local SeeThrough = {}

-- The share of a body that is hidden when everything in front of it keeps `kept` of its opacity.
function SeeThrough.hidden(places: { { number } }, kept: number): number
	local sum = 0
	for _, opacities in places do
		local through = 1
		for _, opacity in opacities do
			through *= 1 - opacity * kept
		end
		sum += 1 - through
	end
	return sum / math.max(#places, 1)
end

-- What everything may keep so that no more than `most` is hidden, but at least `least`. 1: it can stay as it is.
function SeeThrough.kept(places: { { number } }, most: number, least: number): number
	if SeeThrough.hidden(places, 1) <= most then
		return 1
	end
	local low, high = least, 1
	for _ = 1, HALVINGS do
		local middle = (low + high) / 2
		if SeeThrough.hidden(places, middle) > most then
			high = middle
		else
			low = middle
		end
	end
	return low
end

return SeeThrough

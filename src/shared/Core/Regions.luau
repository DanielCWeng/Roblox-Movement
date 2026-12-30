--!strict
-- Regions: which district of the map a point lies in. Owner: MAP. Pure module, for the server and the clients.

local Place = require("../Config/Place")

local Regions = {}

-- A district key of Config.Place.Districts, or "Outside" on the streets. margin: how far beyond its edge still counts.
function Regions.at(x: number, z: number, margin: number?): string
	local more = margin or 0
	for key, district in Place.Districts :: { [string]: any } do
		if
			math.abs(x - district.At[1]) <= district.Size[1] / 2 + more
			and math.abs(z - district.At[2]) <= district.Size[2] / 2 + more
		then
			return key
		end
	end
	return "Outside"
end

return Regions

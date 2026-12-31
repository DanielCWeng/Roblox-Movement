--[[
	In front of what one sees fighters: name, where they stand (x, z), which way one looks (x, z), and from how many studs away.
	`viewer contrast` measures how well each of them stands out there.
]]
local Place = require("../../../src/shared/Config/Place")

local surfaces: { any } = {
	{ "Board", 0, 0, { 0, -1 }, { 15, 40, 80 } },
	{ "Avenue", -92, -40, { 0, -1 }, { 15, 40, 80 } },
	{ "Back Street", -212, -60, { 0, -1 }, { 15, 40, 80 } },
	{ "Rim Street", 100, 324, { -1, 0 }, { 15, 40, 80 } },
	{ "Felt", 300, -270, { 1, 0 }, { 15, 40, 80 } },
	{ "Bays", 152, 165, { 0, 1 }, { 15, 40, 80 } },
	{ "Rim", -270, 332, { 0, 1 }, { 15 } },
	{ "in the Hall", -152, -160, { 0, -1 }, { 15 } },
	{ "in the Cold Room", -144, 124, { 0, -1 }, { 15 } },
	{ "in the Rotunda", 152, -30, { 0, -1 }, { 15 } },
}

-- The fronts of the outer ring.
for name, district in Place.Districts :: { [string]: any } do
	local x, z = district.At[1], district.At[2]
	if math.max(math.abs(x), math.abs(z)) > 200 then
		local turn = math.rad(district.Turn or 0)
		local wx, wz = math.sin(turn), math.cos(turn)
		table.insert(surfaces, { name, x + wx * 43, z + wz * 43, { -wx, -wz }, { 15 } })
	end
end

return surfaces

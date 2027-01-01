--[[
	Named cameras for `viewer map`: where the camera is and what it looks at, in studs. Eye level is 5 to 7.
	docs/v3/MAP.md has the plan of the place. `viewer map spawn1 spawn7` draws some of them.
]]
local Place = require("../../../src/shared/Config/Place")

local BEHIND, OVER = 12.5, 7.5 -- studs: client/View/Camera, seen from the floor

local cameras: { any } = {
	-- The board and what one sees from it
	{ name = "spawn", from = { 0, 7, 73 }, to = { 0, 11, 0 }, fov = 75 },
	{ name = "player", from = { 0, 7, 24 }, to = { 0, 4, -20 } },
	{ name = "king", from = { 4, 7, -30 }, to = { 8, 3, -56 }, fov = 60 },
	{ name = "corner", from = { 72, 20, 72 }, to = { 0, 2, 0 } },
	{ name = "floor", from = { 10, 2.2, 10 }, to = { -30, 0, -20 } },
	{ name = "sky", from = { 14, 4, 14 }, to = { 30, 34, -40 } },
	{ name = "avenue", from = { -100, 7, 92 }, to = { 100, 4, 92 }, fov = 80 },

	-- Each district from the street in front of it, then inside it
	{ name = "tower", from = { -44, 7, -98 }, to = { 0, 32, -152 }, fov = 80 },
	{ name = "tower-gate", from = { 4, 6, -126 }, to = { 0, 12, -156 }, fov = 80 },
	{ name = "tower-books", from = { 48, 14, -176 }, to = { 8, 30, -152 }, fov = 80 },
	{ name = "tower-roof", from = { 12, 63, -145 }, to = { -30, 20, -54 }, fov = 80 },
	{ name = "hall", from = { -124, 7, -78 }, to = { -152, 11, -130 }, fov = 80 },
	{ name = "hall-inside", from = { -152, 7, -122 }, to = { -155, 7, -166 }, fov = 85 },
	{ name = "hall-side", from = { -122, 7, -164 }, to = { -164, 6, -130 }, fov = 85 },
	{ name = "hall-roof", from = { -116, 31, -116 }, to = { -164, 20, -160 }, fov = 85 },
	{ name = "row", from = { 111, 7, -76 }, to = { 155, 13, -130 }, fov = 80 },
	{ name = "row-inside", from = { 185, 7, -120 }, to = { 131, 6, -144 }, fov = 85 },
	{ name = "row-cafe", from = { 135, 7, -128 }, to = { 123, 6, -160 }, fov = 85 },
	{ name = "row-studio", from = { 152, 7, -124 }, to = { 152, 7, -160 }, fov = 85 },
	{ name = "row-screens", from = { 173, 7, -126 }, to = { 178, 7, -160 }, fov = 85 },
	{ name = "row-roofs", from = { 99, 16, -124 }, to = { 181, 24, -142 }, fov = 75 },
	{ name = "trophy", from = { 102, 7, 12 }, to = { 150, 8, -10 }, fov = 80 },
	{ name = "trophy-inside", from = { 150, 7, 14 }, to = { 150, 6, -30 }, fov = 85 },
	{ name = "trophy-ring", from = { 128, 23, 4 }, to = { 170, 10, -16 }, fov = 85 },
	{ name = "books", from = { -84, 7, 40 }, to = { -144, 14, -8 }, fov = 80 },
	{ name = "books-ramp", from = { -144, 7, 82 }, to = { -152, 14, 0 }, fov = 80 },
	{ name = "books-top", from = { -154, 32, -20 }, to = { -74, 12, 30 }, fov = 80 },
	{ name = "books-ribbon", from = { -142, 31, -34 }, to = { -154, 22, -112 }, fov = 80 },
	{ name = "cold", from = { -92, 7, 126 }, to = { -140, 8, 136 }, fov = 80 },
	{ name = "cold-back", from = { -118, 8, 82 }, to = { -154, 7, 112 }, fov = 80 },
	{ name = "cold-inside", from = { -128, 7, 151 }, to = { -158, 6, 120 }, fov = 85 },
	{ name = "park", from = { 0, 7, 58 }, to = { 0, 12, 150 }, fov = 80 },
	{ name = "park-table", from = { -74, 7, 300 }, to = { -92, 4, 312 }, fov = 80 },
	{ name = "park-bandstand", from = { -8, 12, 160 }, to = { 2, 9, 34 }, fov = 85 },
	{ name = "dominoes", from = { 46, 7, 141 }, to = { 52, 10, 116 }, fov = 85 },
	{ name = "training", from = { 102, 9, 106 }, to = { 158, 3, 152 }, fov = 80 },
	{ name = "training-bay", from = { 150, 8, 146 }, to = { 128, 1, 126 }, fov = 80 },
	{ name = "drawer", from = { -99, -11, 318 }, to = { -85, -15, 305 }, fov = 85 },
	-- The subway. stand: where the player is meanwhile, x, y, z; the light down there and the train depend on it.
	{ name = "subway-west", from = { -92, 7, -44 }, to = { -128, 4, -62 }, fov = 75 },
	{ name = "subway-north", from = { 38, 7, -170 }, to = { 58, 4, -146 }, fov = 75 },
	{ name = "subway-east", from = { 92, 7, 73 }, to = { 128, 4, 61 }, fov = 75 },
	{ name = "subway-southwest", from = { -98, 7, 153 }, to = { -134, 4, 167 }, fov = 75 },
	{ name = "subway-dark", from = { -110, 7, -60 }, to = { -148, -20, -60 }, stand = { -116, 0, -60 }, fov = 75 },
	{ name = "subway-down", from = { -148, -22, -60 }, to = { -206, -81, -40 }, stand = { -156, -37, -60 }, fov = 80 },
	{ name = "subway-up", from = { -152, -30, -60 }, to = { -120, 2, -60 }, stand = { -148, -29, -60 }, fov = 75 },
	{ name = "subway-hall-west", from = { -228, -77, 26 }, to = { 0, -71, 0 }, stand = { -221, -85, 24 }, fov = 75 },
	{ name = "subway-hall-east", from = { 228, -77, -30 }, to = { 0, -71, -6 }, stand = { 221, -85, -28 }, fov = 75 },
	{ name = "subway-hall-middle", from = { 4, -78, 74 }, to = { -10, -69, -40 }, stand = { 3, -85, 66 }, fov = 80 },
	{ name = "subway-aisle", from = { -30, -78, -68 }, to = { 120, -71, -60 }, stand = { -22, -85, -67 }, fov = 75 },
	{ name = "subway-bridge", from = { 60, -62, 15 }, to = { -40, -77, -14 }, stand = { 60, -70, 6 }, fov = 80 },
	{ name = "subway-under", from = { -104, -78, 60 }, to = { -150, -63, 6 }, stand = { -110, -85, 54 }, fov = 80 },
	{
		name = "subway-stairs-north",
		from = { 78, -77, -28 },
		to = { 54, -69, -86 },
		stand = { 72, -85, -33 },
		fov = 75,
	},
	{
		name = "subway-corridor",
		from = { -173, -76, 104 },
		to = { -173, -79, 46 },
		stand = { -173, -85, 96 },
		fov = 75,
	},
	{
		name = "subway-landing",
		from = { -163.5, -31.5, 189 },
		to = { -172.5, -49.5, 163 },
		stand = { -167.5, -42.5, 184 },
		fov = 80,
	},
	{
		name = "subway-landing-up",
		from = { -177.5, -32.5, 176 },
		to = { -146.5, -26.5, 183 },
		stand = { -171.5, -42.5, 178 },
		fov = 80,
	},
	{ name = "subway-lost", from = { 20, -77, 76 }, to = { 20, -81, 104 }, stand = { 20, -85, 80 }, fov = 75 },
	{ name = "subway-end", from = { -160, -77, -14 }, to = { -244, -61, 0 }, stand = { -168, -85, -14 }, fov = 70 },
	{ name = "above", from = { 0, 500, 420 }, to = { 0, 0, 40 }, fov = 62 },
	{ name = "outside", from = { 400, 210, 400 }, to = { 0, 0, 0 }, fov = 62 },
	{ name = "west-window", from = { 310, 60, 160 }, to = { -200, 40, -60 }, fov = 70 },

	-- Down the streets, from the eye of somebody who stands in them
	{ name = "street1", from = { -196, 7, -216 }, to = { 200, 6, -210 }, fov = 70 },
	{ name = "street2", from = { -216, 7, -130 }, to = { -210, 6, 200 }, fov = 70 },
	{ name = "street3", from = { 96, 7, 300 }, to = { 90, 6, -200 }, fov = 70 },
	{ name = "street4", from = { 208, 7, 240 }, to = { 213, 8, -200 }, fov = 70 },
	{ name = "street5", from = { -300, 7, 212 }, to = { 200, 6, 211 }, fov = 70 },
	{ name = "street6", from = { 180, 7, -324 }, to = { -200, 6, -322 }, fov = 70 },
	{ name = "tunnel", from = { 200, 7, 280 }, to = { 214, 10, 338 }, fov = 75 },
	{ name = "stop", from = { 200, 7, 222 }, to = { 212, 14, 172 }, fov = 75 },
}

-- Every house of the outer ring: from the street before it, from behind (`-back`), from within (`-inside`) and on its roof
-- (`-roof`). As seen by somebody who looks at its front: right, up, towards them.
local VIEWS: { { any } } = {
	{ "", { 40, 12, 84 }, { 0, 11, 0 } },
	{ "-back", { 58, 14, -66 }, { 0, 20, -10 } },
	{ "-inside", { 30, 7, 32 }, { -16, 9, -10 } },
	{ "-roof", { 32, 9, -14 }, { -24, 0, 30 }, true },
}
for name, district in Place.Districts :: { [string]: any } do
	local x, z = district.At[1], district.At[2]
	if math.max(math.abs(x), math.abs(z)) > 200 then
		local turn = math.rad(district.Turn or 0)
		local function at(own: { number }, up: number): { number }
			return {
				x + math.sin(turn) * own[3] + math.cos(turn) * own[1],
				own[2] + up,
				z + math.cos(turn) * own[3] - math.sin(turn) * own[1],
			}
		end
		for _, view in VIEWS do
			local up = if view[4] then district.Top else 0
			table.insert(cameras, {
				name = string.lower(name) .. view[1],
				from = at(view[2], up),
				to = at(view[3], up),
				stand = if view[1] == "-inside" then at({ 24, 0, 24 }, 0) else nil, -- the lamps in there depend on it
				fov = 75,
			})
		end
	end
end

-- What somebody sees who has just come back at each of the spawn points: over the shoulder, looking at the middle.
for i, spawn in Place.Spawns do
	local x, z = spawn[1], spawn[2]
	local far = math.sqrt(x * x + z * z)
	table.insert(cameras, {
		name = `spawn{i}`,
		from = { x + x / far * 11, 7.5, z + z / far * 11 },
		to = { x - x / far * 20, 5.5, z - z / far * 20 },
		fov = 75,
	})
end

-- A player at each of the twenty places, from the game's own camera.
for i, place in require("./places") :: { { any } } do
	local x, z, to = place[2], place[3], place[4]
	local far = math.sqrt((to[1] - x) ^ 2 + (to[2] - z) ^ 2)
	local wx, wz = (to[1] - x) / far, (to[2] - z) / far
	table.insert(cameras, {
		name = `place{i}`,
		from = { x - wx * BEHIND, OVER, z - wz * BEHIND },
		to = { x + wx * 12, 5, z + wz * 12 },
		fov = 70,
	})
end

return cameras

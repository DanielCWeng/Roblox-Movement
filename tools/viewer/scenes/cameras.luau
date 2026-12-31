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
	{ name = "crooked", from = { -104, 7, 74 }, to = { -118, 6, 52 } },
	{ name = "avenue", from = { -100, 7, 92 }, to = { 100, 4, 92 }, fov = 80 },

	-- Each district from the street in front of it, then inside it
	{ name = "tower", from = { -44, 7, -84 }, to = { 0, 32, -138 }, fov = 80 },
	{ name = "tower-gate", from = { 4, 6, -112 }, to = { 0, 12, -142 }, fov = 80 },
	{ name = "tower-books", from = { 48, 14, -162 }, to = { 8, 30, -138 }, fov = 80 },
	{ name = "tower-roof", from = { 12, 63, -131 }, to = { -30, 20, -40 }, fov = 80 },
	{ name = "hall", from = { -100, 7, -78 }, to = { -128, 11, -130 }, fov = 80 },
	{ name = "hall-inside", from = { -128, 7, -122 }, to = { -131, 7, -166 }, fov = 85 },
	{ name = "hall-side", from = { -98, 7, -164 }, to = { -140, 6, -130 }, fov = 85 },
	{ name = "hall-roof", from = { -92, 31, -116 }, to = { -140, 20, -160 }, fov = 85 },
	{ name = "row", from = { 90, 7, -76 }, to = { 134, 13, -130 }, fov = 80 },
	{ name = "row-inside", from = { 164, 7, -120 }, to = { 110, 6, -144 }, fov = 85 },
	{ name = "row-cafe", from = { 114, 7, -128 }, to = { 102, 6, -160 }, fov = 85 },
	{ name = "row-studio", from = { 131, 7, -124 }, to = { 131, 7, -160 }, fov = 85 },
	{ name = "row-screens", from = { 152, 7, -126 }, to = { 157, 7, -160 }, fov = 85 },
	{ name = "row-roofs", from = { 78, 16, -124 }, to = { 160, 24, -142 }, fov = 75 },
	{ name = "trophy", from = { 92, 7, 12 }, to = { 140, 8, -10 }, fov = 80 },
	{ name = "trophy-inside", from = { 140, 7, 14 }, to = { 140, 6, -30 }, fov = 85 },
	{ name = "trophy-ring", from = { 118, 23, 4 }, to = { 160, 10, -16 }, fov = 85 },
	{ name = "podium", from = { 118, 7, -72 }, to = { 138, 10, -40 }, fov = 75 },
	{ name = "books", from = { -80, 7, 40 }, to = { -140, 14, -8 }, fov = 80 },
	{ name = "books-ramp", from = { -140, 7, 82 }, to = { -148, 14, 0 }, fov = 80 },
	{ name = "books-top", from = { -150, 32, -20 }, to = { -70, 12, 30 }, fov = 80 },
	{ name = "books-ribbon", from = { -138, 31, -34 }, to = { -150, 22, -112 }, fov = 80 },
	{ name = "cold", from = { -82, 7, 114 }, to = { -130, 8, 124 }, fov = 80 },
	{ name = "cold-back", from = { -108, 8, 70 }, to = { -144, 7, 100 }, fov = 80 },
	{ name = "cold-inside", from = { -118, 7, 139 }, to = { -148, 6, 108 }, fov = 85 },
	{ name = "park", from = { 0, 7, 84 }, to = { 0, 12, 176 }, fov = 80 },
	{ name = "park-table", from = { -74, 7, 176 }, to = { -92, 4, 188 }, fov = 80 },
	{ name = "park-bandstand", from = { -8, 12, 186 }, to = { 2, 9, 60 }, fov = 85 },
	{ name = "dominoes", from = { 40, 7, 140 }, to = { 46, 10, 115 }, fov = 85 },
	{ name = "training", from = { 78, 9, 104 }, to = { 134, 3, 150 }, fov = 80 },
	{ name = "training-bay", from = { 122, 8, 146 }, to = { 100, 1, 126 }, fov = 80 },
	{ name = "tracks", from = { 178, 7, 84 }, to = { 188, 6, -60 }, fov = 75 },
	{ name = "tunnel", from = { 174, 7, 166 }, to = { 188, 10, 214 }, fov = 75 },
	{ name = "stop", from = { 168, 7, 112 }, to = { 200, 6, 98 }, fov = 75 },
	{ name = "rim", from = { -200, 19, 150 }, to = { -80, 0, -40 }, fov = 75 },
	{ name = "drawer", from = { -99, -11, 194 }, to = { -85, -15, 181 }, fov = 85 },
	{ name = "northwest", from = { -160, 7, -190 }, to = { -200, 6, -188 }, fov = 80 },
	{ name = "northeast", from = { 120, 7, -176 }, to = { 200, 6, -192 }, fov = 80 },
	{ name = "southwest", from = { -150, 7, 176 }, to = { -200, 5, 190 }, fov = 80 },
	{ name = "southeast", from = { 90, 7, 196 }, to = { 188, 5, 192 }, fov = 80 },
	{ name = "west", from = { -186, 7, 120 }, to = { -186, 8, -40 }, fov = 80 },
	{ name = "east", from = { 174, 7, 60 }, to = { 180, 8, -60 }, fov = 80 },

	-- The subway. stand: where the player is meanwhile, x, y, z; the light down there and the train depend on it.
	{ name = "subway-west", from = { -92, 7, -44 }, to = { -128, 4, -62 }, fov = 75 },
	{ name = "subway-north", from = { 66, 7, -170 }, to = { 86, 4, -146 }, fov = 75 },
	{ name = "subway-east", from = { 88, 7, 78 }, to = { 124, 4, 66 }, fov = 75 },
	{ name = "subway-southwest", from = { -92, 7, 142 }, to = { -128, 4, 156 }, fov = 75 },
	{ name = "subway-dark", from = { -110, 7, -60 }, to = { -148, -20, -60 }, stand = { -116, 0, -60 }, fov = 75 },
	{ name = "subway-down", from = { -148, -17, -60 }, to = { -200, -56, -40 }, stand = { -156, -31, -60 }, fov = 80 },
	{ name = "subway-up", from = { -152, -25, -60 }, to = { -120, 2, -60 }, stand = { -148, -24, -60 }, fov = 75 },
	{ name = "subway-hall-west", from = { -192, -52, 26 }, to = { 0, -46, 0 }, stand = { -185, -60, 24 }, fov = 75 },
	{ name = "subway-hall-east", from = { 192, -52, -30 }, to = { 0, -46, -6 }, stand = { 185, -60, -28 }, fov = 75 },
	{ name = "subway-hall-middle", from = { 4, -53, 74 }, to = { -10, -44, -40 }, stand = { 3, -60, 66 }, fov = 80 },
	{ name = "subway-aisle", from = { -30, -53, -68 }, to = { 120, -46, -60 }, stand = { -22, -60, -67 }, fov = 75 },
	{ name = "subway-bridge", from = { 40, -37, 15 }, to = { -60, -52, -14 }, stand = { 40, -45, 6 }, fov = 80 },
	{ name = "subway-under", from = { -104, -53, 60 }, to = { -150, -38, 6 }, stand = { -110, -60, 54 }, fov = 80 },
	{
		name = "subway-stairs-north",
		from = { 104, -52, -40 },
		to = { 82, -44, -86 },
		stand = { 100, -60, -45 },
		fov = 75,
	},
	{
		name = "subway-corridor",
		from = { -164, -51, 104 },
		to = { -164, -54, 46 },
		stand = { -164, -60, 96 },
		fov = 75,
	},
	{
		name = "subway-landing",
		from = { -144, -13, 155 },
		to = { -168, -26, 150 },
		stand = { -150, -26, 155 },
		fov = 80,
	},
	{ name = "subway-lost", from = { 20, -52, 76 }, to = { 20, -56, 104 }, stand = { 20, -60, 80 }, fov = 75 },
	{ name = "subway-end", from = { -120, -52, -14 }, to = { -204, -36, 0 }, stand = { -128, -60, -14 }, fov = 70 },

	-- From above
	{ name = "above", from = { 0, 250, 190 }, to = { 0, 0, 14 }, fov = 62 },
	{ name = "outside", from = { 250, 120, 250 }, to = { 0, 0, 0 }, fov = 62 },
	{ name = "west-window", from = { 190, 60, 120 }, to = { -200, 40, -60 }, fov = 70 },
}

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

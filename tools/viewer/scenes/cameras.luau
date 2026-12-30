--[[
	Named cameras for `viewer map`: where the camera is and what it looks at, in studs. Eye level is 5 to 7.
	docs/v3/MAP.md has the plan of the place. `viewer map spawn1 spawn7` draws some of them.
]]
local Place = require("../../../src/shared/Config/Place")

local cameras: { any } = {
	-- The board and what one sees from it
	{ name = "spawn", from = { 0, 7, 74 }, to = { 0, 11, 0 }, fov = 75 },
	{ name = "player", from = { 0, 7, 24 }, to = { 0, 4, -20 } },
	{ name = "dummies", from = { 0, 6, -4 }, to = { 0, 3, -34 }, fov = 60 },
	{ name = "corner", from = { 58, 20, 58 }, to = { 0, 2, 0 } },
	{ name = "floor", from = { 10, 2.2, 10 }, to = { -30, 0, -20 } },
	{ name = "sky", from = { 14, 4, 14 }, to = { 30, 34, -40 } },
	{ name = "fallen", from = { -30, 6, 28 }, to = { -58, 5, 62 } },

	-- Each district from the street in front of it, then inside it
	{ name = "tower", from = { -42, 7, -44 }, to = { 0, 32, -96 }, fov = 80 },
	{ name = "tower-gate", from = { 4, 6, -70 }, to = { 0, 12, -100 }, fov = 80 },
	{ name = "tower-books", from = { 46, 14, -120 }, to = { 8, 30, -96 }, fov = 80 },
	{ name = "tower-roof", from = { 12, 63, -89 }, to = { -30, 40, -40 }, fov = 80 },
	{ name = "hall", from = { -104, 7, -66 }, to = { -119, 10, -116 }, fov = 80 },
	{ name = "hall-inside", from = { -118, 6, -104 }, to = { -121, 7, -140 }, fov = 85 },
	{ name = "hall-gallery", from = { -86, 14, -98 }, to = { -140, 4, -130 }, fov = 85 },
	{ name = "row", from = { 104, 7, -72 }, to = { 150, 12, -118 }, fov = 80 },
	{ name = "row-studio", from = { 140, 7, -86 }, to = { 143, 8, -128 }, fov = 80 },
	{ name = "row-cafe", from = { 108, 7, -88 }, to = { 100, 5, -124 }, fov = 80 },
	{ name = "cafe-inside", from = { 107, 6.5, -106 }, to = { 99, 4.5, -128 }, fov = 85 },
	{ name = "row-screens", from = { 184, 7, -88 }, to = { 181, 7, -128 }, fov = 80 },
	{ name = "row-roofs", from = { 90, 19, -100 }, to = { 184, 22, -120 }, fov = 75 },
	{ name = "trophy", from = { 104, 7, 6 }, to = { 146, 10, -14 }, fov = 80 },
	{ name = "trophy-inside", from = { 158, 6, 4 }, to = { 140, 8, -26 }, fov = 85 },
	{ name = "trophy-ring", from = { 120, 24, -14 }, to = { 160, 10, -10 }, fov = 85 },
	{ name = "books", from = { -92, 7, 22 }, to = { -150, 14, -10 }, fov = 80 },
	{ name = "books-top", from = { -150, 34, -26 }, to = { -70, 12, 30 }, fov = 80 },
	{ name = "books-ribbon", from = { -152, 31, -40 }, to = { -140, 24, -110 }, fov = 80 },
	{ name = "cold", from = { -88, 7, 118 }, to = { -130, 8, 127 }, fov = 80 },
	{ name = "cold-back", from = { -96, 8, 78 }, to = { -136, 7, 106 }, fov = 80 },
	{ name = "cold-inside", from = { -116, 7, 137 }, to = { -148, 6, 118 }, fov = 85 },
	{ name = "park", from = { -2, 7, 78 }, to = { -4, 12, 152 }, fov = 80 },
	{ name = "park-table", from = { -34, 6, 158 }, to = { -56, 4, 140 }, fov = 80 },
	{ name = "park-pond", from = { -20, 7, 122 }, to = { -56, 1, 92 }, fov = 80 },
	{ name = "park-bandstand", from = { -10, 14, 164 }, to = { 6, 14, 60 }, fov = 85 },
	{ name = "training", from = { 90, 8, 104 }, to = { 146, 3, 124 }, fov = 80 },
	{ name = "training-bay", from = { 142, 8, 116 }, to = { 116, 1, 96 }, fov = 80 },
	{ name = "tracks", from = { 82, 7, 84 }, to = { 74, 6, -60 }, fov = 75 },
	{ name = "tunnel", from = { 62, 7, 160 }, to = { 76, 10, 214 }, fov = 75 },
	{ name = "stop", from = { 80, 6, 50 }, to = { 60, 5, 32 }, fov = 75 },
	{ name = "rim", from = { -198, 13, 150 }, to = { -80, 0, -40 }, fov = 75 },
	{ name = "drawer", from = { -58, -11, 153 }, to = { -44, -15, 140 }, fov = 85 },
	{ name = "northwest", from = { -160, 7, -164 }, to = { -196, 3, -190 }, fov = 80 },
	{ name = "northeast", from = { 120, 7, -164 }, to = { 190, 4, -186 }, fov = 80 },
	{ name = "southwest", from = { -150, 7, 160 }, to = { -192, 4, 190 }, fov = 80 },
	{ name = "southeast", from = { 100, 7, 178 }, to = { 188, 3, 188 }, fov = 80 },
	{ name = "west", from = { -110, 7, 60 }, to = { -196, 4, 66 }, fov = 80 },
	{ name = "east", from = { 118, 7, 44 }, to = { 196, 4, 20 }, fov = 80 },

	-- The subway. stand: where the player is meanwhile, x, y, z; the light down there and the train depend on it.
	{ name = "subway-west", from = { -52, 7, 36 }, to = { -92, 4, 28 }, fov = 75 },
	{ name = "subway-southwest", from = { -74, 7, 160 }, to = { -112, 4, 170 }, fov = 75 },
	{ name = "subway-east", from = { 80, 7, 42 }, to = { 120, 4, 33 }, fov = 75 },
	{ name = "subway-down", from = { -74, 8, 29 }, to = { -108, -16, 29 }, stand = { -80, 0, 29 }, fov = 75 },
	{ name = "subway-up", from = { -128, -19, 29 }, to = { -90, -4, 29 }, stand = { -120, -26, 29 }, fov = 75 },
	{ name = "subway-hall", from = { -124, -18, 22 }, to = { -124, -21, 70 }, stand = { -124, -26, 28 }, fov = 75 },
	{ name = "subway-north", from = { -168, -17, 70 }, to = { -100, -22, 88 }, stand = { -160, -26, 76 }, fov = 75 },
	{ name = "subway-south", from = { -150, -18, 116 }, to = { -110, -22, 90 }, stand = { -140, -26, 110 }, fov = 75 },
	{ name = "subway-second", from = { 121, -17, 69 }, to = { 170, -22, 88 }, stand = { 126, -26, 74 }, fov = 75 },
	{ name = "subway-tunnel", from = { -56, -22, 92 }, to = { 40, -26, 92 }, stand = { -50, -29.6, 92 }, fov = 75 },
	{ name = "subway-lost", from = { 21.5, -22, 76 }, to = { 12, -26, 63 }, stand = { 13, -29.6, 73 }, fov = 80 },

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

return cameras

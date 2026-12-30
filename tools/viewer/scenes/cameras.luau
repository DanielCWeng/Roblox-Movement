--[[
	Named cameras for `viewer map`: where the camera is and what it looks at, in studs.
	`subject` names a model to look at instead of a point.
]]
return {
	{ name = "spawn", from = { 0, 6, 52 }, to = { 0, 5, 0 } },
	{ name = "player", from = { 0, 7, 24 }, to = { 0, 4, -20 } },
	{ name = "dummies", from = { 0, 6, -4 }, to = { 0, 3, -22 }, fov = 60 },
	{ name = "corner", from = { 58, 20, 58 }, to = { 0, 2, 0 } },
	{ name = "far-corner", from = { -58, 20, -58 }, to = { 0, 2, 0 } },
	{ name = "side", from = { 74, 10, 0 }, to = { 0, 6, 0 } },
	{ name = "tower", from = { 48, 6, -48 }, to = { 76, 14, -76 } },
	{ name = "floor", from = { 10, 2.2, 10 }, to = { -30, 0, -20 } },
	{ name = "sky", from = { 14, 4, 14 }, to = { 30, 34, -40 } },
	{ name = "above", from = { 0, 150, 60 }, to = { 0, 0, 0 } },
	{ name = "outside", from = { 150, 70, 150 }, to = { 0, 10, 0 } },
}

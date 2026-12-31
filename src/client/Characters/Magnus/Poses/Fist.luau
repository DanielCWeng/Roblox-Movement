--!nonstrict
-- One fist and a table 3.6 studs ahead whose top is 2.45 up: before it, on it, and afterwards. Slam and Acting use these.

return {
	Up = {
		Root = { 12, 22, 4, 0.05, -0.08, 0.3 },
		Waist = { 14, 24, 4 },
		Look = { -20, 0, 0 },
		LeftHand = { -1, 2.8, -1.55, -1, -0.2, 0.2 },
		RightHand = { 1.15, 6.25, 0.75, 1, 0.3, 0.4 },
		LeftFoot = { -0.8, -0.65, 0, 0, 8 },
		RightFoot = { 0.75, 0.75, 0, -28, -18 },
	},
	Down = {
		Root = { -30, -16, 0, 0, -0.62, -0.35 },
		Waist = { -34, -14, 0 },
		Look = { -8, 0, 0 },
		LeftHand = { -1.25, 3.2, -0.6, -1, 0.2, 0.4 },
		RightHand = { 0.3, 2.62, -3.05, 1, -0.2, 0 },
		LeftFoot = { -0.85, -1, 0, 0, 10 },
		RightFoot = { 0.8, 0.9, 0, -40, -16 },
	},
	-- The hands go up, away from the table: it wasn't me.
	Innocent = {
		Root = { -2, 0, 0, 0, -0.1, 0.35 },
		Waist = { 2, 0, 0 },
		Look = { -20, 0, 0 },
		LeftHand = { -1.35, 3.45, -1.45, -0.8, -1, 0.2 },
		RightHand = { 1.35, 3.45, -1.45, 0.8, -1, 0.2 },
		LeftWrist = { 64, 0, 0 },
		RightWrist = { 64, 0, 0 },
		LeftFoot = { -0.7, 0.1, 0, 0, 10 },
		RightFoot = { 0.7, 0.45, 0, 0, -12 },
	},
}

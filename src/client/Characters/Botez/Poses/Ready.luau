--!nonstrict
--[[
	How the two stand; their poses start and end here. Little Sister: low, both fists up, on her toes. Big Sister: tall, side on,
	one hand at her hip, a card in the other, as if somebody were still explaining the rules to her.
]]
return {
	-- Upright, for whoever acts in a scene.
	Stands = {
		Root = { 2, 0, 0, 0, -0.04, 0 },
		Waist = { 3, 0, 0 },
		Look = { 0, 0, 0 },
		LeftHand = { -1.15, 2.6, -0.2, -1, 0, 0.5 },
		RightHand = { 1.15, 2.6, -0.2, 1, 0, 0.5 },
		LeftFoot = { -0.52, -0.1, 0, 0, 10 },
		RightFoot = { 0.52, 0.15, 0, 0, -12 },
	},
	Younger = {
		Root = { -14, -26, 0, 0, -0.34, -0.1 },
		Waist = { -5, -8, 0 },
		Look = { -1, 0, 0 },
		LeftHand = { -0.5, 3.5, -1.22, -0.25, -1, 0.2 },
		RightHand = { 0.5, 3.36, -0.92, 0.25, -1, 0.3 },
		LeftWrist = { 24, 0, 0 },
		RightWrist = { 24, 0, 0 },
		LeftFoot = { -0.5, -0.8, 0, -8, 6 },
		RightFoot = { 0.6, 0.75, 0, -40, -26 },
	},
	Elder = {
		Root = { 3, -34, 0, 0, -0.06, 0.12 },
		Waist = { 2, -8, 0 },
		Look = { 3, 0, -3 },
		LeftHand = { -1.36, 2.72, 0.02, -1, 0, 0.5 },
		RightHand = { 0.85, 3.2, -1.05, 0.25, -1, 0.3 },
		LeftWrist = { 0, 0, 40 },
		RightWrist = { 50, 0, 0 },
		LeftFoot = { -0.34, -0.72, 0, 0, 12 },
		RightFoot = { 0.5, 0.52, 0, 0, -40 },
	},
	-- One straight punch, the same whichever of them it is.
	StepsIn = {
		Root = { -26, -34, 0, 0, -0.6, -0.4 },
		Waist = { -4, -16, 0 },
		Look = { 0, 0, 0 },
		LeftHand = { -0.6, 3.5, -1.1, -0.25, -1, 0.3 },
		RightHand = { 1.3, 3.4, 0.8, 1, 0, 0.7 },
		LeftFoot = { -0.5, -1.2, 0, 0, 8 },
		RightFoot = { 0.6, 1.4, 0, -56, -20 },
	},
	Strikes = {
		Root = { -26, 46, 0, 0, -0.52, -0.85 },
		Waist = { -4, 26, 0 },
		Look = { 0, 0, 0 },
		RightHand = { 0, 4.2, -3.05, 1, -0.4, 0.1 },
		RightWrist = { 80, 0, 0 },
		LeftHand = { -0.9, 3.3, -0.2, -0.25, -1, 0.2 },
		LeftFoot = { -0.5, -1.4, 0, 0, 12 },
		RightFoot = { 0.55, 1.2, 0, -58, -6 },
	},
	-- A thumb on her own chest: it was me.
	Me = {
		Root = { 6, -12, 0, 0, -0.05, -0.3 },
		Waist = { 10, -6, 0 },
		Look = { 2, 0, 0 },
		RightHand = { 0.3, 3.34, -0.92, 1, -0.6, 0.2 },
		LeftHand = { -1.36, 2.8, 0.1, -1, 0, 0.5 },
		LeftFoot = { -0.4, -0.75, 0, 0, 12 },
		RightFoot = { 0.55, 0.4, 0, -20, -16 },
	},
}

--!nonstrict
--[[
	Shared poses: for the people something happens to in a cutscene. Every character can play them, so a scene never has to
	know who the victim is. How they are written down: Anim/Clip, Anim/Posture.
]]

local Clip = require("../Clip")
local GUARD = require("./Guard")
local Posture = require("../Posture")

local clip, with = Clip.new, Posture.with

local EASE = {
	Root = { 0, 0, 0, 0, -0.03, 0 },
	Waist = { 1, 0, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -1.12, 2.55, -0.15, -1, 0, 0.6 },
	RightHand = { 1.12, 2.55, -0.15, 1, 0, 0.6 },
	LeftFoot = { -0.55, 0, 0, 0, 8 },
	RightFoot = { 0.55, 0.05, 0, 0, -8 },
}
-- Standing around, breathing.
local Stand = clip(120, {
	{ 0, EASE, "Spline" },
	{ 60, with(EASE, { Root = { 0, 0, 0, 0, -0.07, 0 }, Waist = { 3, 0, 0 } }), "Spline" },
}, { Looped = true })

local WARY = with(GUARD, {
	Root = { 0, -12, 0, 0, -0.2, 0.05 },
	Waist = { 2, -4, 0 },
	LeftHand = { -0.8, 3.1, -1.1 },
	RightHand = { 0.9, 3.0, -0.8 },
})
-- Left, right, up: where am I?
local LookAround = clip(66, {
	{ 0, WARY },
	{ 10, with(WARY, { Look = { 4, 58, 0 }, Waist = { 2, 14, 0 } }), "InOut" },
	{ 20, with(WARY, { Look = { 4, 58, 0 }, Waist = { 2, 14, 0 } }), "Linear" },
	{ 32, with(WARY, { Look = { 8, -58, 0 }, Waist = { 2, -20, 0 } }), "InOut" },
	{ 42, with(WARY, { Look = { 8, -58, 0 }, Waist = { 2, -20, 0 } }), "Linear" },
	{ 56, with(WARY, { Look = { 42, -8, 0 }, Waist = { 14, -4, 0 }, Root = { 6, -12, 0, 0, -0.18, 0.15 } }), "InOut" },
	{ 66, with(WARY, { Look = { 46, -4, 0 }, Waist = { 16, -4, 0 }, Root = { 7, -12, 0, 0, -0.18, 0.18 } }), "Out" },
}, { Faces = { { 0, "Calm" }, { 44, "Shock" } } })

-- Slowly, with the shadow growing.
local LookUp = clip(48, {
	{ 0, with(WARY, { Look = { -6, 0, 0 } }) },
	{ 14, with(WARY, { Look = { -10, 0, 0 } }), "InOut" },
	{
		34,
		with(WARY, {
			Root = { 10, -8, 0, 0, -0.22, 0.2 },
			Waist = { 20, -4, 0 },
			Look = { 54, 0, 0 },
			LeftHand = { -1.3, 2.7, -0.3 },
			RightHand = { 1.3, 2.6, -0.2 },
		}),
		"InOut",
	},
	{
		48,
		with(WARY, {
			Root = { 16, -8, 0, 0, -0.45, 0.35 },
			Waist = { 22, -4, 0 },
			Look = { 58, 0, 0 },
			LeftHand = { -0.9, 4.9, -1.2, -1, -0.4, 0 },
			RightHand = { 0.9, 5.1, -1.2, 1, -0.4, 0 },
		}),
		"In",
	},
}, { Faces = { { 0, "Calm" }, { 20, "Shock" } } })

-- Wants to step out; something holds the feet.
local Trapped = clip(60, {
	{ 0, WARY },
	{ 12, with(WARY, { Root = { -10, -30, -8, 0.3, -0.3, -0.2 }, RightFoot = { 0.68, 0.72, 0, -40, -34 } }), "Out" },
	{ 22, with(WARY, { Root = { 6, 4, 6, -0.2, -0.3, 0.2 }, Look = { -30, 0, 0 } }), "InOut" },
	{ 34, with(WARY, { Root = { -10, 14, 8, -0.3, -0.34, -0.1 }, LeftFoot = { -0.55, -0.75, 0, -36, 6 } }), "Out" },
	{ 60, WARY, "InOut" },
}, { Face = "Hurt" })

-- Bent over from a blow, held in the last hit.
local Struck = clip(40, {
	{
		0,
		{
			Root = { -26, 14, 0, 0, -0.55, 0.5 },
			Waist = { -30, 8, 0 },
			Look = { -10, 0, 0 },
			LeftHand = { -0.35, 2.7, -1.1 },
			RightHand = { 0.9, 2.6, -0.9 },
			LeftFoot = { -0.6, -0.9, 0, 14, 6 },
			RightFoot = { 0.7, 0.4, 0, 0, -20 },
		},
	},
	{
		40,
		{
			Root = { -34, 14, 0, 0, -0.75, 0.55 },
			Waist = { -34, 8, 0 },
			Look = { -20, 0, 0 },
			LeftHand = { -0.3, 2.5, -1.1 },
			RightHand = { 0.9, 2.3, -0.9 },
			LeftFoot = { -0.6, -0.9, 0, 14, 6 },
			RightFoot = { 0.7, 0.4, 0, 0, -20 },
		},
		"Out",
	},
}, { Face = "Hurt" })

-- One arm in front of the eyes: a light, a wind, dust.
local SHIELDED = with(GUARD, {
	Root = { 4, -20, 0, 0, -0.45, 0.25 },
	Waist = { -10, -10, 0 },
	Look = { -8, -14, 0 },
	LeftHand = { 0.1, 4.75, -1.25, -1, 0.1, -0.2 },
	RightHand = { 1.2, 2.8, 0.1 },
})
local Shield = clip(50, {
	{ 0, WARY },
	{ 8, SHIELDED, "Out" },
	{ 50, with(SHIELDED, { Root = { 2, -20, 0, 0, -0.5, 0.35 } }), "Linear" },
}, { Face = "Hurt" })

local LAUGHS = with(EASE, {
	Root = { -30, 0, 0, 0, -0.35, 0.3 },
	Waist = { -36, 0, 0 },
	Look = { -20, 0, 0 },
	LeftHand = { -0.45, 2.6, -1.0 },
	RightHand = { 0.5, 1.9, -1.1 },
	LeftFoot = { -0.65, -0.1, 0, 0, 10 },
	RightFoot = { 0.7, 0.2, 0, 0, -14 },
})
-- Bent over, then thrown back.
local Laugh = clip(48, {
	{ 0, LAUGHS, "Spline" },
	{ 6, with(LAUGHS, { Root = { -34, 0, 0, 0, -0.42, 0.3 } }), "Spline" },
	{ 12, LAUGHS, "Spline" },
	{ 18, with(LAUGHS, { Root = { -34, 0, 0, 0, -0.42, 0.3 } }), "Spline" },
	{ 26, with(LAUGHS, { Root = { 6, 0, 0, 0, -0.1, 0.1 }, Waist = { 16, 0, 0 }, Look = { 26, 0, 0 } }), "Spline" },
	{ 32, with(LAUGHS, { Root = { 4, 0, 0, 0, -0.14, 0.1 }, Waist = { 12, 0, 0 }, Look = { 22, 0, 0 } }), "Spline" },
	{ 38, with(LAUGHS, { Root = { 6, 0, 0, 0, -0.1, 0.1 }, Waist = { 16, 0, 0 }, Look = { 26, 0, 0 } }), "Spline" },
}, { Looped = true, Face = "Grin" })

local ThrowsArms = clip(48, {
	{ 0, EASE },
	{
		10,
		with(EASE, {
			Root = { 8, 0, 0, 0, -0.05, 0.1 },
			Waist = { 14, 0, 0 },
			Look = { 12, 0, 0 },
			LeftHand = { -1.9, 5.7, -0.4, -1, -0.5, 0 },
			RightHand = { 1.9, 5.7, -0.4, 1, -0.5, 0 },
		}),
		"Over",
	},
	{
		24,
		with(EASE, {
			Root = { 4, 0, 0, 0, -0.1, 0.1 },
			Waist = { 8, 0, 0 },
			LeftHand = { -2, 3.8, -0.8, -1, -0.5, 0 },
			RightHand = { 2, 3.8, -0.8, 1, -0.5, 0 },
		}),
		"InOut",
	},
	{ 48, LAUGHS, "InOut" },
}, { Face = "Grin" })

-- Hands in the pockets: the walk of two people in no hurry.
local POCKETS = {
	LeftHand = { -1.02, 2.15, -0.2, -1, 0, 0.7 },
	RightHand = { 1.02, 2.15, -0.2, 1, 0, 0.7 },
}
local Stare = clip(60, {
	{ 0, with(with(EASE, POCKETS), { Waist = { 4, 0, 0 } }), "Spline" },
	{ 30, with(with(EASE, POCKETS), { Waist = { 6, 0, 0 }, Root = { 0, 0, 0, 0, -0.05, 0 } }), "Spline" },
}, { Looped = true, Face = "Smug" })

-- In no hurry at all. One step is 22 frames.
local function strollStep(ahead, behind)
	return with(with(EASE, POCKETS), {
		Root = { 3, 0, 0, 0, -0.08, 0 },
		Waist = { 5, 0, 0 },
		[ahead] = { if ahead == "LeftFoot" then -0.45 else 0.45, -0.95, 0.05, -14, 0 },
		[behind] = { if behind == "LeftFoot" then -0.45 else 0.45, 0.85, 0.12, 26, 0 },
	})
end
local function strollPass(lifted)
	return with(with(EASE, POCKETS), {
		Root = { 0, 0, if lifted == "LeftFoot" then 2 else -2, 0, 0, 0 },
		Waist = { 4, 0, 0 },
		[lifted] = { if lifted == "LeftFoot" then -0.45 else 0.45, 0.1, 0.35, 8, 0 },
	})
end
local Stroll = clip(44, {
	{ 0, strollStep("RightFoot", "LeftFoot"), "Spline" },
	{ 11, strollPass("LeftFoot"), "Spline" },
	{ 22, strollStep("LeftFoot", "RightFoot"), "Spline" },
	{ 33, strollPass("RightFoot"), "Spline" },
}, { Looped = true, Face = "Calm" })

-- As close as it gets. Nobody blinks.
local NOSE = with(with(EASE, POCKETS), {
	Root = { -9, 0, 0, 0, -0.06, -0.1 },
	Waist = { -4, 0, 0 },
	Look = { 10, 0, 0 },
})
local NoseToNose = clip(60, {
	{ 0, NOSE },
	{ 50, with(NOSE, { Root = { -13, 0, 0, 0, -0.08, -0.22 }, Look = { 13, 0, 0 } }), "InOut" },
	{ 60, with(NOSE, { Root = { -13, 0, 0, 0, -0.08, -0.22 }, Look = { 13, 0, 0 } }), "Linear" },
}, { Face = "Fierce" })
-- To the left, at whoever is watching, and back.
local Glance = clip(30, {
	{ 0, with(NOSE, { Root = { -13, 0, 0, 0, -0.08, -0.22 }, Look = { 13, 0, 0 } }) },
	{ 5, with(NOSE, { Root = { -13, 0, 0, 0, -0.08, -0.22 }, Look = { 2, 62, 4 }, Waist = { -2, 16, 0 } }), "Out" },
	{ 22, with(NOSE, { Root = { -13, 0, 0, 0, -0.08, -0.22 }, Look = { 0, 64, 6 }, Waist = { -2, 16, 0 } }), "Linear" },
	{ 30, with(NOSE, { Root = { -13, 0, 0, 0, -0.08, -0.22 }, Look = { 13, 0, 0 } }), "InOut" },
}, { Face = "Calm" })
-- Pushed back on both feet, still laughing.
local SlidesBack = clip(42, {
	{ 0, with(LAUGHS, { Root = { 10, 0, 0, 0, -0.3, 0.3 } }) },
	{
		6,
		with(EASE, {
			Root = { -30, 0, 0, 0, -0.7, 0.3 },
			Waist = { -24, 0, 0 },
			Look = { 26, 0, 0 },
			LeftHand = { -1.5, 3.1, -1.9 },
			RightHand = { 1.5, 3.3, -1.8 },
			LeftFoot = { -0.6, -0.75, 0, 0, 10 },
			RightFoot = { 0.7, 0.35, 0, 0, -14 },
		}),
		"Out",
	},
	{
		42,
		with(EASE, {
			Root = { -12, 0, 0, 0, -0.35, 0.2 },
			Waist = { -10, 0, 0 },
			Look = { 14, 0, 0 },
			LeftHand = { -0.5, 3, -0.8 },
			RightHand = { 1.5, 3.2, -1 },
			LeftFoot = { -0.6, -0.5, 0, 0, 10 },
			RightFoot = { 0.7, 0.3, 0, 0, -14 },
		}),
		"InOut",
	},
}, { Face = "Grin" })

-- For whoever has no gesture of their own: an invisible king is lifted high and set down in front of them.
local Domain = clip(60, {
	{ 0, EASE },
	{
		14,
		with(EASE, {
			Root = { -8, 0, 0, 0, 0.05, 0.1 },
			Waist = { -10, -14, 0 },
			Look = { 24, 0, 0 },
			LeftHand = { -1.5, 1.5, 0.4 },
			RightHand = { 0.5, 5.3, -0.9 },
		}),
		"Out",
	},
	{
		24,
		with(EASE, {
			Root = { -10, 0, 0, 0, 0.1, 0.1 },
			Waist = { -12, -16, 0 },
			Look = { 26, 0, 0 },
			LeftHand = { -1.6, 1.5, 0.5 },
			RightHand = { 0.5, 5.5, -0.8 },
		}),
		"Linear",
	},
	{
		30,
		with(EASE, {
			Root = { 16, 0, 0, 0, -0.5, -0.2 },
			Waist = { 16, 8, 0 },
			Look = { -14, 0, 0 },
			LeftHand = { -1.7, 1.8, 0.9 },
			RightHand = { 0.35, 1.7, -2.2 },
			LeftFoot = { -0.6, -0.8, 0, 0, 10 },
			RightFoot = { 0.6, 0.7, 0, -12, -10 },
		}),
		"In",
	},
	{
		60,
		with(EASE, {
			Root = { 13, 0, 0, 0, -0.45, -0.2 },
			Waist = { 13, 8, 0 },
			Look = { -8, 0, 0 },
			LeftHand = { -1.7, 1.8, 0.9 },
			RightHand = { 0.35, 1.75, -2.2 },
			LeftFoot = { -0.6, -0.8, 0, 0, 10 },
			RightFoot = { 0.6, 0.7, 0, -12, -10 },
		}),
		"Linear",
	},
}, { Face = "Fierce" })

local Fists = clip(36, {
	{ 0, EASE },
	{ 14, GUARD, "Over" },
	{ 36, GUARD, "Linear" },
})

return {
	Stand = Stand,
	LookAround = LookAround,
	LookUp = LookUp,
	Trapped = Trapped,
	Struck = Struck,
	Shield = Shield,
	Laugh = Laugh,
	ThrowsArms = ThrowsArms,
	Stare = Stare,
	Fists = Fists,
	Domain = Domain,
	Stroll = Stroll,
	NoseToNose = NoseToNose,
	Glance = Glance,
	SlidesBack = SlidesBack,
}

--!nonstrict
-- After a win, in the character select, and his emotes.

local Clip = require("../../../Anim/Clip")
local Hold = require("./Hold")
local Plain = require("./Plain")
local Posture = require("../../../Anim/Posture")
local STANDS = require("./Stands")

local clip, with = Clip.new, Posture.with

local SITS = Plain.Sits
local PLAIN = Plain.Stands
local function plain(d)
	return with(PLAIN, d)
end

------------------------------------------------------------------------------------------------
-- After a win, and in the character select
------------------------------------------------------------------------------------------------

-- He gives a hand to nobody, shuts the case on his arm, and has the lights turned down. Hands empty: Effects/Win.
local OFFERS = plain({
	Root = { -5, 10, 0, 0, -0.05, -0.1 },
	Waist = { -4, 10, 0 },
	RightHand = { 0.55, 3.25, -1.95, 0.6, -0.6, 0.2 },
	LeftHand = { -0.55, 3.05, -1.0, -1, 0, 0.2 },
	LeftFoot = { -0.45, -0.35, 0, 0, 4 },
	RightFoot = { 0.45, 0.35, 0, -8, -14 },
})
local SHUTS = plain({
	Waist = { -8, -6, 0 },
	Look = { -30, 10, 0 },
	RightHand = { -0.05, 3.7, -1.15, 1, -0.2, 0 },
	LeftHand = { -0.55, 3.05, -1.0, -1, 0, 0.2 },
})
local LOWER = plain({
	Root = { 2, -10, 0, 0, -0.03, 0 },
	Look = { 32, -22, 0 },
	RightHand = { 1.45, 5.1, -0.9, 1, -0.6, 0.1 },
	RightWrist = { 40, 0, 0 },
	LeftHand = { -1.2, 2.2, 0, -0.6, 0.1, 0.6 },
})
local function shaken(y: number)
	return with(OFFERS, { RightHand = { 0.55, 3.25 + y, -1.95, 0.6, -0.6, 0.2 } })
end
local Win = clip(150, {
	{ 0, with(PLAIN, { LeftHand = { -0.55, 3.05, -1.0, -1, 0, 0.2 } }) },
	{ 14, OFFERS, "Over" },
	{ 26, OFFERS, "Linear" },
	{ 31, shaken(0.24), "InOut" },
	{ 36, shaken(-0.2), "InOut" },
	{ 41, shaken(0.18), "InOut" },
	{ 47, OFFERS, "InOut" },
	{ 60, with(SHUTS, { RightHand = { 0.3, 4.3, -1.1, 1, -0.2, 0 } }), "InOut" },
	{ 66, SHUTS, "In" },
	{ 78, SHUTS, "Linear" },
	{ 94, LOWER, "InOut" },
	{ 104, with(LOWER, { RightHand = { 1.45, 4.3, -1.1, 1, -0.4, 0.1 }, RightWrist = { 10, 0, 0 } }), "InOut" },
	{ 122, plain({ Look = { 4, -10, 0 } }), "InOut" },
	{ 150, plain({ Look = { 0, 0, 0 } }), "InOut" },
}, { Faces = { { 0, "Calm" }, { 58, "Shut" }, { 86, "Calm" } } })

local POSED = Hold.case(
	Hold.blade(
		with(STANDS, {
			Root = { 2, -24, 0, 0, -0.03, 0 },
			Waist = { 3, 6, 0 },
			Look = { -3, 6, 0 },
			LeftHand = { -1.2, 2.18, 0.1, -0.7, 0.1, 0.6 },
			RightHand = { 1.0, 3.15, -0.95, 1, 0, 0.3 },
			LeftFoot = { -0.45, -0.35, 0, 0, 14 },
			RightFoot = { 0.5, 0.3, 0, 0, -34 },
		}),
		{ 0.42, 0.85, 0.35 } -- over his shoulder, clear of his face
	),
	{ 0, -1, 0 },
	{ 1, 0, 0.2 }
)
local Portrait = clip(150, {
	{ 0, POSED, "Spline" },
	{ 75, with(POSED, { Root = { 2, -24, 0, 0, -0.06, 0 }, Waist = { 5, 6, 0 } }), "Spline" },
}, { Looped = true, Face = "Calm" })

------------------------------------------------------------------------------------------------
-- Emotes
------------------------------------------------------------------------------------------------

-- The Good Chair: a push with one foot, legs in the air, and round it goes (Emotes turns the chair with him).
local TUCKED = with(SITS, {
	Root = { 8, 0, 0, 0, -0.52, 0.12 },
	LeftFoot = { -0.4, -1.75, 0.75, 10, 6 },
	RightFoot = { 0.4, -1.75, 0.75, 10, -6 },
})
local ChairSpin = clip(180, {
	{ 0, SITS },
	{ 10, with(SITS, { RightFoot = { 0.7, -1.1, 0, -10, -30 } }), "InOut" },
	{ 18, TUCKED, "Out" },
	{ 90, with(TUCKED, { Spin = { 360, 0 }, Look = { 6, 360, 0 } }), "Linear" },
	{ 162, with(TUCKED, { Spin = { 720, 0 }, Look = { 0, 720, 0 } }), "Linear" },
	{ 180, with(SITS, { Spin = { 720, 0 }, Look = { 0, 720, 0 } }), "Out" },
}, { Looped = true, Faces = { { 0, "Calm" }, { 20, "Smug" }, { 164, "Calm" } } })

-- Move the Cameras: back. Further. Further.
local PUSHES = plain({
	Root = { 0, 14, 0, 0, -0.03, 0 },
	Waist = { 2, 10, 0 },
	RightHand = { 0.45, 4.3, -1.2, 1, -0.6, 0.1 },
	RightWrist = { 62, 0, 0 },
})
local function push(share: number)
	return with(PUSHES, {
		Root = { -3 * share, 14 + 6 * share, 0, 0, -0.05, -0.25 * share },
		RightHand = { 0.35, 4.25, -1.6 - 0.45 * share, 1, -0.5, 0.1 },
	})
end
local BECKONED = with(PUSHES, { RightHand = { 0.55, 4.4, -1.0, 1, -0.6, 0.1 } })
local MoveCameras = clip(150, {
	{ 0, PLAIN },
	{ 14, BECKONED, "InOut" },
	{ 22, push(0.4), "Out" },
	{ 40, push(0.4), "Linear" },
	{ 50, BECKONED, "InOut" },
	{ 57, push(0.75), "Out" },
	{ 76, push(0.75), "Linear" },
	{ 86, BECKONED, "InOut" },
	{ 93, push(1.1), "Out" },
	{ 118, push(1.1), "Linear" },
	{ 134, PLAIN, "InOut" },
	{ 150, PLAIN, "Linear" },
}, { Faces = { { 0, "Shut" }, { 12, "Calm" }, { 118, "Smug" }, { 140, "Calm" } } })

-- Three Glasses: one, two, three, each in one go, and put down on the case. The glasses are Emotes'.
local glasses = { { 0, PLAIN } }
local TAKES = plain({ Waist = { -6, -14, 0 }, Look = { -24, -30, 0 }, RightHand = { 1.7, 2.6, -0.95, 1, 0, 0.3 } })
local DRINKS = plain({
	Root = { 7, 0, 0, 0, -0.03, 0 },
	Waist = { 10, 0, 0 },
	Look = { 26, 0, 0 },
	RightHand = { 0.22, 4.75, -1.35, 1, -0.3, 0 },
})
for i = 0, 2 do
	local from = 12 + i * 46
	table.insert(glasses, { from, TAKES, "InOut" })
	table.insert(glasses, { from + 13, DRINKS, "InOut" })
	table.insert(glasses, { from + 28, with(DRINKS, { Look = { 34, 0, 0 } }), "Linear" })
end
table.insert(glasses, { 150, TAKES, "InOut" })
table.insert(glasses, { 166, plain({ RightHand = { 0.2, 4.55, -0.95, 1, -0.2, 0 }, Look = { -4, 0, 0 } }), "InOut" })
table.insert(glasses, { 174, plain({ RightHand = { 0.75, 4.5, -0.9, 1, -0.2, 0 }, Look = { -2, 8, 0 } }), "InOut" })
table.insert(glasses, { 190, PLAIN, "InOut" })
local OrangeJuice = clip(190, glasses, { Faces = { { 0, "Calm" }, { 25, "Shut" }, { 150, "Calm" } } })

-- Too Bright: one lamp, another, and the one that is worst of all, behind his hand.
local SHADED = plain({
	Root = { 4, 0, 0, 0, -0.03, 0 },
	Waist = { 6, 0, 0 },
	RightHand = { 0.5, 5.15, -1.25, 1, -0.5, 0 },
	RightWrist = { 30, 0, 60 },
})
local CheckLights = clip(200, {
	{ 0, PLAIN },
	{ 18, plain({ Look = { 34, 46, 0 }, Waist = { 5, 12, 0 } }), "InOut" },
	{ 46, plain({ Look = { 34, 46, 0 }, Waist = { 5, 12, 0 } }), "Linear" },
	{ 54, plain({ Look = { 24, 40, 4 }, Waist = { 5, 12, 0 } }), "InOut" },
	{ 74, plain({ Look = { 34, -48, 0 }, Waist = { 5, -14, 0 } }), "InOut" },
	{ 100, plain({ Look = { 34, -48, 0 }, Waist = { 5, -14, 0 } }), "Linear" },
	{ 118, with(SHADED, { Look = { 44, 0, 0 } }), "InOut" },
	{ 156, with(SHADED, { Look = { 46, 6, 0 } }), "Linear" },
	{ 172, plain({ Look = { -12, 0, 0 } }), "InOut" },
	{ 180, plain({ Look = { -10, 22, 0 } }), "InOut" },
	{ 188, plain({ Look = { -10, -20, 0 } }), "InOut" },
	{ 200, PLAIN, "InOut" },
}, { Faces = { { 0, "Calm" }, { 48, "Shut" }, { 64, "Calm" }, { 158, "Shut" }, { 194, "Calm" } } })

return {
	Win = Win,
	Portrait = Portrait,
	ChairSpin = ChairSpin,
	MoveCameras = MoveCameras,
	OrangeJuice = OrangeJuice,
	CheckLights = CheckLights,
}

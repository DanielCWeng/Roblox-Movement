--!nonstrict
-- Magnus's emotes. Props, lights and sounds that go with them are in Emotes.

local Clip = require("../../../Anim/Clip")
local Posture = require("../../../Anim/Posture")
local Stand = require("./Slouch")

local clip, with = Clip.new, Posture.with
local SLOUCH = Stand.Slouch

-- Fights it, loses, covers it with the back of the hand much too late, and needs a moment afterwards.
local WIDE = with(SLOUCH, {
	Root = { 12, 8, 0, 0, -0.02, 0.1 },
	Waist = { 20, 0, 0 },
	Look = { 24, 0, 6 },
	RightHand = { 0.3, 4.1, -1.1, 0.8, -1, 0 },
	RightWrist = { 10, 0, 0 },
	LeftHand = { -1.9, 5.5, 0.3, -0.7, -0.6, 0.4 },
})
local Yawn = clip(150, {
	{ 0, SLOUCH },
	{ 20, with(SLOUCH, { Waist = { -14, -4, -6 }, Look = { -12, 6, 8 } }), "InOut" },
	{ 46, with(WIDE, { LeftHand = { -1.6, 4.4, -0.2, -0.8, -0.6, 0.4 } }), "InOut" },
	{ 60, WIDE, "Out" },
	{ 92, with(WIDE, { Waist = { 23, 0, 0 }, Look = { 27, 4, 8 } }), "Linear" },
	{ 116, with(SLOUCH, { Waist = { -16, -4, -6 }, Look = { -20, 0, 10 } }), "InOut" },
	{ 128, with(SLOUCH, { Look = { -20, -8, 10 } }), "InOut" },
	{ 150, SLOUCH, "InOut" },
}, { Faces = { { 0, "Calm" }, { 18, "Shut" }, { 44, "Shout" }, { 50, "Shut" }, { 96, "Shut" }, { 134, "Calm" } } })

-- Board Game Night: kneels at a small bright board, counts his squares, counts again, and up it goes.
local KNEELS = {
	Root = { -16, 0, 0, 0, -1.15, 0.3 },
	Waist = { -18, 0, 0 },
	Look = { -28, 0, 0 },
	LeftHand = { -0.75, 2.05, -1.1, -1, 0, 0.3 },
	RightHand = { 0.5, 1.55, -1.9, 1, -0.2, 0.2 },
	LeftFoot = { -0.65, -0.75, 0, 0, 8 },
	RightFoot = { 0.6, 0.95, 0.1, -62, -8 },
}
local FLIPS = {
	Root = { 12, 0, 0, 0, -0.1, -0.1 },
	Waist = { 18, 0, 0 },
	Look = { 14, 0, 0 },
	LeftHand = { -1.6, 5.9, -0.7, -1, -0.2, 0.2 },
	RightHand = { 1.6, 5.9, -0.7, 1, -0.2, 0.2 },
	LeftFoot = { -0.85, -0.6, 0, 0, 12 },
	RightFoot = { 0.85, 0.6, 0, 0, -16 },
}
local BoardFlip = clip(190, {
	{ 0, SLOUCH },
	{ 16, KNEELS, "InOut" },
	{ 26, with(KNEELS, { RightHand = { 0.35, 1.2, -2.2, 1, -0.2, 0.2 } }), "InOut" },
	{ 34, with(KNEELS, { RightHand = { 0.05, 1.45, -2.2, 1, -0.2, 0.2 } }), "InOut" },
	{ 42, with(KNEELS, { RightHand = { -0.2, 1.2, -2.2, 1, -0.2, 0.2 } }), "InOut" },
	{ 50, with(KNEELS, { RightHand = { -0.45, 1.45, -2.2, 1, -0.2, 0.2 } }), "InOut" },
	{ 58, with(KNEELS, { RightHand = { -0.6, 1.2, -2.2, 1, -0.2, 0.2 }, Look = { -32, 6, 0 } }), "InOut" },
	{ 84, with(KNEELS, { RightHand = { -0.6, 1.2, -2.2, 1, -0.2, 0.2 }, Look = { -34, 6, 8 } }), "Linear" },
	{ 96, with(KNEELS, { LeftHand = { -1, 1, -1.7, -1, 0, 0.3 }, RightHand = { 1, 1, -1.7, 1, 0, 0.3 } }), "InOut" },
	{
		104,
		with(KNEELS, { LeftHand = { -1, 0.9, -1.7, -1, 0, 0.3 }, RightHand = { 1, 0.9, -1.7, 1, 0, 0.3 } }),
		"Linear",
	},
	{ 111, FLIPS, "In" },
	{ 124, with(FLIPS, { Waist = { 14, 0, 0 } }), "Out" },
	{ 150, with(SLOUCH, { Look = { -4, 40, 4 } }), "InOut" },
	{ 168, with(SLOUCH, { Look = { -4, -36, 4 } }), "InOut" },
	{ 190, SLOUCH, "InOut" },
}, {
	Contact = 111,
	Faces = { { 0, "Smug" }, { 56, "Calm" }, { 66, "Shock" }, { 98, "Fierce" }, { 109, "Shout" }, { 134, "Calm" } },
})

local HUSH = with(SLOUCH, {
	Root = { -4, 6, -2, 0.1, -0.12, 0 },
	Waist = { -10, -2, -3 },
	Look = { -2, 0, 3 },
	RightHand = { 0.14, 3.86, -1.42, 0.7, -1, 0.1 },
	RightWrist = { 34, 0, 0 },
})
local Shush = clip(110, {
	{ 0, SLOUCH },
	{ 14, HUSH, "InOut" },
	{ 34, with(HUSH, { Look = { -2, 34, 3 } }), "InOut" },
	{ 44, with(HUSH, { Look = { -2, 34, 3 } }), "Linear" },
	{ 62, with(HUSH, { Look = { -2, -34, 3 } }), "InOut" },
	{ 72, with(HUSH, { Look = { -2, -34, 3 } }), "Linear" },
	{ 86, with(HUSH, { Look = { 0, 0, 3 } }), "InOut" },
	{ 110, SLOUCH, "InOut" },
}, { Faces = { { 0, "Calm" }, { 12, "Smug" }, { 90, "Calm" } } })

-- One square forward, together; one square back, together. Loops for as long as nobody wants to lose.
local STEP = 1.1
local function shuffled(z, lifted)
	local d = Stand.pocketed({ 2, 0, 0, 0, -0.08, z })
	d.Root = { 2, 0, 0, 0, -0.08, z }
	d.Waist = { -4, 0, 0 }
	d.Look = { -2, 0, 0 }
	d.LeftFoot = { -0.55, z, if lifted == "Left" then 0.5 else 0, 0, 4 }
	d.RightFoot = { 0.55, z, if lifted == "Right" then 0.5 else 0, 0, -4 }
	return d
end
local function mid(z, lifted, tilt)
	local d = shuffled(z, lifted)
	d.Root = { 2, 0, tilt, 0, 0.02, z }
	return d
end
local KingShuffle = clip(96, {
	{ 0, shuffled(0), "InOut" },
	{ 8, mid(-STEP / 2, "Left", -6), "InOut" },
	{ 16, shuffled(-STEP), "InOut" },
	{ 24, with(shuffled(-STEP), { Look = { 4, 0, 5 } }), "InOut" },
	{ 30, with(shuffled(-STEP), { Look = { -4, 0, 5 } }), "InOut" },
	{ 48, shuffled(-STEP), "InOut" },
	{ 56, mid(-STEP / 2, "Right", 6), "InOut" },
	{ 64, shuffled(0), "InOut" },
	{ 72, with(shuffled(0), { Look = { 4, 0, -5 } }), "InOut" },
	{ 78, with(shuffled(0), { Look = { -4, 0, -5 } }), "InOut" },
	{ 96, shuffled(0), "InOut" },
}, { Looped = true, Face = "Calm" })

return { Yawn = Yawn, BoardFlip = BoardFlip, Shush = Shush, KingShuffle = KingShuffle }

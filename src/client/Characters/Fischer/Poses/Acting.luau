--!nonstrict
-- Fischer in his scenes. Every gesture is small. After a win and in his emotes: Gestures.

local Clip = require("../../../Anim/Clip")
local Plain = require("./Plain")
local Posture = require("../../../Anim/Posture")
local STANDS = require("./Stands")

local clip, with = Clip.new, Posture.with

local PLAIN = Plain.Stands
local function plain(d)
	return with(PLAIN, d)
end

------------------------------------------------------------------------------------------------
-- The Empty Chair
------------------------------------------------------------------------------------------------

local WATCH = plain({
	Root = { 0, -8, 0, 0, -0.03, 0 },
	Waist = { -3, -6, 0 },
	Look = { -30, 20, 0 },
	LeftHand = { -0.1, 3.72, -1.15, -1, -0.1, 0 },
	RightHand = { 0.62, 3.4, -0.75, 1, -0.3, 0.2 },
	LeftWrist = { 0, 78, 0 },
})
local LooksAtWatch = clip(40, {
	{ 0, PLAIN },
	{ 11, WATCH, "Out" },
	{ 30, with(WATCH, { Look = { -33, 18, 0 } }), "Linear" },
	{ 40, PLAIN, "InOut" },
}, { Face = "Calm" })

-- The move itself: the watch, a look at them, and he turns his back and leaves it to the chair.
local AWAY = plain({ Root = { -2, 0, 0, 0, -0.04, 0 }, Look = { -4, 0, 0 } })
local EmptyChair = clip(75, {
	{ 0, STANDS },
	{ 10, WATCH, "Out" },
	{ 26, WATCH, "Linear" },
	{ 34, plain({ Look = { 2, 0, 0 } }), "InOut" },
	{ 40, plain({ Look = { 2, 0, 0 } }), "Linear" },
	{ 47, with(AWAY, { Spin = { 96, 0 }, Look = { -4, 168, 0 }, RightFoot = { 0.5, 0.2, 0.2, -10, -40 } }), "In" },
	{ 54, with(AWAY, { Spin = { 180, 0 }, Look = { -4, 180, 0 } }), "Out" },
	{ 75, with(AWAY, { Spin = { 180, 0 }, Look = { -6, 180, 0 } }), "Linear" },
}, { Face = "Calm" })

-- Hands behind his back.
local BEHIND = plain({
	Root = { 1, 0, 0, 0, -0.02, 0 },
	Waist = { 4, 0, 0 },
	LeftHand = { -0.22, 2.3, 0.86, -1, 0.1, 0.4 },
	RightHand = { 0.22, 2.42, 0.94, 1, 0.1, 0.4 },
})
local Waits = clip(120, {
	{ 0, BEHIND, "Spline" },
	{ 60, with(BEHIND, { Root = { 1, 0, 0, 0, -0.05, 0 } }), "Spline" },
}, { Looped = true, Face = "Calm" })
-- In somebody's back: the same, a little bent forward, and he looks down on them.
local Looms = clip(30, {
	{ 0, with(BEHIND, { Root = { -4, 0, 0, 0, -0.03, 0 }, Look = { -10, 0, 0 } }) },
	{ 30, with(BEHIND, { Root = { -7, 0, 0, 0, -0.03, -0.05 }, Look = { -14, 0, 0 } }), "Linear" },
}, { Faces = { { 0, "Shut" }, { 15, "Calm" } } })

-- In the chair: one leg over the other, one arm on the rest, two fingers at his chin.
local SITS = Plain.Sits
local THINKS = with(SITS, {
	Waist = { -10, 6, 0 },
	Look = { -3, 0, 4 },
	RightHand = { 0.42, 3.86, -1.0, 1, -0.6, 0.1 },
	RightWrist = { 24, 0, 10 },
})
local Sits = clip(120, {
	{ 0, SITS, "Spline" },
	{ 60, with(SITS, { Waist = { -3, 0, 0 } }), "Spline" },
}, { Looped = true, Face = "Calm" })
-- He sits down as if he had been there all along; then he looks up.
local Seated = clip(60, {
	{ 0, with(THINKS, { Look = { -24, 0, 4 } }) },
	{ 18, with(THINKS, { Look = { -24, 0, 4 } }), "Linear" },
	{ 28, THINKS, "InOut" },
	{ 60, with(THINKS, { Waist = { -8, 6, 0 } }), "Linear" },
}, { Faces = { { 0, "Shut" }, { 20, "Calm" } } })
local StandsUp = clip(24, {
	{ 0, SITS },
	{
		9,
		plain({
			Root = { -28, 0, 0, 0, -0.5, -0.4 },
			Waist = { -8, 0, 0 },
			LeftHand = { -1.3, 2.2, -0.3, -1, 0, 0.5 },
			RightHand = { 1.3, 2.2, -0.3, 1, 0, 0.5 },
			LeftFoot = { -0.42, -0.6, 0, 0, 6 },
			RightFoot = { 0.42, -0.7, 0, 0, -6 },
		}),
		"In",
	},
	{ 24, STANDS, "Out" },
}, { Face = "Calm" })

------------------------------------------------------------------------------------------------
-- Six-Nil
------------------------------------------------------------------------------------------------

-- One hand, flat, not even high: that's enough.
local ENOUGH = plain({
	Root = { 2, 8, 0, 0, -0.03, 0 },
	Waist = { 3, 6, 0 },
	RightHand = { 1.15, 4.05, -1.55, 1, -0.8, 0.1 },
	RightWrist = { 62, 0, 0 },
})
local Enough = clip(60, {
	{ 0, BEHIND },
	{ 6, with(BEHIND, { Look = { -8, 0, 0 } }), "InOut" },
	{ 17, ENOUGH, "Over" },
	{ 60, with(ENOUGH, { Look = { 2, 0, 0 } }), "Linear" },
}, { Faces = { { 0, "Shut" }, { 8, "Calm" } } })

local SHRUGS = plain({
	Root = { -4, 14, 0, 0, -0.08, 0 },
	Waist = { -6, 10, 0 },
	Look = { -8, 30, 0 },
	LeftHand = { -0.9, 3.0, 0.55, -1, 0.2, 0.3 },
	RightHand = { 0.5, 3.8, -1.05, 1, -0.4, 0 },
})
-- The jacket: off the shoulders, and over the back of the chair beside him.
local TakesItOff = clip(40, {
	{ 0, SHRUGS },
	{
		9,
		with(SHRUGS, { LeftHand = { -1.5, 2.5, 0.6, -1, 0.2, 0.3 }, RightHand = { 1.2, 3.0, 0.4, 1, 0, 0.3 } }),
		"In",
	},
	{
		20,
		plain({
			Root = { -8, -34, 0, 0.1, -0.12, -0.1 },
			Waist = { -6, -18, 0 },
			Look = { -12, -50, 0 },
			RightHand = { 2.1, 3.5, -0.8, 1, 0, 0 },
			LeftHand = { -0.8, 2.6, -0.4, -1, 0, 0.3 },
		}),
		"Out",
	},
	{
		40,
		plain({
			Root = { 0, -10, 0, 0, -0.03, 0 },
			Look = { 0, 10, 0 },
			LeftHand = { 0.15, 3.0, -1.1, -1, 0, 0 },
			RightHand = { 0.2, 3.3, -1.15, 1, -0.2, 0 },
		}),
		"InOut",
	},
}, { Face = "Calm" })
local Stares = clip(60, { { 0, BEHIND }, { 60, with(BEHIND, { Look = { -3, 0, 0 } }), "Linear" } }, { Face = "Calm" })

------------------------------------------------------------------------------------------------
-- Not My Board
------------------------------------------------------------------------------------------------

local ON_THE_HANDLE = plain({
	Root = { 0, -6, 0, 0, -0.03, 0 },
	Look = { -4, 0, 0 },
	RightHand = { 1.35, 3.0, -0.9, 1, 0, 0.4 },
})
local Doorway = clip(60, {
	{ 0, ON_THE_HANDLE },
	{ 26, ON_THE_HANDLE, "Linear" },
	{ 44, PLAIN, "InOut" },
	{ 60, PLAIN, "Linear" },
}, { Face = "Shut" })

local BUTTONS = plain({
	Waist = { -3, 0, 0 },
	Look = { -34, 0, 0 },
	LeftHand = { -0.2, 2.95, -1.02, -1, 0, 0.1 },
	RightHand = { 0.24, 3.0, -1.02, 1, 0, 0.1 },
})
local Buttons = clip(60, {
	{ 0, BUTTONS },
	{ 8, with(BUTTONS, { RightHand = { 0.12, 2.86, -1.1, 1, 0, 0.1 } }), "InOut" },
	{ 16, BUTTONS, "InOut" },
	{ 28, plain({ Look = { 2, 0, 0 } }), "InOut" },
	{ 60, plain({ Look = { 4, 0, 0 } }), "Linear" },
}, { Faces = { { 0, "Shut" }, { 24, "Calm" } } })

------------------------------------------------------------------------------------------------
-- Standing Ovation
------------------------------------------------------------------------------------------------

local SPEAR = plain({
	Root = { 8, -62, 0, 0, -0.45, 0.4 },
	Waist = { 8, -14, 0 },
	Look = { 4, 0, 0 },
	RightHand = { 1.1, 5.0, 1.0, 1, -0.4, 0.2 },
	LeftHand = { -0.4, 4.2, -1.9, -1, -0.2, 0 },
	LeftFoot = { -0.55, -1.3, 0, 0, 10 },
	RightFoot = { 0.6, 1.2, 0, -10, -50 },
})
local THROWN = plain({
	Root = { -22, 48, 0, 0, -0.55, -0.6 },
	Waist = { -10, 22, 0 },
	Look = { 0, 0, 0 },
	RightHand = { 0.2, 3.6, -2.7, 1, 0, 0 },
	LeftHand = { -1.3, 3.0, 0.9, -1, 0, 0.4 },
	LeftFoot = { -0.55, -1.5, 0, 0, 6 },
	RightFoot = { 0.5, 1.6, 0, -50, -20 },
})
local SpearThrow = clip(40, {
	{ 0, SPEAR },
	{ 8, with(SPEAR, { Root = { 11, -68, 0, 0, -0.5, 0.5 } }), "Out" },
	{ 14, THROWN, "In" },
	{ 40, with(THROWN, { Root = { -26, 54, 0, 0, -0.62, -0.7 } }), "Out" },
}, { Contact = 12, Face = "Fierce" })

local Nods = clip(40, {
	{ 0, plain({ Look = { 2, -8, 0 } }) },
	{ 8, plain({ Look = { 2, 0, 0 } }), "InOut" },
	{ 15, plain({ Waist = { -5, 0, 0 }, Look = { -24, 0, 0 } }), "Out" },
	{ 25, plain({ Look = { -2, 4, 0 } }), "InOut" },
	{ 40, plain({ Look = { -4, 14, 0 } }), "InOut" },
}, { Faces = { { 0, "Calm" }, { 13, "Shut" }, { 22, "Calm" } } })

return {
	EmptyChair = EmptyChair,
	LooksAtWatch = LooksAtWatch,
	Waits = Waits,
	Looms = Looms,
	Sits = Sits,
	Seated = Seated,
	StandsUp = StandsUp,
	Enough = Enough,
	TakesItOff = TakesItOff,
	Stares = Stares,
	Doorway = Doorway,
	Buttons = Buttons,
	SpearThrow = SpearThrow,
	Nods = Nods,
}

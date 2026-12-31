--!nonstrict
-- Anna in her scenes, and her mother. Where the cow stands, or where a table is, says Stage/ next door.

local Clip = require("../../../Anim/Clip")
local Posture = require("../../../Anim/Posture")

local clip, with = Clip.new, Posture.with

local STANDS = {
	Root = { 0, 0, 0, 0, -0.05, 0 },
	Waist = { 2, 0, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -1.35, 2.5, -0.1, -1, 0.1, 0.5 },
	RightHand = { 1.42, 2.55, 0.05, 1, 0.1, 0.5 },
	LeftFoot = { -0.5, -0.1, 0, 0, 10 },
	RightFoot = { 0.52, 0.12, 0, 0, -12 },
}
local function stands(d)
	return with(STANDS, d)
end

------------------------------------------------------------------------------------------------
-- At the table. Its top is three studs high and begins at z = -0.9; she sits on a stool
------------------------------------------------------------------------------------------------

local SITS = stands({
	Root = { -6, 0, 0, 0, -0.45, 0.35 },
	Waist = { -12, 0, 0 },
	Look = { -22, 0, 0 },
	LeftHand = { -0.45, 3.9, -1.05, -0.8, -0.9, 0.2 },
	LeftWrist = { 40, 0, 0 },
	RightHand = { 0.85, 3.2, -1.3, 1, -0.3, 0.3 },
	LeftFoot = { -0.5, -1.0, 0, 0, 8 },
	RightFoot = { 0.55, -0.7, 0, -14, -8 },
})
local HOVERS = with(SITS, { RightHand = { 0.35, 3.75, -1.95, 1, -0.2, 0.3 }, RightWrist = { -30, 0, 0 } })
-- Chin in one hand; the other one goes out to a piece, and thinks better of it, twice.
local Thinks = clip(90, {
	{ 0, SITS },
	{ 14, with(SITS, { Look = { -24, 6, 4 } }), "InOut" },
	{ 26, HOVERS, "InOut" },
	{ 34, with(HOVERS, { RightHand = { 0.35, 3.6, -2.0, 1, -0.2, 0.3 } }), "InOut" },
	{ 46, with(SITS, { Look = { -20, -4, -4 } }), "InOut" },
	{ 60, with(HOVERS, { RightHand = { 0.7, 3.7, -1.9, 1, -0.2, 0.3 } }), "InOut" },
	{ 72, with(SITS, { Look = { -14, -30, 0 } }), "InOut" }, -- somebody is there
	{ 90, with(SITS, { Look = { -10, -34, 4 } }), "InOut" },
}, { Faces = { { 0, "Calm" }, { 44, "Shut" }, { 58, "Calm" }, { 70, "Grin" } } })

-- Behind her on the right, somebody who only wanted to say that the buns are ready. Then she sees the board.
local COMES = stands({
	Root = { -4, 0, 0, 0.3, -0.05, 0.5 },
	Look = { -10, 16, 0 },
	LeftHand = { -0.9, 3.0, -0.6, -1, -0.4, 0.3 },
	RightHand = { 0.9, 3.0, -0.6, 1, -0.4, 0.3 },
})
local LEANS_OVER = stands({
	Root = { -26, 8, 0, 0, -0.12, 0.35 },
	Waist = { -22, 6, 0 },
	Look = { -30, 8, 0 },
	LeftHand = { -1.15, 4.3, -1.5, -1, -0.2, 0.2 }, -- on her daughter's shoulder
	RightHand = { 0.7, 3.7, -1.5, 1, 0, 0.3 },
	LeftFoot = { -0.5, -0.5, 0, 0, 8 },
	RightFoot = { 0.5, 0.5, 0, -20, -10 },
})
local LooksOver = clip(100, {
	{ 0, COMES },
	{ 18, with(COMES, { Look = { -24, 10, 0 } }), "InOut" },
	{ 38, LEANS_OVER, "InOut" },
	{ 56, with(LEANS_OVER, { Look = { -34, 2, 6 } }), "InOut" },
	{ 72, with(LEANS_OVER, { RightHand = { 0.2, 4.0, -2.4, 1, 0, 0.3 }, Look = { -30, 14, 0 } }), "InOut" },
	{ 100, with(LEANS_OVER, { RightHand = { 0.1, 3.8, -2.5, 1, 0, 0.3 }, Look = { -30, 14, 0 } }), "InOut" },
}, { Faces = { { 0, "Calm" }, { 50, "Smug" } } })

------------------------------------------------------------------------------------------------
-- Cuts
------------------------------------------------------------------------------------------------

-- Hands behind her back, all politeness: that wasn't her, that was the cow.
local POLITE = stands({
	Root = { 4, 14, 0, 0, -0.05, 0.1 },
	Waist = { 6, 4, 0 },
	Look = { 0, -14, 0 },
	LeftHand = { -0.7, 2.6, 0.75, -1, 0.3, 0 },
	RightHand = { 0.7, 2.6, 0.75, 1, 0.3, 0 },
	LeftFoot = { -0.42, 0, 0, 0, 8 },
	RightFoot = { 0.42, 0, 0, 0, -8 },
})
local NotMe = clip(90, {
	{ 0, POLITE },
	{
		26,
		with(POLITE, {
			Root = { 4, 14, 0, 0, 0.0, 0.1 },
			LeftFoot = { -0.42, 0, 0.12, -14, 8 },
			RightFoot = { 0.42, 0, 0.12, -14, -8 },
		}),
		"InOut",
	},
	{ 40, with(POLITE, { Look = { 4, -34, -6 } }), "InOut" },
	{ 64, with(POLITE, { Look = { 2, 0, 10 } }), "InOut" },
	{ 90, with(POLITE, { Look = { 2, 0, 12 } }), "InOut" },
}, { Faces = { { 0, "Calm" }, { 24, "Shut" }, { 40, "Grin" } } })

-- A hand over her eyes: quite far, that.
local AFTER = stands({
	Root = { 8, -16, 0, 0, -0.1, 0.1 },
	Waist = { 12, -8, 0 },
	Look = { 26, 0, 0 },
	LeftHand = { -0.42, 5.15, -0.95, -1, -0.1, 0.1 },
	LeftWrist = { 0, 0, -60 },
	RightHand = { 1.5, 2.7, 0.3, 1, 0.1, 0.5 },
	LeftFoot = { -0.5, -0.5, 0, 0, 6 },
	RightFoot = { 0.6, 0.6, 0, -16, -24 },
})
local LooksAfter = clip(60, {
	{ 0, with(AFTER, { LeftHand = { -1.2, 3.6, -0.9, -1, -0.4, 0.2 } }) },
	{ 12, AFTER, "Out" },
	{ 36, with(AFTER, { Look = { 30, 0, 6 } }), "InOut" },
	{ 60, with(AFTER, { Look = { 22, 0, -4 } }), "InOut" },
}, { Faces = { { 0, "Shock" }, { 22, "Grin" } } })

-- Hi! And then somebody else says hi, right into the camera.
local HI = stands({
	Root = { -2, 6, 3, 0, -0.04, 0 },
	Look = { 2, 0, 6 },
	LeftHand = { -1.55, 6.0, -0.75, -1, -0.5, 0.2 },
	LeftWrist = { 0, 0, 16 },
})
local LAUGHS = stands({
	Root = { 6, 16, 8, -0.35, -0.08, 0.15 },
	Waist = { 8, 0, 4 },
	Look = { 6, -26, 8 },
	LeftHand = { -0.3, 4.3, -1.0, -1, -0.6, 0.2 },
	RightHand = { 1.9, 4.9, -1.2, 1, -0.5, 0.2 },
	RightWrist = { 50, 0, 0 },
	LeftFoot = { -0.9, 0, 0, 0, 14 },
	RightFoot = { 0.4, 0.1, 0.1, -14, -6 },
})
local Hello = clip(100, {
	{ 0, with(HI, { LeftHand = { -1.4, 4.6, -1.0, -1, -0.5, 0.2 } }) },
	{ 8, with(HI, { LeftWrist = { 0, 0, -26 } }), "Out" },
	{ 16, with(HI, { LeftWrist = { 0, 0, 30 }, LeftHand = { -1.8, 6.0, -0.75, -1, -0.5, 0.2 } }), "InOut" },
	{ 24, with(HI, { LeftWrist = { 0, 0, -26 } }), "InOut" },
	{ 32, with(HI, { LeftWrist = { 0, 0, 30 }, LeftHand = { -1.8, 6.0, -0.75, -1, -0.5, 0.2 } }), "InOut" },
	{ 44, with(HI, { Look = { 0, -40, 0 } }), "InOut" },
	{ 58, LAUGHS, "Over" },
	{ 78, with(LAUGHS, { Root = { 9, 16, 8, -0.35, -0.02, 0.15 } }), "InOut" },
	{ 100, LAUGHS, "InOut" },
}, { Faces = { { 0, "Grin" }, { 44, "Shock" }, { 56, "Shut" }, { 70, "Grin" } } })

-- Her hand still holds the other one's. The rest of them isn't to be seen any more.
local HOLDS = stands({
	Root = { -6, 8, 0, 0, -0.14, 0 },
	Waist = { -8, 10, 0 },
	Look = { -14, 0, 0 },
	RightHand = { 0.1, 3.0, -1.55, 0.8, -0.7, 0.2 },
	LeftFoot = { -0.5, 0.35, 0, 0, 14 },
	RightFoot = { 0.5, -0.35, 0, 0, -4 },
})
local OhNo = clip(120, {
	{ 0, HOLDS },
	{ 14, with(HOLDS, { Look = { 8, 0, 0 } }), "InOut" },
	{
		20,
		with(HOLDS, {
			Root = { 6, 8, 0, 0, 0.12, 0.3 },
			Look = { 0, 0, 0 },
			LeftHand = { -1.8, 4.6, -0.9, -1, 0, 0.2 },
			RightHand = { 0.7, 3.6, -1.4, 1, -0.4, 0.2 },
		}),
		"Out",
	},
	{ 34, with(HOLDS, { Look = { -16, 0, 0 }, LeftHand = { -0.24, 4.55, -0.95, -1, -0.6, 0.1 } }), "InOut" },
	{
		62,
		with(HOLDS, {
			Look = { -18, 0, 8 },
			LeftHand = { -0.24, 4.55, -0.95, -1, -0.6, 0.1 },
			RightHand = { 0.1, 2.7, -1.6, 0.8, -0.7, 0.2 },
		}),
		"InOut",
	},
	{
		74,
		with(HOLDS, {
			Look = { -18, 0, 8 },
			LeftHand = { -0.24, 4.55, -0.95, -1, -0.6, 0.1 },
			RightHand = { 0.1, 3.1, -1.6, 0.8, -0.7, 0.2 },
		}),
		"InOut",
	},
	{
		86,
		with(HOLDS, {
			Look = { -18, 0, 8 },
			LeftHand = { -0.24, 4.55, -0.95, -1, -0.6, 0.1 },
			RightHand = { 0.1, 2.7, -1.6, 0.8, -0.7, 0.2 },
		}),
		"InOut",
	},
	{ 120, with(HOLDS, { Look = { -10, 0, 4 } }), "InOut" },
}, { Faces = { { 0, "Grin" }, { 17, "Shock" }, { 60, "Shut" }, { 84, "Grin" } } })

return {
	Thinks = Thinks,
	LooksOver = LooksOver,
	NotMe = NotMe,
	LooksAfter = LooksAfter,
	Hello = Hello,
	OhNo = OhNo,
}

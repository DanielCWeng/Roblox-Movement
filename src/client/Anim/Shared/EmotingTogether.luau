--!nonstrict
-- Shared poses: the curtain call, and what the second person does in a character's emotes for two. Owner: MODES.

local Clip = require("../Clip")
local Posture = require("../Posture")

local clip = Clip.new
local with = Posture.with

local STAND = {
	Root = { 0, 0, 0, 0, -0.03, 0 },
	Waist = { 2, 0, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -1.2, 2.3, -0.15 },
	RightHand = { 1.2, 2.3, -0.15 },
	LeftFoot = { -0.55, 0, 0, 0, 8 },
	RightFoot = { 0.55, 0, 0, 0, -8 },
}

local HANDS = with(STAND, { LeftHand = { -1.62, 2.9, -0.1, -0.3, -1, 0 }, RightHand = { 1.62, 2.9, -0.1, 0.3, -1, 0 } })
local TOGETHER = with(HANDS, {
	Root = { -38, 0, 0, 0, -0.12, 0.45 },
	Waist = { -24, 0, 0 },
	Look = { -50, 0, 0 },
	LeftHand = { -1.62, 1.9, -0.5, -0.3, 1, 0.4 },
	RightHand = { 1.62, 1.9, -0.5, 0.3, 1, 0.4 },
})
-- Hand in hand, up, and down, twice.
local TrioBow = clip(190, {
	{ 0, STAND },
	{ 16, HANDS, "Out" },
	{
		34,
		with(HANDS, {
			Waist = { 10, 0, 0 },
			Look = { 12, 0, 0 },
			LeftHand = { -1.62, 5.1, -0.2, -1, 0, 0.3 },
			RightHand = { 1.62, 5.1, -0.2, 1, 0, 0.3 },
		}),
		"Out",
	},
	{ 58, TOGETHER, "InOut" },
	{ 80, TOGETHER },
	{
		104,
		with(HANDS, {
			Waist = { 10, 0, 0 },
			Look = { 12, 0, 0 },
			LeftHand = { -1.62, 5.1, -0.2, -1, 0, 0.3 },
			RightHand = { 1.62, 5.1, -0.2, 1, 0, 0.3 },
		}),
		"InOut",
	},
	{ 128, TOGETHER, "InOut" },
	{ 150, TOGETHER },
	{ 190, STAND, "InOut" },
}, { Face = "Grin" })

-- Opposite Magnus in his King Shuffle: back when he comes, forward when he goes, on the same beats as his.
local STEP = 1.1
local function stepped(z: number, look: { number })
	return with(STAND, {
		Root = { 0, 0, 0, 0, -0.05, z },
		Look = look,
		LeftHand = { -1.2, 2.3, z - 0.15 },
		RightHand = { 1.2, 2.3, z - 0.15 },
		LeftFoot = { -0.5, z, 0, 0, 8 },
		RightFoot = { 0.5, z, 0, 0, -8 },
	})
end
local function crossing(z: number, side: number)
	local pose = stepped(z, { 0, 0, 0 })
	pose.Root = { 0, 0, side * 4, 0, 0.08, z }
	pose.LeftFoot = { -0.5, z + (if side < 0 then 0.3 else -0.3), if side < 0 then 0.35 else 0, 0, 8 }
	pose.RightFoot = { 0.5, z + (if side < 0 then -0.3 else 0.3), if side < 0 then 0 else 0.35, 0, -8 }
	return pose
end
local Shuffle = clip(96, {
	{ 0, stepped(0, { 0, 0, 0 }), "InOut" },
	{ 8, crossing(STEP / 2, 1), "InOut" },
	{ 16, stepped(STEP, { 0, 0, 0 }), "InOut" },
	{ 30, stepped(STEP, { 4, 0, -6 }), "InOut" },
	{ 48, stepped(STEP, { 0, 0, 0 }), "InOut" },
	{ 56, crossing(STEP / 2, -1), "InOut" },
	{ 64, stepped(0, { 0, 0, 0 }), "InOut" },
	{ 78, stepped(0, { 4, 0, 6 }), "InOut" },
	{ 96, stepped(0, { 0, 0, 0 }), "InOut" },
}, { Looped = true, Face = "Calm" })

-- Opposite Witty's present: curious, startled, and then very careful with a knight on the head.
local CURIOUS = with(STAND, {
	Root = { -8, 0, 0, 0, -0.08, 0 },
	Look = { -14, 0, 8 },
	LeftHand = { -0.3, 3.1, -0.8, -1, -0.5, 0.2 },
	RightHand = { 0.3, 3.1, -0.8, 1, -0.5, 0.2 },
})
local BALANCES = with(STAND, {
	Root = { 0, 0, 0, 0, -0.2, 0 },
	LeftHand = { -1.9, 3.5, -0.2, -0.3, -1, 0.2 },
	RightHand = { 1.9, 3.5, -0.2, 0.3, -1, 0.2 },
})
local Receive = clip(170, {
	{ 0, STAND },
	{ 20, CURIOUS, "InOut" },
	{ 60, with(CURIOUS, { Look = { -16, 0, -8 } }), "InOut" },
	{
		68,
		with(STAND, {
			Root = { 12, 0, 0, 0, -0.1, 0.3 },
			Look = { 8, 0, 0 },
			LeftHand = { -1.3, 4.9, -0.6, -1, -0.4, 0 },
			RightHand = { 1.3, 4.9, -0.6, 1, -0.4, 0 },
		}),
		"Over",
	},
	{ 92, with(BALANCES, { Look = { 22, 0, 0 } }), "InOut" },
	{ 114, with(BALANCES, { Root = { 0, 0, 0, 0, -0.35, 0 } }), "In" },
	{ 128, with(BALANCES, { Root = { 0, 0, 4, 0.08, -0.2, 0 } }), "InOut" },
	{ 144, with(BALANCES, { Root = { 0, 0, -4, -0.08, -0.2, 0 } }), "InOut" },
	{ 170, STAND, "InOut" },
}, { Faces = { { 0, "Calm" }, { 64, "Shock" }, { 112, "Grin" } } })

-- Opposite Niemann's autograph: waits, takes it, reads it, holds it to the heart.
local Take = clip(200, {
	{ 0, STAND },
	{ 30, CURIOUS, "InOut" },
	{ 90, with(CURIOUS, { Look = { -4, 0, -6 } }), "InOut" },
	{
		112,
		with(STAND, {
			Waist = { -8, 0, 0 },
			Look = { -8, 0, 0 },
			LeftHand = { -0.35, 3.4, -1.45, -1, -0.5, 0.2 },
			RightHand = { 0.35, 3.4, -1.45, 1, -0.5, 0.2 },
		}),
		"Out",
	},
	{ 150, with(CURIOUS, { Look = { -26, 0, 0 } }), "InOut" },
	{
		176,
		with(STAND, {
			Waist = { 6, 0, 0 },
			Look = { 14, 0, 8 },
			LeftHand = { -0.15, 3.25, -0.72, -1, -0.4, 0.2 },
			RightHand = { 0.15, 3.35, -0.78, 1, -0.4, 0.2 },
		}),
		"InOut",
	},
	{ 200, STAND, "InOut" },
}, { Faces = { { 0, "Calm" }, { 100, "Shock" }, { 150, "Grin" } } })

return { EmoteTrioBow = TrioBow, EmoteShuffle = Shuffle, EmoteReceive = Receive, EmoteTake = Take }

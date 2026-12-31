--!nonstrict
-- The Pigeon's four emotes. What it holds and sits on is in Characters/Pigeon/Emotes; the frames have to match.

local Posture = require("../../../Anim/Posture")
local READY = require("./Ready")
local Steady = require("./Steady")

local clip, with = Steady.clip, Posture.with

------------------------------------------------------------------------------------------------
-- Steady (240, looped): the body goes round and round and up and down. The head has no idea
------------------------------------------------------------------------------------------------

local keys = {}
for i = 0, 16 do
	local a = i / 16 * math.pi * 4
	local big = 0.5 - 0.5 * math.cos(i / 16 * math.pi * 2)
	local x, z, y = math.sin(a) * 0.5 * big, math.cos(a) * 0.42 * big, -0.3 - 0.28 * math.sin(a * 1.5) * big
	table.insert(keys, {
		i * 15,
		with(READY, {
			Root = { -20 + math.cos(a) * 20 * big, math.sin(a) * 22 * big, math.sin(a) * -20 * big, x, y, z },
			Waist = { 10, -math.sin(a) * 14 * big, 0 },
			Look = { 0, 0, 0 },
		}),
		"Spline",
	})
end
local SteadyHead = Steady.hold(clip(240, keys, { Looped = true, Face = "Calm" }), Vector3.new(0, 0.72, -0.35))

------------------------------------------------------------------------------------------------
-- On the Egg (240, looped): sits down on a king, wriggles until it is comfortable, and is offended by every look
------------------------------------------------------------------------------------------------

local SITS = with(READY, {
	Root = { -12, 0, 0, 0, -0.72, 0 },
	Waist = { 8, 0, 0 },
	Look = { 0, 40, 0 },
	LeftArm = { -10, 0, -22, 26 },
	RightArm = { -10, 0, 22, 26 },
	LeftFoot = { -0.72, -0.5, 0, 0, 24 },
	RightFoot = { 0.72, -0.5, 0, 0, -24 },
	Neck = { 0, -0.25, 0 },
})
local function wriggle(roll: number)
	return with(SITS, { Root = { -12, roll * 0.6, roll, 0, -0.74, 0 }, Look = { 0, 40, 0 } })
end
local Brood = clip(
	240,
	{
		{ 0, SITS },
		{ 10, wriggle(9), "InOut" },
		{ 18, wriggle(-9), "InOut" },
		{ 26, wriggle(7), "InOut" },
		{ 34, SITS, "InOut" },
		{ 80, with(SITS, { Look = { -4, 40, 0 }, Neck = { 0, -0.36, 0 } }), "InOut" }, -- nearly asleep
		{ 84, with(SITS, { Look = { 6, -44, 0 }, Neck = { 0, 0.3, 0 } }), "Out" }, -- who is there?
		{ 122, with(SITS, { Look = { 6, -44, 0 }, Neck = { 0, 0.3, 0 } }), "Linear" },
		{
			130,
			with(SITS, { Root = { -30, 0, 0, 0, -0.5, 0.2 }, Look = { -84, 0, 0 }, Neck = { 0, 0.4, 0 } }),
			"InOut",
		}, -- still there
		{
			168,
			with(SITS, { Root = { -30, 0, 0, 0, -0.5, 0.2 }, Look = { -84, 0, 14 }, Neck = { 0, 0.4, 0 } }),
			"InOut",
		},
		{ 184, wriggle(6), "InOut" },
		{ 194, wriggle(-6), "InOut" },
		{ 206, SITS, "InOut" },
		{ 240, SITS, "Linear" },
	},
	{
		Looped = true,
		Faces = { { 0, "Calm" }, { 50, "Shut" }, { 84, "Fierce" }, { 126, "Calm" }, { 200, "Shut" }, { 214, "Calm" } },
	}
)

------------------------------------------------------------------------------------------------
-- The Contract (330): the paper off its foot (40), every line of it (60 to 200), and down (220)
------------------------------------------------------------------------------------------------

local LIFTS = with(READY, {
	Root = { -44, 0, -6, -0.35, -0.3, 0.3 },
	Waist = { -10, 0, 0 },
	Look = { -70, -20, 0 },
	RightLeg = { 74, 0, 6, -60, 10 },
	LeftFoot = { -0.3, 0, 0, 0, 14 },
	RightArm = { 60, 0, 6, 20 },
	RightWrist = { 0, 0, 0 },
	Neck = { 0, 0.5, 0 },
})
local READS = with(READY, {
	Root = { -6, 0, 0, 0, -0.1, 0.1 },
	Waist = { 10, 0, 0 },
	Look = { -16, -24, 0 },
	RightHand = { 0.5, 3.9, -1.75, 1, -0.5, 0.2 },
	RightWrist = { 0, 0, 0 },
})
local reads = {
	{ 0, READY },
	{ 24, LIFTS, "InOut" },
	{ 40, with(LIFTS, { Neck = { 0, 0.6, 0 } }), "InOut" },
	{ 60, READS, "InOut" },
}
for line = 0, 3 do -- along every line in small jerks, and back to the start of the next one
	local from = 64 + line * 34
	for word = 0, 3 do
		table.insert(reads, { from + word * 7, with(READS, { Look = { -10 - line * 5, 26 - word * 16, 0 } }), "Out" })
		table.insert(
			reads,
			{ from + word * 7 + 4, with(READS, { Look = { -10 - line * 5, 26 - word * 16, 0 } }), "Linear" }
		)
	end
end
for _, key in
	{
		{ 204, with(READS, { Look = { 0, 0, 0 }, Neck = { 0, 0.2, 0 } }), "Out" },
		{ 214, with(READS, { Look = { 0, 0, 0 }, Neck = { 0, 0.2, 0 } }), "Linear" },
		{
			220,
			with(
				READS,
				{ Look = { -20, 0, 0 }, Neck = { 0, 0.1, -0.4 }, RightHand = { 0.2, 4.1, -1.5, 1, -0.5, 0.2 } }
			),
			"In",
		},
		{ 232, with(READY, { Look = { 30, 0, 0 }, Neck = { 0, 0.4, 0 } }), "InOut" },
		{ 244, with(READY, { Look = { 44, 0, 0 }, Neck = { 0, 0.5, 0 } }), "InOut" },
		{ 254, with(READY, { Look = { 4, 0, 0 }, Neck = { 0, -0.2, 0 } }), "In" }, -- down it goes
		{ 280, with(READY, { Look = { 0, 0, 0 } }), "InOut" },
		{ 330, READY, "InOut" },
	}
do
	table.insert(reads, key)
end
local PaperTrail = clip(330, reads, {
	Faces = {
		{ 0, "Calm" },
		{ 60, "Thin" },
		{ 200, "Shock" },
		{ 217, "Shout" },
		{ 224, "Mutter" },
		{ 246, "Shut" },
		{ 262, "Smug" },
	},
})

------------------------------------------------------------------------------------------------
-- Speech (240, looped): twice round itself, bowing, breast like a balloon
------------------------------------------------------------------------------------------------

local speech = {}
for i = 0, 16 do
	local up = i % 2 == 0
	table.insert(speech, {
		i * 15,
		with(READY, {
			Root = { if up then 6 else -34, 0, 0, 0, if up then -0.06 else -0.34, if up then 0 else -0.1 },
			Waist = { if up then 24 else 8, 0, 0 },
			Look = { if up then 20 else -14, 0, 0 },
			LeftArm = { -20, 0, if up then -40 else -14, 24 },
			RightArm = { -20, 0, if up then 40 else 14, 24 },
			LeftFoot = { -0.5, if i % 4 == 0 then -0.3 else 0.1, if i % 4 == 1 then 0.3 else 0, 0, 14 },
			RightFoot = { 0.5, if i % 4 == 2 then -0.3 else 0.1, if i % 4 == 3 then 0.3 else 0, 0, -14 },
			Neck = { 0, if up then 0.35 else -0.1, if up then 0 else -0.25 },
			Spin = { i * 45, 0 },
		}),
		"InOut",
	})
end
local BigCoo = clip(240, speech, {
	Looped = true,
	Faces = {
		{ 0, "Shout" },
		{ 15, "Shut" },
		{ 30, "Shout" },
		{ 45, "Shut" },
		{ 60, "Grin" },
		{ 90, "Shout" },
		{ 105, "Shut" },
		{ 120, "Shout" },
		{ 135, "Shut" },
		{ 150, "Smug" },
		{ 195, "Shout" },
	},
})

return { SteadyHead = SteadyHead, Brood = Brood, PaperTrail = PaperTrail, BigCoo = BigCoo }

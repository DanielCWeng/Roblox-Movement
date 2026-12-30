--!nonstrict
-- Shared poses: the emotes that belong to nobody. Owner: MODES. Those for several people: EmotingTogether.
-- Props, sounds and which emote plays which pose: client/Modes/SharedEmotes.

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

------------------------------------------------------------------------------------------------
-- Hello, thank you, well played
------------------------------------------------------------------------------------------------

local function waving(x: number, tilt: number)
	return with(STAND, {
		Root = { 0, -4, tilt / 3, 0.08, -0.03, 0 },
		Waist = { 3, -6, -tilt / 2 },
		Look = { 3, 0, tilt },
		RightHand = { x, 5.15, -0.25, 1, -0.7, 0.1 },
		RightWrist = { 0, 0, (x - 1.8) * -40 },
	})
end

local Wave = clip(100, {
	{ 0, STAND },
	{ 12, waving(2.2, 8), "Over" },
	{ 24, waving(1.4, 5), "InOut" },
	{ 36, waving(2.2, 9), "InOut" },
	{ 48, waving(1.4, 5), "InOut" },
	{ 60, waving(2.2, 9), "InOut" },
	{ 72, waving(1.7, 6), "InOut" },
	{ 100, STAND, "InOut" },
}, { Faces = { { 0, "Calm" }, { 8, "Grin" } } })

local Bow = clip(110, {
	{ 0, STAND },
	{
		14,
		with(
			STAND,
			{ Waist = { 8, 0, 0 }, RightHand = { 1.7, 3.4, -0.5 }, LeftHand = { -0.7, 2.8, 0.75, -1, 0, 0.6 } }
		),
		"Out",
	},
	{
		38,
		with(STAND, {
			Root = { -32, 0, 0, 0, -0.1, 0.35 },
			Waist = { -26, 0, 0 },
			Look = { -52, 0, 0 },
			RightHand = { -0.25, 2.75, -1.35, 0.9, 0, 0.2 },
			LeftHand = { -0.6, 3.1, 0.5, -1, 0.2, 0.6 },
			LeftFoot = { -0.4, 0.55, 0, -14, 16 },
			RightFoot = { 0.45, -0.25, 0, 0, -6 },
		}),
		"InOut",
	},
	{
		66,
		with(STAND, {
			Root = { -34, 0, 0, 0, -0.12, 0.36 },
			Waist = { -27, 0, 0 },
			Look = { -56, 0, 0 },
			RightHand = { -0.25, 2.7, -1.38, 0.9, 0, 0.2 },
			LeftHand = { -0.6, 3.05, 0.5, -1, 0.2, 0.6 },
			LeftFoot = { -0.4, 0.55, 0, -14, 16 },
			RightFoot = { 0.45, -0.25, 0, 0, -6 },
		}),
	},
	{ 110, STAND, "InOut" },
}, { Face = "Calm" })

local OPEN = with(STAND, {
	Waist = { 0, 0, 0 },
	Look = { -4, 0, 4 },
	LeftHand = { -0.55, 3.55, -1.15, -1, -0.5, 0.2 },
	RightHand = { 0.6, 3.75, -1.1, 1, -0.5, 0.2 },
	LeftWrist = { 0, 0, -20 },
	RightWrist = { 0, 0, 20 },
})
local SHUT = with(OPEN, {
	Look = { -7, 0, 4 },
	LeftHand = { -0.13, 3.6, -1.3, -1, -0.5, 0.2 },
	RightHand = { 0.13, 3.66, -1.3, 1, -0.5, 0.2 },
})
-- Three. Then he looks whether that was enough.
local Clap = clip(104, {
	{ 0, STAND },
	{ 14, OPEN, "Out" },
	{ 20, SHUT, "In" },
	{ 34, OPEN, "Out" },
	{ 40, SHUT, "In" },
	{ 54, OPEN, "Out" },
	{ 60, SHUT, "In" },
	{ 80, with(SHUT, { Look = { 2, 0, -3 } }), "InOut" },
	{ 104, STAND, "InOut" },
}, { Face = "Calm" })

------------------------------------------------------------------------------------------------
-- The handshake
------------------------------------------------------------------------------------------------

local OFFERED = with(STAND, {
	Root = { -6, 10, 0, 0, -0.06, -0.05 },
	Waist = { -4, 22, 0 },
	Look = { 0, 0, 0 },
	RightHand = { 0.12, 3.1, -1.5, 0.8, -0.7, 0.2 },
	LeftFoot = { -0.5, 0.35, 0, 0, 14 },
	RightFoot = { 0.5, -0.35, 0, 0, -4 },
})
local Offer = clip(150, {
	{ 0, OFFERED, "Spline" },
	{ 50, with(OFFERED, { RightHand = { 0.12, 3.2, -1.52, 0.8, -0.7, 0.2 }, Look = { 0, 14, 5 } }), "Spline" },
	{ 100, with(OFFERED, { RightHand = { 0.14, 3.08, -1.48, 0.8, -0.7, 0.2 }, Look = { 2, -12, -4 } }), "Spline" },
}, { Looped = true, Face = "Calm" })

local function shaken(y: number, nod: number)
	return with(OFFERED, { RightHand = { 0, y, -1.5, 0.8, -0.7, 0.2 }, Look = { nod, 0, 0 } })
end
local Shake = clip(120, {
	{ 0, STAND },
	{ 16, shaken(3.15, 0), "Out" },
	{ 26, shaken(3.45, 3), "InOut" },
	{ 36, shaken(2.8, -5), "InOut" },
	{ 46, shaken(3.4, 2), "InOut" },
	{ 56, shaken(2.85, -5), "InOut" },
	{ 66, shaken(3.3, 0), "InOut" },
	{ 92, shaken(3.1, -3), "InOut" },
	{ 120, STAND, "InOut" },
}, { Face = "Calm" })

------------------------------------------------------------------------------------------------
-- For Pawns
------------------------------------------------------------------------------------------------

-- The king stands on the floor in front, a little to the right: SharedEmotes puts it there.
local REACHES = with(STAND, {
	Root = { -30, 8, 0, 0, -0.62, 0.35 },
	Waist = { -26, 14, 0 },
	Look = { -46, -6, 0 },
	RightHand = { 0.45, 1.75, -1.75, 0.9, 0.2, 0.4 },
	LeftHand = { -0.75, 1.9, -0.75, -0.8, 0.2, 0.4 },
	LeftFoot = { -0.55, 0.65, 0, -24, 14 },
	RightFoot = { 0.6, -0.35, 0, 0, -6 },
})
local Resign = clip(200, {
	{ 0, STAND },
	{ 26, with(STAND, { Waist = { -6, 0, 0 }, Look = { -24, -6, 6 } }), "InOut" },
	{ 46, REACHES, "InOut" },
	{ 54, with(REACHES, { RightHand = { 0.45, 1.6, -2, 0.9, 0.2, 0.4 } }), "In" },
	{ 76, with(STAND, { Root = { 4, 0, 0, 0, -0.03, 0 }, Look = { -20, -4, 0 } }), "InOut" },
	{
		96, -- a shrug
		with(STAND, {
			Root = { 4, 0, 0, 0, -0.03, 0 },
			Look = { -6, -4, 12 },
			LeftHand = { -1.55, 3.2, -0.6, -0.5, -1, 0.2 },
			RightHand = { 1.55, 3.2, -0.6, 0.5, -1, 0.2 },
			LeftWrist = { 0, 0, -60 },
			RightWrist = { 0, 0, 60 },
		}),
		"Over",
	},
	{ 122, with(STAND, { Look = { -22, -5, 0 } }), "InOut" },
	{ 146, with(REACHES, { RightHand = { 0.45, 0.85, -2.1, 0.9, 0.2, 0.4 } }), "InOut" },
	{ 162, REACHES, "InOut" },
	{ 200, STAND, "InOut" },
}, { Faces = { { 0, "Shut" }, { 58, "Calm" }, { 150, "Shut" }, { 176, "Calm" } } })

-- On a chair that isn't there.
local SITS = {
	Root = { 2, 0, 0, 0, -0.86, 0.4 },
	Waist = { -20, -6, 0 },
	Look = { -10, 0, 6 },
	RightHand = { 0.3, 3.05, -1.2, 0.4, -1, -0.1 },
	RightWrist = { 40, 0, 0 },
	LeftHand = { -0.45, 1.75, -0.75, -1, 0, 0.3 },
	LeftFoot = { -0.5, -0.85, 0, 0, 10 },
	RightFoot = { 0.5, -0.65, 0, 0, -6 },
}
local Think = clip(240, {
	{ 0, SITS, "Spline" },
	{ 60, with(SITS, { Root = { 2, 0, 0, 0, -0.9, 0.4 }, Look = { -14, 8, 4 } }), "Spline" },
	{ 120, with(SITS, { Look = { 6, 14, 10 }, Waist = { -16, -6, 0 } }), "Spline" },
	{ 180, with(SITS, { Root = { 2, 0, 0, 0, -0.9, 0.4 }, Look = { -12, -10, 4 } }), "Spline" },
}, { Looped = true, Face = "Shut" })

local SIGN = with(STAND, {
	Waist = { 6, 0, 0 },
	LeftHand = { -0.42, 3.3, -0.95, -1, -0.6, 0.2 },
	RightHand = { 0.42, 3.3, -0.95, 1, -0.6, 0.2 },
})
local function lifted(up: number, look: { number }, turn: number)
	return with(SIGN, {
		Root = { 0, turn, 0, 0, -0.03, 0 },
		Look = look,
		LeftHand = { -0.42, 3.3 + up, -0.95, -1, -0.6, 0.2 },
		RightHand = { 0.42, 3.3 + up, -0.95, 1, -0.6, 0.2 },
	})
end
local DrawOffer = clip(200, {
	{ 0, lifted(0, { 0, 0, 0 }, 0), "InOut" },
	{ 24, lifted(1, { 4, 24, 0 }, 18), "Over" },
	{ 64, lifted(0.9, { 4, 26, 6 }, 20), "InOut" },
	{ 88, lifted(1, { 4, -24, 0 }, -18), "InOut" },
	{ 128, lifted(0.9, { 4, -26, -6 }, -20), "InOut" },
	{ 160, lifted(-0.1, { -26, 0, 0 }, 0), "InOut" },
	{ 184, lifted(-0.15, { -30, 0, 4 }, 0), "InOut" },
	{ 200, lifted(0, { 0, 0, 0 }, 0), "InOut" },
}, { Looped = true, Faces = { { 0, "Grin" }, { 150, "Hurt" }, { 192, "Grin" } } })

local MUNCHES = with(STAND, {
	Root = { 0, 0, 0, 0, -0.05, 0 },
	Waist = { 4, 0, 0 },
	LeftHand = { -0.35, 3.05, -0.9, -1, -0.4, 0.3 },
	RightHand = { 0.05, 3.6, -0.95, 1, -0.3, 0.2 },
	LeftFoot = { -0.6, 0.1, 0, 0, 14 },
	RightFoot = { 0.6, -0.1, 0, 0, -10 },
})
local EATS = with(MUNCHES, { RightHand = { 0.22, 4.2, -0.85, 1, -0.6, 0.2 }, Look = { 4, 0, 0 } })
local Spectator = clip(160, {
	{ 0, MUNCHES, "InOut" },
	{ 18, EATS, "InOut" },
	{ 30, with(EATS, { Look = { 0, 6, 0 } }), "InOut" },
	{ 48, with(MUNCHES, { Look = { 0, 16, 0 } }), "InOut" },
	{ 66, with(EATS, { Look = { 2, 14, 0 } }), "InOut" },
	{ 96, with(MUNCHES, { Look = { 0, -18, 0 }, Root = { -5, 0, 0, 0, -0.05, 0 } }), "InOut" },
	{ 126, with(MUNCHES, { Look = { 4, -18, 6 }, Root = { -7, 0, 0, 0, -0.05, 0 } }), "InOut" },
	{ 160, MUNCHES, "InOut" },
}, { Looped = true, Faces = { { 0, "Grin" }, { 96, "Shock" }, { 134, "Grin" } } })

-- Arms in, straight as a plank: the body disappears inside the piece.
local Statue = clip(120, {
	{
		0,
		with(STAND, {
			LeftHand = { -0.95, 2.1, 0 },
			RightHand = { 0.95, 2.1, 0 },
			LeftFoot = { -0.3, 0, 0, 0, 0 },
			RightFoot = { 0.3, 0, 0, 0, 0 },
		}),
	},
}, { Looped = true, Face = "Calm" })

------------------------------------------------------------------------------------------------
-- The Caro-Can-Can
------------------------------------------------------------------------------------------------

local AKIMBO = with(STAND, {
	Waist = { 8, 0, 0 },
	LeftHand = { -0.95, 2.85, -0.1, -1, 0, 0.5 },
	RightHand = { 0.95, 2.85, -0.1, 1, 0, 0.5 },
})
-- up: which leg. A bent knee, a kick, and a hop in between.
local function knee(side: number)
	local pose = with(AKIMBO, { Root = { 2, side * -8, 0, 0, 0.14, 0 }, Look = { 2, 0, side * 6 } })
	local up, down = { 0.45 * side, -0.62, 1.35, 20, 0 }, { -0.42 * side, 0, 0.12, -30, 0 }
	pose.RightFoot, pose.LeftFoot = if side > 0 then up else down, if side > 0 then down else up
	return pose
end
local function kick(side: number)
	local pose = with(AKIMBO, { Root = { 12, side * -6, 0, 0, 0.02, 0 }, Look = { 0, 0, side * -8 } })
	local up, down = { 0.45 * side, -1.75, 2.5, 60, 0 }, { -0.42 * side, 0.1, 0, 0, 0 }
	pose.RightFoot, pose.LeftFoot = if side > 0 then up else down, if side > 0 then down else up
	return pose
end
local LOW = with(AKIMBO, { Root = { 0, 0, 0, 0, -0.2, 0 } })
local CanCan = clip(112, {
	{ 0, LOW, "InOut" },
	{ 8, knee(1), "Out" },
	{ 16, LOW, "In" },
	{ 24, kick(1), "Out" },
	{ 32, LOW, "In" },
	{ 40, knee(-1), "Out" },
	{ 48, LOW, "In" },
	{ 56, kick(-1), "Out" },
	{ 64, LOW, "In" },
	{ 72, kick(1), "Out" },
	{ 80, LOW, "In" },
	{ 88, kick(-1), "Out" },
	{ 96, LOW, "In" },
	{ 104, with(AKIMBO, { Root = { 0, 0, 0, 0, 0.12, 0 }, Look = { 6, 0, 0 } }), "Out" },
	{ 112, LOW, "In" },
}, { Looped = true, Face = "Grin" })

return {
	EmoteWave = Wave,
	EmoteBow = Bow,
	EmoteClap = Clap,
	EmoteOffer = Offer,
	EmoteShake = Shake,
	EmoteResign = Resign,
	EmoteThink = Think,
	EmoteDrawOffer = DrawOffer,
	EmoteSpectator = Spectator,
	EmoteStatue = Statue,
	EmoteCanCan = CanCan,
}

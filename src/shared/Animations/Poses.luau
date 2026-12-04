--!strict
--[[
	Poses: the key poses every generated animation is built from.

	These are animation assets, not gameplay tunables: changing them changes how a move LOOKS, never its
	timing (timing always comes from the frame data in Config). See KeyframeSampler for the axis conventions.
	Each joint entry is { rx, ry, rz, px, py, pz } (degrees, studs).
	Pure data.
]]

local P = {}

-- Fighting stance: fists up, knees soft, left side slightly forward.
P.Stance = {
	Root = { 0, -10, 0, 0, -0.25, 0 },
	Waist = { -4, 10, 0 },
	Neck = { 2, -8, 0 },
	LeftShoulder = { 60, 0, -12 },
	LeftElbow = { 95, 0, 0 },
	RightShoulder = { 50, 0, 14 },
	RightElbow = { 110, 0, 0 },
	LeftHip = { 14, 10, 0 },
	LeftKnee = { -14, 0, 0 },
	RightHip = { -8, 10, 0 },
	RightKnee = { -18, 0, 0 },
}

P.StanceBreath = {
	Root = { 0, -10, 0, 0, -0.35, 0 },
	Waist = { -6, 10, 0 },
	Neck = { 4, -8, 0 },
	LeftShoulder = { 62, 0, -12 },
	LeftElbow = { 98, 0, 0 },
	RightShoulder = { 52, 0, 14 },
	RightElbow = { 112, 0, 0 },
	LeftHip = { 16, 10, 0 },
	LeftKnee = { -18, 0, 0 },
	RightHip = { -6, 10, 0 },
	RightKnee = { -22, 0, 0 },
}

-- M1 1: jab (left)
P.JabWind = {
	Root = { 0, 0, 0, 0, -0.3, 0 },
	Waist = { -4, 18, 0 },
	LeftShoulder = { 55, 0, -10 },
	LeftElbow = { 120, 0, 0 },
	RightShoulder = { 50, 0, 14 },
	RightElbow = { 110, 0, 0 },
	LeftHip = { 14, 0, 0 },
	LeftKnee = { -14, 0, 0 },
	RightKnee = { -18, 0, 0 },
}
P.JabHit = {
	Root = { -4, -15, 0, 0, -0.35, -0.3 },
	Waist = { -8, -22, 0 },
	LeftShoulder = { 92, 0, 6 },
	LeftElbow = { 4, 0, 0 },
	RightShoulder = { 55, 0, 14 },
	RightElbow = { 115, 0, 0 },
	LeftHip = { 24, 0, 0 },
	LeftKnee = { -10, 0, 0 },
	RightHip = { -14, 0, 0 },
	RightKnee = { -20, 0, 0 },
}

-- M1 2: cross (right)
P.CrossWind = {
	Root = { 0, -15, 0, 0, -0.3, 0 },
	Waist = { -4, -20, 0 },
	LeftShoulder = { 70, 0, -12 },
	LeftElbow = { 100, 0, 0 },
	RightShoulder = { 45, 0, 18 },
	RightElbow = { 125, 0, 0 },
	LeftHip = { 14, 0, 0 },
	RightKnee = { -20, 0, 0 },
}
P.CrossHit = {
	Root = { -6, 20, 0, 0, -0.4, -0.4 },
	Waist = { -10, 32, 0 },
	LeftShoulder = { 55, 0, -20 },
	LeftElbow = { 120, 0, 0 },
	RightShoulder = { 92, 0, -6 },
	RightElbow = { 4, 0, 0 },
	LeftHip = { 22, 0, 0 },
	LeftKnee = { -12, 0, 0 },
	RightHip = { -18, 0, 0 },
	RightKnee = { -30, 0, 0 },
}

-- M1 3: hook (left, wide)
P.HookWind = {
	Root = { 0, -20, 0, 0, -0.4, 0 },
	Waist = { -6, 30, 0 },
	LeftShoulder = { 40, 0, -70 },
	LeftElbow = { 85, 0, 0 },
	RightShoulder = { 55, 0, 14 },
	RightElbow = { 115, 0, 0 },
	LeftKnee = { -20, 0, 0 },
	RightKnee = { -22, 0, 0 },
}
P.HookHit = {
	Root = { -4, 25, 0, 0, -0.45, -0.3 },
	Waist = { -10, -48, 0 },
	LeftShoulder = { 88, 0, -45 },
	LeftElbow = { 80, 0, 0 },
	RightShoulder = { 50, 0, 20 },
	RightElbow = { 120, 0, 0 },
	LeftHip = { 20, 0, 0 },
	LeftKnee = { -18, 0, 0 },
	RightHip = { -10, 0, 0 },
	RightKnee = { -26, 0, 0 },
}

-- M1 4: launcher (right uppercut)
P.LauncherWind = {
	Root = { -8, -20, 0, 0, -1.0, 0 },
	Waist = { -18, -20, 0 },
	Neck = { 10, 0, 0 },
	LeftShoulder = { 60, 0, -20 },
	LeftElbow = { 100, 0, 0 },
	RightShoulder = { 15, 0, 20 },
	RightElbow = { 95, 0, 0 },
	LeftHip = { 35, 0, 0 },
	LeftKnee = { -45, 0, 0 },
	RightHip = { 20, 0, 0 },
	RightKnee = { -50, 0, 0 },
}
P.LauncherHit = {
	Root = { 4, 25, 0, 0, 0.35, -0.3 },
	Waist = { 14, 30, 0 },
	Neck = { -10, 0, 0 },
	LeftShoulder = { 30, 0, -30 },
	LeftElbow = { 60, 0, 0 },
	RightShoulder = { 165, 0, -10 },
	RightElbow = { 25, 0, 0 },
	LeftHip = { 5, 0, 0 },
	LeftKnee = { -5, 0, 0 },
	RightHip = { -20, 0, 0 },
	RightKnee = { -10, 0, 0 },
}

-- Dashes (left versions; right is mirrored in the library)
P.DashSideLeft = {
	Root = { 0, 0, 22, 0, -0.6, 0 },
	Waist = { -6, 0, 6 },
	Neck = { 0, 0, -10 },
	LeftShoulder = { 30, 0, -45 },
	LeftElbow = { 40, 0, 0 },
	RightShoulder = { 55, 0, 30 },
	RightElbow = { 100, 0, 0 },
	LeftHip = { 0, 0, -18 },
	LeftKnee = { -20, 0, 0 },
	RightHip = { 0, 0, 25 },
	RightKnee = { -35, 0, 0 },
}
P.DashBack = {
	Root = { 14, 0, 0, 0, -0.6, 0 },
	Waist = { 6, 0, 0 },
	Neck = { -8, 0, 0 },
	LeftShoulder = { 70, 0, -20 },
	LeftElbow = { 90, 0, 0 },
	RightShoulder = { 70, 0, 20 },
	RightElbow = { 90, 0, 0 },
	LeftHip = { 35, 0, 0 },
	LeftKnee = { -40, 0, 0 },
	RightHip = { -10, 0, 0 },
	RightKnee = { -30, 0, 0 },
}
P.DashFront = {
	Root = { -26, 0, 0, 0, -0.7, 0 },
	Waist = { -10, 0, 0 },
	Neck = { 18, 0, 0 },
	LeftShoulder = { -40, 0, -20 },
	LeftElbow = { 20, 0, 0 },
	RightShoulder = { -40, 0, 20 },
	RightElbow = { 20, 0, 0 },
	LeftHip = { 45, 0, 0 },
	LeftKnee = { -60, 0, 0 },
	RightHip = { -30, 0, 0 },
	RightKnee = { -30, 0, 0 },
}

-- Defence
P.Block = {
	Root = { 0, 0, 0, 0, -0.5, 0 },
	Waist = { -12, 0, 0 },
	Neck = { 10, 0, 0 },
	LeftShoulder = { 85, -25, -10 },
	LeftElbow = { 115, 0, 0 },
	RightShoulder = { 85, 25, 10 },
	RightElbow = { 115, 0, 0 },
	LeftHip = { 16, 0, 0 },
	LeftKnee = { -22, 0, 0 },
	RightHip = { -6, 0, 0 },
	RightKnee = { -26, 0, 0 },
}
P.Parry = {
	Root = { 0, 15, 0, 0, -0.4, 0 },
	Waist = { -4, 25, 0 },
	LeftShoulder = { 60, 0, -15 },
	LeftElbow = { 100, 0, 0 },
	RightShoulder = { 115, 0, 55 },
	RightElbow = { 35, 0, 0 },
	LeftKnee = { -18, 0, 0 },
	RightKnee = { -18, 0, 0 },
}
P.GuardBroken = {
	Root = { 14, 0, 0, 0, -0.5, 0.4 },
	Waist = { 12, 0, 0 },
	Neck = { -20, 0, 0 },
	LeftShoulder = { 25, 0, -75 },
	LeftElbow = { 30, 0, 0 },
	RightShoulder = { 25, 0, 75 },
	RightElbow = { 30, 0, 0 },
	LeftHip = { -10, 0, 0 },
	LeftKnee = { -25, 0, 0 },
	RightHip = { 20, 0, 0 },
	RightKnee = { -15, 0, 0 },
}
P.Hitstun = {
	Root = { 10, 8, 0, 0, -0.35, 0.3 },
	Waist = { 14, 10, 4 },
	Neck = { -16, 0, 6 },
	LeftShoulder = { 20, 0, -30 },
	LeftElbow = { 40, 0, 0 },
	RightShoulder = { 20, 0, 30 },
	RightElbow = { 40, 0, 0 },
	LeftKnee = { -20, 0, 0 },
	RightKnee = { -15, 0, 0 },
}
P.GetUpLow = {
	Root = { -20, 0, 0, 0, -2.2, 0 },
	Waist = { -25, 0, 0 },
	Neck = { 15, 0, 0 },
	LeftShoulder = { 30, 0, -20 },
	LeftElbow = { 30, 0, 0 },
	RightShoulder = { -10, 0, 25 },
	RightElbow = { 20, 0, 0 },
	LeftHip = { 90, 0, 0 },
	LeftKnee = { -95, 0, 0 },
	RightHip = { 10, 0, 0 },
	RightKnee = { -110, 0, 0 },
}

-- THE ROOOOK!
P.RookWind = {
	Root = { 4, -30, 0, 0, -0.3, 0.3 },
	Waist = { 10, -40, 0 },
	Neck = { -6, 30, 0 },
	LeftShoulder = { 80, 0, -30 },
	LeftElbow = { 20, 0, 0 },
	RightShoulder = { 165, 0, 35 },
	RightElbow = { 70, 0, 0 },
	LeftHip = { 25, 0, 0 },
	LeftKnee = { -15, 0, 0 },
	RightHip = { -15, 0, 0 },
	RightKnee = { -30, 0, 0 },
}
P.RookRelease = {
	Root = { -10, 30, 0, 0, -0.5, -0.5 },
	Waist = { -18, 40, 0 },
	Neck = { 12, -20, 0 },
	LeftShoulder = { -20, 0, -25 },
	LeftElbow = { 30, 0, 0 },
	RightShoulder = { 75, 0, -10 },
	RightElbow = { 5, 0, 0 },
	LeftHip = { 30, 0, 0 },
	LeftKnee = { -25, 0, 0 },
	RightHip = { -25, 0, 0 },
	RightKnee = { -15, 0, 0 },
}
P.Facepalm = {
	Root = { 0, 0, 0, 0, -0.2, 0 },
	Waist = { -12, 0, 0 },
	Neck = { 22, 0, 0 },
	LeftShoulder = { 5, 0, -10 },
	LeftElbow = { 10, 0, 0 },
	RightShoulder = { 125, -35, 0 },
	RightElbow = { 135, 0, 0 },
	LeftKnee = { -8, 0, 0 },
	RightKnee = { -8, 0, 0 },
}

-- En Passant (left diagonal; right is mirrored)
P.EnPassantLeft = {
	Root = { -10, 25, 18, 0, -1.0, 0 },
	Waist = { -10, -20, 6 },
	Neck = { 6, -15, 0 },
	LeftShoulder = { 40, 0, -40 },
	LeftElbow = { 60, 0, 0 },
	RightShoulder = { 75, 0, 15 },
	RightElbow = { 110, 0, 0 },
	LeftHip = { 25, 0, -20 },
	LeftKnee = { -40, 0, 0 },
	RightHip = { -10, 0, 20 },
	RightKnee = { -45, 0, 0 },
}

-- Knight Fork
P.KnightTuck = {
	Root = { -15, 0, 0, 0, 0.5, 0 },
	Waist = { -15, 0, 0 },
	Neck = { 15, 0, 0 },
	LeftShoulder = { 140, 0, -30 },
	LeftElbow = { 40, 0, 0 },
	RightShoulder = { 140, 0, 30 },
	RightElbow = { 40, 0, 0 },
	LeftHip = { 80, 0, 0 },
	LeftKnee = { -110, 0, 0 },
	RightHip = { 60, 0, 0 },
	RightKnee = { -100, 0, 0 },
}
P.KnightCut = {
	Root = { -5, 0, -28, 0, 0, 0 },
	Waist = { -10, 0, -10 },
	Neck = { 5, 0, 15 },
	LeftShoulder = { 60, 0, -80 },
	LeftElbow = { 20, 0, 0 },
	RightShoulder = { 100, 0, 60 },
	RightElbow = { 30, 0, 0 },
	LeftHip = { 30, 0, -25 },
	LeftKnee = { -60, 0, 0 },
	RightHip = { 40, 0, 15 },
	RightKnee = { -70, 0, 0 },
}
P.KnightLand = {
	Root = { -18, 0, 0, 0, -1.6, 0 },
	Waist = { -20, 0, 0 },
	Neck = { 20, 0, 0 },
	LeftShoulder = { 20, 0, -55 },
	LeftElbow = { 15, 0, 0 },
	RightShoulder = { 20, 0, 55 },
	RightElbow = { 15, 0, 0 },
	LeftHip = { 70, 0, -15 },
	LeftKnee = { -100, 0, 0 },
	RightHip = { -20, 0, 15 },
	RightKnee = { -80, 0, 0 },
}

-- Guess the Elo
P.HeadsetOn = {
	Root = { 0, 0, 0, 0, -0.1, 0 },
	Waist = { -4, 0, 0 },
	Neck = { 8, 0, 0 },
	LeftShoulder = { 140, 0, -55 },
	LeftElbow = { 125, 0, 0 },
	RightShoulder = { 140, 0, 55 },
	RightElbow = { 125, 0, 0 },
}
P.Welcome = {
	Root = { 0, 0, 0, 0, 0, 0 },
	Waist = { 8, 0, 0 },
	Neck = { -10, 0, 0 },
	LeftShoulder = { 45, 0, -80 },
	LeftElbow = { 15, 0, 0 },
	RightShoulder = { 45, 0, 80 },
	RightElbow = { 15, 0, 0 },
	LeftHip = { 0, 0, -8 },
	RightHip = { 0, 0, 8 },
}
P.Scream = {
	Root = { 6, 0, 0, 0, -0.6, 0.2 },
	Waist = { 14, 0, 0 },
	Neck = { -25, 0, 0 },
	LeftShoulder = { 160, 0, -35 },
	LeftElbow = { 140, 0, 0 },
	RightShoulder = { 160, 0, 35 },
	RightElbow = { 140, 0, 0 },
	LeftHip = { 10, 0, -10 },
	LeftKnee = { -30, 0, 0 },
	RightHip = { 10, 0, 10 },
	RightKnee = { -30, 0, 0 },
}
P.ScreamShake = {
	Root = { 4, 4, 3, 0, -0.65, 0.2 },
	Waist = { 18, -4, 0 },
	Neck = { -30, 6, 0 },
	LeftShoulder = { 165, 0, -30 },
	LeftElbow = { 150, 0, 0 },
	RightShoulder = { 165, 0, 30 },
	RightElbow = { 150, 0, 0 },
	LeftHip = { 10, 0, -10 },
	LeftKnee = { -32, 0, 0 },
	RightHip = { 10, 0, 10 },
	RightKnee = { -32, 0, 0 },
}

-- Training dummy
P.DummyStrikeWind = {
	Root = { 6, -20, 0, 0, -0.2, 0.3 },
	Waist = { 10, -25, 0 },
	RightShoulder = { 170, 0, 20 },
	RightElbow = { 40, 0, 0 },
	LeftShoulder = { 40, 0, -20 },
	LeftElbow = { 30, 0, 0 },
	LeftHip = { 15, 0, 0 },
	RightKnee = { -15, 0, 0 },
}
P.DummyStrikeHit = {
	Root = { -14, 20, 0, 0, -0.6, -0.5 },
	Waist = { -22, 25, 0 },
	RightShoulder = { 60, 0, 0 },
	RightElbow = { 5, 0, 0 },
	LeftShoulder = { -10, 0, -25 },
	LeftElbow = { 20, 0, 0 },
	LeftHip = { 30, 0, 0 },
	LeftKnee = { -30, 0, 0 },
	RightHip = { -20, 0, 0 },
}

-- Combat systems v2: hit 4 in the air, the counter stance.
-- Uppercut (hit 4 while jumping): legs tucked under, rising fist.
P.UppercutWind = {
	Root = { -10, -20, 0, 0, -0.4, 0 },
	Waist = { -20, -20, 0 },
	Neck = { 10, 0, 0 },
	LeftShoulder = { 60, 0, -20 },
	LeftElbow = { 100, 0, 0 },
	RightShoulder = { 10, 0, 20 },
	RightElbow = { 100, 0, 0 },
	LeftHip = { 70, 0, 0 },
	LeftKnee = { -90, 0, 0 },
	RightHip = { 50, 0, 0 },
	RightKnee = { -80, 0, 0 },
}
P.UppercutHit = {
	Root = { 8, 25, 0, 0, 0.2, -0.2 },
	Waist = { 16, 30, 0 },
	Neck = { -16, 0, 0 },
	LeftShoulder = { 30, 0, -30 },
	LeftElbow = { 60, 0, 0 },
	RightShoulder = { 175, 0, -6 },
	RightElbow = { 10, 0, 0 },
	LeftHip = { 40, 0, 0 },
	LeftKnee = { -70, 0, 0 },
	RightHip = { 10, 0, 0 },
	RightKnee = { -30, 0, 0 },
}
-- Downslam (hit 4 while falling): both fists overhead, then hammered down.
P.DownslamWind = {
	Root = { -12, 0, 0, 0, 0, 0 },
	Waist = { -16, 0, 0 },
	Neck = { 8, 0, 0 },
	LeftShoulder = { 165, 0, 10 },
	LeftElbow = { 40, 0, 0 },
	RightShoulder = { 165, 0, -10 },
	RightElbow = { 40, 0, 0 },
	LeftHip = { 30, 0, 0 },
	LeftKnee = { -50, 0, 0 },
	RightHip = { 30, 0, 0 },
	RightKnee = { -50, 0, 0 },
}
P.DownslamHit = {
	Root = { 24, 0, 0, 0, -0.5, -0.4 },
	Waist = { 30, 0, 0 },
	Neck = { -10, 0, 0 },
	LeftShoulder = { 70, 0, 16 },
	LeftElbow = { 10, 0, 0 },
	RightShoulder = { 70, 0, -16 },
	RightElbow = { 10, 0, 0 },
	LeftHip = { 40, 0, 0 },
	LeftKnee = { -60, 0, 0 },
	RightHip = { 20, 0, 0 },
	RightKnee = { -40, 0, 0 },
}
-- Counter-Gambit: a low, open guard that invites the hit.
P.CounterStance = {
	Root = { 0, -25, 0, 0, -0.6, 0.2 },
	Waist = { -6, -15, 0 },
	Neck = { 6, 20, 0 },
	LeftShoulder = { 70, 0, -40 },
	LeftElbow = { 60, 0, 0 },
	RightShoulder = { 30, 0, 30 },
	RightElbow = { 120, 0, 0 },
	LeftHip = { 25, 0, 0 },
	LeftKnee = { -35, 0, 0 },
	RightHip = { -10, 0, 0 },
	RightKnee = { -30, 0, 0 },
}

return P

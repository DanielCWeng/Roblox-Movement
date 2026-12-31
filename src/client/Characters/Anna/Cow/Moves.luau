--!nonstrict
--[[
	Moves: how the cow walks, gallops, stands about and does what a move wants. An act is written in the frames of the rider's own
	clip of the same name (Poses/Riding), so the two always move as one.

	Joints: Body, Neck, Head, Jaw, Tail, FrontLeft, FrontRight, BackLeft, BackRight: { rx, ry, rz, x, y, z }. More than 0 in rx is
	nose up for the body, forward for a leg.
]]

local KeyframeSampler = require("@game/ReplicatedStorage/Shared/Core/KeyframeSampler")

local FPS = 60
local WALK_STRIDE, GALLOP_STRIDE = 6.2, 15 -- studs for one round of the legs
local WALKS, GALLOPS = 3, 24 -- studs per second: from here on it is a walk, and from here on all of it is a gallop

local Moves = {}

local function act(frames: number, keys: { { any } }, contact: number?)
	local list = {}
	for _, key in keys do
		table.insert(list, { T = key[1] / FPS, Pose = key[2], Ease = key[3] })
	end
	return { Name = "", Length = frames / FPS, Looped = false, Keyframes = list, Contact = contact and contact / FPS }
end

local REST = {}
-- Both front legs off the floor. The hind feet stay where they are, so the body goes back and up.
local REARS = {
	Body = { 34, 0, 0, 0, 0.75, 0.9 },
	Neck = { -8, 0, 0 },
	Head = { -14, 0, 0 },
	FrontLeft = { 62, 0, 0 },
	FrontRight = { 38, 0, 0 },
	BackLeft = { -28, 0, 0, 0, -0.2, 0 },
	BackRight = { -28, 0, 0, 0, -0.2, 0 },
	Tail = { -40, 0, 0 },
}
local STAMPS = {
	Body = { -9, 0, 0, 0, -0.35, -0.5 },
	Neck = { -16, 0, 0 },
	Head = { -10, 0, 0 },
	FrontLeft = { 12, 0, 0, 0, 0.3, 0 },
	FrontRight = { 4, 0, 0, 0, 0.3, 0 },
	BackLeft = { 20, 0, 0 },
	BackRight = { 16, 0, 0 },
	Tail = { -50, 0, 0 },
}
local LOW = {
	Body = { -7, 0, 0, 0, -0.2, 0.5 },
	Neck = { -46, 0, 0 },
	Head = { -34, 0, 0 },
	FrontLeft = { -16, 0, 0 },
	FrontRight = { 14, 0, 0 },
	BackLeft = { 18, 0, 0 },
	BackRight = { 24, 0, 0 },
	Tail = { -20, 0, 20 },
}
local BUTTS = {
	Body = { 5, 0, 0, 0, 0.1, -1.0 },
	Neck = { 14, 0, 0, 0, 0, -0.35 },
	Head = { -20, 0, 0 },
	FrontLeft = { 34, 0, 0 },
	FrontRight = { 22, 0, 0 },
	BackLeft = { -30, 0, 0 },
	BackRight = { -38, 0, 0 },
	Tail = { -60, 0, 0 },
}
local function side(pose, way: number)
	local out = {}
	for name, joint in pose do
		out[name] = table.clone(joint)
	end
	out.Neck = { (pose.Neck or { 0 })[1], 34 * way, 0 }
	out.Head = { (pose.Head or { 0 })[1], 22 * way, -16 * way }
	return out
end
local MOOS = {
	Body = { 5, 0, 0, 0, 0.05, 0.1 },
	Neck = { 22, 0, 0, 0, 0, -0.1 },
	Head = { 24, 0, 0 },
	Jaw = { -34, 0, 0 },
	BackLeft = { 4, 0, 0 },
	BackRight = { 4, 0, 0 },
	Tail = { -46, 0, 0 },
}
local BREATH = { Body = { -3, 0, 0, 0, -0.12, 0.2 }, Neck = { -18, 0, 0 }, Head = { -22, 0, 0 }, Jaw = { 0, 0, 0 } }
local KICKS = {
	Body = { -30, 0, 0, 0, 0.55, -0.7 },
	Neck = { 6, 0, 0 },
	Head = { 12, 0, 0 },
	FrontLeft = { 26, 0, 0, 0, -0.1, 0 },
	FrontRight = { 26, 0, 0, 0, -0.1, 0 },
	BackLeft = { -72, 0, 0 },
	BackRight = { -64, 0, 0 },
	Tail = { -80, 0, 0 },
}
local LEAPS = {
	Body = { 16, 0, 0 },
	Neck = { 6, 0, 0 },
	FrontLeft = { 58, 0, 0 },
	FrontRight = { 46, 0, 0 },
	BackLeft = { -50, 0, 0 },
	BackRight = { -58, 0, 0 },
	Tail = { -66, 0, 0 },
}
local FALLS = {
	Body = { -14, 0, 0 },
	Neck = { 10, 0, 0 },
	Head = { -10, 0, 0 },
	FrontLeft = { 34, 0, 0 },
	FrontRight = { 28, 0, 0 },
	BackLeft = { 20, 0, 0 },
	BackRight = { 26, 0, 0 },
	Tail = { -100, 0, 0 },
}
local NODS = { Neck = { -24, 0, 0 }, Head = { -16, 0, 0 }, FrontLeft = { 26, 0, 0, 0, 0.2, 0 } }

-- By the name of the rider's clip.
Moves.Acts = {
	-- Her punches: the head from the left, the head from the right, down with both, and all of her.
	M1_1 = act(26, {
		{ 0, REST },
		{ 7, side(LOW, -0.9), "Out" },
		{ 13, side(BUTTS, 0.7), "In" },
		{ 26, REST, "InOut" },
	}, 13),
	M1_2 = act(26, {
		{ 0, REST },
		{ 7, side(LOW, 0.9), "Out" },
		{ 13, side(BUTTS, -0.7), "In" },
		{ 26, REST, "InOut" },
	}, 13),
	M1_3 = act(30, { { 0, REST }, { 9, REARS, "Out" }, { 14, STAMPS, "In" }, { 30, REST, "InOut" } }, 14),
	M1_4 = act(46, {
		{ 0, REST },
		{ 11, LOW, "Out" },
		{ 17, BUTTS, "In" },
		{ 24, REARS, "Out" },
		{ 46, REST, "InOut" },
	}, 17),
	M1_Uppercut = act(
		42,
		{ { 0, REST }, { 10, LOW, "Out" }, { 17, REARS, "In" }, { 28, REARS }, { 42, REST, "InOut" } },
		17
	),
	M1_Downslam = act(42, { { 0, LEAPS }, { 10, REARS, "Out" }, { 17, STAMPS, "In" }, { 42, REST, "InOut" } }, 17),
	Headbutt = act(52, {
		{ 0, REST },
		{ 7, BREATH, "Out" },
		{ 15, LOW, "InOut" },
		{ 19, LOW },
		{ 21, BUTTS, "In" },
		{ 32, BUTTS },
		{ 40, REST, "Out" },
		{ 52, REST },
	}, 21),
	Moo = act(39, { { 0, REST }, { 11, BREATH, "Out" }, { 15, MOOS, "In" }, { 28, MOOS }, { 39, REST, "InOut" } }, 15),
	HerdMoo = act(80, {
		{ 0, REST },
		{ 14, BREATH, "Out" },
		{ 20, MOOS, "In" },
		{ 32, BREATH, "InOut" },
		{ 38, MOOS, "In" },
		{ 52, BREATH, "InOut" },
		{ 60, MOOS, "In" },
		{ 70, MOOS },
		{ 80, REST, "InOut" },
	}, 20),
	TwoKnights = act(60, { { 0, REST }, { 8, NODS, "Out" }, { 14, REST, "In" }, { 60, REST } }, 14),
	FourKnights = act(
		62,
		{ { 0, REST }, { 8, REARS, "Out" }, { 16, STAMPS, "In" }, { 30, REST, "InOut" }, { 62, REST } },
		16
	),
	MilkBreak = act(36, {
		{ 0, REST },
		{ 14, { Neck = { -10, 24, 0 }, Head = { -14, 20, 0 } }, "InOut" },
		{ 26, { Neck = { -20, 24, 0 }, Head = { -20, 20, 0 }, Jaw = { -14, 0, 0 } }, "InOut" },
		{ 36, REST, "InOut" },
	}, 20),
	MilkRound = act(
		50,
		{ { 0, REST }, { 16, LOW, "Out" }, { 26, KICKS, "In" }, { 34, KICKS }, { 50, REST, "InOut" } },
		26
	),
	Stampede = act(90, {
		{ 0, REST },
		{ 12, REARS, "Out" },
		{ 26, REARS },
		{ 32, STAMPS, "In" },
		{ 40, REST, "InOut" },
		{ 90, REST },
	}, 32),
	OverTheMoon = act(90, {
		{ 0, REST },
		{ 14, LOW, "Out" },
		{ 19, REARS, "In" },
		{ 30, LEAPS, "InOut" },
		{ 46, LEAPS },
		{ 58, FALLS, "InOut" },
		{ 64, STAMPS, "In" },
		{ 72, STAMPS },
		{ 90, REST, "InOut" },
	}, 64),
	HopOff = act(21, { { 0, REST }, { 7, LOW, "Out" }, { 21, LOW } }, 9),
	DashFront = act(20, { { 0, REST }, { 4, LEAPS, "Out" }, { 14, LEAPS }, { 20, STAMPS, "InOut" } }),
	DashStrike = act(18, { { 0, BUTTS }, { 6, BUTTS }, { 18, REST, "InOut" } }, 0),
	DashBack = act(16, { { 0, REST }, { 4, REARS, "Out" }, { 16, REST, "InOut" } }),
	DashSide = act(18, { { 0, REST }, { 4, LEAPS, "Out" }, { 12, LEAPS }, { 18, REST, "InOut" } }),
	DashSideRight = act(18, { { 0, REST }, { 4, LEAPS, "Out" }, { 12, LEAPS }, { 18, REST, "InOut" } }),
	AirJump = act(30, { { 0, LEAPS }, { 6, REARS, "Out" }, { 16, LEAPS, "InOut" }, { 30, FALLS, "InOut" } }),
	Awaken = act(60, { { 0, REST }, { 16, REARS, "Out" }, { 44, REARS }, { 60, REST, "InOut" } }),
}

-- For stages, by name: one picture each.
Moves.Poses = {
	Rest = REST,
	Rears = REARS,
	Stamps = STAMPS,
	Low = LOW,
	Butts = BUTTS,
	Moos = MOOS,
	Leaps = LEAPS,
	Falls = FALLS,
	Kicks = KICKS,
	Looks = { Neck = { 6, 30, 0 }, Head = { -4, 34, 0 } },
	LooksRight = { Neck = { 6, -30, 0 }, Head = { -4, -34, 0 } },
	Grazes = { Neck = { -64, 0, 0, 0, -0.4, 0 }, Head = { -10, 0, 0 }, Jaw = { -10, 0, 0 } },
	-- Down on her hindquarters, with all her weight, and in no hurry to get up again.
	Sits = {
		Body = { 30, 0, 0, 0, -1.05, 0.2 },
		Neck = { -4, 0, 0 },
		Head = { -20, 0, 0 },
		FrontLeft = { -26, 0, 0, 0, 0.1, 0 },
		FrontRight = { -26, 0, 0, 0, 0.1, 0 },
		BackLeft = { 58, 0, -12, 0, 0.5, 0 },
		BackRight = { 58, 0, 12, 0, 0.5, 0 },
		Tail = { 40, 0, 20 },
	},
}

function Moves.sample(name: string, t: number)
	local anim = Moves.Acts[name]
	return if anim then KeyframeSampler.sample(anim, t) else nil
end

Moves.blend = KeyframeSampler.blend

-- One pose on top of another: the angles are added.
function Moves.plus(a, b)
	local out = {}
	for name, joint in a do
		out[name] = table.clone(joint)
	end
	for name, joint in b do
		local under = out[name] or {}
		local sum = table.create(6, 0)
		for i = 1, 6 do
			sum[i] = (under[i] or 0) + (joint[i] or 0)
		end
		out[name] = sum
	end
	return out
end

-- How far the legs go round for so many studs at this speed.
function Moves.stride(speed: number): number
	local g = math.clamp((speed - WALKS * 3) / (GALLOPS - WALKS * 3), 0, 1)
	return WALK_STRIDE + (GALLOP_STRIDE - WALK_STRIDE) * g
end

--[[
	Standing, walking or running. phase: rounds of the legs. t: seconds, for what goes on while she stands: she chews, looks about,
	and swings her tail. bob: the body goes up and down by itself; with a rider the rider's seat does that.
]]
function Moves.gait(speed: number, phase: number, t: number, bob: boolean)
	local m = math.clamp(speed / WALKS, 0, 1)
	local g = math.clamp((speed - WALKS * 3) / (GALLOPS - WALKS * 3), 0, 1)
	local round = phase * math.pi * 2
	local s, s2 = math.sin(round), math.sin(round + 0.5)
	local walk, run = 24 * m * (1 - g), 46 * g
	local still = 1 - m
	local chew = if math.sin(t * 0.7) > -0.3 then math.max(0, math.sin(t * 8.5)) else 0
	local look = math.sin(t * 0.43) * still
	return {
		Body = {
			7 * g * math.sin(round + 2.2),
			0,
			2.2 * m * (1 - g) * s,
			0,
			if bob then 0.34 * g * math.sin(round + 1) + 0.07 * m * math.abs(s) else 0,
			0,
		},
		Neck = {
			-10 * g - 9 * g * math.sin(round + 2.2) + 4 * m * (1 - g) * s + 3 * still * math.sin(t * 0.9),
			16 * look,
			0,
		},
		Head = { 8 * g + 2 * math.sin(t * 1.1) * still, 18 * look, 0 },
		Jaw = { -9 * chew * still, 0, 5 * math.cos(t * 8.5) * still * chew },
		Tail = { -14 * m - 52 * g, 0, 16 * math.sin(t * 2.1) * (1 + m) },
		FrontLeft = { walk * s + run * s2, 0, 0 },
		FrontRight = { -walk * s + run * math.sin(round), 0, 0 },
		BackLeft = { -walk * s - run * math.sin(round + 0.9), 0, 0 },
		BackRight = { walk * s - run * math.sin(round + 0.4), 0, 0 },
	}
end

-- In the air with nothing else to do.
function Moves.air(rising: boolean)
	return if rising then LEAPS else FALLS
end

return Moves

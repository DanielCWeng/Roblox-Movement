--!nonstrict
--[[
	The Queen Blunder: puts her down as if that were a move, is proud of it, sees it, and turns round to whoever is looking.
	Everybody sees them turn to themselves, so there is a turn for each side the camera may be on: BLUNDER_SIDES times
	EmoteBlunderTurn, the first one straight ahead, the others going round to the left. Props: Modes/Emotes/Blunder.
]]

local Clip = require("../Clip")
local Posture = require("../Posture")

local clip, with = Clip.new, Posture.with

local FRAMES = 224
local SEES = 82 -- up to here all of them are the same
local SIDES = 8

local STAND = {
	Root = { 0, 0, 0, 0, -0.03, 0 },
	Waist = { 2, 0, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -1.2, 2.3, -0.15 },
	RightHand = { 1.2, 2.3, -0.15 },
	LeftFoot = { -0.55, 0, 0, 0, 8 },
	RightFoot = { 0.55, 0, 0, 0, -8 },
}
local LIFTS = with(STAND, {
	Root = { 4, -10, 0, 0, 0, 0 },
	Waist = { 6, -8, 0 },
	Look = { 4, 0, 0 },
	RightHand = { 0.9, 4.9, -1.7, 1, -0.3, 0.2 },
	LeftHand = { -1.05, 2.75, -0.3, -1, 0, 0.5 },
})
local PUTS = with(STAND, {
	Root = { -16, 12, 0, 0, -0.35, -0.2 },
	Waist = { -20, 10, 0 },
	Look = { -20, 0, 0 },
	RightHand = { 1.05, 2.45, -2.4, 1, -0.2, 0.1 },
	LeftHand = { -1.05, 2.75, -0.3, -1, 0, 0.5 },
	LeftFoot = { -0.6, -0.7, 0, 0, 8 },
	RightFoot = { 0.6, 0.6, 0, -22, -12 },
})
-- Both hands on the hips. Somebody should take a picture.
local PROUD = with(STAND, {
	Root = { 5, 0, 0, 0, 0, 0 },
	Waist = { 8, 0, 0 },
	Look = { 6, 0, 6 },
	LeftHand = { -1.0, 2.6, -0.3, -1, -0.1, 0.6 },
	RightHand = { 1.0, 2.6, -0.3, 1, -0.1, 0.6 },
	LeftFoot = { -0.75, 0, 0, 0, 16 },
	RightFoot = { 0.75, 0, 0, 0, -16 },
})
local COLD = with(PROUD, { Root = { 0, 0, 0, 0, -0.08, 0 }, Waist = { -8, 0, 0 }, Look = { -20, 6, 0 } })

local begins = {
	{ 0, STAND },
	{ 14, LIFTS, "InOut" },
	{ 24, with(LIFTS, { RightHand = { 0.8, 5.1, -1.8, 1, -0.3, 0.2 } }), "Out" },
	{ 30, PUTS, "In" },
	{ 36, with(PUTS, { Root = { -17, 12, 0, 0, -0.38, -0.2 } }), "Out" },
	{ 50, PROUD, "InOut" },
	{ 62, with(PROUD, { Look = { 0, 0, 6 } }), "InOut" },
	{ 70, with(PROUD, { Look = { 8, 0, 6 } }), "InOut" },
	{ 78, COLD, "Out" },
	{ SEES, COLD, "Linear" },
}
local faces = { { 0, "Calm" }, { 26, "Fierce" }, { 38, "Grin" }, { 74, "Shock" } }

local function begun(): { { any } }
	return table.clone(begins)
end

-- A place beside the body, carried round with it. at: x, y, z and which way the elbow points.
local function carried(at: { number }, degrees: number): { number }
	local turn = CFrame.Angles(0, math.rad(degrees), 0)
	local place, elbow = turn * Vector3.new(at[1], at[2], at[3]), turn * Vector3.new(at[4], at[5], at[6])
	return { place.X, place.Y, place.Z, elbow.X, elbow.Y, elbow.Z }
end

local function stepped(foot: { number }, degrees: number, lift: number): { number }
	local place = CFrame.Angles(0, math.rad(degrees), 0) * Vector3.new(foot[1], 0, foot[2])
	return { place.X, place.Z, lift, 0, foot[5] + degrees }
end

-- degrees: to the left. The head goes first, as far as a neck does, then the chest, and the feet do the rest.
local function turned(degrees: number, lift: number?)
	local neck = math.clamp(degrees, -62, 62)
	local chest = math.clamp(degrees - neck, -40, 40)
	local hips = degrees - neck - chest
	local shoulders = hips + chest
	return with(COLD, {
		Root = { 2, hips, 0, 0, -0.08, 0 },
		Waist = { 0, chest, 0 },
		Look = { -2, degrees, 0 },
		LeftHand = carried(PROUD.LeftHand, shoulders),
		RightHand = carried(PROUD.RightHand, shoulders),
		LeftFoot = stepped(PROUD.LeftFoot, hips, if hips ~= 0 then lift or 0 else 0),
		RightFoot = stepped(PROUD.RightFoot, hips, 0),
	})
end

-- What there is of it until somebody's own turn takes over.
local waits = begun()
table.insert(waits, { FRAMES, COLD, "Linear" })
local poses = { EmoteBlunder = clip(FRAMES, waits, { Faces = faces }) }
for side = 0, SIDES - 1 do
	local degrees = side * 360 / SIDES
	degrees = if degrees > 180 then degrees - 360 else degrees
	local keys = begun()
	-- so slowly that it hurts
	table.insert(keys, { 108, turned(degrees / 2, 0.2), "In" })
	table.insert(keys, { 134, turned(degrees), "Out" })
	table.insert(keys, { 178, turned(degrees), "Linear" })
	table.insert(keys, { 187, with(turned(degrees), { Look = { -16, degrees, 0 } }), "InOut" })
	table.insert(keys, { 196, turned(degrees), "InOut" })
	table.insert(keys, { 211, turned(degrees / 2, 0.2), "In" })
	table.insert(keys, { FRAMES, STAND, "Out" })
	local own = table.clone(faces)
	table.insert(own, { 126, "Calm" })
	table.insert(own, { 184, "Shut" })
	table.insert(own, { 196, "Smug" })
	poses[`EmoteBlunderTurn{side}`] = clip(FRAMES, keys, { Faces = own })
end
return poses

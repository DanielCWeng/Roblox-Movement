--!nonstrict
--[[
	His punches with the Rook, like something being put down for good: a short hook, the elbow, the shoulder with the block on
	it, and one swing with the whole body. Wind-ups are two frames longer than usual (Styles in shared/Characters/Fischer).
]]

local Clip = require("../../../Anim/Clip")
local Hold = require("./Hold")
local Posture = require("../../../Anim/Posture")
local READY = require("./Ready")
local STANDS = require("./Stands")

local clip, with, blade = Clip.new, Posture.with, Hold.blade

local HOOK_READY = blade(
	with(READY, {
		Root = { -6, -52, 0, 0, -0.45, 0.2 },
		Waist = { 0, -24, 0 },
		RightHand = { 1.5, 3.4, 0.8, 0.8, 0, 0.6 },
	}),
	{ 0.6, 0.55, 0.6 }
)
local HOOK = blade({
	Root = { -10, 50, -3, 0, -0.55, -0.5 },
	Waist = { -4, 26, 0 },
	RightHand = { -0.05, 3.75, -1.95, 1, 0.1, -0.5 },
	Look = { -2, 0, 0 },
	LeftHand = { -1.35, 2.75, 0.7, -0.9, 0, 0.5 },
	LeftFoot = { -0.55, 0.5, 0, -24, 14 },
	RightFoot = { 0.55, -1.3, 0, 0, 4 },
}, { -0.75, 0.05, -0.65 })
local M1_1_Rook = clip(26, {
	{ 0, READY },
	{ 9, HOOK_READY, "Out" },
	{ 13, HOOK, "In" },
	{ 26, blade(with(HOOK, { Root = { -10, 58, -3, 0, -0.55, -0.55 } }), { -0.9, -0.05, -0.4 }), "Out" },
}, { Contact = 13, Face = "Fierce" })

local ELBOW = blade({
	Root = { -14, 74, 0, 0, -0.55, -0.9 },
	Waist = { -4, 26, 0 },
	Look = { -2, 0, 0 },
	LeftHand = { -1.2, 3, 0.8, -1, 0, 0.5 },
	RightHand = { -0.55, 4.25, -0.95, 0.9, 0.1, -1 },
	LeftFoot = { -0.55, 1, 0, -36, 20 },
	RightFoot = { 0.6, -1.4, 0, 0, 8 },
}, { -0.55, 0.8, 0.2 })
local M1_2_Rook = clip(26, {
	{ 0, HOOK },
	{
		8,
		blade(
			with(READY, { Root = { -8, 6, 0, 0, -0.6, 0.1 }, RightHand = { 0.5, 3.6, -0.6, 1, 0, 0 } }),
			{ -0.4, 0.9, 0 }
		),
		"Out",
	},
	{ 13, ELBOW, "In" },
	{ 26, with(ELBOW, { Root = { -16, 80, 0, 0, -0.6, -1.05 } }), "Out" },
}, { Contact = 13, Face = "Fierce" })

local BLOCK_ON_SHOULDER = blade({
	Root = { -22, 82, 0, 0, -0.8, -1.1 },
	Waist = { -10, 14, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -1, 2.9, 1.1, -1, 0, 0.4 },
	RightHand = { 0.35, 4.75, -1.15, 0.6, -0.8, -0.8 },
	LeftFoot = { -0.5, 1.4, 0, -46, 24 },
	RightFoot = { 0.6, -1.5, 0, 0, 12 },
}, { 0.35, 0.35, 0.9 })
local M1_3_Rook = clip(29, {
	{ 0, ELBOW },
	{
		9,
		blade(
			with(BLOCK_ON_SHOULDER, {
				Root = { -8, 34, 0, 0, -0.95, 0.3 },
				RightFoot = { 0.6, 0.4, 0, -10, 0 },
				LeftFoot = { -0.5, 0.6, 0, -20, 20 },
			}),
			{ 0.5, 0.3, 0.85 }
		),
		"Out",
	},
	{ 14, BLOCK_ON_SHOULDER, "In" },
	{ 29, blade(with(BLOCK_ON_SHOULDER, { Root = { -24, 86, 0, 0, -0.85, -1.4 } }), { 0.35, 0.35, 0.9 }), "Out" },
}, { Contact = 14, Face = "Fierce" })

-- Both hands, all the way round from behind him; the case swings after it.
local WINDS_UP = blade({
	Root = { -8, -86, 0, 0, -0.75, 0.3 },
	Waist = { 4, -34, 0 },
	Look = { 0, 6, 0 },
	LeftHand = { 0.55, 3.4, 0.6, -1, -0.2, 0 },
	RightHand = { 1.3, 3.3, 1.5, 1, -0.1, 0.2 },
	LeftFoot = { -0.6, -0.9, 0, 0, -10 },
	RightFoot = { 0.7, 0.9, 0, -14, -50 },
}, { 0.35, 0.05, 1 })
local SWINGS = blade({
	Root = { -14, 40, -4, 0, -0.85, -0.8 },
	Waist = { -6, 22, 0 },
	Look = { 0, 0, 0 },
	LeftHand = { -0.75, 3.6, -1.7, -1, 0, 0 },
	RightHand = { 0.2, 3.65, -2.55, 1, 0, 0 },
	LeftFoot = { -0.6, 0.9, 0, -30, 20 },
	RightFoot = { 0.6, -1.5, 0, 0, 0 },
}, { -0.1, 0.05, -1 })
local SWUNG = blade(
	with(SWINGS, {
		Root = { -12, 86, -4, 0, -0.8, -0.8 },
		Waist = { -4, 34, 0 },
		LeftHand = { -1.7, 3.6, 0.2, -1, 0, 0.4 },
		RightHand = { -1.5, 3.7, -1.1, 1, 0, -0.4 },
	}),
	{ -0.85, 0.1, 0.55 }
)
local M1_4_Rook = clip(45, {
	{ 0, BLOCK_ON_SHOULDER },
	{ 10, WINDS_UP, "Out" },
	{ 13, WINDS_UP, "Linear" },
	{ 17, SWINGS, "In" },
	{ 21, SWUNG, "Out" },
	{ 32, SWUNG, "Linear" },
	{ 45, STANDS, "InOut" },
}, { Contact = 17, Faces = { { 0, "Fierce" }, { 14, "Shout" }, { 34, "Calm" } } })

return {
	["M1_1:Rook"] = M1_1_Rook,
	["M1_2:Rook"] = M1_2_Rook,
	["M1_3:Rook"] = M1_3_Rook,
	["M1_4:Rook"] = M1_4_Rook,
}

--!nonstrict
-- The guard both strings of punches begin with.

local Hold = require("./Hold")
local Posture = require("../../../Anim/Posture")
local STANDS = require("./Stands")

return Hold.blade(
	Posture.with(STANDS, {
		Root = { -5, -24, 0, 0, -0.3, 0 },
		Waist = { -2, -8, 0 },
		LeftHand = { -1.15, 2.7, 0.1, -0.8, 0, 0.6 },
		RightHand = { 1.35, 3.2, 0.1, 1, -0.1, 0.5 },
		LeftFoot = { -0.5, -0.85, 0, 0, 6 },
		RightFoot = { 0.6, 0.7, 0, -20, -28 },
	}),
	{ 0.6, 0.35, 0.7 }
)

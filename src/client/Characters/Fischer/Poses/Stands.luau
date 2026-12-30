--!nonstrict
-- How he stands when he does nothing. Every one of his own animations starts and ends here.

local Hold = require("./Hold")

return Hold.case(
	Hold.blade({
		Root = { 1, -10, 0, 0, -0.03, 0 },
		Waist = { 1, 4, 0 },
		Look = { -2, 0, 0 },
		LeftHand = { -1.24, 2.2, 0.05, -0.7, 0.1, 0.6 },
		RightHand = { 1.3, 2.22, -0.1, 0.7, 0.1, 0.6 },
		LeftFoot = { -0.42, -0.12, 0, 0, 5 },
		RightFoot = { 0.46, 0.16, 0, 0, -14 },
	}, { 0.28, -0.5, 0.8 }),
	{ 0, -1, 0 },
	{ 1, 0, 0 }
)

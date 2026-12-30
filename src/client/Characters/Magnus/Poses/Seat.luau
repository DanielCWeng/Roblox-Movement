--!nonstrict
-- Sitting in Chair.luau. Hands are given as if he stood: they come down and back together with the hips.

local Posture = require("../../../Anim/Posture")

local HIPS = { 0, -0.86, 0.75 }

local function seated(d)
	d = table.clone(d)
	for _, name in { "LeftHand", "RightHand" } do
		if d[name] then
			local hand = table.clone(d[name])
			for i = 1, 3 do
				hand[i] += HIPS[i]
			end
			d[name] = hand
		end
	end
	return d
end

return {
	Hips = HIPS,
	seated = seated,
	-- Both hands on the armrests.
	Sits = Posture.with(
		seated({ LeftHand = { -1.34, 2.95, -1.35, -1, -0.2, 0.6 }, RightHand = { 1.34, 2.95, -1.35, 1, -0.2, 0.6 } }),
		{
			Root = { 6, 0, 0, HIPS[1], HIPS[2], HIPS[3] },
			Waist = { -4, 0, 0 },
			Look = { -2, 0, 0 },
			LeftFoot = { -0.6, -0.75, 0, 0, 10 },
			RightFoot = { 0.65, -0.5, 0, 0, -12 },
		}
	),
}

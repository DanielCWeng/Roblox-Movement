--!nonstrict
--[[
	Slouch: how he stands when nothing asks him not to. Most poses start and end here: weight on the right leg, right shoulder
	low, left hand in the pocket, the king in the other one. Pockets: what the hands do when both are put away; the king
	hangs down along the leg then, out of sight.
]]

local LEFT = { LeftHand = { -1.0, 2.56, -0.12, -1, 0, 0.55 }, LeftWrist = { -14, 0, 0 } }
local RIGHT = { RightHand = { 1.0, 2.56, -0.12, 1, 0, 0.55 }, RightWrist = { -82, 0, 0 } }

-- The same pockets on hips that have turned and moved: Root as in Anim/Posture.
local function pocketed(root: { number }): { [string]: { number } }
	local turn = math.rad(root[2])
	local function moved(hand: { number }): { number }
		local out = {}
		for i = 0, 3, 3 do
			local x, z = hand[1 + i], hand[3 + i]
			out[1 + i] = x * math.cos(turn) + z * math.sin(turn)
			out[2 + i] = hand[2 + i]
			out[3 + i] = -x * math.sin(turn) + z * math.cos(turn)
		end
		out[1] += root[4]
		out[2] += root[5]
		out[3] += root[6]
		return out
	end
	return {
		LeftHand = moved(LEFT.LeftHand),
		LeftWrist = LEFT.LeftWrist,
		RightHand = moved(RIGHT.RightHand),
		RightWrist = RIGHT.RightWrist,
	}
end

return {
	pocketed = pocketed,
	Slouch = {
		Root = { 4, 14, -3, 0.12, -0.1, 0.08 },
		Waist = { -8, -6, -7 },
		Look = { -2, 6, 4 },
		LeftHand = LEFT.LeftHand,
		LeftWrist = LEFT.LeftWrist,
		RightHand = { 1.42, 3.15, -1.05, 0.8, -0.7, 0.3 },
		LeftFoot = { -0.78, -0.5, 0, 0, 20 },
		RightFoot = { 0.5, 0.22, 0, 0, -10 },
	},
	Pockets = {
		LeftHand = LEFT.LeftHand,
		LeftWrist = LEFT.LeftWrist,
		RightHand = RIGHT.RightHand,
		RightWrist = RIGHT.RightWrist,
	},
}

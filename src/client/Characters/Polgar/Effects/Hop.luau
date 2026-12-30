--!strict
-- The second jump: a short cord thrown straight up, one pull, and it falls behind her. The pose is DoubleJump in Poses/Stance.

local ClientTypes = require("../../../ClientTypes")
local Cord = require("../Cord")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Look = require("../Look")

local WIDTH = 0.15
local HIGH = 13 -- studs over her hand: where the end of it is
local OUT, PULLED, GONE = 3, 9, 22 -- frames

local function hop(cue: ClientTypes.Cue)
	local body = cue.Body
	local cord = Cord.new(WIDTH)
	local top = Hands.at(body, "Right") + Vector3.new(0, HIGH, 0)
	Look.sound("CordOut", body.Root)
	Fx.ring(CFrame.lookAlong(Hands.feet(body), Vector3.yAxis), 4.4, 0.24, Look.Red)
	cue.Maid:Add(Hands.draw(body, GONE, function(frame)
		local hand = Hands.at(body, "Right")
		if frame < PULLED then
			cord.Place(hand, hand:Lerp(top, math.min(1, frame / OUT)), 0)
		else
			-- Let go: the upper end comes down past her.
			local u = (frame - PULLED) / (GONE - PULLED)
			cord.Place(hand, top:Lerp(hand - Vector3.new(0, 2, 0), u * u), 1.6 * u, frame * 0.4)
		end
	end, cord.Give))
	cue:Wait(PULLED)
	Fx.star(top, 1.6, Look.Brass)
	Look.sound("CordLets", body.Root)
	cue:Wait(GONE - PULLED)
end

return { DoubleJump = hop }

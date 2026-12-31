--!strict
-- The second jump: five beats of two small wings. Every beat pushes a flat ring of air down and costs a feather.

local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Look = require("../Look")

local BEATS, EVERY = 4, 6 -- frames, as in the pose
local FIRST = 2

local function flap(cue: ClientTypes.Cue)
	local body = cue.Body
	Look.feathers(CFrame.lookAlong(body.Root.Position, -Vector3.yAxis), 6, 10)
	cue:Wait(FIRST)
	for i = 1, BEATS do
		Fx.ring(CFrame.lookAlong(Hands.feet(body), Vector3.yAxis), 5.6 - i * 0.8, 0.2, Look.Pale)
		Look.feathers(CFrame.lookAlong(body.Root.Position, -Vector3.yAxis), 1, 7)
		cue:Wait(EVERY)
	end
end

return { AirJump = flap }

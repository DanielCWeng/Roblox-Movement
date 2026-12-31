--!strict
-- The ship has him by the belt for a quarter of a second: light from above that hangs on to him, and rings that stay behind.

local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Glow = require("../Glow")
local Hands = require("../../../Moves/Hands")
local Paint = require("../Paint")

local HOLDS, SHUTS = 11, 6 -- frames
local WIDE = 2.1

local function airJump(cue: ClientTypes.Cue)
	local from = cue.At.Position
	local beam = Glow.beam(cue.Detail)
	local wide, narrow =
		Glow.circle(14, Paint.Green, true, cue.Detail), Glow.circle(10, Paint.Window, false, cue.Detail)
	Fx.squares(CFrame.lookAlong(from, Vector3.yAxis), 6, 12, Paint.Green)
	Hands.draw(cue.Body, HOLDS + SHUTS, function(frame, t)
		local shut = math.clamp((frame - HOLDS) / SHUTS, 0, 1)
		local open = math.clamp((frame + 1) / 3, 0, 1)
		-- Thin over his own camera, so that he sees where he is going.
		beam.Place(Hands.feet(cue.Body), WIDE * open * (1 - 0.9 * shut), if cue.Mine then 0.6 else 0.35)
		local at = CFrame.new(from) * CFrame.Angles(0, frame * 0.14, 0)
		wide.Place(at, 1.2 + 1.6 * (1 - (1 - t) ^ 3), 0.28 * (1 - t) + 0.02, 0.1 + 0.8 * t * t)
		narrow.Place(at, 1.8 * (1 - t) + 0.1, 0.16, 0.2 + 0.7 * t * t)
	end, function()
		beam.Release()
		wide.Release()
		narrow.Release()
	end)
end

return { AirJump = airJump }

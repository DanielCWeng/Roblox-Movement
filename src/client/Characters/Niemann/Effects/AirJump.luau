--!strict
-- A spotlight from below, a flashbulb, and paper when his arms open.

local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Glitter = require("../Glitter")
local Timeline = require("../../../Fx/Timeline")

local WIDTH, HEIGHT = 3.2, 9
local SECONDS = 0.42
local OPENS = 17 -- frames: the end of the somersault in his pose

local function airJump(cue: ClientTypes.Cue)
	local at = cue.At
	-- Upside down: the lamp stands somewhere under him.
	local lamp = at * CFrame.Angles(math.pi, 0, 0)
	local place, off = Glitter.spotlight(lamp, WIDTH, HEIGHT)
	Timeline.add(SECONDS, function(t)
		place(lamp, math.min(1, (1 - t) * 2) * 1.8)
	end, off)
	Glitter.flashbulb(at.Position, 5)
	Fx.ring(Fx.down(at.Position), 6, 0.22, Glitter.Raspberry)
	cue:Wait(OPENS)
	local chest = cue.Body.Root.Position
	Glitter.confetti(CFrame.lookAlong(chest, Vector3.yAxis), math.ceil(9 * cue.Detail), 13)
end

return { AirJump = airJump }

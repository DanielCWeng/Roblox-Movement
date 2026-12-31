--!strict
-- Two squares of a marble board, one higher than the other, each there for as long as his shoe is on it.

local ClientTypes = require("../../../ClientTypes")
local Hands = require("../../../Moves/Hands")
local Marble = require("../Marble")

local SIDE, STAYS = 2.7, 0.3 -- studs, seconds: gone before he falls past it
local SECOND_AFTER = 8 -- frames: when the left foot comes down in his pose
local UNDER = Vector3.new(0, -0.3, 0) -- a tile is as thick as this

local function step(cue: ClientTypes.Cue, at: Vector3, beside: number, color: Color3)
	local look = Marble.flat(cue.Body.Root.CFrame.LookVector)
	local where = CFrame.lookAlong(at + UNDER, look) * CFrame.new(beside, 0, -0.3)
	Marble.tile(where, SIDE, STAYS, color)
	Marble.dust(where.Position, math.ceil(4 * cue.Detail), SIDE / 2)
end

local function airJump(cue: ClientTypes.Cue)
	step(cue, cue.At.Position, 0.45, Marble.Ivory)
	cue:Wait(SECOND_AFTER)
	step(cue, Hands.feet(cue.Body), -0.45, Marble.Lacquer)
end

return { AirJump = airJump }

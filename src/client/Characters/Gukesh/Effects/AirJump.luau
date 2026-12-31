--!strict
--[[
	The second jump: he has seen himself one square higher, and then he is. His shape in light stands up there before him and is gone
	when he fills it; below, the square he was on closes.
]]

local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Look = require("../Look")

local HIGHER = 4.2 -- studs, as high as Config.Feel.Jump.Air carries him
local FOLDS = 3 -- frames until his hands are folded: that is how he sees himself
local THERE = 13 -- frames until he has arrived
local SQUARE = 3

local function lifted(cue: ClientTypes.Cue)
	local body = cue.Body
	local start = body.Root.CFrame
	local goal = start + Vector3.new(0, HIGHER, 0)
	local floor = CFrame.lookAlong(cue.At.Position, Vector3.yAxis, Look.flat(start.LookVector))
	Fx.square(floor, SQUARE, 0.08, Look.Gold, { Hold = 0.16 })
	cue:Wait(FOLDS)
	local draw, give = Look.ghost(body, Look.Ghost)
	cue.Maid:Add(Hands.draw(body, THERE - FOLDS, function(_, t)
		local now = body.Root.Position -- he may be steered: it waits where he will be
		draw(CFrame.new(now.X - start.X, 0, now.Z - start.Z) * goal, 0.45 + 0.55 * t ^ 2)
	end, give))
	cue:Wait(THERE - FOLDS)
	Fx.square(floor + Vector3.new(0, HIGHER, 0), SQUARE * 0.8, 0.06, Look.Ghost, { Hold = 0.1 })
end

return { AirJump = lifted }

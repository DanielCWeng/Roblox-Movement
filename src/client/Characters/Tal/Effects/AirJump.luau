--!strict
--[[
	The Pawn Step: under his foot stands a pawn, in the middle of the air. He steps on it, it is as surprised as he is, and falls. Then it
	isn't there any more either.
]]

local ClientTypes = require("../../../ClientTypes")
local Hands = require("../../../Moves/Hands")
local Look = require("../Look")
local Pool = require("../../../Fx/Pool")
local Timeline = require("../../../Fx/Timeline")

local TALL = 1.7
local PRESSED = 0.1 -- seconds he stands on it
local FALLS = 0.75
local GRAVITY = 46

local function steps(cue: ClientTypes.Cue)
	local flat = Look.flat(cue.At.LookVector)
	local top = cue.At.Position - Vector3.new(0, 0.1, 0)
	local stands = CFrame.lookAlong(top - Vector3.new(0, TALL, 0), flat)
	local pawn = Look.piece("Pawn", TALL)
	pawn.Parent = workspace:FindFirstChild("Effects")
	Look.puff(stands.Position + Vector3.new(0, TALL / 2, 0), 2.4, 0.3)
	Timeline.add(FALLS, function(t)
		local now = t * FALLS
		local falls = math.max(0, now - PRESSED)
		local squeezed = if falls == 0 then 0.14 * math.sin(now / PRESSED * math.pi) else 0
		pawn:PivotTo(
			stands
				* CFrame.new(0, -squeezed * TALL - GRAVITY / 2 * falls ^ 2, 0.8 * falls)
				* CFrame.Angles(4.4 * falls, 0, 1.6 * falls)
		)
		pawn:ScaleTo(math.max(0.05, 1 - math.clamp((t - 0.75) / 0.25, 0, 1)))
	end, function()
		Look.puff(pawn:GetPivot().Position, 1.6, 0.25)
		pawn:PivotTo(Pool.Away)
		pawn:Destroy()
	end)
	cue.Maid:Add(Hands.draw(cue.Body, 30, function(_, t)
		Look.opens(cue.Body, 0.9 * math.sin(t * math.pi))
	end, function()
		Look.opens(cue.Body, 0)
	end))
end

return { AirJump = steps }

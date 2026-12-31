--!strict
-- He leaves his own crouch behind, the square under it stays lit, and an arrow says where he went: it was a premove.

local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Ink = require("../../../Fx/Ink")
local Look = require("../Look")
local Timeline = require("../../../Fx/Timeline")

local STAYS = 0.36 -- seconds
local SQUARE = 3.4
local LINES = { -0.7, 0, 0.7 } -- beside the middle of the body

local function square(at: Vector3)
	local frame = Ink.frame({ Color = Look.Mint, Material = Enum.Material.Neon })
	Timeline.add(STAYS, function(t)
		frame.Place(Fx.down(at), SQUARE * (1 - 0.35 * t), 0.26 * (1 - t) + 0.02)
	end, function()
		Ink.release(frame)
	end)
end

local function airJump(cue: ClientTypes.Cue)
	local feet = cue.At.Position
	square(feet)
	cue:Wait(1) -- until he has crouched
	Fx.afterimage(cue.Body, Look.Mint, STAYS)
	cue:Wait(3)
	local now = Hands.feet(cue.Body)
	for i, side in LINES do
		local lift = (cue.At * CFrame.new(side, 0, 0)).Position - feet
		Look.line(feet + lift, now + lift + Vector3.new(0, 1.5, 0), if i == 2 then 0.22 else 0.1, 0.24, Look.Mint)
	end
	local way: Vector3 = cue.Data.Direction
	if way.Magnitude > 0.1 then
		local arrow = Look.arrow(Look.Amber)
		local to = feet + Vector3.new(0, 3.4, 0) + way.Unit * 5.5
		Timeline.add(0.26, function(t)
			arrow.Place(feet:Lerp(to, math.max(0, t * 1.6 - 0.6)), feet:Lerp(to, math.min(1, 0.4 + t * 2)), 0.26)
		end, arrow.Give)
	end
end

return { AirJump = airJump }

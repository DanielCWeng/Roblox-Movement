--!strict
-- Marker: where his next helper will land, on the floor and only for himself, for as long as he is still choosing.

local Aim = require("../../Control/Aim")
local ClientTypes = require("../../ClientTypes")
local Glow = require("./Glow")
local Hands = require("../../Moves/Hands")
local Paint = require("./Paint")

local Marker = {}

-- frames: until the server decides. The same sum as Aiming.spot on the server, without its walls.
function Marker.follow(cue: ClientTypes.Cue, radius: number, frames: number)
	if not cue.Mine then
		return
	end
	local range = (cue.Move and cue.Move.Params and (cue.Move.Params :: any).Range) or 60
	local body = cue.Body
	local edge, middle = Glow.circle(18, Paint.Green, true), Glow.circle(6, Paint.Window)
	local stop = Hands.draw(body, frames, function(frame, t)
		local feet = Hands.feet(body)
		local point = Aim.point()
		local way = Vector3.new(point.X - feet.X, 0, point.Z - feet.Z)
		if way.Magnitude > range or way:Dot(workspace.CurrentCamera.CFrame.LookVector) < 0 then
			way = Paint.flat(workspace.CurrentCamera.CFrame.LookVector) * range
		end
		local at = CFrame.new(Glow.floor(feet + way + Vector3.new(0, 3, 0)))
		edge.Place(at * CFrame.Angles(0, frame * 0.03, 0), radius * (1.25 - 0.25 * math.min(1, t * 4)), 0.3, 0.1)
		middle.Place(at, 0.8, 0.2, 0.2)
	end, function()
		edge.Release()
		middle.Release()
	end)
	cue.Maid:Add(stop)
end

return Marker

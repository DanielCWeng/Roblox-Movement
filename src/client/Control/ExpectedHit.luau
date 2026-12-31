--!strict
--[[
	ExpectedHit: whom the own move touches on this screen, before the server has said so, for the first spark and the first frames
	of hitstop. It decides nothing: the server's answer replaces it.
]]

local Aim = require("./Aim")
local Bodies = require("../Bodies")
local ClientTypes = require("../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Facing = require("./Facing")
local Overlay = require("./Overlay")
local Own = require("./Own")
local Shapes = require("@game/ReplicatedStorage/Shared/Core/Shapes")
local Stature = require("@game/ReplicatedStorage/Shared/Core/Stature")
local Types = require("@game/ReplicatedStorage/Shared/Types")

type Body = ClientTypes.Body

local Feel = Config.Feel
local HALF = Config.Fight.Health.HurtboxHalfSize
local RADIUS = (HALF[1] + HALF[3]) / 2
local MOST_STOP = 3 -- frames of hitstop we dare to show before the server has decided

local ExpectedHit = {}

-- The nearest body that the attack touches on this screen, and where.
function ExpectedHit.touched(cast: Own.Cast): { Body: Body, At: Vector3 }?
	local move, own = cast.Move, Own.Body
	local hit = move.Hit or (move.Hits and move.Hits[1])
	local shape = hit and hit.Shape
	if not shape or not own or move.Family == "Projectile" or move.Family == "Summon" then
		return nil -- somebody or something else strikes, from elsewhere
	end
	local from = own.Root.Position
	local at = CFrame.lookAt(from, from + Facing.direction())
	local throughWalls = move.Params ~= nil and move.Params.ThroughWalls == true
	local nearest, best = nil, math.huge
	for _, body in Bodies.all() do
		if not Aim.mayHurt(body) or (body.Model:GetAttribute("Downed") and not (hit :: Types.Hit).Grounded) then
			continue
		end
		local there = Overlay.position(body)
		local p = at:PointToObjectSpace(there)
		local scale = Stature.girth(body.Character, body.Model:GetAttribute("Style"))
		local distance = (there - from).Magnitude
		if
			distance < best
			and Shapes.touches(shape, p.X, p.Y, p.Z, RADIUS * scale, HALF[2] * scale)
			and (throughWalls or Aim.sees(body))
		then
			nearest, best = body, distance
		end
	end
	if not nearest then
		return nil
	end
	local there = Overlay.position(nearest)
	return { Body = nearest, At = there + (from - there).Unit * 0.9 + Vector3.new(0, 0.4, 0) }
end

function ExpectedHit.stopFrames(cast: Own.Cast, victim: Body): number
	local hit = cast.Move.Hit or (cast.Move.Hits and cast.Move.Hits[1])
	local frames = (hit and hit.Stop) or 0
	if victim.Model:GetAttribute("Blocking") then
		frames *= Feel.Hitstop.BlockedMultiplier
	end
	return math.min(math.floor(frames + 0.5), MOST_STOP)
end

return ExpectedHit

--!strict
--[[
	Release: nobody hangs in the air. A body without a floor under it falls; one that doesn't, or that trembles on the
	spot, is held by things that are closer together than it is wide. After Config.Feel.Release.Seconds it is let go to the
	nearest free side: a hop out of the gap first, and if that doesn't get it out either, it is put there.
]]

local Clearance = require("./Clearance")
local ClientTypes = require("../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Motion = require("./Motion")
local Paths = require("@game/ReplicatedStorage/Shared/Core/Paths")

type Body = ClientTypes.Body

local Rules = Config.Feel.Release
local SIDES = 16
local STEP = 0.5 -- studs between two places that are looked at

local Release = {
	Count = 0, -- how often it was needed; the tests read it
}

local anchor: Vector3? = nil -- where the body has been hanging about
local since = 0
local stood = 0 -- seconds with a floor, without a break
local hopped = false -- out of this place already, in vain

local rays = RaycastParams.new()
rays.FilterType = Enum.RaycastFilterType.Exclude
rays.RespectCanCollide = true
local boxes = OverlapParams.new()
boxes.FilterType = Enum.RaycastFilterType.Exclude
boxes.RespectCanCollide = true
boxes.MaxParts = 1

local function feetOf(body: Body): Vector3
	return body.Root.Position - Vector3.new(0, body.Humanoid.HipHeight + body.Root.Size.Y / 2, 0)
end

-- The nearest place beside the body where one can stand or fall on, as a way from here: up first, then over.
-- What the body is caught in touches it, and a sweep doesn't see that: so every place is looked at by itself.
local function nearest(feet: Vector3): Vector3?
	local best, bestCost = nil, math.huge
	for lift = 0, Rules.Lift, STEP do
		local up = Vector3.new(0, lift, 0)
		if lift > 0 and not Clearance.open(feet, up, rays) then
			break
		end
		for i = 1, SIDES do
			local angle = i / SIDES * 2 * math.pi
			local side = Vector3.new(math.cos(angle), 0, math.sin(angle))
			for studs = 1, math.min(Rules.Reach, bestCost - lift - STEP), STEP do
				local way = side * studs
				if not Clearance.open(feet + up, way, rays) then
					break
				elseif
					Clearance.free(feet + up + way, boxes) and Clearance.lands(feet + up + way, Rules.Reach, rays)
				then
					best, bestCost = up + way, studs + lift
					break
				end
			end
		end
	end
	return best
end

local function letGo(body: Body)
	rays.FilterDescendantsInstances = { body.Model.Parent :: Instance }
	boxes.FilterDescendantsInstances = rays.FilterDescendantsInstances
	local way = nearest(feetOf(body))
	if not way then
		return
	end
	Release.Count += 1
	local flat = Vector3.new(way.X, 0, way.Z)
	if hopped then
		Motion.put(body.Root.CFrame + way)
	else
		Motion.carry(Paths.climb(0, flat.Magnitude, way.Y, way.Y, Rules.Frames, 0), flat, { GiveUp = Rules.Studs })
	end
	hopped = not hopped
end

function Release.become()
	anchor, stood, hopped = nil, 0, false
end

-- Every frame. free: nothing but the ground and the walls has a say in where the body is.
function Release.step(body: Body, dt: number, airborne: boolean, free: boolean)
	stood = if airborne then 0 else stood + dt
	local at = body.Root.Position
	if stood > Rules.StandsSeconds then
		anchor, hopped = nil, false
	elseif not free then
		anchor = nil -- the hop out of the gap comes by here as well, so whether there was one is kept
	elseif not anchor or (at - anchor).Magnitude > Rules.Studs then
		anchor, since = at, os.clock()
	elseif os.clock() - since > Rules.Seconds then
		letGo(body)
		anchor = nil
	end
end

return Release

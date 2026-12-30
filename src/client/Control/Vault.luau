--!strict
--[[
	Vault: a sprint into something low goes over it. Owner: CORE_FEEL. This looks for the way; Motion carries the body.
	Numbers: Config.Feel.Vault. Off in duels and domains, where nobody should be moved by surprise.
]]

local ClientTypes = require("../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Paths = require("@game/ReplicatedStorage/Shared/Core/Paths")

local Rules = Config.Feel.Vault
local REACH_SECONDS = 0.1 -- how early it starts: this long before the body would touch
local BODY = 1.2 -- half a body, seen from the side
local KNEE = Config.Feel.Walk.StepUp
local HEAD_ON = math.cos(math.rad(40))

local Vault = {}

local rays = RaycastParams.new()
rays.FilterType = Enum.RaycastFilterType.Exclude
rays.RespectCanCollide = true

local function cast(from: Vector3, way: Vector3): RaycastResult?
	return workspace:Raycast(from, way, rays)
end

-- How far it goes on at that height; nil if farther than one can hop over: then one stays on top.
local function depthOf(front: Vector3, direction: Vector3, height: number): number?
	for depth = 1, Rules.MaxDepth do
		local floor = cast(front + direction * depth + Vector3.new(0, height + 0.5, 0), Vector3.new(0, -height - 1, 0))
		if not floor or floor.Position.Y < front.Y + height - KNEE then
			return depth
		end
	end
	return nil
end

-- The path over whatever is ahead, or nil if there is nothing, or nothing that can be climbed.
function Vault.find(body: ClientTypes.Body, wish: Vector3, speed: number): Paths.Path?
	if speed < Rules.MinSpeed or wish.Magnitude < 0.5 or body.Model:GetAttribute("Arena") ~= "Town" then
		return nil
	end
	rays.FilterDescendantsInstances = { body.Model.Parent :: Instance }
	local root = body.Root
	local direction = wish.Unit
	local feet = root.Position - Vector3.new(0, body.Humanoid.HipHeight + root.Size.Y / 2, 0)
	local wall = cast(feet + Vector3.new(0, KNEE, 0), direction * (speed * REACH_SECONDS + BODY))
	if not wall or -wall.Normal:Dot(direction) < HEAD_ON then
		return nil
	end
	local toWall = wall.Distance
	-- From above, just behind the front: how high is it?
	local above = Rules.MaxClimbHeight + 1
	local top = cast(feet + direction * (toWall + 0.4) + Vector3.new(0, above, 0), Vector3.new(0, -above, 0))
	if not top or top.Normal.Y < 0.7 then
		return nil
	end
	-- On a staircase the feet are higher by the time they get there: what counts is the last step.
	local before = cast(feet + direction * (toWall - 0.2) + Vector3.new(0, KNEE, 0), Vector3.new(0, -KNEE, 0))
	if before and top.Position.Y - before.Position.Y < KNEE then
		return nil
	end
	local height = top.Position.Y - feet.Y
	if height > Rules.MaxClimbHeight or height < KNEE then
		return nil
	end
	-- Is there room for a body up there?
	local tall = body.Humanoid.HipHeight + root.Size.Y + 1
	if cast(top.Position + Vector3.new(0, 0.2, 0), Vector3.new(0, tall, 0)) then
		return nil
	end
	local frames = if height <= Rules.MaxHeight then Rules.VaultFrames else Rules.ClimbFrames
	local depth = depthOf(feet + direction * toWall, direction, height)
	if depth and height <= Rules.MaxHeight then
		return Paths.climb(toWall, toWall + depth + BODY, height, 0, frames, speed)
	end
	return Paths.climb(toWall, toWall + BODY + 0.5, height, height, frames, speed)
end

return Vault

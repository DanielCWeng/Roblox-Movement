--!strict
--[[
	Vault: a sprint into something low goes over it. This looks for the way; Motion carries the body.
	Numbers: Config.Feel.Vault. Off in duels and domains, where nobody should be moved by surprise.
	Nobody starts before Clearance has said that a body fits all the way over and can stand or fall on behind it.
]]

local Clearance = require("./Clearance")
local ClientTypes = require("../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Paths = require("@game/ReplicatedStorage/Shared/Core/Paths")

local Rules = Config.Feel.Vault
local REACH_SECONDS = 0.1 -- how early it starts: this long before the body would touch
local BODY = 1.2 -- half a body, seen from the side
local ON_TOP = BODY + 0.5 -- studs from the front of a thing to where one stands on it
local KNEE = Config.Feel.Walk.StepUp
local HEAD_ON = math.cos(math.rad(40))
local BENDS = { CFrame.identity, CFrame.Angles(0, math.rad(20), 0), CFrame.Angles(0, math.rad(-20), 0) }

local Vault = {}

local rays = RaycastParams.new()
rays.FilterType = Enum.RaycastFilterType.Exclude
rays.RespectCanCollide = true

local tried: Vector3? = nil -- the edge of the last way that was given out
local refused: Vector3? = nil -- the edge that did not let the body over
local refusedUntil = 0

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

-- The path over whatever is ahead and its direction, or nil if there is nothing, or nothing that can be climbed.
function Vault.find(body: ClientTypes.Body, wish: Vector3, speed: number): (Paths.Path?, Vector3)
	if speed < Rules.MinSpeed or wish.Magnitude < 0.5 or body.Model:GetAttribute("Arena") ~= "Town" then
		return nil, wish
	end
	rays.FilterDescendantsInstances = { body.Model.Parent :: Instance }
	local root = body.Root
	local direction = wish.Unit
	local feet = root.Position - Vector3.new(0, body.Humanoid.HipHeight + root.Size.Y / 2, 0)
	local wall = cast(feet + Vector3.new(0, KNEE, 0), direction * (speed * REACH_SECONDS + BODY))
	if not wall or -wall.Normal:Dot(direction) < HEAD_ON then
		return nil, wish
	end
	if refused and os.clock() < refusedUntil and (wall.Position - refused).Magnitude < Rules.SameEdgeStuds then
		return nil, wish
	end
	local toWall = wall.Distance
	-- From above, just behind the front: how high is it?
	local above = Rules.MaxClimbHeight + 1
	local top = cast(feet + direction * (toWall + 0.4) + Vector3.new(0, above, 0), Vector3.new(0, -above, 0))
	if not top or top.Normal.Y < 0.7 then
		return nil, wish
	end
	-- On a staircase the feet are higher by the time they get there: what counts is the last step.
	local before = cast(feet + direction * (toWall - 0.2) + Vector3.new(0, KNEE, 0), Vector3.new(0, -KNEE, 0))
	if before and top.Position.Y - before.Position.Y < KNEE then
		return nil, wish
	end
	local height = top.Position.Y - feet.Y
	if height > Rules.MaxClimbHeight or height < KNEE then
		return nil, wish
	end
	local hop = height <= Rules.MaxHeight
	local frames = if hop then Rules.VaultFrames else Rules.ClimbFrames
	local depth = if hop then depthOf(feet + direction * toWall, direction, height) else nil
	-- Beside a corner there is room a little to the left or to the right of straight ahead.
	for _, turn in BENDS do
		local way = turn * direction
		local function free(studs: number): boolean
			return Clearance.over(feet, way, height + Paths.CLEARANCE, studs, rays)
		end
		if depth and free(toWall + depth + BODY) then
			tried = wall.Position
			return Paths.climb(toWall, toWall + depth + BODY, height, 0, frames, speed), way
		elseif free(toWall + ON_TOP) then
			tried = wall.Position
			return Paths.climb(toWall, toWall + ON_TOP, height, height, frames, speed), way
		end
	end
	return nil, wish
end

-- The way over was blocked after all: leave that edge alone for a while.
function Vault.failed()
	refused, refusedUntil = tried, os.clock() + Rules.RetrySeconds
end

return Vault

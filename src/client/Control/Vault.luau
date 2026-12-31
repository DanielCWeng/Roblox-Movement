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
local BEHIND = { 0.4, ON_TOP } -- studs behind the front where the height is measured: a low edge may have more behind it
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

-- How much higher than the feet is what lies there? nil if one can't stand on it.
local function heightAt(feet: Vector3, at: Vector3): number?
	local above = Rules.MaxClimbHeight + 1
	local top = cast(at + Vector3.new(0, above, 0), Vector3.new(0, -above, 0))
	return if top and top.Normal.Y >= 0.7 then top.Position.Y - feet.Y else nil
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

-- The way over an edge of that height, straight ahead or bent a little: beside a corner there is room to one side.
local function wayOver(
	feet: Vector3,
	direction: Vector3,
	front: number,
	height: number,
	speed: number
): (Paths.Path?, Vector3)
	local hop = height <= Rules.MaxHeight
	local frames = if hop then Rules.VaultFrames else Rules.ClimbFrames
	local depth = if hop then depthOf(feet + direction * front, direction, height) else nil
	for _, turn in BENDS do
		local way = turn * direction
		if depth then
			local behind = front + depth + BODY
			local over = Clearance.over(feet, way, height, behind, rays)
			if over then
				return Paths.climb(front, behind, height, 0, frames, speed, over), way
			end
		end
		local over = Clearance.over(feet, way, height, front + ON_TOP, rays)
		if over then
			return Paths.climb(front, front + ON_TOP, height, height, frames, speed, over), way
		end
	end
	return nil, direction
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
	local reach = speed * REACH_SECONDS + BODY
	local wall = cast(feet + Vector3.new(0, KNEE, 0), direction * (reach + Rules.EavesStuds))
	if not wall or -wall.Normal:Dot(direction) < HEAD_ON then
		return nil, wish
	end
	if refused and os.clock() < refusedUntil and (wall.Position - refused).Magnitude < Rules.SameEdgeStuds then
		return nil, wish
	end
	local toWall = wall.Distance
	local lowest = KNEE
	for _, behind in BEHIND do
		local height = heightAt(feet, feet + direction * (toWall + behind))
		if not height or height > Rules.MaxClimbHeight or height < lowest then
			break
		end
		-- On a staircase the feet are higher by the time they get there: what counts is the last step.
		local before = cast(feet + direction * (toWall - 0.2) + Vector3.new(0, KNEE, 0), Vector3.new(0, -KNEE, 0))
		if before and feet.Y + height - before.Position.Y < KNEE then
			break
		end
		-- A roof sticks out over the wall below it: one goes up in front of the roof.
		local eaves = cast(feet + Vector3.new(0, height - 0.2, 0), direction * toWall)
		local front = if eaves then eaves.Distance else toWall
		if front > reach then
			break
		end
		local path, way = wayOver(feet, direction, front, height, speed)
		if path then
			tried = wall.Position
			return path, way
		end
		lowest = height + 0.1
	end
	return nil, wish
end

-- The way over was blocked after all: leave that edge alone for a while.
function Vault.failed()
	refused, refusedUntil = tried, os.clock() + Rules.RetrySeconds
end

return Vault

--!strict
--[[
	WallHits: tells who is thrown into what. Owner: CORE_FEEL. A player's throw is flown by their own client, so the server
	doesn't wait for the body to arrive: it follows the same path ahead of time and speaks up when the body gets there.
	What a wall does to them (damage, cracks, breaking) is up to whoever listens:
		WallHits.Hit:Connect(function(hit) ... end)       once per throw
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")
local FightTypes = require("../Fight/FightTypes")
local Fighters = require("../Fight/Fighters")
local Paths = require("@game/ReplicatedStorage/Shared/Core/Paths")
local Signal = require("@game/ReplicatedStorage/Shared/Vendor/Signal")

type Fighter = FightTypes.Fighter
export type WallHit = {
	Victim: Fighter,
	Part: BasePart,
	At: Vector3, -- on the wall
	Normal: Vector3,
	Speed: number, -- studs per second, flat
}

local FPS = Config.Feel.FPS
local STRIDE = 2 -- frames between two looks along the path
local BODY = 1 -- half a body, seen from the side
local HEIGHTS = { 1, -0.8 } -- from the middle of the body: chest and knees
local SLOPE = 0.6 -- the upward part of a normal: what lies flatter is a floor

local WallHits = {
	Hit = Signal.new() :: Signal.Signal<WallHit>,
}

local coming: { [Fighter]: { Due: number, Hit: WallHit } } = {} -- Due: the victim's own time, which stands still in hitstop

local rays = RaycastParams.new()
rays.FilterType = Enum.RaycastFilterType.Exclude
rays.RespectCanCollide = true

local function wallBetween(from: Vector3, to: Vector3): RaycastResult?
	local way = to - from
	local reach = way + Vector3.new(way.X, 0, way.Z).Unit * BODY
	local nearest: RaycastResult? = nil
	for _, height in HEIGHTS do
		local hit = workspace:Raycast(from + Vector3.new(0, height, 0), reach, rays)
		if hit and hit.Normal.Y < SLOPE and (not nearest or hit.Distance < nearest.Distance) then
			nearest = hit
		end
	end
	return nearest
end

-- The victim starts along this path now.
function WallHits.expect(victim: Fighter, path: Paths.Path, direction: Vector3)
	coming[victim] = nil
	local flat = Vector3.new(direction.X, 0, direction.Z)
	if flat.Magnitude < 0.01 or (path.At(path.Frames)) < 1 then
		return -- straight up or down
	end
	flat = flat.Unit
	rays.FilterDescendantsInstances = { workspace:FindFirstChild("Fighters") :: Instance }
	local start = victim.Root.Position
	local before = start
	for frame = STRIDE, math.ceil(path.Frames), STRIDE do
		local along, _, up = path.At(math.min(frame, path.Frames))
		local at = start + flat * along + Vector3.new(0, up, 0)
		local hit = wallBetween(before, at)
		if hit then
			coming[victim] = {
				Due = Fighters.time(victim) + (frame - STRIDE) / FPS,
				Hit = {
					Victim = victim,
					Part = hit.Instance :: BasePart,
					At = hit.Position,
					Normal = hit.Normal,
					Speed = (path.At(path.Frames)) / path.Frames * FPS,
				},
			}
			return
		end
		before = at
	end
end

function WallHits.forget(victim: Fighter)
	coming[victim] = nil
end

function WallHits.step()
	for victim, one in coming do
		if Fighters.get(victim.Id) ~= victim then
			coming[victim] = nil
		elseif Fighters.time(victim) >= one.Due then
			coming[victim] = nil
			WallHits.Hit:Fire(one.Hit)
		end
	end
end

return WallHits

--!strict
--[[
	WallHits: tells who is thrown into what. Owner: CORE_FEEL. A player's throw is flown by their own client, so the server
	doesn't wait for the body to arrive: it follows the same path ahead of time and speaks up when the body gets there.
	What a wall does to them (damage, cracks, breaking) is up to whoever listens:
		WallHits.Hit:Connect(function(hit) ... end)       once for everything in the way of a throw
	What gives way doesn't end the flight: whoever knows says so ahead of time in WallHits.GivesWay.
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
	Distance: number, -- studs of the whole throw
	Way: Vector3, -- flat, length 1
	Body: Vector3, -- where the middle of the body is then
	Through: boolean, -- it gives way
	First: boolean, -- of this throw: only the first one hurts
}

local FPS = Config.Feel.FPS
local STRIDE = 2 -- frames between two looks along the path
local BODY = 1 -- half a body, seen from the side
local MOST = 4 -- things in the way of one throw
local HEIGHTS = { 1, -0.8 } -- from the middle of the body: chest and knees
local SLOPE = 0.6 -- the upward part of a normal: what lies flatter is a floor

local WallHits = {
	Hit = Signal.new() :: Signal.Signal<WallHit>,
	Slammed = Signal.new() :: Signal.Signal<Fighter>, -- straight into the floor
	-- Set by World/BreakSystem. The part, and all that breaks with it, is out of the way of the rest of the flight.
	GivesWay = nil :: ((WallHit) -> { BasePart }?)?,
	Foreseen = Signal.new() :: Signal.Signal<Fighter, { WallHit }>, -- at the start of a throw that goes through something
}

type Coming = { Due: number, Hit: WallHit } -- Due: the victim's own time, which stands still in hitstop
local coming: { [Fighter]: { Coming } } = {}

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
	local distance = path.At(path.Frames)
	if flat.Magnitude < 0.01 or distance < 1 then
		return -- straight up or down
	end
	flat = flat.Unit
	local ignored: { Instance } = { workspace:FindFirstChild("Fighters") :: Instance }
	rays.FilterDescendantsInstances = ignored
	local start = victim.Root.Position
	local before = start
	local list: { Coming } = {}
	local through = {}
	local frame = STRIDE
	while frame <= math.ceil(path.Frames) and #list < MOST do
		local along, _, up = path.At(math.min(frame, path.Frames))
		local at = start + flat * along + Vector3.new(0, up, 0)
		local found = wallBetween(before, at)
		if not found then
			before = at
			frame += STRIDE
			continue
		end
		local hit: WallHit = {
			Victim = victim,
			Part = found.Instance :: BasePart,
			At = found.Position,
			Normal = found.Normal,
			Speed = distance / path.Frames * FPS,
			Distance = distance,
			Way = flat,
			Body = Vector3.new(found.Position.X, before.Y, found.Position.Z),
			Through = false,
			First = #list == 0,
		}
		table.insert(list, { Due = Fighters.time(victim) + (frame - STRIDE) / FPS, Hit = hit })
		local open = WallHits.GivesWay and WallHits.GivesWay(hit)
		if not open then
			break
		end
		hit.Through = true
		table.insert(through, hit)
		for _, part in open do
			table.insert(ignored, part)
		end
		rays.FilterDescendantsInstances = ignored
	end
	if #list > 0 then
		coming[victim] = list
	end
	if #through > 0 then
		WallHits.Foreseen:Fire(victim, through)
	end
end

function WallHits.forget(victim: Fighter)
	coming[victim] = nil
end

function WallHits.step()
	for victim, list in coming do
		if Fighters.get(victim.Id) ~= victim then
			coming[victim] = nil
			continue
		end
		while list[1] and Fighters.time(victim) >= list[1].Due do
			WallHits.Hit:Fire((table.remove(list, 1) :: Coming).Hit)
		end
		if #list == 0 and coming[victim] == list then
			coming[victim] = nil
		end
	end
end

return WallHits

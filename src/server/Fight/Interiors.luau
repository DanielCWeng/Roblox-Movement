--!strict
--[[
	Interiors: the solid part of a domain: the floor and the walls high above the map, and the shell that stays on it.
	All of it is invisible; the clients build what one sees (client/Characters/<Id>/World).

	Every slot in use has a sign, the folder "Slot<n>": who opened it and where its cover stands. Messages get lost and people
	arrive late, so this, and not a message, is what a client goes by in the end (client/Scenes/DomainWatch).
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")
local FightTypes = require("./FightTypes")
local Things = require("./Things")
local Trove = require("@game/ReplicatedStorage/Shared/Vendor/Trove")

type Fighter = FightTypes.Fighter

export type Room = {
	Slot: number,
	Center: CFrame, -- top of the floor
	Radius: number,
	Walls: { BasePart },
	Sign: Folder,
	Cover: FightTypes.Maid?, -- what stands on the map
	Maid: FightTypes.Maid,
}

local PLAN = Config.Place.DomainSlots
local RULES = Config.Fight.Domain
local FLOOR_THICKNESS = 4
local WALL_THICKNESS = 4
local WALL_PIECES = 24
local SHELL_PIECES = 12

local Interiors = {}

local taken: { [number]: Room } = {}

local folder = Instance.new("Folder")
folder.Name = "Interiors"
folder.Parent = workspace

local function solid(name: string, size: Vector3, at: CFrame): BasePart
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.Transparency = 1
	part.CanQuery = false -- cameras and shots must not notice it
	part.CastShadow = false
	part.Size = size
	part.CFrame = at
	part.Parent = folder
	return part
end

-- A ring of upright blocks. Returns them in order.
local function ring(name: string, center: CFrame, radius: number, height: number, pieces: number): { BasePart }
	local parts = {}
	local width = 2 * (radius + WALL_THICKNESS) * math.tan(math.pi / pieces)
	for i = 1, pieces do
		local at = center
			* CFrame.Angles(0, i / pieces * math.pi * 2, 0)
			* CFrame.new(0, height / 2, -(radius + WALL_THICKNESS / 2))
		table.insert(parts, solid(name, Vector3.new(width, height, WALL_THICKNESS), at))
	end
	return parts
end

function Interiors.hasRoom(): boolean
	for slot = 1, RULES.Slots do
		if not taken[slot] then
			return true
		end
	end
	return false
end

-- Takes a free slot and builds floor and walls. nil if all are in use.
function Interiors.open(): Room?
	for slot = 1, RULES.Slots do
		if taken[slot] then
			continue
		end
		local center = CFrame.new(PLAN.First[1] + PLAN.Apart * (slot - 1), PLAN.First[2], PLAN.First[3])
		local maid: any = Trove.new()
		local width = 2 * (PLAN.FloorRadius + WALL_THICKNESS)
		local floor =
			solid("Floor", Vector3.new(width, FLOOR_THICKNESS, width), center * CFrame.new(0, -FLOOR_THICKNESS / 2, 0))
		floor.CanQuery = true -- effects look for the ground
		maid:Add(floor)
		local walls = ring("Wall", center, PLAN.FloorRadius, PLAN.WallHeight, WALL_PIECES)
		for _, wall in walls do
			maid:Add(wall)
		end
		local sign = Instance.new("Folder")
		sign.Name = `Slot{slot}`
		sign.Parent = folder
		maid:Add(sign)
		local room: Room = {
			Slot = slot,
			Center = center,
			Radius = PLAN.FloorRadius,
			Walls = walls,
			Sign = sign,
			Cover = nil,
			Maid = maid,
		}
		taken[slot] = room
		return room
	end
	return nil
end

function Interiors.close(room: Room)
	if taken[room.Slot] == room then
		taken[room.Slot] = nil
		Interiors.uncover(room)
		room.Maid:Clean()
	end
end

-- The walls come closer. Whoever is outside is brought in by Domains.
function Interiors.resize(room: Room, radius: number)
	room.Radius = radius
	for i, wall in room.Walls do
		wall.CFrame = room.Center
			* CFrame.Angles(0, i / WALL_PIECES * math.pi * 2, 0)
			* CFrame.new(0, PLAN.WallHeight / 2, -(radius + WALL_THICKNESS / 2))
	end
end

-- Where the feet go: 1 is the owner, 2 stands opposite, everybody else in an arc on the same circle.
function Interiors.mark(room: Room, index: number): CFrame
	local owner = room.Center * CFrame.new(0, 0, RULES.MarkDistance / 2)
	if index == 1 then
		return owner
	end
	local step = math.ceil((index - 2) / 2) * (if index % 2 == 1 then 1 else -1)
	local around = owner * CFrame.Angles(0, math.rad(step * RULES.ArcDegrees), 0)
	return around * CFrame.new(0, 0, -RULES.MarkDistance) * CFrame.Angles(0, math.pi, 0)
end

-- The nearest place on the floor, a little away from the wall.
function Interiors.inside(room: Room, at: Vector3): Vector3
	local center = room.Center.Position
	local offset = Vector3.new(at.X - center.X, 0, at.Z - center.Z)
	local most = room.Radius - 3
	if offset.Magnitude > most then
		offset = offset.Unit * most
	end
	return center + offset
end

-- What stays on the map: a drum nobody can walk through, which people outside can strike. `at` is the floor under it.
-- owners: one, or the two of a clash.
function Interiors.cover(
	room: Room,
	at: CFrame,
	arena: string,
	owners: { Fighter },
	struck: (by: Fighter, damage: number) -> ()
)
	Interiors.uncover(room)
	local maid: any = Trove.new()
	room.Cover = maid
	for _, part in ring("Shell", at, RULES.ShellRadius - WALL_THICKNESS, RULES.ShellHeight, SHELL_PIECES) do
		maid:Add(part)
	end
	maid:Add(Things.add({
		Arena = arena,
		At = at,
		Radius = RULES.ShellRadius,
		Height = RULES.ShellHeight,
		Owner = owners[1],
		Struck = struck,
	}))
	local sign = room.Sign
	sign:SetAttribute("Character", owners[1].Character.Id)
	sign:SetAttribute("Against", if owners[2] then owners[2].Character.Id else nil)
	sign:SetAttribute("Cover", at)
end

function Interiors.uncover(room: Room)
	local cover = room.Cover
	if cover then
		room.Cover = nil
		room.Sign:SetAttribute("Cover", nil)
		cover:Clean()
	end
end

return Interiors

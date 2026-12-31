--[[
	Walker: where can somebody get to on foot? For the live tests of the map.
	Lays a grid over the table, finds every floor in it on which a body has room, and joins the ones between which one can
	walk, climb, drop or jump, a second time in the air as well. No physics: the numbers are those of docs/v3/MAP.md, section 1.
]]

local roblox = require("@lune/roblox")

local Feel = require("../../src/shared/Config/Feel")
local Place = require("../../src/shared/Config/Place")
local Instances = require("../../tools/viewer/lib/Instances")
local Shapes = require("../../tools/viewer/lib/Shapes")

local Vector3, CFrame = roblox.Vector3, roblox.CFrame
local DATA = Instances.Fields.data

local STEP = 3 -- studs between two points of the grid
local HALF = Place.Table.HalfSize - 6
local GRAVITY = 196.2
local SKY = 150
local DEEP = -66 -- under the bed of the subway
local GROUND = -1 -- what is lower is under the table
local CLIMB = 8.5
local STAIR = 1.4
-- A jump from a sprint and a second one in the air: how high, for how many seconds up, and how far down one still aims.
local FIRST, SECOND = Feel.Jump.Power, Feel.Jump.Air.Power
local LEAP = {
	High = (FIRST ^ 2 + SECOND ^ 2) / (2 * GRAVITY) - 0.3,
	Rising = (FIRST + SECOND) / GRAVITY,
	Down = 30,
	Speed = Feel.Walk.SprintSpeed,
	Arcs = { 1, 6 }, -- studs over the higher end: close over the edge, or over something in between
}
local WALKABLE = 0.64 -- of the normal: 50 degrees
local WIDTH = 0.95 -- half a body
local WAYS = {} -- short steps, for tight corners
for x = -2, 2 do
	for z = -2, 2 do
		table.insert(WAYS, Vector3.new(x, 0, z))
	end
end
local HEIGHTS = { 2.4, 3.2, 4 } -- of the body, where it may touch nothing; what is lower is a step

local Walker = {}
Walker.__index = Walker

export type Spot = {
	X: number,
	Y: number,
	Z: number,
	I: number,
	K: number,
	Part: any,
	Out: { Spot },
	Into: { Spot },
	Reached: number?, -- the how-manieth spot one got to
	Back: number?,
	Tried: number?, -- so many were reached when somebody last tried to leap here
}

-- Only looks where it is told to: `free` and `floor`, without the grid.
function Walker.eye(machine: any): any
	local rays = machine.globals.RaycastParams.new()
	rays.RespectCanCollide = true
	local boxes = machine.globals.OverlapParams.new()
	boxes.RespectCanCollide = true
	local self = setmetatable({
		space = machine:service("Workspace"),
		rays = rays,
		boxes = boxes,
		spots = {},
		columns = {},
	}, Walker)
	return self
end

-- counts: is this place (a body over a floor) one anybody could be at? The others aren't looked at.
function Walker.new(machine: any, counts: ((any) -> boolean)?): any
	local self = Walker.eye(machine)
	self.counts = counts
	self:survey()
	self:join()
	return self
end

-- Room for a body whose feet are here?
function Walker:free(x: number, y: number, z: number): boolean
	for _, part in self.space:GetPartBoundsInBox(CFrame.new(x, y + 3.2, z), Vector3.new(2, 3.6, 2), self.boxes) do
		local data, frame = part[DATA], part.CFrame
		for _, height in HEIGHTS do
			local own = frame:PointToObjectSpace(Vector3.new(x, y + height, z))
			local a, b, c = Shapes.closest(data.shape, data.half.X, data.half.Y, data.half.Z, own.X, own.Y, own.Z)
			if (Vector3.new(a, b, c) - own).Magnitude < WIDTH then
				return false
			end
		end
	end
	return true
end

function Walker:floor(x: number, top: number, z: number): any
	return self.space:Raycast(Vector3.new(x, top, z), Vector3.new(0, DEEP - top, 0), self.rays)
end

function Walker:survey()
	local count = HALF // STEP
	for i = -count, count do
		for k = -count, count do
			local x, z = i * STEP, k * STEP
			local column, top = {}, SKY
			while top > DEEP + 1 do
				local hit = self:floor(x, top, z)
				if not hit then
					break
				end
				local y = hit.Position.Y
				local counts = not self.counts or self.counts(Vector3.new(x, y + 3, z))
				if counts and hit.Normal.Y > WALKABLE and self:free(x, y, z) then
					local spot: Spot = { X = x, Y = y, Z = z, I = i, K = k, Part = hit.Instance, Out = {}, Into = {} }
					table.insert(column, spot)
					table.insert(self.spots, spot)
				end
				-- Down through whatever that was.
				top = y - 0.3
				while
					top > DEEP
					and #self.space:GetPartBoundsInBox(CFrame.new(x, top, z), Vector3.one * 0.1, self.boxes) > 0
				do
					top -= 0.5
				end
			end
			self.columns[i * 1000 + k] = column
		end
	end
end

function Walker:column(i: number, k: number): { Spot }
	return self.columns[i * 1000 + k] or {}
end

local function link(a: Spot, b: Spot)
	table.insert(a.Out, b)
	table.insert(b.Into, a)
end

-- Does one land on this spot when one falls from so high, or is there a floor in between?
function Walker:falls(high: number, spot: Spot): boolean
	local hit = self:floor(spot.X, high + 0.5, spot.Z)
	return hit ~= nil and hit.Position.Y < spot.Y + 0.6
end

-- Nothing over the head on the way straight up to this height: a ceiling is thinner than the steps one looks in.
function Walker:rises(spot: Spot, high: number): boolean
	local head = Vector3.new(spot.X, spot.Y + 3, spot.Z)
	return self.space:Raycast(head, Vector3.new(0, high + 3 - head.Y, 0), self.rays) == nil
end

function Walker:passes(a: Spot, b: Spot): boolean
	local up = b.Y - a.Y
	local high = math.max(a.Y, b.Y)
	if up > CLIMB then
		return false
	elseif up > STAIR and not (self:rises(a, high) and self:free(a.X, high, a.Z)) then
		return false
	elseif up < -STAIR and not (self:free(b.X, high, b.Z) and self:falls(high, b)) then
		return false
	end
	return self:free((a.X + b.X) / 2, high, (a.Z + b.Z) / 2)
end

local HALF_AROUND = { { 1, -1 }, { 1, 0 }, { 1, 1 }, { 0, 1 } } -- the other half has looked at these already

function Walker:join()
	for _, spot in self.spots do
		for _, way in HALF_AROUND do
			for _, other in self:column(spot.I + way[1], spot.K + way[2]) do
				local there = self:passes(spot, other)
				if there then
					link(spot, other)
				end
				-- On the level the way back is the same one.
				local back = there
				if math.abs(other.Y - spot.Y) > STAIR then
					back = self:passes(other, spot)
				end
				if back then
					link(other, spot)
				end
			end
		end
	end
end

-- The lowest floor on the table at the grid point nearest to this place.
function Walker:at(x: number, z: number): Spot?
	local lowest: Spot? = nil
	for _, spot in self:column(math.round(x / STEP), math.round(z / STEP)) do
		if spot.Y > GROUND and (not lowest or spot.Y < lowest.Y) then
			lowest = spot
		end
	end
	return lowest
end

local marked = 0

local function flood(from: Spot, ways: string, mark: string)
	if (from :: any)[mark] then
		return
	end
	local queue = { from }
	marked += 1
	(from :: any)[mark] = marked
	local head = 1
	while queue[head] do
		for _, nextOne in (queue[head] :: any)[ways] do
			if not nextOne[mark] then
				marked += 1
				nextOne[mark] = marked
				table.insert(queue, nextOne)
			end
		end
		head += 1
	end
end

-- How far one gets in the air before the feet are so much higher (or lower) than where they left.
local function reach(up: number): number
	return if up > LEAP.High or up < -LEAP.Down
		then 0
		else LEAP.Speed * (LEAP.Rising + math.sqrt(2 * (LEAP.High - up) / GRAVITY))
end
local CELLS = math.ceil(reach(-LEAP.Down) / STEP)

function Walker:arc(a: Spot, b: Spot, high: number, over: number): boolean
	local points = math.max(6, math.ceil(math.sqrt((a.X - b.X) ^ 2 + (a.Z - b.Z) ^ 2) / 2))
	for f = 0, points - 1 do
		local share = f / points
		local y = high + 0.3 + math.sin(share * math.pi) * over
		if not self:free(a.X + (b.X - a.X) * share, y, a.Z + (b.Z - a.Z) * share) then
			return false
		end
	end
	return true
end

function Walker:leaps(a: Spot, b: Spot): boolean
	local up = b.Y - a.Y
	if math.sqrt((a.X - b.X) ^ 2 + (a.Z - b.Z) ^ 2) > reach(up) then
		return false
	end
	local high = math.max(a.Y, b.Y)
	if up < -STAIR and not self:falls(high, b) then
		return false
	elseif up > STAIR and not self:rises(a, high) then
		return false
	end
	for _, over in LEAP.Arcs do
		if high + over <= a.Y + LEAP.High + 1 and self:arc(a, b, high, over) then
			return true
		end
	end
	return false
end

-- Marks every spot one can get to from here, and every one from which one can get here.
function Walker:explore(from: Spot)
	flood(from, "Out", "Reached")
	local around = {}
	for di = -CELLS, CELLS do
		for dk = -CELLS, CELLS do
			if di * di + dk * dk <= CELLS * CELLS then
				table.insert(around, { di, dk })
			end
		end
	end
	-- From near to far: most leaps are short ones, and those are quickly looked at.
	table.sort(around, function(a, b)
		return a[1] ^ 2 + a[2] ^ 2 < b[1] ^ 2 + b[2] ^ 2
	end)
	local function leapTo(spot: Spot): boolean
		local before = spot.Tried or 0
		spot.Tried = marked
		for _, way in around do
			for _, other in self:column(spot.I + way[1], spot.K + way[2]) do
				if other.Reached and other.Reached > before and self:leaps(other, spot) then
					link(other, spot)
					flood(spot, "Out", "Reached")
					return true
				end
			end
		end
		return false
	end
	local again = true
	while again do
		again = false
		for _, spot in self.spots do
			again = (not spot.Reached and leapTo(spot)) or again
		end
	end
	flood(from, "Into", "Back")
end

-- The grid is coarse. Can one get from here to a spot with a way back, in steps of one stud? What is found out holds for
-- everything that leads here, so that a roof full of such spots is only searched once.
function Walker:escapes(from: Spot): boolean
	if not from.Back and self:creeps(from) then
		flood(from, "Into", "Back")
	end
	return from.Back ~= nil
end

function Walker:creeps(from: Spot): boolean
	local seen, queue, head = {}, { Vector3.new(from.X, from.Y, from.Z) }, 1
	while queue[head] and head < 1500 do
		local at = queue[head]
		head += 1
		for _, way in WAYS do
			local point = at + way
			local name = `{point.X},{point.Z}`
			local hit = not seen[name] and self:floor(point.X, at.Y + CLIMB, point.Z)
			seen[name] = true
			if hit and self:free(point.X, math.max(hit.Position.Y, at.Y), point.Z) then
				if point.X % STEP == 0 and point.Z % STEP == 0 then
					for _, spot in self:column(point.X // STEP, point.Z // STEP) do
						if spot.Back and math.abs(spot.Y - hit.Position.Y) < 0.5 then
							return true
						end
					end
				end
				table.insert(queue, Vector3.new(point.X, hit.Position.Y, point.Z))
			end
		end
	end
	return false
end

return Walker

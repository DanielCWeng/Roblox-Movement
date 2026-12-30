--[[
	Walker: where can somebody get to on foot? For the live tests of the map.
	Lays a grid over the table, finds every floor in it on which a body has room, and joins the ones between which one can
	walk, climb, drop or jump. No physics: the numbers are those of docs/v3/MAP.md, section 1.
]]

local roblox = require("@lune/roblox")

local Instances = require("../../tools/viewer/lib/Instances")
local Shapes = require("../../tools/viewer/lib/Shapes")

local Vector3, CFrame = roblox.Vector3, roblox.CFrame
local DATA = Instances.Fields.data

local STEP = 3 -- studs between two points of the grid
local HALF = 198
local SKY = 150
local DEEP = -66 -- under the bed of the subway
local GROUND = -1 -- what is lower is under the table
local CLIMB = 8.5
local STAIR = 1.4
local LEAP = { Cells = 4, Up = 4, Down = 30 } -- a jump from a sprint: 12 studs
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
	Reached: boolean?,
	Back: boolean?,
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

function Walker.new(machine: any): any
	local self = Walker.eye(machine)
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
				if hit.Normal.Y > WALKABLE and self:free(x, y, z) then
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

function Walker:passes(a: Spot, b: Spot): boolean
	local up = b.Y - a.Y
	local high = math.max(a.Y, b.Y)
	if up > CLIMB then
		return false
	elseif up > STAIR and not self:free(a.X, high, a.Z) then
		return false
	elseif up < -STAIR and not (self:free(b.X, high, b.Z) and self:falls(high, b)) then
		return false
	end
	return self:free((a.X + b.X) / 2, high, (a.Z + b.Z) / 2)
end

function Walker:join()
	for _, spot in self.spots do
		for di = -1, 1 do
			for dk = -1, 1 do
				if di ~= 0 or dk ~= 0 then
					for _, other in self:column(spot.I + di, spot.K + dk) do
						if self:passes(spot, other) then
							link(spot, other)
						end
					end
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

local function flood(from: Spot, ways: string, mark: string)
	if (from :: any)[mark] then
		return
	end
	local queue = { from }
	(from :: any)[mark] = true
	local head = 1
	while queue[head] do
		for _, nextOne in (queue[head] :: any)[ways] do
			if not nextOne[mark] then
				nextOne[mark] = true
				table.insert(queue, nextOne)
			end
		end
		head += 1
	end
end

function Walker:leaps(a: Spot, b: Spot): boolean
	local up = b.Y - a.Y
	if up > LEAP.Up or up < -LEAP.Down then
		return false
	end
	local high = math.max(a.Y, b.Y)
	if up < -STAIR and not self:falls(high, b) then
		return false
	end
	for f = 0, 5 do
		local share = f / 6
		local y = high + 0.3 + math.sin(share * math.pi)
		if not self:free(a.X + (b.X - a.X) * share, y, a.Z + (b.Z - a.Z) * share) then
			return false
		end
	end
	return true
end

-- Marks every spot one can get to from here, and every one from which one can get here.
function Walker:explore(from: Spot)
	flood(from, "Out", "Reached")
	local again = true
	while again do
		again = false
		for _, spot in self.spots do
			for di = -LEAP.Cells, LEAP.Cells do
				for dk = -LEAP.Cells, LEAP.Cells do
					if spot.Reached or di * di + dk * dk > LEAP.Cells * LEAP.Cells then
						continue
					end
					for _, other in self:column(spot.I + di, spot.K + dk) do
						if other.Reached and self:leaps(other, spot) then
							link(other, spot)
							flood(spot, "Out", "Reached")
							again = true
							break
						end
					end
				end
			end
		end
	end
	flood(from, "Into", "Back")
end

-- The grid is coarse. Can one get from here to a spot with a way back, in steps of one stud?
function Walker:escapes(from: Spot): boolean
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

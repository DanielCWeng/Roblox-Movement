--!strict
--[[
	Floor: what an effect does to the ground: cracks, dust, squares that light up, arrows.
	Everything lies on the grid of the board: cracks run along squares, slabs tilt up as whole tiles.
]]

local Build = require("../Model/Build")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Ink = require("./Ink")
local Paper = require("./Paper")
local Pool = require("./Pool")
local Quality = require("./Quality")
local Timeline = require("./Timeline")
local Whose = require("./Whose")

local IVORY = Build.rgb(Config.Art.Colors.Ivory)
local EBONY = Build.rgb(Config.Art.Colors.Ebony)
local FLAG = Build.rgb(Config.Art.Colors.Flag)

local GRID = 2 -- studs between two cracks that run side by side
local LIFT = 0.04
local DUST_CLEAR = 0.55 -- it lies round the feet of whoever has just been hit

local Floor = {}

local random = Random.new()

local function out(t: number): number -- fast, then slow
	return 1 - (1 - t) ^ 3
end

-- Cracks that run from the middle along the squares, and at the rim whole tiles that tip up.
function Floor.crack(at: Vector3, radius: number, seconds: number?)
	local height, ground = Paper.floor(at, 14)
	local detail = Quality.at(at)
	if not (height and ground) or detail == 0 then
		return
	end
	local life = seconds or 2.2
	local dark = ground.Color:Lerp(EBONY, 0.75)
	local middle = Vector3.new(at.X, height, at.Z)
	local turn = CFrame.Angles(0, random:NextNumber(0, math.pi / 2), 0)

	local lines: { { Part: BasePart, From: Vector3, To: Vector3, Wide: number, Begin: number } } = {}
	local arms = math.max(4, math.round((5 + radius * 0.5) * detail))
	for arm = 1, arms do
		local way = math.floor((arm - 1) * 4 / arms) -- the side it goes to; it steps sideways now and then
		local point = Vector3.zero
		local steps = math.max(2, math.round(radius / GRID * random:NextNumber(0.6, 1)))
		for step = 1, steps do
			local side = if step > 1 and random:NextNumber() < 0.45 then random:NextInteger(0, 1) * 2 - 1 else 0
			local direction = CFrame.Angles(0, math.rad(90 * (way + side)), 0) * Vector3.new(0, 0, -1)
			local nextPoint = point + direction * GRID * random:NextNumber(0.7, 1.15)
			table.insert(lines, {
				Part = Pool.take("Block", Vector3.one * 0.05, Pool.Away, { Color = dark }),
				From = point,
				To = nextPoint,
				Wide = 0.34 * (1 - (step - 1) / steps) + 0.08,
				Begin = (step - 1) / steps * 0.6,
			})
			point = nextPoint
		end
	end

	local slabs: { { Part: BasePart, Stand: CFrame, Size: Vector3 } } = {}
	if radius >= 5 then
		local count = math.round((4 + radius * 0.7) * detail)
		for i = 1, count do
			local angle = (i + random:NextNumber(-0.3, 0.3)) / count * math.pi * 2
			local size = Vector3.new(1, 0.5, 1) * (radius * random:NextNumber(0.13, 0.24) + 0.3)
			local place = CFrame.Angles(0, angle, 0) * CFrame.new(0, 0, -radius * random:NextNumber(0.62, 0.95))
			table.insert(slabs, {
				Part = Pool.take("Block", size, Pool.Away, {
					Color = ground.Color:Lerp(EBONY, random:NextNumber(0.05, 0.3)),
					Material = ground.Material,
				}),
				Stand = place * CFrame.Angles(math.rad(random:NextNumber(22, 48)), random:NextNumber(-0.4, 0.4), 0),
				Size = size,
			})
		end
	end

	local origin = CFrame.new(middle) * turn
	Timeline.add(life, function(t)
		local now = t * life
		local sink = math.clamp((now - life + 0.5) / 0.5, 0, 1)
		for _, line in lines do
			local grown = math.clamp((now / 0.09 - line.Begin) / 0.4, 0, 1)
			local way = line.To - line.From
			local length = math.max(way.Magnitude * grown, 0.02)
			line.Part.Size = Vector3.new(line.Wide * (1 - sink), 0.05, length + line.Wide * 0.5)
			line.Part.CFrame = origin
				* CFrame.lookAlong(line.From + way.Unit * length / 2 + Vector3.new(0, LIFT, 0), way.Unit)
			line.Part.Transparency = if grown == 0 then 1 else sink
		end
		local up = math.clamp(now / 0.07, 0, 1)
		local over = if now < 0.2 then math.sin(up * math.pi) * 0.5 else 0
		for _, slab in slabs do
			local rise = (up - 1 - sink * 1.2) * slab.Size.Y * 2
			slab.Part.CFrame = origin * CFrame.new(0, rise + over + slab.Size.X * 0.12, 0) * slab.Stand
		end
	end, function()
		for _, line in lines do
			Pool.give(line.Part)
		end
		for _, slab in slabs do
			Pool.give(slab.Part)
		end
	end)
end

-- Low, wide, in the colour of the floor: flat blocks that roll outward and thin out.
function Floor.dust(at: Vector3, size: number)
	local height, ground = Paper.floor(at, 8)
	local detail = Quality.at(at, size < 3)
	if not (height and ground) or detail == 0 then
		return
	end
	local color = ground.Color:Lerp(IVORY, 0.6)
	local count = math.max(3, math.round((4 + size * 1.3) * detail))
	for i = 1, count do
		local angle = (i + random:NextNumber(-0.4, 0.4)) / count * math.pi * 2
		local way = Vector3.new(math.cos(angle), 0, math.sin(angle))
		local far = size * random:NextNumber(0.55, 1.1)
		local big = size * random:NextNumber(0.12, 0.25)
		local spin = random:NextNumber(-2, 2)
		local part = Pool.take("Block", Vector3.one * 0.1, Pool.Away, { Color = color, Transparency = DUST_CLEAR })
		Timeline.add(random:NextNumber(0.35, 0.6), function(t)
			local grow = 0.4 + 0.6 * out(t)
			part.Size = Vector3.new(big * grow, big * grow * 0.75, big * grow)
			part.CFrame = CFrame.new(
				Vector3.new(at.X, height + big * (0.25 + 0.5 * t), at.Z) + way * far * (0.25 + 0.75 * out(t))
			) * CFrame.Angles(spin * t, angle + spin * t, 0)
			part.Transparency = DUST_CLEAR + (1 - DUST_CLEAR) * t * t
		end, function()
			Pool.give(part)
		end)
	end
end

export type SquareOptions = {
	Depth: number?, -- default: as wide as `size`
	Danger: boolean?, -- it's meant for the local player: a second edge in Flag
	Hold: number?, -- seconds it stays full
}

--[[
	A telegraph. `at` is its middle, its -z the way it points. The squares light up from the middle outward and the last
	one is full after `seconds`: that's when it hits. Returns a function that ends it early.
]]
function Floor.square(at: CFrame, size: number, seconds: number, color: Color3, options: SquareOptions?): () -> ()
	local deep = options and options.Depth or size
	local hold = options and options.Hold or 0.08
	local height = Paper.floor(at.Position, 14)
	local flat = Vector3.new(at.LookVector.X, 0, at.LookVector.Z)
	local place = CFrame.lookAlong(
		Vector3.new(at.X, (height or at.Y) + 0.06, at.Z),
		if flat.Magnitude > 0.01 then flat.Unit else -Vector3.zAxis
	)
	-- A warning is never quiet, whoever it comes from.
	local isQuiet = Whose.isQuiet()
	Whose.set(isQuiet and not (options and options.Danger))
	local parts: { BasePart } = {}
	local function part(partSize: Vector3, where: CFrame, partColor: Color3): BasePart
		local made = Pool.take("Block", partSize, place * where, { Color = partColor, Material = Enum.Material.Neon })
		table.insert(parts, made)
		return made
	end

	local function edge(x: number, z: number, wide: number, partColor: Color3, y: number)
		part(Vector3.new(x + wide, 0.05, wide), CFrame.new(0, y, -z / 2), partColor)
		part(Vector3.new(x + wide, 0.05, wide), CFrame.new(0, y, z / 2), partColor)
		part(Vector3.new(wide, 0.05, z - wide), CFrame.new(-x / 2, y, 0), partColor)
		part(Vector3.new(wide, 0.05, z - wide), CFrame.new(x / 2, y, 0), partColor)
	end
	edge(size, deep, 0.22, color, 0)
	if options and options.Danger then
		edge(size + 0.6, deep + 0.6, 0.22, FLAG, 0)
	end

	local across = math.clamp(math.round(size / 4), 1, 6)
	local along = math.clamp(math.round(deep / 4), 1, 6)
	local cell = Vector3.new(size / across, 0.04, deep / along)
	local cells: { { Part: BasePart, Far: number, Dark: boolean } } = {}
	local farthest = 0.001
	for x = 1, across do
		for z = 1, along do
			local px, pz = (x - (across + 1) / 2) * cell.X, (z - (along + 1) / 2) * cell.Z
			local far = math.max(math.abs(px) / size, math.abs(pz) / deep)
			farthest = math.max(farthest, far)
			local made = part(Vector3.new(cell.X - 0.12, 0.04, cell.Z - 0.12), CFrame.new(px, -0.02, pz), color)
			table.insert(cells, { Part = made, Far = far, Dark = (x + z) % 2 == 0 })
		end
	end

	Whose.set(isQuiet)

	local total = seconds + hold
	return Timeline.add(total, function(t)
		local filled = t * total / seconds
		for _, one in cells do
			local begin = one.Far / farthest * 0.7
			local lit = if across * along == 1 then filled else math.clamp((filled - begin) / 0.3, 0, 1)
			if across * along == 1 then
				one.Part.Size = Vector3.new(cell.X * math.min(lit, 1), 0.04, cell.Z * math.min(lit, 1))
			end
			one.Part.Transparency = 1 - lit * (if one.Dark then 0.62 else 0.42)
		end
		if filled >= 1 then
			for _, one in cells do
				one.Part.Transparency = 0.15
			end
		end
	end, function()
		for _, one in parts do
			Pool.give(one)
		end
	end)
end

-- An arrow like on an analysis board. It is drawn from one end to the other, waits, and thins out.
function Floor.arrow(from: Vector3, to: Vector3, width: number, seconds: number, color: Color3): () -> ()
	local way = to - from
	local length = way.Magnitude
	if length < 0.5 then
		return function() end
	end
	local head = math.min(width * 2.2, length * 0.6)
	local frame = CFrame.lookAlong(from, way.Unit)
	local shaft = Pool.take("Block", Vector3.one * 0.1, frame, { Color = color, Material = Enum.Material.Neon })
	local shade = Pool.take("Block", Vector3.one * 0.1, frame, { Color = EBONY })
	local point = Ink.spike({ Color = color, Material = Enum.Material.Neon })
	local pointShade = Ink.spike({ Color = EBONY })
	return Timeline.add(seconds, function(t)
		local now = t * seconds
		local drawn = out(math.clamp(now / math.min(0.14, seconds * 0.4), 0, 1))
		local thin = 1 - math.clamp((now - seconds + 0.12) / 0.12, 0, 1)
		local long = math.max(length * drawn - head, 0.05)
		local wide = math.max(width * thin, 0.02)
		shaft.Size = Vector3.new(wide, 0.08, long)
		shaft.CFrame = frame * CFrame.new(0, 0, -long / 2)
		shade.Size = Vector3.new(wide + 0.24, 0.05, long + 0.12)
		shade.CFrame = frame * CFrame.new(0, -0.05, -long / 2 + 0.06)
		local tip = frame * CFrame.new(0, 0, -long) * CFrame.Angles(0, 0, math.pi / 2)
		point.Place(tip, head, wide * 2.4)
		pointShade.Place(tip * CFrame.new(-0.05, 0, 0.12), head + 0.4, wide * 2.4 + 0.5)
	end, function()
		Pool.give(shaft)
		Pool.give(shade)
		Ink.release(point)
		Ink.release(pointShade)
	end)
end

return Floor

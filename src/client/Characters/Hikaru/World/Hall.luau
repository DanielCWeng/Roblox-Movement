--!strict
--[[
	Hall: the inside of One Plus Zero. A black floor like still water, the lines of a board on it, trees of variations all round,
	and the great dial on the horizon, whose light lies on the floor in strips. The same builder makes the half of a clash.
]]

local Branches = require("./Branches")
local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Dial = require("./Dial")
local Look = require("../Look")
local Paper = require("../../../Fx/Paper")
local Quality = require("../../../Fx/Quality")

type Strip = { Part: BasePart, Z: number }
export type Hall = {
	Center: CFrame,
	Trees: { Branches.Tree },
	Dial: Dial.Dial,
	Floor: BasePart,
	Strips: { Strip }, -- what lies on the floor across
	Long: { BasePart }, -- the board's lines that run along z
	Side: number?,
	Gone: boolean,
}

local NEON = Enum.Material.Neon
local WALL = Color3.fromRGB(6, 10, 17)
local FLOOR = Color3.fromRGB(9, 13, 20)
local CHIPS = Color3.fromRGB(30, 54, 60) -- what breaks out of the floor
local LINE = Color3.fromRGB(26, 58, 64)
local HORIZON = Color3.fromRGB(58, 122, 124)
local WIDE, CELL = 330, 12 -- of the floor, and of one square on it
local DIAL_FAR, DIAL_HIGH = 152, 37
local NEARER, SMALLER = 0.58, 0.6 -- in a clash: the roof over both halves is lower than his own
local WALL_FAR, WALL_HIGH = 176, 230
local MANY = 26 -- parts per frame while building
-- Turn round the middle (0 is under the dial), how far, how high, how often it splits.
local TREES = {
	{ 34, 122, 84, 5 },
	{ -33, 116, 96, 5 },
	{ 68, 108, 74, 4 },
	{ -72, 112, 70, 4 },
	{ 112, 104, 88, 5 },
	{ -108, 110, 78, 4 },
	{ 154, 112, 72, 4 },
	{ -152, 106, 92, 5 },
}
local LOST_FROM, LOST_OVER = 20, 34 -- studs of floor lost in a clash: when his trees begin to wither, and how long it takes

local Hall = {}

local all: { [Instance]: Hall } = {}

-- side: nil for all of it, 1 or -1 for the half behind +z or -z.
function Hall.build(folder: Folder, center: CFrame, maid: ClientTypes.Maid, side: number?): Hall
	-- The dial stands in front of the owner; in a clash, behind him.
	local ahead = center * CFrame.Angles(0, if side == 1 then math.pi else 0, 0)
	local random = Random.new(60)
	local detailed = Quality.limits().Detail >= 0.6
	local made = 0
	local function rest(parts: number)
		made += parts
		if made >= MANY then
			made = 0
			task.wait()
		end
	end
	local function plain(size: Vector3, at: CFrame, color: Color3, glows: boolean?): BasePart
		local part = Build.part("Block", size, at, color, {
			Material = if glows then NEON else Enum.Material.SmoothPlastic,
			Anchored = true,
			Shadow = false,
		})
		part.Parent = folder
		rest(1)
		return part
	end

	local deep = if side then WIDE / 2 else WIDE
	local floor = plain(Vector3.new(WIDE, 1, deep), center * CFrame.new(0, -0.5, (side or 0) * deep / 2), FLOOR)
	local near, small = if side then NEARER else 1, if side then SMALLER else 1
	local high = DIAL_HIGH * small
	local face = ahead * CFrame.new(0, high, -DIAL_FAR * near) * CFrame.Angles(0, math.pi, 0)
	local dial = Dial.build(folder, face, high, small)
	rest(MANY)
	local hall: Hall = {
		Center = center,
		Trees = {},
		Dial = dial,
		Floor = floor,
		Strips = {},
		Long = {},
		Side = side,
		Gone = false,
	}
	all[folder] = hall
	-- What one really stands on is the server's, grey and out of sight: cracks and rubble take their colour from it.
	local _, ground = Paper.floor(center.Position)
	local grey = ground and ground.Color
	if ground then
		ground.Color = CHIPS
	end
	maid:Add(function()
		all[folder] = nil
		if ground and grey then
			ground.Color = grey
		end
	end)
	if not side then
		plain(Vector3.new(WIDE + 40, 2, WIDE + 40), center * CFrame.new(0, WALL_HIGH - 10, 0), WALL, true)
		local wide = 2 * WALL_FAR * math.tan(math.pi / 12) + 2
		for i = 0, 11 do
			local at = center * CFrame.Angles(0, i / 12 * math.pi * 2, 0) * CFrame.new(0, 0, -WALL_FAR)
			plain(Vector3.new(wide, WALL_HIGH, 2), at * CFrame.new(0, WALL_HIGH / 2 - 5, 0), WALL, true)
			plain(Vector3.new(wide, 0.7, 0.4), at * CFrame.new(0, 0.6, 1.4), HORIZON, true)
			if detailed then
				plain(
					Vector3.new(wide * random:NextNumber(0.3, 0.8), 0.25, 0.4),
					at * CFrame.new(random:NextNumber(-9, 9), random:NextNumber(3, 7), 1.4),
					LINE,
					true
				)
			end
		end
	end

	local function across(z: number, wide: number, thick: number, x: number, y: number, color: Color3)
		if side and z * side < 0 then
			return
		end
		local part = plain(Vector3.new(wide, 0.06, thick), center * CFrame.new(x, y, z), color, true)
		table.insert(hall.Strips, { Part = part, Z = z })
	end
	local step = if detailed then CELL else CELL * 2
	for i = -6, 6 do
		local at = i * step
		if math.abs(at) <= CELL * 6 then
			across(at, CELL * 12, 0.14, 0, 0, LINE)
			local long = plain(
				Vector3.new(0.14, 0.06, CELL * (if side then 6 else 12)),
				center * CFrame.new(at, 0, (side or 0) * CELL * 3),
				LINE,
				true
			)
			table.insert(hall.Long, long)
		end
	end
	-- The dial's light on the water: strips that get wider and closer together towards it.
	local strips = if detailed then 34 else 16
	for i = 1, strips do
		local share = i / strips
		local z = -(14 + (DIAL_FAR * near - 18) * share)
		local wide = (5 + 62 * share ^ 1.5) * random:NextNumber(0.4, 1)
		local x = random:NextNumber(-1, 1) * wide * 0.25
		local color = FLOOR:Lerp(Look.Mint, 0.26 + 0.6 * share * random:NextNumber(0.6, 1))
		across(if side == 1 then -z else z, wide, random:NextNumber(0.2, 0.5) + share * 0.8, x, 0.01, color)
	end

	for _, place in TREES do
		local turn = math.rad(place[1])
		if side and math.cos(turn) < 0.1 then
			continue
		end
		local foot = ahead
			* CFrame.Angles(0, turn, 0)
			* CFrame.new(0, 0, -place[2] * near)
			* CFrame.Angles(0, math.pi, 0)
		local levels = if detailed and not side then place[4] else 4
		table.insert(hall.Trees, Branches.tree(folder, foot, place[3] * small, levels, detailed, random))
		rest(MANY)
	end
	return hall
end

function Hall.of(folder: Instance): Hall?
	return all[folder]
end

-- The one this place in the world is part of.
function Hall.at(place: Vector3): Hall?
	for _, hall in all do
		if (hall.Center.Position - place).Magnitude < 90 then
			return hall
		end
	end
	return nil
end

-- Every frame. seconds: the lowest clock in the room.
function Hall.run(hall: Hall, seconds: number, now: number)
	if hall.Gone then
		return
	end
	Dial.show(hall.Dial, seconds, now)
	for _, tree in hall.Trees do
		Branches.pulse(tree, now)
	end
end

function Hall.grow(hall: Hall, share: number)
	for _, tree in hall.Trees do
		Branches.grow(tree, share)
	end
end

-- seconds: how long ago it began to end.
function Hall.fall(hall: Hall, seconds: number)
	hall.Gone = true
	Hall.grow(hall, math.clamp(1 - seconds * 2.2, 0, 1))
	Dial.crack(hall.Dial, seconds)
end

-- Half of a clash: only what lies on its own side of the seam. Whoever loses ground, loses lines.
function Hall.cut(hall: Hall, seam: number)
	local side = hall.Side or 1
	local far = WIDE / 2
	local deep = math.max(1, far - seam * side)
	hall.Floor.Size = Vector3.new(WIDE, 1, deep)
	hall.Floor.CFrame = hall.Center * CFrame.new(0, -0.5, side * (far - deep / 2))
	for _, strip in hall.Strips do
		strip.Part.Transparency = if (strip.Z - seam) * side > 0 then 0 else 1
	end
	local left = math.max(0.1, CELL * 6 - seam * side)
	for _, line in hall.Long do
		line.Size = Vector3.new(line.Size.X, line.Size.Y, left)
		local x = hall.Center:PointToObjectSpace(line.Position).X
		line.CFrame = hall.Center * CFrame.new(x, 0, side * (CELL * 6 - left / 2))
	end
	Hall.grow(hall, 1 - math.clamp((seam * side - LOST_FROM) / LOST_OVER, 0, 0.75))
end

return Hall

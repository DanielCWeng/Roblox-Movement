--!strict
--[[
	Meadow: the inside of her domain. A chessboard mown into the grass of a summer field, and round it what belongs there: red
	cottages with white corners, birches, a lake, a pole with a wreath, a few cows that don't care, and a sun that stands on the
	edge of the world and doesn't go down. The lanes that tremble are made of the same squares, so they are really there one by one.
	The same builder makes the half of a clash.
]]

local Build = require("../../../Model/Build")
local CowBody = require("../Cow/Body")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local ClientTypes = require("../../../ClientTypes")
local Look = require("../Look")
local Moves = require("../Cow/Moves")
local Paper = require("../../../Fx/Paper")
local Quality = require("../../../Fx/Quality")
local RunService = game:GetService("RunService")

type Tile = { Part: BasePart, At: CFrame, X: number, Z: number, Color: Color3 }
type Loose = { Part: BasePart, At: CFrame }
type Trembling = { File: boolean, Lane: number, Back: boolean, Began: number, Seconds: number }
export type Meadow = {
	Center: CFrame,
	Folder: Folder,
	Side: number?,
	Tiles: { Tile },
	Parts: { Loose }, -- everything that is rolled up in the end
	Cows: { { Cow: CowBody.Cow, At: CFrame, Phase: number } },
	Lanes: { Trembling },
	Gone: boolean,
	Began: number,
}

local NEON, SMOOTH, GRASS = Enum.Material.Neon, Enum.Material.SmoothPlastic, Enum.Material.Grass
local RULES: any = (Characters.get("Anna").Domain :: any).Params
local CELL, LANES = RULES.LaneStuds, RULES.Lanes
local MOWN, SHORT = Color3.fromRGB(122, 176, 76), Color3.fromRGB(176, 214, 112)
local TALL, FAR_GRASS = Color3.fromRGB(104, 156, 70), Color3.fromRGB(92, 140, 78)
local HOT = Color3.fromRGB(255, 226, 120) -- a lane that something is about to use
local RED, RED_DARK = Color3.fromRGB(176, 58, 44), Color3.fromRGB(144, 44, 36)
local WHITE, ROOF = Color3.fromRGB(250, 246, 238), Color3.fromRGB(74, 62, 70)
local BARK, LEAF, LEAF_LIGHT =
	Color3.fromRGB(240, 236, 228), Color3.fromRGB(120, 172, 84), Color3.fromRGB(160, 200, 104)
local WOOD, LAKE = Color3.fromRGB(172, 144, 116), Color3.fromRGB(148, 176, 214)
local SUN, WAY = Color3.fromRGB(255, 218, 104), Color3.fromRGB(255, 206, 120)
-- From the horizon up.
local SKY = {
	Color3.fromRGB(242, 158, 92),
	Color3.fromRGB(230, 134, 112),
	Color3.fromRGB(190, 126, 148),
	Color3.fromRGB(122, 122, 178),
	Color3.fromRGB(82, 108, 172),
}
local FAR, SKY_SIDES, SKY_ROW = 210, 18, 38
local WOODS, PIECES = 176, 34 -- the line of trees: how far, how many
local MANY = 22 -- parts per frame while building
local SHAKES = 0.34 -- studs a square jumps

local Meadow = {}

local all: { [Instance]: Meadow } = {}

local at, turn = CFrame.new, Build.turn
local v = Vector3.new

function Meadow.of(folder: Instance): Meadow?
	return all[folder]
end

------------------------------------------------------------------------------------------------
-- What stands about
------------------------------------------------------------------------------------------------

type Add = (shape: Build.Shape, size: Vector3, at: CFrame, color: Color3, material: Enum.Material?) -> BasePart

-- Red with white corners. Its door looks along -z of `foot`.
local function cottage(add: Add, foot: CFrame, scale: number, detailed: boolean)
	local function put(size: Vector3, where: CFrame, color: Color3, glows: boolean?)
		add("Block", size * scale, foot * (where.Rotation + where.Position * scale), color, if glows then NEON else nil)
	end
	put(v(18, 9, 12), at(0, 4.5, 0), RED)
	put(v(18.4, 0.8, 12.4), at(0, 0.4, 0), Color3.fromRGB(150, 146, 146))
	for x = -1, 1, 2 do
		for z = -1, 1, 2 do
			put(v(0.9, 9, 0.9), at(9 * x, 4.5, 6 * z), WHITE)
		end
		-- The roof: two boards that lean on each other. The gable is a red wedge on each side of the ridge.
		put(v(20.4, 0.8, 9.4), at(0, 11.3, 3.4 * x) * turn(38 * x, 0, 0), ROOF)
		for z = -1, 1, 2 do
			add(
				"Wedge",
				v(0.6, 5.2, 6) * scale,
				foot * at(v(8.7 * x, 11.6, 3 * z) * scale) * turn(0, if z > 0 then 180 else 0, 0),
				RED_DARK
			)
		end
	end
	put(v(1.8, 5, 1.8), at(4.6, 14.4, 1.6), Color3.fromRGB(196, 120, 98))
	put(v(3.2, 6, 0.4), at(0, 3.4, -6.1), WHITE)
	put(v(2.4, 5.2, 0.5), at(0, 3.2, -6.15), Look.Sky)
	for x = -1, 1, 2 do
		put(v(3.6, 3.8, 0.4), at(5.6 * x, 5, -6.1), WHITE)
		put(v(2.8, 3, 0.5), at(5.6 * x, 5, -6.15), SUN, true) -- somebody is still up
		if detailed then
			put(v(2.8, 0.3, 0.6), at(5.6 * x, 5, -6.18), WHITE)
			put(v(0.3, 3, 0.6), at(5.6 * x, 5, -6.18), WHITE)
			put(v(3.8, 0.7, 1), at(5.6 * x, 2.8, -6.5), if x < 0 then Look.Pink else Look.Brass)
		end
	end
end

local function birch(add: Add, foot: CFrame, scale: number, random: Random)
	local lean = foot * turn(random:NextNumber(-4, 4), random:NextNumber(0, 360), random:NextNumber(-4, 4))
	add("Cylinder", v(20, 1.1, 1.1) * scale, lean * at(0, 10 * scale, 0) * turn(0, 0, 90), BARK)
	for i = 1, 3 do
		local y = (2.6 + i * 3.4 + random:NextNumber(-1, 1)) * scale
		add("Block", v(1.16, 0.5, 0.7) * scale, lean * at(0, y, 0) * turn(0, i * 120, 0), Look.Spot)
	end
	for i = 1, 3 do
		local a = i * 2.2
		local size = v(random:NextNumber(7, 9), random:NextNumber(6, 8), random:NextNumber(7, 9)) * scale
		add(
			"Ball",
			size,
			lean * at(v(math.cos(a) * 1.8, 14 + i * 3, math.sin(a) * 1.8) * scale),
			if i % 2 == 0 then LEAF else LEAF_LIGHT
		)
	end
end

-- The pole one dances round at midsummer: a cross, a wreath on each arm, leaves all the way up.
local function maypole(add: Add, foot: CFrame)
	add("Cylinder", v(26, 1, 1), foot * at(0, 13, 0) * turn(0, 0, 90), LEAF)
	add("Cylinder", v(13, 0.8, 0.8), foot * at(0, 20, 0), LEAF)
	add("Ball", v(2, 2, 2), foot * at(0, 26.4, 0), Look.Brass)
	for side = -1, 1, 2 do
		for i = 1, 10 do
			local a = i / 10 * math.pi * 2
			add(
				"Block",
				v(1.3, 0.8, 0.8),
				foot * at(5.4 * side, 16.4, 0) * CFrame.Angles(0, 0, a) * at(0, 2, 0),
				if i % 3 == 0 then Look.Pink elseif i % 3 == 1 then LEAF_LIGHT else WHITE
			)
		end
	end
end

-- Slanting rails between leaning posts, as they have been put up there for a thousand years.
local function fence(add: Add, from: Vector3, to: Vector3, posts: number)
	for i = 0, posts do
		local p = from:Lerp(to, i / posts)
		add("Block", v(0.5, 4.6, 0.5), CFrame.lookAlong(p + v(0, 2.1, 0), to - from) * turn(0, 0, 5), WOOD)
	end
	for i = 1, posts do
		local a, b = from:Lerp(to, (i - 1) / posts), from:Lerp(to, i / posts)
		for high = 1, 3 do
			local low, up = a + v(0, high * 1.1 - 0.4, 0), b + v(0, high * 1.1 + 0.8, 0)
			add("Block", v(0.24, 0.36, (up - low).Magnitude + 0.8), CFrame.lookAt((low + up) / 2, up), WOOD)
		end
	end
end

------------------------------------------------------------------------------------------------
-- All of it
------------------------------------------------------------------------------------------------

-- side: nil for all of it, 1 or -1 for the half behind +z or -z (a clash).
function Meadow.build(folder: Folder, center: CFrame, maid: ClientTypes.Maid, side: number?): Meadow
	local detailed = Quality.limits().Detail >= 0.6
	local random = Random.new(2403)
	local meadow: Meadow = {
		Center = center,
		Folder = folder,
		Side = side,
		Tiles = {},
		Parts = {},
		Cows = {},
		Lanes = {},
		Gone = false,
		Began = os.clock(),
	}
	all[folder] = meadow
	local made = 0
	local function add(
		shape: Build.Shape,
		size: Vector3,
		where: CFrame,
		color: Color3,
		material: Enum.Material?
	): BasePart
		local part = Build.part(shape, size, center * where, color, {
			Material = material or SMOOTH,
			Anchored = true,
			Shadow = false,
		})
		part.Parent = folder
		table.insert(meadow.Parts, { Part = part, At = where })
		made += 1
		if made % MANY == 0 then
			task.wait()
		end
		return part
	end
	local function mine(z: number): boolean
		return not side or z * side > -2
	end
	-- The ground one really stands on is the server's, grey and out of sight: turf takes its colour from it.
	local _, ground = Paper.floor(center.Position)
	local grey = ground and ground.Color
	if ground then
		ground.Color = MOWN
	end
	maid:Add(function()
		all[folder] = nil
		if ground and grey then
			ground.Color = grey
		end
	end)

	-- The board, mown into the grass
	for x = 1, LANES do
		for z = 1, LANES do
			local place = v((x - 0.5 - LANES / 2) * CELL, 0, (z - 0.5 - LANES / 2) * CELL)
			if not mine(place.Z) then
				continue
			end
			local where = at(place.X, -0.98, place.Z)
			local color = if (x + z) % 2 == 0 then MOWN else SHORT
			table.insert(
				meadow.Tiles,
				{ Part = add("Block", v(CELL, 2, CELL), where, color, GRASS), At = where, X = x, Z = z, Color = color }
			)
		end
	end
	-- The field round it: higher grass, then the far bank, and the lake between it and the sun.
	local edge = LANES * CELL / 2
	local wide = FAR * 2
	local halfway = if side then side * FAR / 2 else 0
	add("Block", v(wide, 2, if side then FAR else wide), at(0, -1.16, halfway), TALL, GRASS)
	for way = 0, 3 do
		local out = turn(0, way * 90, 0) * at(0, 0, -(edge + 3))
		if mine(out.Position.Z) then
			-- A swath of long grass along each side, so that the board is something that was cut out of it.
			for i = -4, 4 do
				local p = out * at(i * 10, 0.2, random:NextNumber(-1, 1))
				if mine(p.Position.Z) and math.abs(i) > 3 then
					add("Block", v(10, 1.6, 5), p, FAR_GRASS, GRASS)
				end
			end
		end
	end
	if mine(-1) then
		add("Block", v(230, 0.3, 96), at(-10, -0.04, -128), LAKE)
		for i = 1, 9 do
			-- The way of light on the water.
			add("Block", v(26 - i * 2.2, 0.14, 2.6), at(18 + random:NextNumber(-3, 3), 0.14, -84 - i * 9), WAY, NEON)
		end
		add("Cylinder", v(1, 60, 60), at(18, 24, -(FAR - 4)) * turn(0, 90, 0), SUN, NEON)
		add("Cylinder", v(1, 84, 84), at(18, 24, -(FAR - 2)) * turn(0, 90, 0), SKY[1]:Lerp(SUN, 0.5), NEON)
	end

	-- The sky: rings of boards, warm below and blue above.
	local across = 2 * FAR * math.tan(math.pi / SKY_SIDES) + 1
	for row, color in SKY do
		local tilt = (row - 1) * 14
		for i = 1, SKY_SIDES do
			local a = turn(0, i / SKY_SIDES * 360, 0)
			local where = a * at(0, (row - 0.5) * SKY_ROW * 0.92 - 8, -(FAR - (row - 1) ^ 2 * 4.4)) * turn(tilt, 0, 0)
			if mine(where.Position.Z) then
				-- Away from the sun it is a little later.
				local late = 0.24 * (1 - math.cos(i / SKY_SIDES * math.pi * 2)) / 2
				add("Block", v(across, SKY_ROW * 1.08, 1), where, color:Lerp(SKY[5], late), NEON)
			end
		end
	end
	add("Block", v(wide, 1, if side then FAR else wide), at(0, 176, halfway), SKY[5], NEON)
	for i = 1, if detailed then 9 else 5 do
		local a = turn(0, i * 47 + 12, 0)
		local where = a * at(0, 44 + i % 4 * 15, -(FAR - 28))
		if mine(where.Position.Z) then
			local long = 30 + i % 3 * 22
			add("Block", v(long, 3, 1), where, Color3.fromRGB(248, 186, 150), NEON)
			add("Block", v(long * 0.6, 3, 1), where * at(long * 0.14, 2.6, -0.2), Color3.fromRGB(255, 212, 172), NEON)
		end
	end

	-- The woods on the other side of everything
	for i = 1, PIECES do
		local a = turn(0, (i + 0.5) / PIECES * 360, 0)
		local where = a * at(0, 0, -WOODS)
		local isLake = where.Position.Z < -100 and math.abs(where.Position.X - 18) < 64
		if mine(where.Position.Z) then
			local high = if isLake then 6 else random:NextNumber(17, 28)
			local color = Color3.fromRGB(74, 104, 88):Lerp(SKY[2], if isLake then 0.42 else 0.16)
			add("Block", v(34, high, 3), where * at(0, high / 2, 0), color)
			if not isLake then
				add("Wedge", v(3, high * 0.5, 15), where * at(8, high * 1.24, 0) * turn(0, 90, 0), color)
				add("Wedge", v(3, high * 0.5, 15), where * at(-7, high * 1.24, 0) * turn(0, -90, 0), color)
			end
		end
	end

	-- Three cottages, the pole, the birches, the fence in the corners where no lane ends
	local homes: { { CFrame | number } } = {
		{ at(-74, 0, -62) * turn(0, 218, 0), 1.25 },
		{ at(84, 0, -38) * turn(0, 116, 0), 1.05 },
		{ at(66, 0, 84) * turn(0, 36, 0), 1.2 },
		{ at(-88, 0, 62) * turn(0, -58, 0), 1 },
	}
	for i, home in homes do
		local foot = home[1] :: CFrame
		if mine(foot.Position.Z) and (detailed or i < 4) then
			cottage(add, foot, home[2] :: number, detailed)
		end
	end
	if mine(-60) then
		maypole(add, at(-34, 0, -72))
	end
	for i = 1, if detailed then 12 else 6 do
		local a = turn(0, i * 137.5 + 20, 0)
		local where = a * at(0, 0, -(76 + i * 6))
		if mine(where.Position.Z) and not (where.Position.Z < -70 and math.abs(where.Position.X - 14) < 60) then
			birch(add, at(where.Position), random:NextNumber(0.9, 1.4), random)
		end
	end
	for x = -1, 1, 2 do
		for z = -1, 1, 2 do
			if mine(z * edge) then
				local corner = v((edge + 7) * x, 0, (edge + 7) * z)
				fence(add, corner, corner - v(22 * x, 0, 0), 4)
				fence(add, corner, corner - v(0, 0, 22 * z), 4)
			end
		end
	end
	-- Flowers, where nobody has mown
	for i = 1, if detailed then 72 else 26 do
		local a = i * 2.39996
		local away = edge + 5 + (i * 7.3) % 34
		local place = v(math.cos(a) * away, 0, math.sin(a) * away) * 1.12
		local isInLens = place.Z > edge and math.abs(place.X) < 20 -- the picture with the sun is taken from there
		if mine(place.Z) and not isInLens and math.max(math.abs(place.X), math.abs(place.Z)) > edge + 1 then
			local color = if i % 4 == 0
				then Look.Brass
				elseif i % 4 == 1 then Look.Pink
				elseif i % 4 == 2 then Look.Sky
				else WHITE
			add("Block", v(1.1, 0.7, 1.1), at(place + v(0, 0.9 + i % 3 * 0.3, 0)) * turn(12, i * 40, 14), color)
		end
	end

	-- Those who have seen all this before
	local pasture: { CFrame } = {
		at(56, 0, -58) * turn(0, 60, 0),
		at(-62, 0, 8) * turn(0, -30, 0),
		at(30, 0, 66) * turn(0, 130, 0),
		at(-46, 0, 58) * turn(0, 200, 0),
	}
	for i, where in pasture do
		if mine(where.Position.Z) and (detailed or i <= 2) then
			local cow = CowBody.new(folder, maid, { Simple = true, Coat = (i - 1) % 3 + 1 })
			table.insert(meadow.Cows, { Cow = cow, At = where, Phase = i * 1.7 })
			cow.Place(center * where, Moves.Poses.Grazes)
			task.wait()
		end
	end
	return meadow
end

------------------------------------------------------------------------------------------------
-- What moves
------------------------------------------------------------------------------------------------

local function eats(meadow: Meadow, t: number)
	for _, one in meadow.Cows do
		local round = (t * 0.11 + one.Phase) % 1
		local up = Look.smooth((round - 0.7) / 0.05) * (1 - Look.smooth((round - 0.94) / 0.05))
		local pose = Moves.blend(Moves.Poses.Grazes, Moves.Poses.Looks, up)
		one.Cow.Place(meadow.Center * one.At, pose)
	end
end

-- From the edge it will come from, square by square, so that one sees which way it runs.
local function trembles(meadow: Meadow, now: number)
	for _, tile in meadow.Tiles do
		local hot, jump = 0, 0
		for _, lane in meadow.Lanes do
			if (if lane.File then tile.X else tile.Z) == lane.Lane then
				local along = if lane.File then tile.Z else tile.X
				local from = if lane.Back then along - 1 else LANES - along
				local t = now - lane.Began - from * 0.035
				if t > 0 then
					local late = Look.smooth(t / lane.Seconds)
					hot = math.max(hot, 0.35 + 0.65 * late)
					jump = math.max(
						jump,
						SHAKES * (0.35 + late) * math.abs(math.sin(t * 21 + tile.X * 1.9 + tile.Z * 2.7))
					)
				end
			end
		end
		local where = tile.At * CFrame.new(0, if hot > 0 then 0.12 + jump else 0, 0)
		if tile.Part.CFrame ~= meadow.Center * where then
			tile.Part.CFrame = meadow.Center * where
		end
		tile.Part.Color = tile.Color:Lerp(HOT, hot)
	end
end

-- It lasts until the cow is through.
function Meadow.warn(meadow: Meadow, lane: number, file: boolean, back: boolean, seconds: number)
	local one: Trembling = { File = file, Lane = lane, Back = back, Began = os.clock(), Seconds = seconds }
	table.insert(meadow.Lanes, one)
	task.delay(seconds + LANES * CELL / RULES.CowSpeed + 0.1, function()
		local index = table.find(meadow.Lanes, one)
		if index then
			table.remove(meadow.Lanes, index)
			if not meadow.Gone then
				trembles(meadow, os.clock())
			end
		end
	end)
end

-- Where one of its lanes begins and which way it goes, on the floor.
function Meadow.line(meadow: Meadow, lane: number, file: boolean, back: boolean): CFrame
	local across = (lane - 0.5 - LANES / 2) * CELL
	local reach = LANES * CELL / 2 * (if back then -1 else 1)
	local from = if file then v(across, 0, reach) else v(reach, 0, across)
	local to = if file then v(across, 0, -reach) else v(-reach, 0, across)
	return meadow.Center * CFrame.lookAt(from, to)
end

function Meadow.run(meadow: Meadow, maid: ClientTypes.Maid)
	local drawn = 0
	maid:Connect(RunService.RenderStepped, function()
		if meadow.Gone then
			return
		end
		drawn += 1
		if #meadow.Lanes > 0 then
			trembles(meadow, os.clock())
		end
		if drawn % 3 == 0 then
			eats(meadow, os.clock() - meadow.Began)
		end
	end)
end

return Meadow

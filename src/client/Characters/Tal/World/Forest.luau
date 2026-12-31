--!strict
--[[
	Forest: the inside of his domain. A clearing at night that is a chessboard, and round it trees as straight as rooks, each ring paler than
	the one before because the mist has the moon in it. Sums are cut into the bark. Between the trunks stand the pieces he has
	given away, as tall as houses, and there are eyes. docs/v3/scenes/tal.md
]]

local Bodies = require("../../../Bodies")
local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Look = require("../Look")
local Night = require("./Night")
local Numbers = require("../../../Screens/Kit/Numbers")
local Paper = require("../../../Fx/Paper")
local Quality = require("../../../Fx/Quality")
local RunService = game:GetService("RunService")
local Sums = require("./Sums")

type Bit = { Part: BasePart, At: CFrame }
type Tree = { Bits: { Bit }, Turn: number, At: CFrame, Sum: Sums.Sum?, Bark: CFrame, Down: number }
export type Forest = {
	Center: CFrame,
	Folder: Folder,
	Side: number?,
	Seam: number,
	Trees: { Tree },
	Ground: { Bit }, -- of half a wood
	Way: number?, -- where the trees make room, in radians
	Up: number, -- 0: the trees are still in the ground, 1: they stand
	Eyes: number, -- share of the eyes that are open
	FallsAt: number?,
}

local SMOOTH, NEON = Enum.Material.SmoothPlastic, Enum.Material.Neon
local BARK, LEAF, MOSS, STONE = Night.Bark, Night.Leaf, Night.Moss, Night.Stone

local RINGS = { { 67, 22, 8 }, { 86, 20, 6.4 }, { 104, 26, 7 } } -- studs from the middle, trees, thickness
local TALL, DEEP = 66, 72 -- of the trees, and how far under the ground they wait
local MANY = 22 -- parts per frame while building
local ROOM = math.rad(13) -- the trees on each side of the path make way
local SINKS = 2.4 -- of a tree's height each second
local STEP = 0.08 -- seconds between two pictures
local BLINKS, CHANGES = 3.7, 2.6 -- seconds
local SUM_HIGH, SUM_AT = 3.1, 13
local WRONG_FOR = 0.3 -- seconds; it is said again long before that
local FALLS = 0.8 -- seconds

local Forest = {}

local all: { [Instance]: Forest } = {}

local function plantTree(
	add: Night.Add,
	ring: number,
	turn: number,
	out: number,
	wide: number,
	detail: number,
	i: number
): Tree
	local at = Night.around(turn, out)
	local tree: Tree = { Bits = {}, Turn = turn, At = at, Bark = CFrame.identity, Down = 0 }
	local function bit(kind: Build.Shape, size: Vector3, where: CFrame, color: Color3)
		table.insert(tree.Bits, { Part = add(kind, size, at * where, color), At = where })
	end
	local lean = Build.turn(0, (i * 37) % 24 - 12, 0)
	bit("Block", Vector3.new(wide, TALL, wide), CFrame.new(0, TALL / 2 - 1, 0) * lean, BARK[ring])
	if ring == 3 then
		return tree -- a shape in the mist
	end
	bit("Block", Vector3.new(wide * 1.5, 2.4, wide * 1.5), CFrame.new(0, 0.6, 0) * lean, BARK[ring]) -- its foot, like a rook's
	local first = 32 + (i * 13) % 9
	local rows = if detail < 0.6 then 1 else 3 - ring + 1
	for k = 1, rows do
		local size = 25 - k * 4
		bit(
			"Block",
			Vector3.new(size, 3.4, size),
			CFrame.new(0, first + k * 8, 0) * Build.turn((k % 2) * 6 - 3, i * 31 + k * 40, 5),
			LEAF[ring]
		)
	end
	if ring == 1 and detail >= 0.6 then
		-- One bare branch, on the side where somebody would hit his head.
		local side = if i % 2 == 0 then 1 else -1
		bit(
			"Block",
			Vector3.new(11, 1.3, 1.3),
			CFrame.new(side * 7, 23 + i % 5, 1) * Build.turn(0, 0, 24 * side),
			BARK[1]
		)
	end
	return tree
end

local function offWay(turn: number, way: number): number
	return math.abs((turn - way + math.pi) % (2 * math.pi) - math.pi)
end

local function draw(forest: Forest, tree: Tree)
	local down = math.max(tree.Down, 1 - forest.Up) * DEEP
	local at = forest.Center * tree.At * CFrame.new(0, -down, 0)
	if forest.Side and tree.At.Z * forest.Side < forest.Seam * forest.Side + 5 then
		at = CFrame.new(0, -3000, 0)
	end
	for _, bit in tree.Bits do
		bit.Part.CFrame = at * bit.At
	end
	if tree.Sum then
		Sums.place(tree.Sum, at * tree.Bark)
	end
end

local function live(forest: Forest, maid: ClientTypes.Maid, watching: { Night.Pair })
	local waited, clock, changed = 0, 0, 0
	local withSums = {}
	for _, tree in forest.Trees do
		if tree.Sum and not tree.Sum.Stays then
			table.insert(withSums, tree)
		end
	end
	local shownUp = -1
	maid:Connect(RunService.RenderStepped, function(dt: number)
		waited += dt
		if waited < STEP then
			return
		end
		clock += waited
		local mine = Bodies.mine()
		if mine and (mine.Root.Position - forest.Center.Position).Magnitude < Night.Far then
			Numbers.confuse(WRONG_FOR)
		end
		local falls = if forest.FallsAt then math.clamp((os.clock() - forest.FallsAt) / FALLS, 0, 1) else 0
		for _, tree in forest.Trees do
			local goal = if forest.Way and offWay(tree.Turn, forest.Way) < ROOM then 1 else falls
			local step = math.clamp(goal - tree.Down, -SINKS * waited, SINKS * waited)
			if step ~= 0 or forest.Up ~= shownUp then
				tree.Down += step
				draw(forest, tree)
			end
		end
		shownUp = forest.Up
		waited = 0
		if #withSums > 0 and clock - changed > CHANGES then
			changed = clock
			local tree = withSums[math.floor(clock / CHANGES) * 5 % #withSums + 1]
			Sums.change(tree.Sum :: Sums.Sum)
			draw(forest, tree)
		end
		for i, pair in watching do
			local isOpen = i / #watching <= forest.Eyes and (clock / BLINKS + pair.Late) % 1 > 0.07 and falls == 0
			for side, part in pair.Parts do
				local size = part.Size
				part.CFrame = forest.Center
					* pair.At
					* CFrame.new((side * 2 - 3) * size.X, if isOpen then 0 else -500, 0)
			end
		end
	end)
end

-- side: nil for all of it, 1 or -1 for the half behind +z or -z (a clash).
function Forest.build(folder: Folder, center: CFrame, maid: ClientTypes.Maid, side: number?): Forest
	local detail = Quality.limits().Detail
	local made = 0
	local function add(kind: Build.Shape, size: Vector3, at: CFrame, color: Color3, glows: boolean?): BasePart
		local part = Build.part(kind, size, center * at, color, {
			Material = if glows then NEON else SMOOTH,
			Anchored = true,
			Shadow = false,
		})
		part.Parent = folder
		made += 1
		if made >= MANY then
			made = 0
			task.wait()
		end
		return part
	end
	local forest: Forest = {
		Center = center,
		Folder = folder,
		Side = side,
		Seam = 0,
		Trees = {},
		Ground = {},
		Up = 1,
		Eyes = 1,
	}
	all[folder] = forest
	-- The ground one really stands on is the server's, grey and out of sight: dust takes its colour from it.
	local _, ground = Paper.floor(center.Position)
	local grey = ground and ground.Color
	if ground then
		ground.Color = MOSS
	end
	maid:Add(function()
		all[folder] = nil
		if ground and grey then
			ground.Color = grey
		end
	end)
	if side then
		for i = 0, 15 do
			local z = side * (i + 0.5) * 4
			local at = CFrame.new(0, -1, z)
			local part = add("Block", Vector3.new(120, 2, 4), at, if i % 2 == 0 then MOSS else STONE:Lerp(MOSS, 0.4))
			table.insert(forest.Ground, { Part = part, At = at })
		end
	else
		Night.sky(add)
		Night.board(add, detail)
	end
	local everySum = if detail < 0.6 then 4 else 2 -- the last tree of the ring stands straight ahead and has the famous one
	for ring, plan in RINGS do
		local out, count, wide = plan[1], plan[2], plan[3]
		if ring == 3 and (side or detail < 0.6) then
			continue
		end
		for i = 1, count do
			local turn = (i + ring * 0.37 + ((i * 7) % 5 - 2) * 0.05) / count * math.pi * 2
			if side and -math.cos(turn) * side < 0.1 then
				continue
			end
			local hasSum = ring == 1 and (count - i) % everySum == 0
			local tree = plantTree(add, ring, turn, out, if hasSum then wide * 1.12 else wide, detail, i)
			if hasSum then
				tree.Bits[1].At = CFrame.new(0, TALL / 2 - 1, 0) -- this one shows its face
				tree.Bark = CFrame.new(0, SUM_AT + i % 3 * 1.6, wide * 0.56 + 0.1) * CFrame.Angles(0, math.pi, 0)
				tree.Sum = Sums.new((count - i) / everySum + 1, SUM_HIGH, function(size, at, color, glows)
					return add("Block", size, at, color, glows)
				end)
			end
			draw(forest, tree)
			table.insert(forest.Trees, tree)
		end
	end
	if not side then
		Night.lostPieces(folder, center, detail)
	end
	live(forest, maid, if side then {} else Night.eyes(add, detail))
	return forest
end

function Forest.of(folder: Instance): Forest?
	return all[folder]
end

-- The one this spot is in, for his scenes.
function Forest.near(spot: Vector3): Forest?
	for _, forest in all do
		if (forest.Center.Position - spot).Magnitude < Night.Far then
			return forest
		end
	end
	return nil
end

-- 0: the trees are still under the ground, 1: they stand.
function Forest.rise(forest: Forest, share: number)
	forest.Up = share
end

-- Where the trees make room for the path; nil: they close again.
function Forest.part(forest: Forest, way: number?)
	forest.Way = way
end

function Forest.fall(forest: Forest)
	forest.FallsAt = os.clock()
end

-- A clash: everything on its side of the seam is there, the rest isn't.
function Forest.cut(forest: Forest, seam: number)
	forest.Seam = seam
	local side = forest.Side or 1
	for _, row in forest.Ground do
		local from, to = row.At.Z * side - 2, row.At.Z * side + 2
		local edge = seam * side
		if to <= edge then
			row.Part.CFrame = CFrame.new(0, -3000, 0)
			continue
		end
		local low = math.max(from, edge)
		row.Part.Size = Vector3.new(120, 2, to - low)
		row.Part.CFrame = forest.Center * CFrame.new(0, -1, (low + to) / 2 * side)
	end
	for _, tree in forest.Trees do
		draw(forest, tree)
	end
end

return Forest

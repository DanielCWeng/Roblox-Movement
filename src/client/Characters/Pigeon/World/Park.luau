--!strict
--[[
	Park: the inside of its domain. A square of old paving in a park where everybody is as high as a pigeon: a bench like a house, a
	man on it who has bread and all the time in the world, a stone chess table that nobody finished a game on. All round the floor
	stand the others, two hundred of them, and look at whoever has the bread. They are the edge: when the floor gets smaller, they
	have come closer.
]]

local Bodies = require("../../../Bodies")
local Build = require("../../../Model/Build")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local ClientTypes = require("../../../ClientTypes")
local Flock = require("../Flock")
local Look = require("../Look")
local Man = require("./Man")
local Paper = require("../../../Fx/Paper")
local Pieces = require("../../../Model/Pieces")
local Quality = require("../../../Fx/Quality")
local RunService = game:GetService("RunService")

export type Park = {
	Center: CFrame,
	Folder: Folder,
	Side: number?,
	Seam: number,
	Radius: number, -- of the floor, as the server has it
	Shown: number, -- where the crowd is right now
	Watches: Vector3?, -- what they all look at; nil: the middle
	LeftAt: number?, -- since when they are flying off
	Rows: { { Part: BasePart, Z: number } }, -- of half a park
}

local RULES: any = (Characters.get("Pigeon").Domain :: any).Params
local SMOOTH = Enum.Material.SmoothPlastic
local SAND, SLAB = Color3.fromRGB(222, 206, 174), Color3.fromRGB(240, 230, 206)
local STONE, STONE_DARK = Color3.fromRGB(176, 172, 166), Color3.fromRGB(126, 124, 128)
local GRASS, HEDGE = Color3.fromRGB(124, 166, 96), Color3.fromRGB(74, 118, 82)
local LEAF, LEAF_LIGHT = Color3.fromRGB(96, 150, 92), Color3.fromRGB(142, 184, 104)
local BARK, IRON = Color3.fromRGB(116, 88, 70), Color3.fromRGB(58, 74, 70)
local WOOD = Color3.fromRGB(176, 116, 66)
local SKY, SKY_LOW, CLOUD = Color3.fromRGB(142, 190, 224), Color3.fromRGB(196, 220, 232), Color3.fromRGB(246, 248, 250)
local FAR, HIGH = 190, 170
local TILE, TILES = 7, 8 -- the old paving is a board, like everything here
local MANY = 22 -- parts per frame while building
local BIRD = 2 -- size of those who stand round the floor
local RINGS = { 62, 66, 40 }
local STEP = 0.1 -- seconds between two pictures of the crowd: birds move in jerks anyway
local COMES_CLOSER = 9 -- studs per second

local Park = {}

local all: { [Instance]: Park } = {}

type Plain = (kind: Build.Shape, size: Vector3, at: CFrame, color: Color3, glows: boolean?) -> BasePart

------------------------------------------------------------------------------------------------
-- The crowd
------------------------------------------------------------------------------------------------

type Spot = { Turn: number, Out: number, Perch: CFrame?, Late: number }

-- Where the unlucky ones sit who came too late for the floor: seen from the middle of the park.
local PERCHES: { { number } } = { -- x, y, z
	{ -34, 57.4, -64 },
	{ -27, 57.4, -64 },
	{ -20, 57.4, -64 },
	{ 24, 57.4, -64 },
	{ 32, 57.4, -64 },
	{ 37, 57.4, -64 },
	{ -36, 27, -52 },
	{ -31, 27, -50 },
	{ 30, 27, -51 },
	{ 35, 27, -53 },
	{ 58, 36, -12 },
	{ 63, 36, -4 },
	{ 86, 36, -26 },
	{ 90, 36, -8 },
	{ 78, 36, 2 },
	{ -9.6, 56.8, -61 },
	{ 9.8, 56.8, -61 },
	{ 1, 86.4, -61 },
}

local function crowd(park: Park, maid: ClientTypes.Maid, share: number)
	local random = Random.new(200)
	local spots: { Spot } = {}
	for ring, count in RINGS do
		local many = math.ceil(count * share)
		for i = 1, many do
			local turn = (i + random:NextNumber(-0.3, 0.3)) / many * math.pi * 2
			local out = 2.6 + (ring - 1) * 3.4 + random:NextNumber(-0.7, 0.9) + (if ring == 3 then i % 4 * 3 else 0)
			if park.Side and -math.cos(turn) * park.Side < 0.02 then
				continue
			end
			table.insert(spots, { Turn = turn, Out = out, Late = random:NextInteger(0, 4) })
		end
	end
	if not park.Side then
		for i, at in PERCHES do
			local perch = CFrame.new(at[1], at[2] + Flock.Stands * BIRD, at[3])
			table.insert(spots, { Turn = 0, Out = 0, Perch = perch, Late = i % 5 })
		end
	end
	local flock = Flock.new(#spots, BIRD, "Sits", park.Folder)
	local heading: { number } = {}
	local tick, waited = 0, STEP
	maid:Connect(RunService.RenderStepped, function(dt: number)
		waited += dt
		if waited < STEP then
			return
		end
		local gone = if park.LeftAt then os.clock() - park.LeftAt else 0
		local way = park.Radius - park.Shown
		park.Shown += math.clamp(way, -COMES_CLOSER * waited, COMES_CLOSER * waited)
		waited = 0
		tick += 1
		local watched = if park.Watches then park.Center:PointToObjectSpace(park.Watches) else Vector3.zero
		local closer = math.abs(way) > 0.1
		for i, spot in spots do
			local at = if spot.Perch
				then spot.Perch.Position
				else Vector3.new(
					math.sin(spot.Turn) * (park.Shown + spot.Out),
					Flock.Stands * BIRD,
					-math.cos(spot.Turn) * (park.Shown + spot.Out)
				)
			if park.Side and at.Z * park.Side < park.Seam * park.Side + 1 then
				flock.Hide(i)
				continue
			end
			-- Each turns its head on its own time, and all at once: nobody turns slowly.
			if not heading[i] or (tick + spot.Late) % 5 == 0 then
				heading[i] = math.atan2(at.X - watched.X, at.Z - watched.Z)
			end
			local hop = if closer and not spot.Perch then math.abs(math.sin(tick * 1.4 + i)) * 0.9 else 0
			local up = gone * (18 + i % 7 * 5) + gone * gone * 60
			local place = CFrame.new(at + Vector3.new(0, hop + up, 0)) * CFrame.Angles(0, heading[i], 0)
			flock.Put(i, park.Center * place, nil, if closer then 0.3 else Flock.nod(tick * STEP * 0.7, i) * 0.5)
		end
		flock.Show()
	end)
end

------------------------------------------------------------------------------------------------
-- What doesn't move
------------------------------------------------------------------------------------------------

local function bench(plain: Plain)
	for i = 0, 4 do
		plain("Block", Vector3.new(96, 2.4, 5), CFrame.new(0, 25.4, -47.6 - i * 6.2), WOOD) -- the seat
	end
	for i = 0, 3 do
		plain("Block", Vector3.new(96, 5, 2), CFrame.new(0, 34 + i * 7, -76 - i * 1.6), WOOD)
	end
	for _, x in { -44, 44 } do
		plain("Block", Vector3.new(4, 26, 4), CFrame.new(x, 12, -50), IRON)
		plain("Block", Vector3.new(4, 60, 4), CFrame.new(x, 28, -79) * Build.turn(8, 0, 0), IRON)
		plain("Block", Vector3.new(4, 3, 34), CFrame.new(x, 23, -62), IRON)
		plain("Block", Vector3.new(5, 3, 26), CFrame.new(x, 40, -60), IRON)
	end
end

-- An old game on it. Black has knocked over his own king, or somebody has walked through it.
local function chessTable(plain: Plain, folder: Folder, center: CFrame, detail: number)
	local at = CFrame.new(74, 0, -14)
	plain("Block", Vector3.new(24, 3, 24), at * CFrame.new(0, 1.5, 0), STONE_DARK)
	plain("Block", Vector3.new(12, 30, 12), at * CFrame.new(0, 17, 0), STONE)
	plain("Block", Vector3.new(44, 4, 44), at * CFrame.new(0, 33.6, 0), STONE)
	for x = 0, 7 do
		for z = 0, 7 do
			if (x + z) % 2 == 0 and x < 5 then -- what one can see from down there
				plain(
					"Block",
					Vector3.new(4.6, 0.5, 4.6),
					at * CFrame.new((x - 3.5) * 4.7, 35.7, (z - 3.5) * 4.7),
					STONE_DARK
				)
			end
		end
	end
	local men: { { any } } = {
		{ "King", 17, CFrame.new(60, 35.9, -10), false },
		{ "Rook", 11, CFrame.new(56, 35.9, 4), true },
		{ "Queen", 15, CFrame.new(70, 35.9, -26), true },
		{ "Knight", 12, CFrame.new(58, 35.9, -24) * CFrame.Angles(0, 1.2, 0), false },
		-- One has been pushed off the edge, and not by the wind.
		{ "Bishop", 14, CFrame.new(57, 2.4, 14) * CFrame.Angles(0, 0.7, 0) * CFrame.Angles(0, 0, 1.52), true },
		{ "Pawn", 9, CFrame.new(54, 1.6, -30) * CFrame.Angles(0, -0.6, 0) * CFrame.Angles(0, 0, -1.5), false },
	}
	for _, man in men do
		local model = Pieces.piece(man[1], man[2], {
			Color = if man[4] then Look.Paper else Color3.fromRGB(84, 70, 74),
			Detail = if detail < 0.6 then 0.3 else 0.6,
		})
		for _, part in model:GetChildren() do
			if part:IsA("BasePart") then
				part.Anchored = true
			end
		end
		model:PivotTo(center * man[3])
		model.Parent = folder
		task.wait()
	end
end

local function trees(plain: Plain, detail: number)
	local random = Random.new(7)
	local spots = { { -118, -70 }, { -96, 74 }, { 40, 122 }, { 128, 60 }, { 122, -96 }, { -140, 4 }, { -40, 140 } }
	for i, spot in spots do
		if detail < 0.6 and i > 4 then
			break
		end
		local tall = random:NextNumber(78, 104)
		local at = CFrame.new(spot[1], 0, spot[2])
		plain("Cylinder", Vector3.new(tall, 11, 11), at * CFrame.new(0, tall / 2, 0) * Build.turn(0, 0, 90), BARK)
		for k = 1, 4 do
			local turn = CFrame.Angles(0, k * 1.6 + i, 0)
			local big = random:NextNumber(44, 62)
			plain(
				"Ball",
				Vector3.new(big, big * 0.7, big),
				at * turn * CFrame.new(0, tall + (k % 2) * 16 - 6, -15),
				if k % 2 == 0 then LEAF else LEAF_LIGHT
			)
		end
	end
	-- One lamp, so that one knows where one is when the bench is behind one.
	local lamp = CFrame.new(-66, 0, 52)
	plain("Block", Vector3.new(9, 4, 9), lamp * CFrame.new(0, 2, 0), IRON)
	plain("Cylinder", Vector3.new(74, 3, 3), lamp * CFrame.new(0, 40, 0) * Build.turn(0, 0, 90), IRON)
	plain("Ball", Vector3.one * 13, lamp * CFrame.new(0, 81, 0), CLOUD, true)
	plain("Block", Vector3.new(12, 2, 12), lamp * CFrame.new(0, 88, 0), IRON)
end

local function sky(plain: Plain, detail: number)
	plain("Block", Vector3.new(FAR * 2.3, 2, FAR * 2.3), CFrame.new(0, HIGH, 0), SKY, true)
	plain("Block", Vector3.new(FAR * 2.3, 2, FAR * 2.3), CFrame.new(0, -3, 0), GRASS)
	local wide = 2 * FAR * math.tan(math.pi / 12) + 2
	for i = 0, 11 do
		local at = CFrame.Angles(0, i / 12 * math.pi * 2, 0) * CFrame.new(0, 0, -FAR)
		plain("Block", Vector3.new(wide, HIGH - 40, 2), at * CFrame.new(0, HIGH / 2 + 20, 0), SKY, true)
		plain("Block", Vector3.new(wide, 44, 2), at * CFrame.new(0, 20, 1), SKY_LOW, true)
		plain("Block", Vector3.new(wide, 26 + i % 3 * 5, 6), at * CFrame.new(0, 8, 6), HEDGE)
		if detail >= 0.6 or i % 2 == 0 then
			local puff = at * CFrame.new((i * 37) % 60 - 30, 92 + (i * 23) % 40, 5)
			plain("Ball", Vector3.new(46, 13, 5), puff, CLOUD, true)
			plain("Ball", Vector3.new(26, 18, 5), puff * CFrame.new(5, 6, 0), CLOUD, true)
		end
	end
end

------------------------------------------------------------------------------------------------

-- side: nil for all of it, 1 or -1 for the half behind +z or -z (a clash).
function Park.build(folder: Folder, center: CFrame, maid: ClientTypes.Maid, side: number?): Park
	local detail = Quality.limits().Detail
	local made = 0
	local function plain(kind: Build.Shape, size: Vector3, at: CFrame, color: Color3, glows: boolean?): BasePart
		local part = Build.part(kind, size, center * at, color, {
			Material = if glows then Enum.Material.Neon else SMOOTH,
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
	local park: Park = {
		Center = center,
		Folder = folder,
		Side = side,
		Seam = 0,
		Radius = RULES.FloorFrom,
		Shown = RULES.FloorFrom,
		Rows = {},
	}
	all[folder] = park
	-- The ground one really stands on is the server's, grey and out of sight: dust takes its colour from it.
	local _, ground = Paper.floor(center.Position)
	local grey = ground and ground.Color
	if ground then
		ground.Color = SAND
	end
	maid:Add(function()
		all[folder] = nil
		if ground and grey then
			ground.Color = grey
		end
	end)
	if side then
		for i = 0, 13 do
			local z = side * (i + 0.5) * 4
			local part = plain("Block", Vector3.new(104, 2, 4), CFrame.new(0, -1, z), if i % 2 == 0 then SAND else SLAB)
			table.insert(park.Rows, { Part = part, Z = z })
		end
		crowd(park, maid, 0.6)
		return park
	end
	plain("Cylinder", Vector3.new(2, 168, 168), CFrame.new(0, -1.04, 0) * Build.turn(0, 0, 90), SAND)
	for x = 0, TILES - 1 do
		for z = 0, TILES - 1 do
			local at = Vector3.new((x - (TILES - 1) / 2) * TILE, 0, (z - (TILES - 1) / 2) * TILE)
			local color = if (x + z) % 2 == 0 then STONE_DARK:Lerp(SAND, 0.35) else SLAB
			plain("Block", Vector3.new(TILE - 0.16, 1, TILE - 0.16), CFrame.new(at.X, -0.5, at.Z), color)
		end
	end
	sky(plain, detail)
	bench(plain)
	Man.build(plain, park.Center, maid)
	chessTable(plain, folder, center, detail)
	trees(plain, detail)
	crowd(park, maid, if detail >= 0.6 then 1 else 0.5)
	return park
end

function Park.of(folder: Instance): Park?
	return all[folder]
end

-- They look at whoever has the bread. Asked for in every picture by the one who draws it.
function Park.watch(park: Park, id: number?)
	local body = id and Bodies.get(id)
	park.Watches = if body then body.Root.Position else nil
end

function Park.leave(park: Park)
	park.LeftAt = park.LeftAt or os.clock()
end

-- Half of a clash: only what lies on its own side of the seam.
function Park.cut(park: Park, seam: number)
	park.Seam = seam
	local side = park.Side or 1
	for _, row in park.Rows do
		row.Part.Transparency = if (row.Z - seam) * side > -2 then 0 else 1
	end
end

return Park

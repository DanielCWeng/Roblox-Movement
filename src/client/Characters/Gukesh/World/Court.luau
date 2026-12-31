--!strict
--[[
	Court: the place where the First Board is laid out: a court at the bottom of a stepwell. Eight by eight squares of red sandstone and
	white marble with the crossed squares of the old board, still water round it, steps that go up on all four sides in
	double flights, an arcade with pavilions on the rim, and a square of evening sky. Palace and well, nothing else.
	The four bastions in the water are where the arms stand (./Arms).
]]

local Build = require("../../../Model/Build")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local ClientTypes = require("../../../ClientTypes")
local Paper = require("../../../Fx/Paper")
local Quality = require("../../../Fx/Quality")
local Timeline = require("../../../Fx/Timeline")

type Tile = { Part: BasePart, At: CFrame, Z: number, Away: number }
export type Court = { Center: CFrame, Tiles: { Tile }, Side: number? }

local RULES: any = (Characters.get("Gukesh").Domain :: any).Params
local NEON, SMOOTH = Enum.Material.Neon, Enum.Material.SmoothPlastic

local Court = {}

Court.Sandstone = Color3.fromRGB(178, 84, 62)
Court.Marble = Color3.fromRGB(238, 226, 208)
Court.Shade = Color3.fromRGB(112, 50, 48)
Court.Honey = Color3.fromRGB(214, 156, 108) -- the stone of the steps, so that the red of the board stays its own
Court.Lamp = Color3.fromRGB(255, 196, 104)

local SANDSTONE, MARBLE, SHADE, LAMP = Court.Sandstone, Court.Marble, Court.Shade, Court.Lamp
local HONEY = Court.Honey
local LINE = Color3.fromRGB(92, 44, 44)
local WATER = Color3.fromRGB(46, 74, 104)
local DOME = Color3.fromRGB(246, 232, 210)
local SKY = {
	Color3.fromRGB(226, 184, 146),
	Color3.fromRGB(190, 134, 138),
	Color3.fromRGB(116, 96, 140),
	Color3.fromRGB(44, 50, 98),
}

local MANY = 22 -- parts per frame while building
local CELL, SQUARES = RULES.SquareStuds, RULES.Squares
local BOARD = CELL * SQUARES / 2 -- studs from the middle to the edge
local PAVED, WET = 72, 82 -- how far the paving and the water reach
local STEP_DEEP, STEP_HIGH = 7, 4.6
local RIM = 9 -- studs: the arcade on top of the last step
local CROSSED = { 1, 4, 5, 8 } -- files and ranks: where two of these meet, the old board has a cross

-- Where the arms stand when it isn't their turn: middle of a bastion, seen from the middle of the board.
Court.Bastions = {
	Elephant = Vector3.new(-84, 0, -26),
	Horse = Vector3.new(82, 0, -34),
	Chariot = Vector3.new(82, 0, 22),
}
Court.Line = -68 -- z of the foot soldiers
Court.Board = BOARD

local all: { [Instance]: Court } = {}

-- side: nil for all of it, 1 or -1 for the half behind +z or -z (a clash).
function Court.build(folder: Folder, center: CFrame, maid: ClientTypes.Maid, side: number?): Court
	local detailed = Quality.limits().Detail >= 0.6
	local made = 0
	local function add(
		shape: Build.Shape,
		size: Vector3,
		at: CFrame,
		color: Color3,
		glows: boolean?,
		shine: number?
	): BasePart
		local part = Build.part(shape, size, center * at, color, {
			Material = if glows then NEON else SMOOTH,
			Reflectance = shine,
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
	local function block(size: Vector3, at: CFrame, color: Color3, glows: boolean?): BasePart
		return add("Block", size, at, color, glows)
	end
	local court: Court = { Center = center, Tiles = {}, Side = side }
	all[folder] = court
	-- The ground one really stands on is the server's, grey and out of sight: rubble takes its colour from it.
	local _, ground = Paper.floor(center.Position)
	local grey = ground and ground.Color
	if ground then
		ground.Color = SANDSTONE
	end
	maid:Add(function()
		all[folder] = nil
		if ground and grey then
			ground.Color = grey
		end
	end)

	-- The board. Under it everything is the colour of the joints.
	for file = 1, SQUARES do
		for rank = 1, SQUARES do
			local x, z = (file - (SQUARES + 1) / 2) * CELL, (rank - (SQUARES + 1) / 2) * CELL
			if side and z * side < 0 then
				continue
			end
			local at = CFrame.new(x, -1, z)
			local red = (file + rank) % 2 == 0
			local part = block(Vector3.new(CELL - 0.3, 2, CELL - 0.3), at, if red then SANDSTONE else MARBLE)
			part.Reflectance = 0.05
			local away = math.max(math.abs(x), math.abs(z))
			table.insert(court.Tiles, { Part = part, At = center * at, Z = z, Away = away })
			if detailed and not side and table.find(CROSSED, file) and table.find(CROSSED, rank) then
				for turn = -1, 1, 2 do
					block(
						Vector3.new(CELL * 1.05, 0.08, 0.34),
						CFrame.new(x, 0.01, z) * Build.turn(0, 45 * turn, 0),
						if red then MARBLE:Lerp(SANDSTONE, 0.35) else SANDSTONE
					)
				end
			end
		end
	end
	local reach = if side then BOARD else BOARD * 2
	block(Vector3.new(BOARD * 2, 1, reach), CFrame.new(0, -1.2, if side then side * BOARD / 2 else 0), LINE)

	-- One frame after the other round the board. wide, high: of its profile; far: from the middle to its middle; y: its middle.
	local function around(
		far: number,
		wide: number,
		high: number,
		y: number,
		color: Color3,
		glows: boolean?,
		shine: number?
	)
		for i = 0, 3 do
			local turned = CFrame.Angles(0, math.rad(90 * i), 0)
			local z = (turned * Vector3.new(0, 0, -far)).Z
			if side and i % 2 == 0 and z * side < 0 then
				continue
			end
			local long = if i % 2 == 0 then 2 * far + wide else 2 * far - wide
			local at = turned * CFrame.new(0, y, -far)
			if side and i % 2 == 1 then
				long /= 2
				at = CFrame.new(0, 0, side * long / 2) * at
			end
			add("Block", Vector3.new(long, high, wide), at, color, glows, shine)
		end
	end
	around(BOARD + 0.6, 1.2, 0.7, 0, MARBLE)
	around((BOARD + 1.2 + PAVED) / 2, PAVED - BOARD - 1.2, 1.6, -0.9, SHADE:Lerp(SANDSTONE, 0.5))
	around(PAVED - 0.5, 1, 1.2, -0.2, SANDSTONE)
	around((PAVED + WET) / 2, WET - PAVED, 1, -1.9, WATER, false, 0.32)

	local levels = if side then 3 elseif detailed then 7 else 5
	for level = 1, levels do
		local far = WET + (level - 0.5) * STEP_DEEP
		local top = (level - 1) * STEP_HIGH - 0.6
		-- Lighter from step to step: the light of the evening doesn't get all the way down.
		local color = SHADE:Lerp(HONEY, 0.3 + 0.7 * level / levels)
		around(far, STEP_DEEP, STEP_HIGH + 1, top - STEP_HIGH / 2 + 0.5, color)
		around(far - STEP_DEEP / 2 + 0.3, 0.6, 0.5, top + 0.2 + 0.75, color:Lerp(MARBLE, 0.32))
	end
	if side then
		return court
	end

	-- The double flights: two short stairs that meet, bay after bay and level after level. In between burn lamps.
	local bays = if detailed then 5 else 3
	for i = 0, 3 do
		local turned = CFrame.Angles(0, math.rad(90 * i), 0)
		for level = 1, levels - 1 do
			local far = WET + level * STEP_DEEP - 1.3
			local bottom = (level - 1) * STEP_HIGH + 0.4
			local width = 2 * far - 8
			for bay = 1, bays do
				local x = ((bay - 0.5 + (level % 2) * 0.5) / (bays + 0.5) - 0.5) * width
				if detailed or level <= 2 then
					for flight = -1, 1, 2 do
						add(
							"Wedge",
							Vector3.new(2.6, STEP_HIGH, 6.4),
							turned
								* CFrame.new(x + flight * 3.2, bottom + STEP_HIGH / 2, -far)
								* Build.turn(0, -90 * flight, 0),
							SHADE:Lerp(HONEY, 0.1 + 0.45 * level / levels)
						)
					end
				end
				if (bay + level) % 2 == 0 then
					block(
						Vector3.new(0.9, 1.1, 0.9),
						turned * CFrame.new(x + 8.4, bottom + 0.9, -far + 0.4),
						LAMP,
						true
					)
				end
			end
		end
	end

	-- The rim: an arcade of openings with light in some of them, and a pavilion over every corner and every middle.
	local rimFar = WET + levels * STEP_DEEP + 2
	local rimY = (levels - 1) * STEP_HIGH - 0.2
	around(rimFar + 2, 4, RIM, rimY + RIM / 2, SANDSTONE)
	around(rimFar - 0.4, 3.4, 0.7, rimY + RIM + 0.3, MARBLE)
	local openings = if detailed then 11 else 7
	for i = 0, 3 do
		local turned = CFrame.Angles(0, math.rad(90 * i), 0)
		for one = 1, openings do
			local x = (one - (openings + 1) / 2) / openings * 2 * rimFar * 0.94
			local at = turned * CFrame.new(x, rimY, -rimFar + 0.1)
			local lit = (one + i) % 3 == 0
			local inside = if lit then LAMP:Lerp(SANDSTONE, 0.25) else SHADE:Lerp(SKY[4], 0.45)
			block(Vector3.new(6.6, 5, 0.5), at * CFrame.new(0, 2.6, 0), inside, lit)
			block(Vector3.new(4.7, 4.7, 0.5), at * CFrame.new(0, 5, 0) * Build.turn(0, 0, 45), inside, lit)
		end
	end
	local function pavilion(at: CFrame, size: number)
		for x = -1, 1, 2 do
			for z = -1, 1, 2 do
				block(
					Vector3.new(0.7, 5, 0.7) * size,
					at * CFrame.new(x * 2.4 * size, 2.5 * size, z * 2.4 * size),
					MARBLE
				)
			end
		end
		block(Vector3.new(6.4, 0.6, 6.4) * size, at * CFrame.new(0, 0.3 * size, 0), SANDSTONE)
		block(Vector3.new(7.4, 0.5, 7.4) * size, at * CFrame.new(0, 5.2 * size, 0), SANDSTONE)
		add("Ball", Vector3.new(5.6, 5, 5.6) * size, at * CFrame.new(0, 5.8 * size, 0), DOME)
		add("Block", Vector3.new(0.4, 2, 0.4) * size, at * CFrame.new(0, 9 * size, 0), Color3.fromRGB(217, 164, 65))
	end
	for i = 0, 3 do
		local turned = CFrame.Angles(0, math.rad(90 * i), 0)
		pavilion(turned * CFrame.new(-rimFar - 1, rimY + RIM + 0.6, -rimFar - 1), 1.7)
		if detailed then
			for _, x in { -0.36, 0.36 } do
				pavilion(turned * CFrame.new(x * 2 * rimFar, rimY + RIM + 0.6, -rimFar - 2), 1.1)
			end
		end
		pavilion(turned * CFrame.new(0, rimY + RIM + 0.6, -rimFar - 2), 2.1)
	end

	-- The bastions, and a lamp at every corner of the board and of the water.
	for _, at: Vector3 in Court.Bastions :: any do
		block(Vector3.new(34, 3, 34), CFrame.new(at) * CFrame.new(0, -1.6, 0), SANDSTONE)
		block(Vector3.new(35, 0.6, 35), CFrame.new(at) * CFrame.new(0, -0.5, 0), MARBLE)
		block(Vector3.new(32.4, 0.5, 32.4), CFrame.new(at) * CFrame.new(0, -0.18, 0), SHADE:Lerp(SANDSTONE, 0.6))
	end
	for x = -1, 1, 2 do
		for z = -1, 1, 2 do
			local at = CFrame.new(x * (BOARD + 5), 0, z * (BOARD + 5))
			block(Vector3.new(2.4, 4, 2.4), at * CFrame.new(0, 2, 0), MARBLE)
			block(Vector3.new(1.4, 1.6, 1.4), at * CFrame.new(0, 4.8, 0), LAMP, true)
			block(Vector3.new(2, 0.4, 2), at * CFrame.new(0, 5.8, 0), MARBLE)
		end
	end

	-- Evening: square like everything else, four bands of it, and the first stars.
	local far = rimFar + 60
	local y = rimY - 10
	for band, high in { 26, 34, 50, 90 } do
		around(far, 2, high, y + high / 2, SKY[band], true)
		y += high
	end
	block(Vector3.new(far * 2 + 4, 2, far * 2 + 4), CFrame.new(0, y - 1, 0), SKY[4], true)
	local random = Random.new(1886)
	for _ = 1, if detailed then 36 else 14 do
		local star = random:NextNumber(0.5, 1.3)
		block(
			Vector3.new(star, 0.2, star),
			CFrame.new(random:NextNumber(-0.9, 0.9) * far, y - 2.4, random:NextNumber(-0.9, 0.9) * far)
				* Build.turn(0, 45, 0),
			MARBLE,
			true
		)
	end
	return court
end

function Court.of(folder: Instance): Court?
	return all[folder]
end

------------------------------------------------------------------------------------------------
-- What happens to it
------------------------------------------------------------------------------------------------

local FALL_SECONDS = 0.6

-- From the edge to the middle the squares go down, as if somebody closed the board.
function Court.fall(court: Court)
	Timeline.add(FALL_SECONDS, function(t)
		for _, tile in court.Tiles do
			local begins = 0.45 * (1 - tile.Away / BOARD)
			local since = math.clamp((t - begins) / 0.55, 0, 1)
			tile.Part.CFrame = tile.At * CFrame.new(0, -46 * since * since, 0)
		end
	end)
end

-- Half of a clash: only what lies on its own side of the seam.
function Court.cut(court: Court, seam: number)
	local side = court.Side or 1
	for _, tile in court.Tiles do
		tile.Part.Transparency = if (tile.Z - seam) * side > -CELL / 2 then 0 else 1
	end
end

return Court

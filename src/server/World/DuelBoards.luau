--!strict
--[[
	DuelBoards: a board of its own for two, far away from the town. Owner: MAP. docs/v3/MAP.md, section 7.
	Built when the first duel needs it, painted anew for every pair, put away when nobody uses it.
]]

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Standing = require("./Standing")
local Signs = require("@game/ReplicatedStorage/Shared/MapKit/Signs")

type Bench = Bench.Bench
type Built = { Model: Model, Light: { BasePart }, Dark: { BasePart }, Banners: { BasePart } }

local PLAN = Config.Place.DuelBoards
local SQUARES = 8
local STEP = PLAN.Size / SQUARES
local HALF = PLAN.Size / 2
local FRAME = 6
local ROWS = 3
local RISE = 3.6 -- of a row of the stands
local DRAWN: Bench.Options = { Drawn = true, Shadow = false }

local built: { [number]: Built } = {}

local DuelBoards = {}

function DuelBoards.middle(board: number): Vector3
	return Vector3.new(PLAN.First[1] + PLAN.Apart * (board - 1), PLAN.First[2], PLAN.First[3])
end

local function floor(bench: Bench, one: Built)
	for row = 0, SQUARES - 1 do
		for column = 0, SQUARES - 1 do
			local x, z = (column + 0.5) * STEP - HALF, (row + 0.5) * STEP - HALF
			local light = (row + column) % 2 == 0
			local square = bench:slab(STEP, STEP, x, z, 0, if light then "Ivory" else "Walnut", { Shadow = false })
			table.insert(if light then one.Light else one.Dark, square)
		end
	end
	-- What really carries the two: see Depth in Config.Place.Table.
	local deep, wide = Config.Place.Table.Depth, PLAN.Size + FRAME * 2
	bench:stand(wide, deep, wide, 0, -0.1 - deep, 0, "Ebony", { Hidden = true, Name = "Ground" })
	for turn = 0, 3 do
		local side = bench:at(0, 0, 0, turn * 90)
		side:slab(
			PLAN.Size + FRAME * 2,
			FRAME,
			0,
			HALF + FRAME / 2,
			0.05 + (turn % 2) * 0.05,
			"Maple",
			{ Shadow = false }
		)
		side:slab(PLAN.Size, 0.5, 0, HALF + 0.4, 0.16, "Brass", { Shadow = false })
		side:stand(PLAN.Size + 4, PLAN.WallHeight, 2, 0, -1, HALF + 1.4, "Ebony", { Hidden = true, Name = "Wall" })
	end
	bench:stand(PLAN.Size + 4, 2, PLAN.Size + 4, 0, PLAN.WallHeight - 1, 0, "Ebony", { Hidden = true, Name = "Wall" })
end

-- Somebody cut out of paper: a head and a body. A few hold up a small flag.
local function spectator(bench: Bench, x: number, y: number, z: number, index: number)
	local paint = ({ "Ivory", "Ink++", "Maple", "Felt++", "Ivory-", "Ink+" })[index % 6 + 1]
	local high = 4.6 + (index * 5 % 4) * 0.6
	local body = bench:stand(3.2, high, 0.2, x, y, z, paint, DRAWN)
	local head = bench:block(
		Vector3.new(2.2, 2.2, 0.2),
		CFrame.new(x, y + high + 1, z) * CFrame.Angles(0, 0, math.rad(index * 23 % 40 + 25)),
		paint,
		DRAWN
	)
	body:AddTag("Spectator") -- they jump up when somebody is knocked out: client/World/CrowdSystem
	head:AddTag("Spectator")
end

local function stands(bench: Bench, one: Built)
	for turn = 0, 3 do
		local side = bench:at(0, 0, 0, turn * 90)
		for row = 1, ROWS do
			local z = HALF + FRAME + row * 5
			side:stand(
				PLAN.Size + row * 10,
				RISE,
				5,
				0,
				(row - 1) * RISE - 0.6,
				z,
				if row % 2 == 0 then "Walnut-" else "Walnut",
				DRAWN
			)
			for i = 1, 6 do
				local x = (i - 3.5) * 14 + (row % 2) * 6 - 3
				spectator(side, x, row * RISE - 0.6, z, i * 3 + row * 7 + turn)
			end
		end
		-- One banner to each side; it takes the colour of whoever starts there.
		local banner = side:stand(26, 9, 0.4, 0, 13, HALF + FRAME + ROWS * 5 + 4, "Ivory", DRAWN)
		table.insert(one.Banners, banner)
		for x = -1, 1, 2 do
			side:stand(1, 24, 1, x * 13.6, -1, HALF + FRAME + ROWS * 5 + 4, "Brass", DRAWN)
		end
	end
	for x = -1, 1, 2 do
		for z = -1, 1, 2 do
			Standing.piece(
				bench,
				"Rook",
				13,
				CFrame.new(x * (HALF + 14), -0.6, z * (HALF + 14)),
				if x == z then "Ivory" else "Ebony",
				{ Solid = false }
			)
		end
	end
end

-- The clock over the north side. Whoever runs the round writes into the label "Time" (Modes).
local function clock(bench: Bench, board: number)
	local own = bench:at(0, 32, -HALF - 32)
	own:stand(34, 14, 6, 0, 0, 0, "Walnut", DRAWN)
	own:stand(36, 1.4, 7, 0, 14, 0, "Maple", DRAWN)
	own:stand(36, 1.4, 7, 0, -1.4, 0, "Maple", DRAWN)
	local face = own:stand(28, 9, 0.4, 0, 2.4, 3.1, "Ebony", DRAWN)
	face.Name = "DuelClock"
	face:AddTag("DuelClock")
	face:SetAttribute("Board", board)
	local label =
		Signs.write(face, Enum.NormalId.Back, "READY", { Font = "Clock", Color = "Lamp", Glow = true, Fill = 0.8 })
	label.Name = "Time"
	for x = -1, 1, 2 do
		own:stand(2, 32, 2, x * 13, -33, 0, "Walnut-", DRAWN)
	end
end

local function build(board: number): Built
	local model = Instance.new("Model")
	model.Name = `DuelBoard{board}`
	model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	local one: Built = { Model = model, Light = {}, Dark = {}, Banners = {} }
	local bench = Bench.new(model, CFrame.new(DuelBoards.middle(board)), Config.Place.Seed + board)
	floor(bench, one)
	stands(bench, one)
	clock(bench, board)
	return one
end

local function paint(parts: { BasePart }, color: Color3)
	for _, part in parts do
		part.Color = color
	end
end

local function rgb(color: { number }): Color3
	return Color3.fromRGB(color[1], color[2], color[3])
end

-- Light squares and the south banner are the first one's, dark squares and the north banner the second one's. Bright
-- colours are taken back towards paper and wood, so that the fighters stay the strongest thing in the picture.
function DuelBoards.open(board: number, characterA: string, characterB: string)
	local one = built[board] or build(board)
	built[board] = one
	local a, b = rgb(Characters.get(characterA).Colors.Main), rgb(Characters.get(characterB).Colors.Main)
	local ivory, ink = rgb(Config.Art.Colors.Ivory), rgb(Config.Art.Colors.Ink)
	paint(one.Light, a:Lerp(ivory, 0.62))
	paint(one.Dark, b:Lerp(ink, 0.55))
	for i, banner in one.Banners do
		banner.Color = if i % 2 == 1 then a else b
	end
	one.Model.Parent = workspace:FindFirstChild("Place") or workspace
end

function DuelBoards.close(board: number)
	local one = built[board]
	if one then
		one.Model.Parent = nil
	end
end

return DuelBoards

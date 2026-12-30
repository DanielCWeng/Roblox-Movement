--!strict
--[[
	SubwayCar: the train of the Bishop Line, as one sees it: a pencil box on wheels with a bishop's slit in its forehead. Owner: MAP.
	What is solid about it: shared/MapKit/Carriage. Coordinates: x along the line, y = 0 its floor, z across.
]]

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Carpentry = require("@game/ReplicatedStorage/Shared/MapKit/Carpentry")
local Carriage = require("@game/ReplicatedStorage/Shared/MapKit/Carriage")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Paint = require("@game/ReplicatedStorage/Shared/MapKit/Paint")
local Signs = require("@game/ReplicatedStorage/Shared/MapKit/Signs")

type Bench = Bench.Bench
type Leaf = { Part: BasePart, At: CFrame, Slide: number, Side: number }

export type Car = {
	Model: Model,
	-- at: the middle of its floor. doors: how far they are open on both sides, north and south, 0 to 1.
	Place: (at: Vector3, north: number, south: number) -> (),
	-- Which way it goes: along x or against it.
	Lead: (direction: number) -> (),
	Solid: (boolean) -> (),
	-- From inside one looks out; from outside the windows are lit paper.
	Inside: (boolean) -> (),
}

local PLAN = Config.Place.Subway
local TRAIN = PLAN.Train
local LONG, WIDE, ROOM = TRAIN.Length, TRAIN.Width, TRAIN.Room
local WALL = TRAIN.Wall
local SILL = 3.4 -- of all windows
local HEAD = 8.2 -- of those in the doors and in the fronts; the others go up to where the doors end
local BED = PLAN.Line.Bed - PLAN.Floor
local PIXELS = 20

local BODY: Bench.Options = { Shadow = true, Material = Enum.Material.SmoothPlastic }
local DRAWN: Bench.Options = { Drawn = true, Shadow = false }
local GLOW: Bench.Options = { Drawn = true, Shadow = false, Material = Enum.Material.Neon }
local PANE: Bench.Options =
	{ Drawn = true, Shadow = false, Material = Enum.Material.Glass, Transparency = 0.86, Name = "Pane" }

local SubwayCar = {}

local papers: { SurfaceGui } = {}

-- Lamplight behind paper, with the outlines of whoever rides: heads are pawns here.
local function paper(pane: BasePart, face: Enum.NormalId, seed: number)
	local gui = Signs.canvas(pane, face, PIXELS, "Paper")
	gui.LightInfluence = 0
	local size = if face == Enum.NormalId.Left or face == Enum.NormalId.Right then pane.Size.Z else pane.Size.X
	local wide, high = size * PIXELS, pane.Size.Y * PIXELS
	local ground = Instance.new("Frame")
	ground.BorderSizePixel = 0
	ground.BackgroundColor3 = Paint.color("Lamp")
	ground.Size = UDim2.fromScale(1, 1)
	ground.Parent = gui
	local function shape(x: number, y: number, w: number, h: number, round: boolean)
		local one = Instance.new("Frame")
		one.BorderSizePixel = 0
		one.BackgroundColor3 = Paint.color("Walnut-")
		one.AnchorPoint = Vector2.new(0.5, 1)
		one.Position = UDim2.fromOffset(x, high - y)
		one.Size = UDim2.fromOffset(w, h)
		one.Parent = gui
		if round then
			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(0.5, 0)
			corner.Parent = one
		end
	end
	local count = math.floor(size / 3.4)
	for i = 1, count do
		if (seed + i * 5) % 3 ~= 0 then
			local x = (i - 0.5) / count * wide
			local tall = 1 + ((seed * 7 + i * 3) % 4) * 0.12
			shape(x, 0, 44, 26 * tall, false)
			shape(x, 24 * tall, 26, 8, false)
			shape(x, 28 * tall, 24, 24, true)
		end
	end
	table.insert(papers, gui)
end

-- One stretch of a side wall between two doors, with its window.
local function stretch(bench: Bench, from: number, to: number, side: number, seed: number)
	local z = side * (WIDE - WALL) / 2
	local long, x = to - from, (from + to) / 2
	local post = 1
	bench:stand(long, SILL, WALL, x, 0, z, "Felt", BODY)
	for finish = -1, 1, 2 do
		bench:stand(post, TRAIN.DoorHeight - SILL, WALL, x + finish * (long - post) / 2, SILL, z, "Ivory", BODY)
	end
	bench:stand(long, 0.3, WALL + 0.3, x, SILL - 0.3, z, "Brass", DRAWN)
	local pane = bench:stand(long - post * 2, TRAIN.DoorHeight - SILL, 0.16, x, SILL, z, "Sky", PANE)
	paper(pane, if side < 0 then Enum.NormalId.Front else Enum.NormalId.Back, seed)
	if long > 8 then
		-- A bench under it, for those who have time.
		bench:stand(long - 1, 1.5, 1.7, x, 0, side * (WIDE / 2 - WALL - 0.85), "Walnut", DRAWN)
		bench:stand(long - 1, 0.35, 1.9, x, 1.5, side * (WIDE / 2 - WALL - 0.95), "Flag-", {
			Drawn = true,
			Shadow = false,
			Material = Enum.Material.Fabric,
		})
	end
end

local function door(bench: Bench, x: number, side: number, leaves: { Leaf }, seed: number)
	local z = side * (WIDE - WALL) / 2
	local half = TRAIN.DoorWidth / 2
	for wing = -1, 1, 2 do
		local middle = x + wing * half / 2
		local parts: { BasePart } = {
			bench:stand(half - 0.05, SILL, WALL - 0.12, middle, 0, z, "Brass-", BODY),
			bench:stand(half - 0.05, TRAIN.DoorHeight - HEAD, WALL - 0.12, middle, HEAD, z, "Brass-", BODY),
			bench:stand(0.6, HEAD - SILL, WALL - 0.12, x + wing * 0.32, SILL, z, "Brass-", BODY),
		}
		local pane = bench:stand(half - 0.6, HEAD - SILL, 0.14, middle + wing * 0.3, SILL, z, "Sky", PANE)
		paper(pane, if side < 0 then Enum.NormalId.Front else Enum.NormalId.Back, seed + wing)
		table.insert(parts, pane)
		for _, part in parts do
			-- They run along the outside of the wall.
			table.insert(leaves, { Part = part, At = part.CFrame, Slide = wing * (half - 0.1), Side = side })
		end
	end
end

-- Both ends are the front: it goes to and fro.
local function front(bench: Bench): BasePart
	local half = WIDE / 2
	bench:stand(WIDE, SILL, WALL, 0, 0, 0, "Felt", BODY)
	bench:stand(WIDE, ROOM - HEAD, WALL, 0, HEAD, 0, "Ivory", BODY)
	for side = -1, 1, 2 do
		bench:stand(2.6, HEAD - SILL, WALL, side * (half - 1.3), SILL, 0, "Ivory", BODY)
		bench:disc(1.7, 0.4, CFrame.new(side * 5.2, 1.6, -0.4) * CFrame.Angles(math.pi / 2, 0, 0), "Lamp+", GLOW)
	end
	local pane = bench:stand(WIDE - 5.2, HEAD - SILL, 0.16, 0, SILL, 0, "Sky", PANE)
	paper(pane, Enum.NormalId.Front, 4)
	bench:disc(3.4, 0.5, CFrame.new(0, 1.5, -0.4) * CFrame.Angles(math.pi / 2, 0, 0), "Ivory", DRAWN)
	bench:block(
		Vector3.new(0.5, 2.7, 0.3),
		CFrame.new(0.2, 1.6, -0.6) * CFrame.Angles(0, 0, math.rad(-35)),
		"Ebony",
		DRAWN
	)
	local name = bench:stand(9.6, 1.5, 0.3, 0, HEAD + 0.5, -0.4, "Ebony", DRAWN)
	Signs.write(name, Enum.NormalId.Front, "BISHOP LINE", { Color = "Lamp", Glow = true, Fill = 0.84 })
	return name
end

-- One light for both fronts: it shines from the one that goes ahead.
local function headlight(): SpotLight
	local beam = Instance.new("SpotLight")
	beam.Face = Enum.NormalId.Front
	beam.Angle = 70
	beam.Range = 60
	beam.Brightness = 2.4
	beam.Color = Paint.color("Lamp+")
	return beam
end

local function inside(bench: Bench)
	bench:stand(LONG - 1.2, 0.06, WIDE - 1.2, 0, 0, 0, "Maple", {
		Drawn = true,
		Shadow = false,
		Material = Enum.Material.WoodPlanks,
	})
	local lamps = {}
	for side = -1, 1, 2 do
		for i = -1.5, 1.5 do
			table.insert(lamps, bench:stand(11.6, 0.25, 0.9, i * 13, ROOM - 0.25, side * 3, "Lamp", GLOW))
		end
		-- The whole line on one board, over the middle door.
		local map =
			bench:stand(13, 1.3, 0.2, 0, TRAIN.DoorHeight + 0.15, side * (WIDE / 2 - WALL - 0.1), "Ivory", DRAWN)
		Signs.write(
			map,
			if side < 0 then Enum.NormalId.Back else Enum.NormalId.Front,
			"ZUGZWANG  ———  EN PASSANT  ———  ZUGZWANG",
			{ Font = "Text", Fill = 0.7 }
		)
		for _, x in { -9, 9 } do
			bench:rod(0.3, Vector3.new(x, 0, side * 3.4), Vector3.new(x, ROOM, side * 3.4), "Brass", DRAWN)
		end
	end
	Carpentry.light(lamps[2], "Lamp", 1.1, 34)
end

local function under(bench: Bench)
	bench:stand(LONG - 2, 1.4, WIDE - 4, 0, -2.2, 0, "Ebony", BODY)
	for _, x in { -19, 19 } do
		bench:rod(2.8, Vector3.new(x, BED + 1.9, -4.2), Vector3.new(x, BED + 1.9, 4.2), "Brass-", DRAWN)
	end
end

function SubwayCar.build(): Car
	table.clear(papers)
	local model = Instance.new("Model")
	model.Name = "BishopLine"
	local bench = Bench.new(model, CFrame.identity, 1)
	local leaves: { Leaf } = {}

	bench:stand(LONG, 1, WIDE, 0, -1, 0, "Walnut", BODY)
	bench:stand(LONG, TRAIN.Height - ROOM - 0.7, WIDE, 0, ROOM, 0, "Ivory", BODY)
	bench:stand(LONG - 2, 0.7, WIDE - 3, 0, TRAIN.Height - 0.7, 0, "Felt-", BODY)
	local seed = 0
	for side = -1, 1, 2 do
		local high = ROOM - TRAIN.DoorHeight
		bench:stand(LONG - WALL * 2, high, WALL, 0, TRAIN.DoorHeight, side * (WIDE - WALL) / 2, "Ivory", BODY)
		for _, one in Carriage.stretches() do
			seed += 1
			stretch(bench, one[1], one[2], side, seed)
		end
		for _, x in TRAIN.Doors do
			seed += 1
			door(bench, x, side, leaves, seed)
		end
	end
	local west = front(bench:at(-(LONG - WALL) / 2, 0, 0, 90))
	local east = front(bench:at((LONG - WALL) / 2, 0, 0, -90))
	local beam = headlight()
	beam.Parent = east
	inside(bench)
	under(bench)
	model.WorldPivot = CFrame.identity

	-- Everything keeps its place in the train; the doors have one more way to go.
	local parts: { BasePart }, frames: { CFrame }, homes: { CFrame } = {}, {}, {}
	local solids: { BasePart } = {}
	local leafOf: { [BasePart]: Leaf } = {}
	for _, leaf in leaves do
		leafOf[leaf.Part] = leaf
	end
	for _, item in model:GetDescendants() do
		if item:IsA("BasePart") then
			table.insert(parts, item)
			table.insert(homes, item.CFrame)
			if item.CanCollide then
				table.insert(solids, item)
				item.CanCollide = false
			end
			item.CanQuery = false
		end
	end
	local isSolid, isInside = false, false
	return {
		Model = model,
		Place = function(at, north, south)
			local base = CFrame.new(at)
			for i, part in parts do
				local leaf = leafOf[part]
				local home = homes[i]
				if leaf then
					local open = if leaf.Side < 0 then north else south
					home = CFrame.new(leaf.Slide * open, 0, leaf.Side * math.min(open * 6, 1) * 0.56) * home
				end
				frames[i] = base * home
			end
			workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
		end,
		Lead = function(direction)
			beam.Parent = if direction < 0 then west else east
		end,
		Solid = function(on)
			if on ~= isSolid then
				isSolid = on
				for _, part in solids do
					part.CanCollide, part.CanQuery = on, on
				end
			end
		end,
		Inside = function(on)
			if on ~= isInside then
				isInside = on
				for _, gui in papers do
					gui.Enabled = not on
				end
			end
		end,
	}
end

return SubwayCar

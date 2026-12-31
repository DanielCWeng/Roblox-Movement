--!strict
--[[
	SubwayCar: the train of the Bishop Line: a pencil box on wheels with a bishop's slit in its forehead, at both ends.
	Like the Express it is only drawn: whoever stands before it meets the server's answer. Its roof is solid; one can ride on
	it. Coordinates: x along the line, y = 0 the platform, z across.
]]

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Paint = require("@game/ReplicatedStorage/Shared/MapKit/Paint")
local Signs = require("@game/ReplicatedStorage/Shared/MapKit/Signs")

type Bench = Bench.Bench

export type Car = {
	Model: Model,
	-- Which way it goes, 1 or -1 along x: the headlight shines ahead.
	Lead: (direction: number) -> (),
}

local PLAN = Config.Place.Subway
local TRAIN = PLAN.Train
local LONG, WIDE, HIGH = TRAIN.Length, TRAIN.Width, TRAIN.Height
local BED = PLAN.Line.Bed - PLAN.Floor
local WALL = 0.6
local SILL, HEAD = 3.4, 8.6 -- lower and upper edge of the windows
local ROOF = 1.4
local DOORS = { -18, 0, 18 } -- their middles
local DOOR = 8 -- how wide
local POSTS = { -27.5, -13.4, -4.6, 4.6, 13.4, 27.5 }
local PIXELS = 20

local BODY: Bench.Options = { Drawn = true, Shadow = false, Material = Enum.Material.SmoothPlastic }
local DRAWN: Bench.Options = { Drawn = true, Shadow = false }
local GLOW: Bench.Options = { Drawn = true, Shadow = false, Material = Enum.Material.Neon }

local SubwayCar = {}

-- Lamplight behind paper, with the outlines of whoever rides: heads are pawns here.
local function paper(pane: BasePart, face: Enum.NormalId, seed: number)
	local gui = Signs.canvas(pane, face, PIXELS, "Paper")
	gui.LightInfluence = 0
	gui.MaxDistance = 500
	local size = pane.Size.X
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
end

local function side(bench: Bench, way: number)
	local z = way * (WIDE - WALL) / 2
	bench:stand(LONG, SILL, WALL, 0, 0, z, "Felt", BODY)
	bench:stand(LONG, HIGH - ROOF - HEAD, WALL, 0, HEAD, z, "Ivory", BODY)
	bench:stand(LONG, 0.4, WALL + 0.3, 0, SILL - 0.4, z, "Brass", DRAWN)
	local pane = bench:stand(LONG - 1, HEAD - SILL, 0.2, 0, SILL, z, "Lamp", BODY)
	paper(pane, if way < 0 then Enum.NormalId.Front else Enum.NormalId.Back, way + 3)
	for _, x in POSTS do
		bench:stand(1, HEAD - SILL, WALL, x, SILL, z, "Ivory", BODY)
	end
	for _, x in DOORS do
		bench:stand(DOOR, SILL + 0.1, WALL + 0.2, x, 0, z, "Brass-", BODY)
		bench:stand(DOOR, 0.9, WALL + 0.2, x, HEAD - 0.1, z, "Brass-", BODY)
		for edge = -1, 1 do
			bench:stand(0.5, HEAD - SILL, WALL + 0.2, x + edge * (DOOR / 2 - 0.25), SILL, z, "Brass-", BODY)
		end
	end
end

-- Both ends are the front: it goes to and fro. The bench looks ahead.
local function front(bench: Bench): BasePart
	local half = WIDE / 2
	bench:stand(WIDE, SILL, WALL, 0, 0, 0, "Felt", BODY)
	bench:stand(WIDE, HIGH - ROOF - HEAD, WALL, 0, HEAD, 0, "Ivory", BODY)
	for way = -1, 1, 2 do
		bench:stand(2.6, HEAD - SILL, WALL, way * (half - 1.3), SILL, 0, "Ivory", BODY)
		bench:disc(2.4, 0.4, CFrame.new(way * 5, 1.6, -0.4) * CFrame.Angles(math.pi / 2, 0, 0), "Lamp+", GLOW)
	end
	local pane = bench:stand(WIDE - 5.2, HEAD - SILL, 0.16, 0, SILL, 0, "Lamp", BODY)
	paper(pane, Enum.NormalId.Front, 4)
	bench:disc(3.4, 0.5, CFrame.new(0, 1.5, -0.4) * CFrame.Angles(math.pi / 2, 0, 0), "Ivory", DRAWN)
	bench:block(
		Vector3.new(0.5, 2.7, 0.3),
		CFrame.new(0.2, 1.6, -0.6) * CFrame.Angles(0, 0, math.rad(-35)),
		"Ebony",
		DRAWN
	)
	local name = bench:stand(9.6, 1.5, 0.3, 0, HEAD + 0.4, -0.4, "Ebony", DRAWN)
	Signs.write(name, Enum.NormalId.Front, "BISHOP LINE", { Color = "Lamp", Glow = true, Fill = 0.84 })
	return name
end

function SubwayCar.build(): Car
	local model = Instance.new("Model")
	model.Name = "BishopLine"
	local bench = Bench.new(model, CFrame.identity, 1)
	bench:stand(LONG, 1, WIDE, 0, -1, 0, "Walnut", BODY)
	bench:stand(LONG - 2, 1.4, WIDE - 4, 0, -2.2, 0, "Ebony", BODY)
	bench:stand(LONG + 0.6, 0.5, WIDE + 0.6, 0, HIGH - ROOF, 0, "Brass", DRAWN)
	for _, x in { -19, 19 } do
		bench:rod(2.8, Vector3.new(x, BED + 1.9, -4.2), Vector3.new(x, BED + 1.9, 4.2), "Brass-", DRAWN)
	end
	-- The only thing on it one can touch.
	bench:stand(LONG, ROOF, WIDE, 0, HIGH - ROOF, 0, "Walnut", { Name = "Roof", Shadow = false })
	side(bench, -1)
	side(bench, 1)
	local west = front(bench:at(-(LONG - WALL) / 2, 0, 0, 90))
	local east = front(bench:at((LONG - WALL) / 2, 0, 0, -90))
	local beam = Instance.new("SpotLight")
	beam.Face = Enum.NormalId.Front
	beam.Angle = 70
	beam.Range = 60
	beam.Brightness = 4
	beam.Color = Paint.color("Lamp+")
	beam.Parent = east
	model.WorldPivot = CFrame.identity
	return {
		Model = model,
		Lead = function(direction)
			beam.Parent = if direction < 0 then west else east
		end,
	}
end

return SubwayCar

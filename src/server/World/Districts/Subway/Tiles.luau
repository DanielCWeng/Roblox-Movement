--!strict
-- Tiles: what the hall of the subway is made of: ivory tiles over a green wainscot, a floor laid like a board, strips of
-- light. y = 0 is the platform.

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Cut = require("@game/ReplicatedStorage/Shared/MapKit/Cut")
local Paint = require("@game/ReplicatedStorage/Shared/MapKit/Paint")
local Signs = require("@game/ReplicatedStorage/Shared/MapKit/Signs")

type Bench = Bench.Bench

local DRAWN: Bench.Options = { Drawn = true, Shadow = false }
local GLOW: Bench.Options = { Drawn = true, Shadow = false, Material = Enum.Material.Neon }
local TILED: Bench.Options = { Shadow = false, Material = Enum.Material.SmoothPlastic }
local FACE = 0.5 -- studs of a wall that can break; behind it comes the wood of the table, which can't
local WAINSCOT = 4.2
local SQUARE = 6.6 -- studs: the pattern of the floor
local SQUARES_SEEN = 460

local Tiles = {
	Color = "Felt",
	Thick = 1.5, -- of a wall
	Low = 16, -- so high the tiles of a wall can be knocked off; over it there is only stone
	Longest = 80,
}

--[[
	A wall down here consists of a face that breaks where it is hit, and raw wood behind it, so that nobody gets out.
	x: its middle. The face is z = 0 of the bench and looks to -z.
]]
function Tiles.clad(bench: Bench, long: number, high: number, x: number, foot: number)
	local face = bench:brittle({ Look = "Stone", Backed = true })
	face:stand(long, high, FACE, x, foot, FACE / 2, "Ivory", TILED)
	bench:stand(long, high, Tiles.Thick - FACE, x, foot, (Tiles.Thick + FACE) / 2, "Walnut-", { Shadow = true })
	if foot == 0 then
		bench:stand(long, WAINSCOT, 0.3, x, 0, 0, Tiles.Color, DRAWN)
	end
end

-- The tiled part of a wall from one x to another, less the openings ({ from x, from y, to x, to y }).
function Tiles.wall(bench: Bench, from: number, to: number, openings: { Cut.Box })
	for _, piece in Cut.without({ from, 0, to, Tiles.Low }, openings) do
		Tiles.clad(bench, piece[3] - piece[1], piece[4] - piece[2], (piece[1] + piece[3]) / 2, piece[2])
	end
end

-- Laid like a board. The squares are painted on: one part, one canvas.
function Tiles.floor(bench: Bench, box: Cut.Box, top: number, thick: number)
	local z0, z1 = box[2], box[4]
	Cut.even(box[1], box[3], Tiles.Longest, function(x, wide)
		local slab = bench:block(
			Vector3.new(wide, thick, z1 - z0),
			CFrame.new(x, top - thick / 2, (z0 + z1) / 2),
			"Ivory--",
			{ Shadow = false, Material = Enum.Material.SmoothPlastic }
		)
		local columns, rows = math.round(wide / SQUARE), math.round((z1 - z0) / SQUARE)
		local gui = Signs.canvas(slab, Enum.NormalId.Top, 4, "Squares")
		gui.MaxDistance = SQUARES_SEEN
		for row = 0, rows - 1 do
			for column = row % 2, columns - 1, 2 do
				local square = Instance.new("Frame")
				square.BorderSizePixel = 0
				square.BackgroundColor3 = Paint.color("Felt-")
				square.Position = UDim2.fromScale(column / columns, row / rows)
				square.Size = UDim2.fromScale(1 / columns, 1 / rows)
				square.Parent = gui
			end
		end
	end)
end

-- A strip of light in a brass tray, its underside at `high`, long along the x axis of the bench. It only glows; the clients
-- hang real light on those that are near (client/World/Lamplight).
function Tiles.lamp(bench: Bench, long: number, high: number)
	bench:stand(long + 0.8, 0.6, 2.4, 0, high + 0.4, 0, "Brass-", DRAWN)
	local strip = bench:stand(long, 0.4, 1.6, 0, high, 0, "Lamp", GLOW)
	strip:AddTag("SubwayLamp")
end

return Tiles

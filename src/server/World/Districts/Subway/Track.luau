--!strict
--[[
	Track: the floor on both sides, the bed with its rails between them, and at both ends of the hall the tunnel that the
	train comes out of. Nobody gets farther into it than Tunnel.Open.
]]

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Cut = require("@game/ReplicatedStorage/Shared/MapKit/Cut")
local Paint = require("@game/ReplicatedStorage/Shared/MapKit/Paint")
local Signs = require("@game/ReplicatedStorage/Shared/MapKit/Signs")
local Tiles = require("./Tiles")

type Bench = Bench.Bench

local PLAN = Config.Place.Subway
local LINE, HALL, TUNNEL = PLAN.Line, PLAN.Hall, PLAN.Tunnel
local BED = LINE.Bed - PLAN.Floor
local HALF = LINE.HalfWidth
local DRAWN: Bench.Options = { Drawn = true, Shadow = false }
local GLOW: Bench.Options = { Drawn = true, Shadow = false, Material = Enum.Material.Neon }
local PIXELS = 5
local STRIP = 100 -- studs: the longest part with bars on it
local SLEEPERS = 4 -- studs from one to the next

-- Bars across a strip, painted on: sleepers, stripes.
local function bars(slab: BasePart, every: number, wide: number, share: number, paint: string)
	local gui = Signs.canvas(slab, Enum.NormalId.Top, PIXELS, "Bars")
	gui.MaxDistance = 320
	for i = 0, math.round(slab.Size.X / every) - 1 do
		local bar = Instance.new("Frame")
		bar.BorderSizePixel = 0
		bar.BackgroundColor3 = Paint.color(paint)
		bar.Position = UDim2.new(0, i * every * PIXELS, 0.5 - share / 2, 0)
		bar.Size = UDim2.new(0, wide * PIXELS, share, 0)
		bar.Parent = gui
	end
end

local function bed(bench: Bench, from: number, to: number)
	Cut.even(from, to, STRIP, function(x, long)
		local slab =
			bench:slab(long, HALF * 2, x, LINE.Z, BED, "Ink--", { Shadow = false, Material = Enum.Material.Fabric })
		bars(slab, SLEEPERS, 1.6, 0.62, "Walnut-")
		-- In pieces, because they light up one after the other when a train comes.
		for side = -1, 1, 2 do
			local rail = bench:slab(long - 0.1, 0.6, x, LINE.Z + side * 3.4, BED + 0.5, "Brass-", { Shadow = false })
			rail:AddTag("SubwayRail")
		end
	end)
end

local function platform(bench: Bench, side: number)
	local edge = LINE.Z + side * HALF
	local wall = if side < 0 then HALL[2] else HALL[4]
	Tiles.floor(bench, { HALL[1], math.min(edge, wall), HALL[3], math.max(edge, wall) }, 0, -BED + 0.4)
	-- Striped like the crossings of the Express: from here on it is your own fault.
	Cut.even(HALL[1], HALL[3], STRIP, function(x, long)
		local strip = bench:slab(long, 1.6, x, edge + side * 0.8, 0.05, "Ivory", { Shadow = false })
		bars(strip, 4, 2, 1, "Flag")
	end)
end

-- The mouth: a gate of dark wood with a rook's crown on it. The bench looks into the hall, y = 0 on the platform.
local function mouth(bench: Bench)
	local high = TUNNEL.Height
	for side = -1, 1, 2 do
		bench:stand(3, high + 3, 3, side * (HALF + 1.5), 0, -0.6, "Walnut-", { Shadow = false })
		local lamp = bench:ball(2, CFrame.new(side * (HALF + 1.5), high + 4, -0.8), "Mint", GLOW)
		lamp:AddTag("SubwaySignal")
	end
	bench:stand(HALF * 2, 3, 3, 0, high, -0.6, "Walnut-", { Shadow = false })
	for i = -1, 1 do
		bench:stand(3.4, 2.4, 3, i * 5.6, high + 3, -0.6, "Walnut-", DRAWN)
	end
end

-- Behind it: dark, but for two hoops of light that show how long it is.
local function tunnel(bench: Bench)
	local high, deep = TUNNEL.Height - BED, TUNNEL.Deep
	for side = -1, 1, 2 do
		bench:stand(1, high, deep, side * (HALF + 0.5), BED, deep / 2 + 1.5, "Ink--", { Shadow = false })
	end
	bench:stand(HALF * 2 + 2, 1, deep, 0, TUNNEL.Height, deep / 2 + 1.5, "Ink--", { Shadow = true })
	bench:stand(HALF * 2, high, 1, 0, BED, deep + 1, "Ebony", { Shadow = false })
	for _, z in { 16, 36 } do
		for side = -1, 1, 2 do
			bench:stand(0.3, high - 2, 0.6, side * (HALF - 0.15), BED + 1, z, "Lamp--", GLOW)
		end
	end
	bench:stand(HALF * 2, high, 1, 0, BED, TUNNEL.Open + 0.5, "Ink", { Hidden = true, Name = "Barrier" })
end

return function(bench: Bench)
	platform(bench, -1)
	platform(bench, 1)
	bed(bench, HALL[1] - TUNNEL.Deep, HALL[1])
	bed(bench, HALL[1], HALL[3])
	bed(bench, HALL[3], HALL[3] + TUNNEL.Deep)
	for _, own in { bench:at(HALL[1], 0, LINE.Z, -90), bench:at(HALL[3], 0, LINE.Z, 90) } do
		mouth(own)
		tunnel(own)
	end
end

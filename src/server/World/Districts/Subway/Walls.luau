--!strict
--[[
	Walls: the four walls of the hall. Below, tiles that come off where somebody is thrown at them; above, a piece as tall
	as a house in every bay. Openings are where the stairs come in, and the boarded doorway of the lost property.
]]

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Cut = require("@game/ReplicatedStorage/Shared/MapKit/Cut")
local Posters = require("./Posters")
local Signs = require("@game/ReplicatedStorage/Shared/MapKit/Signs")
local Tiles = require("./Tiles")
local WaysDown = require("@game/ReplicatedStorage/Shared/Core/WaysDown")

type Bench = Bench.Bench

local PLAN = Config.Place.Subway
local HALL, STAIRS, VAULT = PLAN.Hall, PLAN.Stairs, PLAN.Vault
local HIGH = PLAN.Ceiling - PLAN.Floor
local PLAIN: Bench.Options = { Shadow = true, Material = Enum.Material.SmoothPlastic }
local DRAWN: Bench.Options = { Drawn = true, Shadow = false }
local MURALS = { "Pawn", "Rook", "Bishop", "Queen", "Bishop", "Rook" }
local MURAL = { Foot = 5, High = 40 } -- studs over the tiles, studs high
local POST = 2.6 -- studs: the wood between two bays
local FRAME = 0.7 -- studs: the wood around an opening
local UNDER = 3 -- studs from the steps down to where a wall under them begins

-- The bench of a long wall looks into the hall; on the northern side its x runs the other way.
local function along(side: number, x: number): number
	return if side < 0 then -x else x
end

local function openings(side: number): { Cut.Box }
	local list: { Cut.Box } = {}
	local function open(x: number, half: number, low: number, high: number)
		table.insert(list, { along(side, x) - half, low, along(side, x) + half, high })
	end
	for _, way in WaysDown.all() do
		if way.Plan.Turn and -way.Plan.Turn[2] == side then
			open(way.Flights[2].X, STAIRS.Width / 2, 0, STAIRS.Headroom)
		elseif way.Plan.Walled and -way.Plan.Way[2] == side then
			local flight = way.Flights[1]
			local wall = if side < 0 then HALL[2] else HALL[4]
			local step = flight.Drop - math.abs(wall - flight.Z) / flight.Run * flight.Drop
			open(flight.X, STAIRS.Width / 2, step - UNDER, step + STAIRS.Headroom)
		end
	end
	if side > 0 then
		open(PLAN.LostProperty.X, PLAN.LostProperty.Door[1] / 2, 0, PLAN.LostProperty.Door[2])
	end
	return list
end

-- Would a post at this place stand in an opening?
local function cutsInto(x: number, holes: { Cut.Box }): boolean
	for _, hole in holes do
		if x > hole[1] - POST and x < hole[3] + POST then
			return true
		end
	end
	return false
end

local function frame(bench: Bench, opening: Cut.Box)
	local x0, y0, x1, y1 = opening[1], opening[2], opening[3], opening[4]
	for _, x in { x0 + FRAME / 2, x1 - FRAME / 2 } do
		bench:stand(FRAME, y1 - y0, Tiles.Thick + 0.8, x, y0, Tiles.Thick / 2, "Walnut-", DRAWN)
	end
	bench:stand(x1 - x0, FRAME, Tiles.Thick + 0.8, (x0 + x1) / 2, y1, Tiles.Thick / 2, "Walnut-", DRAWN)
end

local function longWall(hall: Bench, side: number)
	local bench = hall:at(0, 0, if side < 0 then HALL[2] else HALL[4], if side < 0 then 180 else 0)
	local holes = openings(side)
	for _, hole in holes do
		frame(bench, hole)
	end
	local number = 0
	Cut.even(HALL[1], HALL[3], PLAN.Bay, function(x, long)
		number += 1
		Tiles.wall(bench, x - long / 2, x + long / 2, holes)
		local upper = Cut.without({ x - long / 2, Tiles.Low, x + long / 2, VAULT.Aisle }, holes)
		for _, piece in upper do
			local wall = bench:stand(
				piece[3] - piece[1],
				piece[4] - piece[2],
				Tiles.Thick,
				(piece[1] + piece[3]) / 2,
				piece[2],
				Tiles.Thick / 2,
				"Ivory-",
				PLAIN
			)
			if #upper == 1 then
				local shape = MURALS[(number + (if side < 0 then 2 else 0)) % #MURALS + 1]
				Posters.mural(wall, Enum.NormalId.Front, shape, MURAL.Foot, MURAL.High, "Felt", "Ivory-")
			end
		end
		if number > 1 and not cutsInto(x - long / 2, holes) then
			bench:stand(POST, VAULT.Aisle, 1, x - long / 2, 0, -0.3, "Walnut-", DRAWN)
		end
	end)
	for _, piece in Cut.without({ HALL[1], Tiles.Low, HALL[3], Tiles.Low + 0.6 }, holes) do
		bench:stand(piece[3] - piece[1], 0.6, 0.8, (piece[1] + piece[3]) / 2, Tiles.Low, -0.2, "Brass", DRAWN)
	end
end

-- What everybody looks at from the platform: how long until the next train. client/World/SubwaySystem writes on it.
local function clock(bench: Bench)
	bench:stand(34, 12, 2, 0, 24, -1, "Walnut", DRAWN)
	bench:stand(35, 0.8, 2.6, 0, 23.4, -1, "Brass", DRAWN)
	for side = -1, 1, 2 do
		bench:stand(5, if side < 0 then 1 else 2.2, 2, side * 9, 36, -1, "Brass", DRAWN)
	end
	local board = bench:stand(32, 10, 0.4, 0, 25, -2.1, "Ebony", DRAWN)
	board:AddTag("SubwayClock")
	local gui = Signs.canvas(board, Enum.NormalId.Front, 14, "Clock")
	gui.LightInfluence = 0
	gui.MaxDistance = 600
	Signs.label(
		gui,
		"0:00",
		UDim2.fromScale(0.5, 0.36),
		UDim2.fromScale(0.9, 0.62),
		{ Font = "Clock", Color = "Lamp", Name = "Time" }
	)
	Signs.label(
		gui,
		"next train",
		UDim2.fromScale(0.5, 0.82),
		UDim2.fromScale(0.9, 0.24),
		{ Color = "Ivory", Name = "Where" }
	)
end

local function endWall(bench: Bench)
	local gate, tunnel = PLAN.Line.HalfWidth, PLAN.Tunnel
	local half = (HALL[4] - HALL[2]) / 2
	local long = (half - gate) / 2
	for side = -1, 1, 2 do
		for i = 0, 1 do
			local x = side * (gate + long * (i + 0.5))
			Tiles.clad(bench, long, Tiles.Low, x, 0)
			local high = if i == 0 then HIGH else VAULT.Aisle
			bench:stand(long, high - Tiles.Low, Tiles.Thick, x, Tiles.Low, Tiles.Thick / 2, "Ivory-", PLAIN)
		end
		bench:stand(half - gate, 0.6, 0.8, side * (gate + half) / 2, Tiles.Low - 0.3, -0.2, "Brass", DRAWN)
	end
	bench:stand(gate * 2, HIGH - tunnel.Height, Tiles.Thick, 0, tunnel.Height, Tiles.Thick / 2, "Ivory-", PLAIN)
	clock(bench)
end

return function(bench: Bench)
	longWall(bench, -1)
	longWall(bench, 1)
	endWall(bench:at(HALL[1], 0, 0, -90))
	endWall(bench:at(HALL[3], 0, 0, 90))
end

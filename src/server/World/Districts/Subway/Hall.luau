--!strict
-- The hall between the stairs and a platform: a corner to run round, ticket gates, posters, a sign that points. Owner: MAP.

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Carpentry = require("@game/ReplicatedStorage/Shared/MapKit/Carpentry")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Paint = require("@game/ReplicatedStorage/Shared/MapKit/Paint")
local Posters = require("./Posters")
local Signs = require("@game/ReplicatedStorage/Shared/MapKit/Signs")
local Stationery = require("@game/ReplicatedStorage/Shared/MapKit/Stationery")
local Tiles = require("./Tiles")

type Bench = Bench.Bench

local PLAN = Config.Place.Subway
local DRAWN: Bench.Options = { Drawn = true, Shadow = false }
local HANGS: { { string } } = { { "Bishop", "Move" }, { "Queen", "Pieces" }, { "Passing", "Rook" } }

-- "Trains" and an arrow, to the left or to the right.
local function pointer(board: BasePart, left: boolean)
	local gui = Signs.canvas(board, Enum.NormalId.Front, 30)
	gui.LightInfluence = 0
	local side = if left then -1 else 1
	Signs.label(gui, "Trains", UDim2.fromScale(0.5 - side * 0.12, 0.5), UDim2.fromScale(0.6, 0.76), { Color = "Lamp" })
	local function bar(x: number, y: number, long: number, turn: number)
		local one = Instance.new("Frame")
		one.BorderSizePixel = 0
		one.BackgroundColor3 = Paint.color("Lamp")
		one.AnchorPoint = Vector2.new(0.5, 0.5)
		one.Position = UDim2.new(0.5 + side * 0.36, side * x, 0.5, y)
		one.Size = UDim2.fromOffset(long, 9)
		one.Rotation = turn
		one.Parent = gui
	end
	bar(0, 0, 60, 0)
	bar(19, -10, 34, 45 * side)
	bar(19, 10, 34, -45 * side)
end

-- Three posts with an arm each. Everything gives way to somebody in a hurry.
local function gates(bench: Bench, id: string)
	for i = -1, 1 do
		local own =
			bench:at(i * 4.8, 0, 0):breakable({ Id = `{id}Gate{i + 2}`, Strength = 1, Flimsy = true, Look = "Wood" })
		own:stand(1.1, 3.2, 3, 0, 0, 0, "Walnut", { Shadow = false })
		own:stand(1.4, 0.4, 3.3, 0, 3.2, 0, "Brass", DRAWN)
		own:stand(0.7, 0.3, 0.7, 0, 3.6, -0.8, "Mint", { Drawn = true, Shadow = false, Material = Enum.Material.Neon })
		own:stand(3.4, 0.3, 0.3, 2.2, 2.4, 0, "Brass", DRAWN)
	end
end

return function(bench: Bench, entrance: any, index: number)
	local x0, z0, x1, z1 = entrance.Hall[1], entrance.Hall[2], entrance.Hall[3], entrance.Hall[4]
	local color = Tiles.Colors[entrance.Station]
	local middle = (x0 + x1) / 2
	local half = PLAN.Stairs.Width / 2
	-- Along the hall: 1 where the platform is at the larger z.
	local toPlatform = -entrance.Platform
	local near = if toPlatform > 0 then z1 else z0 -- the end with the platform
	local far = if toPlatform > 0 then z0 else z1

	Tiles.floor(bench, x0, z0, x1, (z0 + z1) / 2, 1, color)
	Tiles.floor(bench, x0, (z0 + z1) / 2, x1, z1, 1, color)
	Tiles.ceiling(bench, x0 - 1, z0 - 1, x1 + 1, z1 + 1)

	-- The long wall opposite the stairs, the short one at the end, the rest beside the stairs.
	local across = if entrance.Way < 0 then x0 else x1
	local beside = if entrance.Way < 0 then x1 else x0
	local opposite = bench:at(across, 0, (z0 + z1) / 2, if entrance.Way < 0 then -90 else 90)
	Tiles.wall(opposite, -(z1 - z0) / 2, (z1 - z0) / 2, color)
	Tiles.wall(bench:at(middle, 0, far, if toPlatform > 0 then 180 else 0), -half - 1.5, half + 1.5, color)
	local from = entrance.Street[2] + toPlatform * half
	local short = bench:at(beside, 0, (from + near) / 2, if entrance.Way < 0 then 90 else -90)
	local reach = math.abs(near - from) / 2
	Tiles.wall(short, -reach, reach, color)

	-- What one sees from the stairs: where to go.
	local stairs = bench:at(across - entrance.Way * 0.3, 0, entrance.Street[2], if entrance.Way < 0 then -90 else 90)
	local arrow = stairs:stand(13, 2.6, 0.3, 0, 9.6, 0, "Ebony", DRAWN)
	local left = (toPlatform > 0) == (entrance.Way < 0) -- to the left of somebody who comes down
	pointer(arrow, left)
	Posters.hang(stairs:at(if left then 5.6 else -5.6, 0, 0), HANGS[index][1], 4.9)
	Posters.hang(short:at(0, 0, -0.1), HANGS[index][2], 7.4)

	gates(bench:at(middle, 0, near - toPlatform * 5, if toPlatform > 0 then 0 else 180), `Hall{index}`)
	local lamp = Tiles.lamp(bench:at(middle, 0, (z0 + z1) / 2, 90), 12, Tiles.High - 3)
	if index < 3 then
		Carpentry.light(lamp, "Lamp", PLAN.Lamps.Brightness, PLAN.Lamps.Range)
	end
	Tiles.rib(bench:at(0, 0, from), x0, x1, "Walnut-")

	-- Somebody's luggage in the corner.
	local own = bench
		:at(across - entrance.Way * 2.8, 0, far + toPlatform * 2.8, 14 * index)
		:breakable({ Id = `Hall{index}Luggage`, Strength = 1, Flimsy = true, Look = "Wood" })
	Stationery.matchbox(own, 4.4, 2.6, 3, if index == 2 then "Flag--" else "Ink+", "HOME")
	Stationery.matchbox(own:at(0.2, 2.6, 0, 20), 3.2, 1.8, 2.4, "Brass-")
end

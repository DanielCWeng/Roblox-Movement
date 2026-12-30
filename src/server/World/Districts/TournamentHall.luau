--!strict
-- The Playing Hall: a cigar box in which a tournament is held. docs/v3/MAP.md, section 2. Its front looks to +z.

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Carpentry = require("@game/ReplicatedStorage/Shared/MapKit/Carpentry")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Paint = require("@game/ReplicatedStorage/Shared/MapKit/Paint")
local Standing = require("../Standing")
local Signs = require("@game/ReplicatedStorage/Shared/MapKit/Signs")
local Stationery = require("@game/ReplicatedStorage/Shared/MapKit/Stationery")

type Bench = Bench.Bench

local DRAWN: Bench.Options = { Drawn = true, Shadow = false }
local X, Z = 40, 30 -- half of the box
local CEILING, ROOF = 20, 22
local GALLERY = 8
local WALL = 2
local INSIDE = X - WALL
local BACK = -Z + WALL -- inner face of the back wall
local GLASS = { Transparency = 0.45, Material = Enum.Material.Glass, Shadow = false }

local WOOD: Bench.Brittle = { Look = "Wood" }

local function walls(hall: Bench)
	local bench = hall:brittle(WOOD)
	local boards = { Vary = true }
	for i = -2, 2 do
		bench:stand(X * 2 / 5 - 0.1, CEILING, WALL, i * X * 2 / 5, 0, -Z + WALL / 2, "Walnut+", boards)
	end
	for side = -1, 1, 2 do
		local wall = side * (X - WALL / 2)
		-- A side door in the middle, 8 wide and 10 high.
		bench:stand(WALL, CEILING, 22, wall, 0, -15, "Walnut+", boards)
		bench:stand(WALL, CEILING, 18, wall, 0, 13, "Walnut+", boards)
		bench:stand(WALL, CEILING - 10, 8, wall, 10, 0, "Walnut+", boards)
		Carpentry.frame(bench:at(side * X, 0, 0, 90), 8, 10, 0.8, "Maple")
		-- The paper band every cigar box has.
		bench:stand(0.2, 2.4, 52, side * (X + 0.05), 14, -3, "Ivory", DRAWN)
		bench:stand(0.24, 0.5, 52, side * (X + 0.05), 15, -3, "Brass", DRAWN)
	end
	bench:stand(X * 2, 2.4, 0.2, 0, 14, -Z - 0.05, "Ivory", DRAWN)
	bench:stand(X * 2, 0.5, 0.24, 0, 15, -Z - 0.05, "Brass", DRAWN)
end

-- Six columns carry the beam and the front third of the lid: without most of them it comes down.
local FRONT: Bench.Brittle = { Look = "Wood", Section = "HallFront", Role = "Load" }

local function front(hall: Bench)
	local bench = hall:brittle(FRONT)
	local columns = hall:brittle({ Look = "Stone", Section = "HallFront", Role = "Support" })
	for i = 0, 5 do
		Carpentry.column(columns:at(-33 + i * 13.2, 0, 26), 2.6, CEILING - 1, "Ivory", "Maple")
	end
	bench:stand(X * 2 + 1, 5, 3, 0, CEILING - 1, 27, "Walnut")
	bench:stand(X * 2 + 2, 0.7, 4, 0, CEILING - 1.4, 27, "Brass", DRAWN)
	local sign = bench:stand(44, 4, 0.4, 0, CEILING - 0.6, 28.6, "Ivory", DRAWN)
	bench:stand(45, 4.8, 0.3, 0, CEILING - 1, 28.45, "Walnut--", DRAWN)
	Signs.write(sign, Enum.NormalId.Back, "SILENCE", { Fill = 0.86 })
	for side = -1, 1, 2 do
		Standing.piece(bench, "Pawn", 3.4, CFrame.new(side * 27, ROOF, 27), "Brass", { Solid = false })
	end
end

-- The lid, with three panes of glass one can crash through.
local function lid(bench: Bench)
	local thick = ROOF - CEILING
	local rear, fore = bench:brittle(WOOD), bench:brittle(FRONT)
	local function piece(own: Bench, x0: number, x1: number, z0: number, z1: number)
		own:stand(x1 - x0 - 0.1, thick, z1 - z0 - 0.1, (x0 + x1) / 2, CEILING, (z0 + z1) / 2, "Walnut", { Vary = true })
	end
	local edge = X + 0.8
	for i, z in { { -Z - 0.8, -6 }, { 6, 25.4 } } do
		local own = if i == 1 then rear else fore
		piece(own, -edge, -14, z[1], z[2])
		piece(own, -14, 14, z[1], z[2])
		piece(own, 14, edge, z[1], z[2])
	end
	for _, x in { { -edge, -30 }, { -18, -6 }, { 6, 18 }, { 30, edge } } do
		piece(rear, x[1], x[2], -6, 6)
	end
	for i = -1, 1 do
		local pane = bench:breakable({ Id = `Skylight{i + 2}`, Strength = 1, Look = "Glass" })
		pane:stand(12, 0.4, 12, i * 24, ROOF - 0.7, 0, "Sky+", GLASS)
		for _, k in { -2, 2 } do
			pane:stand(0.3, 0.5, 12, i * 24 + k, ROOF - 0.75, 0, "Walnut--", { Shadow = false })
			pane:stand(12, 0.5, 0.3, i * 24, ROOF - 0.75, k, "Walnut--", { Shadow = false })
		end
	end
	local label = fore:slab(30, 14, 0, 16, ROOF + 0.05, "Ivory", {
		Drawn = true, -- half in the lid, half a hair above it
		Shadow = false,
		Material = Enum.Material.SmoothPlastic,
	})
	Signs.write(label, Enum.NormalId.Top, "PLEASE DO NOT\nFIGHT ON THE BOX", { Lines = 2, Fill = 0.8 })
end

local function galleries(hall: Bench)
	local bench, rails = hall:brittle(WOOD), hall:brittle(WOOD)
	for side = -1, 1, 2 do
		local own, rail = bench:at(side * (INSIDE - 4), 0, 0), rails:at(side * (INSIDE - 4), 0, 0)
		for i = 0, 2 do
			own:stand(
				8,
				1,
				12.6,
				0,
				GALLERY - 1,
				-10.2 + i * 12.7,
				"Maple",
				{ Vary = true, Material = Enum.Material.WoodPlanks }
			)
		end
		-- The rail and what holds the floor up.
		rail:stand(0.5, 0.4, 38, -side * 3.7, GALLERY + 2, 2.6, "Walnut-", { Shadow = false })
		own:stand(0.5, 1.2, 38, -side * 3.7, GALLERY - 1.1, 2.6, "Walnut-", { Shadow = false })
		for i = 0, 6 do
			rail:stand(0.4, 2, 0.4, -side * 3.7, GALLERY, -15.5 + i * 6.1, "Brass", { Shadow = false })
		end
		for _, z in { -8, 8, 20 } do
			own:stand(1, GALLERY - 1, 1, -side * 3.4, 0, z, "Walnut-", { Shadow = false })
		end
		-- Stairs from the stage end, up towards the street.
		Carpentry.stairs(hall:at(side * (INSIDE - 3.6), 0, BACK, 180), 6.4, GALLERY, 11.4, "Maple-")
	end
	bench:stand(INSIDE * 2 - 16, 1, 5, 0, GALLERY - 1, 19.4, "Maple", { Material = Enum.Material.WoodPlanks })
	for side = -1, 1, 2 do
		rails:stand(INSIDE * 2 - 16, 0.4, 0.4, 0, GALLERY + 1.4, 19.4 + side * 2.3, "Walnut-", { Shadow = false })
		for i = -3, 3 do
			rails:stand(0.35, 1.4, 0.35, i * 9, GALLERY, 19.4 + side * 2.3, "Brass", { Shadow = false })
		end
	end
end

-- The board on the stage shows a position; beside it stand the lists the clients fill in (client/World/BoardsSystem).
local POSITION: { { any } } = {
	{ 5, 1, "♚" },
	{ 6, 2, "♟" },
	{ 7, 2, "♟" },
	{ 8, 3, "♟" },
	{ 4, 4, "♛" },
	{ 1, 2, "♟" },
	{ 3, 6, "♘" },
	{ 6, 7, "♙" },
	{ 7, 7, "♙" },
	{ 8, 7, "♙" },
	{ 7, 8, "♔" },
	{ 4, 8, "♖" },
	{ 2, 3, "♙" },
}

local function stage(bench: Bench)
	bench:stand(40, 1.2, 10, 0, 0, BACK + 5, "Maple-", { Material = Enum.Material.WoodPlanks })
	bench:stand(40.4, 0.3, 0.6, 0, 1, BACK + 10, "Brass", DRAWN)
	bench:stand(18, 18, 0.6, 0, 1.2, BACK + 0.5, "Walnut-")
	local panel = bench:stand(16, 16, 0.4, 0, 2.2, BACK + 0.9, "Ivory", { Drawn = true })
	local gui = Signs.canvas(panel, Enum.NormalId.Back, 24, "Demonstration")
	for row = 0, 7 do
		for column = 0, 7 do
			if (row + column) % 2 == 1 then
				local square = Instance.new("Frame")
				square.BorderSizePixel = 0
				square.BackgroundColor3 = Paint.color("Maple")
				square.Position = UDim2.fromScale(column / 8, row / 8)
				square.Size = UDim2.fromScale(1 / 8, 1 / 8)
				square.Parent = gui
			end
		end
	end
	for _, piece in POSITION do
		Signs.label(
			gui,
			piece[3],
			UDim2.fromScale((piece[1] - 0.5) / 8, (piece[2] - 0.5) / 8),
			UDim2.fromScale(0.115, 0.115),
			{ Font = "Text" }
		)
	end
	for side = -1, 1, 2 do
		-- Curtains.
		for i = 0, 3 do
			bench:disc(
				1.9,
				CEILING - 1.2,
				CFrame.new(side * (10.6 + i * 1.5), 1.2 + (CEILING - 1.2) / 2, BACK + 1.2),
				if i % 2 == 0 then "Felt" else "Felt-",
				DRAWN
			)
		end
		-- The arbiter's desk and a flag stand would be too much; a plant of green felt isn't.
		bench:disc(2.4, 2, CFrame.new(side * 18, 2.2, BACK + 7), "Maple", { Shadow = false })
		for i = 1, 3 do
			bench:disc(
				4 - i,
				1.4,
				CFrame.new(side * 18, 2.6 + i * 1.3, BACK + 7),
				"Felt+",
				{ Drawn = true, Shadow = false }
			)
		end
	end
end

local function lists(bench: Bench)
	for i, name in { "Knockouts", "Rating", "Streak", "Server" } do
		local side = if i <= 2 then -1 else 1
		local z = if i % 2 == 1 then -6 else 11
		local sheet = Signs.board(
			bench,
			13,
			8,
			CFrame.new(side * (INSIDE - 0.2), GALLERY + 6, z) * CFrame.Angles(0, math.rad(90) * side, 0)
		)
		sheet.Name = "List" .. name
		sheet:AddTag("Board")
		sheet:SetAttribute("List", name)
	end
end

local function tables(bench: Bench)
	for row = 0, 1 do
		for i = 0, 4 do
			local own = bench
				:at(-20.8 + i * 10.4, 0, -9 + row * 15)
				:breakable({ Id = `HallTable{row * 5 + i + 1}`, Strength = 1, Flimsy = true, Look = "Wood" })
			Carpentry.chessTable(own, if row == 0 then "Felt" else "Felt-")
		end
	end
end

-- The way onto the lid: tins against the west wall, 8, 15 and then the roof. They end before the side door.
local function tins(hall: Bench)
	local bench = hall:at(-X - 4.5, 0, 0):model("Tins")
	Stationery.matchbox(bench:at(0, 0, -9.5), 9, 8, 9, "Felt", "MATCHES")
	Stationery.matchbox(bench:at(0, 0, -18.5), 9, 8, 9, "Flag--", "MATCHES")
	Stationery.matchbox(bench:at(0, 8, -18.7), 9, 7, 8.6, "Ink+", "NIBS")
	Stationery.matchbox(bench:at(0, 0, -26.5), 9, 15, 7, "Walnut", "CIGAR BANDS")
	Stationery.matchbox(bench:at(-0.8, 15, -26.5), 9, ROOF - 15, 7, "Maple-", "LAST ONE") -- the lid sticks out
end

return function(folder: Instance, at: CFrame)
	local bench = Bench.new(folder, at, Config.Place.Seed)
	for i = 0, 4 do
		for k = 0, 3 do
			bench:slab(
				X * 2 / 5 - 0.1,
				14.9,
				-X + (i + 0.5) * X * 2 / 5,
				-Z + 7.5 + k * 15,
				0,
				"Maple+",
				{ Vary = true, Shadow = false, Material = Enum.Material.WoodPlanks }
			)
		end
	end
	bench:slab(10, 34, 0, 5, 0.06, "Felt", { Shadow = false })
	walls(bench)
	front(bench)
	lid(bench)
	galleries(bench)
	stage(bench)
	lists(bench)
	tables(bench)
	tins(bench)
	for side = -1, 1, 2 do
		-- Two chandeliers out of pencils.
		local own = bench:at(side * 13, CEILING - 5, 4)
		own:stand(0.3, 4, 0.3, 0, 1, 0, "Brass", DRAWN)
		for i = 0, 2 do
			own:block(
				Vector3.new(9, 0.5, 0.5),
				CFrame.new(0, 1, 0) * CFrame.Angles(0, math.rad(60 * i), 0),
				"Brass",
				DRAWN
			)
			for flip = -1, 1, 2 do
				own:block(
					Vector3.new(0.8, 1, 0.8),
					CFrame.Angles(0, math.rad(60 * i), 0) * CFrame.new(flip * 4.2, 1.7, 0),
					"Lamp",
					{ Drawn = true, Shadow = false, Material = Enum.Material.Neon }
				)
			end
		end
		local heart = own:ball(1.2, CFrame.new(0, 1, 0), "Brass", DRAWN)
		Carpentry.light(heart, "Lamp", 1.7, 44)
	end
end

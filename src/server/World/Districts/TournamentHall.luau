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
local CEILING, ROOF = 22, 24
local WALL = 2
local DOOR = { From = -24, To = -8, High = 13 } -- in both side walls, along z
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
	local rear, fore = -Z + WALL, Z - 6
	for side = -1, 1, 2 do
		local wall = side * (X - WALL / 2)
		for _, piece in { { rear, DOOR.From }, { DOOR.To, (DOOR.To + fore) / 2 }, { (DOOR.To + fore) / 2, fore } } do
			bench:stand(WALL, CEILING, piece[2] - piece[1] - 0.1, wall, 0, (piece[1] + piece[2]) / 2, "Walnut+", boards)
		end
		local wide, middle = DOOR.To - DOOR.From, (DOOR.From + DOOR.To) / 2
		bench:stand(WALL, CEILING - DOOR.High, wide, wall, DOOR.High, middle, "Walnut+", boards)
		Carpentry.frame(bench:at(side * X, 0, middle, 90), wide, DOOR.High, 0.8, "Maple")
		-- The paper band every cigar box has.
		bench:stand(0.2, 2.4, fore - rear, side * (X + 0.05), 15, (fore + rear) / 2, "Ivory", DRAWN)
		bench:stand(0.24, 0.5, fore - rear, side * (X + 0.05), 16, (fore + rear) / 2, "Brass", DRAWN)
	end
	bench:stand(X * 2, 2.4, 0.2, 0, 15, -Z - 0.05, "Ivory", DRAWN)
	bench:stand(X * 2, 0.5, 0.24, 0, 16, -Z - 0.05, "Brass", DRAWN)
end

-- Four columns carry the beam and the front third of the lid: when only one of them is left it comes down.
local FRONT: Bench.Brittle = { Look = "Wood", Section = "HallFront", Role = "Load" }

local function front(hall: Bench)
	local bench = hall:brittle(FRONT)
	local columns = hall:brittle({ Look = "Stone", Section = "HallFront", Role = "Support" })
	for i = 0, 3 do
		Carpentry.column(columns:at(-36 + i * 24, 0, 26), 3.4, CEILING - 3, "Ivory", "Maple")
	end
	bench:stand(X * 2 + 1, 5, 3, 0, ROOF - 5, 27, "Walnut")
	bench:stand(X * 2 + 2, 0.7, 4, 0, ROOF - 5.4, 27, "Brass", DRAWN)
	local sign = bench:stand(44, 4, 0.4, 0, ROOF - 4.5, 28.6, "Ivory", DRAWN)
	bench:stand(45, 4.8, 0.3, 0, ROOF - 4.9, 28.45, "Walnut--", DRAWN)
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
	end
end

local function lists(bench: Bench)
	for i, name in { "Knockouts", "Rating", "Streak", "Server" } do
		local side = if i <= 2 then -1 else 1
		local z = if i % 2 == 1 then 0 else 15
		local sheet = Signs.board(
			bench,
			13,
			8,
			CFrame.new(side * (INSIDE - 0.2), 10, z) * CFrame.Angles(0, math.rad(90) * side, 0)
		)
		sheet.Name = "List" .. name
		sheet:AddTag("Board")
		sheet:SetAttribute("List", name)
	end
end

-- Along the side walls: the middle is for those who don't sit.
local function tables(bench: Bench)
	for i = 0, 3 do
		local side = if i < 2 then -1 else 1
		local own = bench
			:at(side * (INSIDE - 4.4), 0, if i % 2 == 0 then 0 else 15)
			:breakable({ Id = `HallTable{i + 1}`, Strength = 1, Flimsy = true, Look = "Wood" })
		Carpentry.chessTable(own, if i % 2 == 0 then "Felt" else "Felt-")
	end
end

-- The way onto the lid: three tins against the east wall, 8, 16 and 24 high, for whoever comes from the Board.
local function tins(hall: Bench)
	local bench = hall:at(X + 7.9, 0, 0):model("Tins")
	for i, tin in { { "MATCHES", "Flag--" }, { "NIBS", "Ink+" }, { "CIGAR BANDS", "Felt" } } do
		Stationery.matchbox(bench:at(0, 0, 33 - i * 10, -90), 9.9, i * 8, 14, tin[2], tin[1])
	end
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
	walls(bench)
	front(bench)
	lid(bench)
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

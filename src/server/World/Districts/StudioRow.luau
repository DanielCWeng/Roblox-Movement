--!strict
--[[
	Studio Row: three houses out of boxes, rooms open to the street (+z), roofs at 13, 21 and 29. Owner: MAP.
	The way over the roofs: crate behind the café, 13, ledge, 21, ledge, 29. Every jump is under 10 studs.
]]

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Carpentry = require("@game/ReplicatedStorage/Shared/MapKit/Carpentry")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Standing = require("../Standing")
local Signs = require("@game/ReplicatedStorage/Shared/MapKit/Signs")
local Stationery = require("@game/ReplicatedStorage/Shared/MapKit/Stationery")

type Bench = Bench.Bench

local DRAWN: Bench.Options = { Drawn = true, Shadow = false }
local NEON: Bench.Options = { Drawn = true, Shadow = false, Material = Enum.Material.Neon }
local WIDE = 25
local FRONT, REAR = 18, -14
local DEEP = FRONT - REAR
local MIDDLE = (FRONT + REAR) / 2
local WALL = 1.2
local OUT = 2 -- how far a lid stands out over the alley

-- The lowest box of a house: back, two sides, ceiling. Its lid is what one walks on.
-- section: its lid comes down when the walls are gone. Not where another box stands on it.
local function room(house: Bench, high: number, paint: string, lid: string, section: string?)
	local bench = house:brittle({ Look = "Paper", Section = section, Role = if section then "Support" else nil })
	local top = house:brittle({ Look = "Wood", Section = section, Role = if section then "Load" else nil })
	house:slab(WIDE, DEEP, 0, MIDDLE, 0, "Maple", { Shadow = false, Material = Enum.Material.WoodPlanks })
	bench:stand(WIDE, high - 1, WALL, 0, 0, REAR + WALL / 2, paint)
	for side = -1, 1, 2 do
		bench:stand(WALL, high - 1, DEEP - WALL, side * (WIDE - WALL) / 2, 0, MIDDLE + WALL / 2, paint)
		bench:stand(1, high - 2.4, 0.5, side * (WIDE / 2 - 0.8), 0, FRONT + 0.2, lid, DRAWN)
	end
	top:stand(WIDE + OUT * 2, 1, DEEP + 1, 0, high - 1, MIDDLE, lid)
	top:stand(WIDE + OUT * 2, 2.6, 0.5, 0, high - 2.6, FRONT + 0.6, lid)
	top:stand(WIDE + OUT * 2, 2.6, 0.5, 0, high - 2.6, REAR - 0.6, lid)
end

-- A closed box on top of it, a little askew.
local function box(house: Bench, y: number, high: number, paint: string, lid: string, label: string)
	local bench, top = house:brittle({ Look = "Paper" }), house:brittle({ Look = "Wood" })
	bench:stand(WIDE - 0.6, high - 0.5, DEEP - 0.6, 0, y, MIDDLE, paint)
	top:stand(WIDE + OUT * 2, 1, DEEP + 1, 0, y + high - 1, MIDDLE, lid)
	top:stand(WIDE + OUT * 2, 2.4, 0.5, 0, y + high - 2.4, FRONT + 0.6, lid)
	top:stand(WIDE + OUT * 2, 2.4, 0.5, 0, y + high - 2.4, REAR - 0.6, lid)
	local sticker = bench:stand(12, high - 4.4, 0.2, -5, y + 0.8, FRONT - 0.2, "Ivory", DRAWN)
	Signs.write(sticker, Enum.NormalId.Back, label, { Lines = 2, Fill = 0.8 })
	bench:stand(1, high - 4.4, 0.24, 2.4, y + 0.8, FRONT - 0.2, "Brass", DRAWN)
end

local function awning(bench: Bench, wide: number, y: number)
	local stripes = 8
	local each = wide / stripes
	for i = 1, stripes do
		local x = (i - 0.5) * each - wide / 2
		local paint = if i % 2 == 0 then "Ivory" else "Flag"
		bench:block(
			Vector3.new(each, 0.3, 8),
			CFrame.new(x, y, FRONT + 4.4) * CFrame.Angles(math.rad(14), 0, 0),
			paint,
			{ Material = Enum.Material.Fabric }
		)
		bench:stand(each - 0.1, 1, 0.2, x, y - 2, FRONT + 8.2, paint, { Drawn = true, Material = Enum.Material.Fabric })
	end
end

local function cafe(bench: Bench)
	room(bench, 13, "Ivory-", "Walnut", "CafeRoof")
	local shade = bench:breakable({ Id = "CafeAwning", Strength = 1, Look = "Felt" })
	awning(shade, 24, 8.6)
	local name = bench:stand(20, 2.2, 0.3, 0, 10.5, FRONT + 1, "Ebony", DRAWN)
	Signs.write(name, Enum.NormalId.Back, "THE EN PASSANT", { Color = "Ivory", Fill = 0.8 })

	-- Counter, machine, what there is to drink.
	bench:stand(15, 3.4, 2.6, -2, 0, REAR + 7, "Walnut")
	bench:stand(15.6, 0.4, 3.2, -2, 3.4, REAR + 7, "Maple", { Shadow = false })
	bench:stand(3.4, 2.6, 2, -6.4, 3.8, REAR + 7, "Brass", { Drawn = true })
	bench:stand(2.4, 0.7, 1.4, -6.4, 4.4, REAR + 8.2, "Ebony", DRAWN)
	for i = 0, 3 do
		bench:disc(0.9, 1, CFrame.new(-2.4 + i * 1.5, 4.3, REAR + 7), "Ivory", DRAWN)
	end
	local menu = Signs.board(bench, 9, 5, CFrame.new(-4, 8.4, REAR + WALL + 0.2) * CFrame.Angles(0, math.pi, 0), nil, {
		Paper = "Ebony",
		Frame = "Maple",
	})
	Signs.write(
		menu,
		Enum.NormalId.Front,
		"BLACK · WITH TEMPO\nWHITE · MOVES FIRST\nTEA · DRAWN BY REPETITION",
		{ Lines = 3, Color = "Ivory", Font = "Text", Fill = 0.8 }
	)
	-- Three lamps over the counter; the middle one is the one that shines.
	for i = -1, 1 do
		local x = -2 + i * 5
		bench:stand(0.16, 3, 0.16, x, 9, REAR + 8, "Ebony", DRAWN)
		bench:disc(2.4, 0.8, CFrame.new(x, 8.8, REAR + 8), "Flag-", DRAWN)
		local bulb = bench:ball(1.2, CFrame.new(x, 8.3, REAR + 8), "Lamp+", NEON)
		if i == 0 then
			Carpentry.light(bulb, "Lamp", 1.6, 34)
		end
	end
	-- Cups on a shelf, and today's cake.
	bench:stand(11, 0.3, 1.6, 5.4, 6, REAR + WALL + 0.8, "Maple", DRAWN)
	for i = 0, 5 do
		bench:disc(
			1,
			1.1,
			CFrame.new(1.2 + i * 1.7, 6.8, REAR + WALL + 0.8),
			if i % 2 == 0 then "Ivory" else "Sky",
			DRAWN
		)
	end
	bench:disc(2.2, 0.2, CFrame.new(3.4, 3.9, REAR + 7), "Ivory", DRAWN)
	bench:disc(1.8, 1, CFrame.new(3.4, 4.5, REAR + 7), "Maple++", DRAWN)
	bench:disc(1.85, 0.3, CFrame.new(3.4, 5.1, REAR + 7), "Flag+", DRAWN)
	-- The Coach's corner: a board for markers, with an arrow that has gone too far.
	local board =
		Signs.board(bench, 9, 6, CFrame.new(11, 5.6, 4) * CFrame.Angles(0, math.rad(90), 0), nil, { Frame = "Brass" })
	Signs.write(board, Enum.NormalId.Front, "THE ROOK\nIS FINE", { Lines = 2, Color = "Ink", Fill = 0.6 })
	for i = 0, 2 do
		bench:rod(
			0.3,
			Vector3.new(10.6, 2.6, 1 + i * 1.6),
			Vector3.new(10.6, 2.6, 2.2 + i * 1.6),
			({ "Flag", "Felt", "Ink" })[i + 1],
			DRAWN
		)
	end

	for i = -1, 1, 2 do
		local seat = bench
			:at(i * 7.5, 0, FRONT + 5)
			:breakable({ Id = `CafeTable{(i + 3) / 2}`, Strength = 1, Flimsy = true, Look = "Wood" })
		seat:disc(4, 0.4, CFrame.new(0, 2.8, 0), "Ivory")
		seat:disc(0.6, 2.6, CFrame.new(0, 1.3, 0), "Ebony", { Shadow = false })
		seat:disc(2.4, 0.3, CFrame.new(0, 0.15, 0), "Ebony", DRAWN)
		seat:disc(0.8, 0.8, CFrame.new(0.8, 3.4, 0.4), "Ivory-", DRAWN)
		for side = -1, 1, 2 do
			seat:disc(2, 0.4, CFrame.new(side * 3.4, 1.7, 0), "Flag-", { Shadow = false })
			seat:disc(0.5, 1.5, CFrame.new(side * 3.4, 0.75, 0), "Ebony", DRAWN)
			seat:stand(0.3, 2, 1.8, side * 4.4, 1.9, 0, "Flag-", { Shadow = false })
		end
	end
end

local function studio(bench: Bench)
	room(bench, 13, "Ink+", "Maple")
	-- A ring lamp as big as a gate.
	local ring = bench:at(0, 6.6, FRONT - 0.6)
	for i = 0, 17 do
		local turn = CFrame.Angles(0, 0, math.rad(i * 20))
		if i ~= 9 then -- open at the floor
			ring:block(Vector3.new(2.1, 0.9, 0.9), turn * CFrame.new(0, 5.7, 0), "Lamp+", NEON)
			ring:block(Vector3.new(2.4, 0.4, 1.3), turn * CFrame.new(0, 6.35, 0), "Ebony", DRAWN)
		end
	end
	local sign = bench:stand(7, 2.2, 0.8, 9.4, 13.2, FRONT + 0.5, "Ebony", { Drawn = true })
	sign.Name = "OnAir"
	sign:AddTag("OnAir")
	Signs.write(sign, Enum.NormalId.Back, "ON AIR", { Color = "Ivory--", Fill = 0.7, Glow = true })

	-- Foam on the wall in squares, a desk, a microphone, the guest's chair.
	for x = -2, 2 do
		for y = 0, 1 do
			local dark = (x + y) % 2 == 0
			bench:stand(4.2, 4.2, 0.5, x * 4.3, 1.8 + y * 4.3, REAR + WALL + 0.3, if dark then "Ink" else "Ink-", DRAWN)
		end
	end
	bench:stand(10, 0.5, 3.6, 0, 2.7, REAR + 9, "Maple")
	bench:stand(9, 2.7, 0.4, 0, 0, REAR + 8, "Walnut", { Shadow = false })
	bench:rod(0.25, Vector3.new(-2.6, 3.2, REAR + 9), Vector3.new(-1.4, 5.4, REAR + 9.6), "Ebony", DRAWN)
	bench:rod(0.8, Vector3.new(-1.6, 5.2, REAR + 9.5), Vector3.new(-0.5, 5.6, REAR + 9.9), "Brass", DRAWN)
	bench:disc(2.6, 0.5, CFrame.new(4, 1.8, REAR + 14), "Flag--", { Shadow = false })
	bench:disc(0.6, 1.6, CFrame.new(4, 0.8, REAR + 14), "Ebony", DRAWN)
	bench:stand(2.4, 2.8, 0.4, 4, 2, REAR + 15.2, "Flag--", { Shadow = false })
	local guest = Signs.board(bench, 7, 1.6, CFrame.new(0, 9.7, FRONT - 0.2) * CFrame.Angles(0, math.pi, 0))
	Signs.write(guest, Enum.NormalId.Front, "Today's guest: you")
	local lamp = bench:stand(6, 0.4, 1.4, 0, 11.4, 2, "Lamp+", NEON)
	Carpentry.light(lamp, "Lamp", 1.4, 30)

	box(bench, 13, 8, "Maple+", "Walnut-", "CAMERA\n1 PIECE. MISSING: 1")
	-- The ledge on the café's side.
	bench:stand(6.4, 1.2, 12, -WIDE / 2 - 3.2, 11.8, 6, "Maple")
	bench:rod(0.5, Vector3.new(-WIDE / 2 - 5, 11.8, 6), Vector3.new(-WIDE / 2, 7, 6), "Brass", DRAWN)
end

local function corner(bench: Bench)
	room(bench, 12, "Felt-", "Ivory-")
	for i = -1, 1 do
		local at = CFrame.new(i * 7.4, 7.4, REAR + WALL + 0.8 + math.abs(i) * 0.7)
			* CFrame.Angles(0, math.pi - i * 0.24, 0)
		bench:block(Vector3.new(7, 4.6, 0.6), at, "Ebony", DRAWN)
		local screen = bench:block(Vector3.new(6.5, 4.1, 0.2), at * CFrame.new(0, 0, -0.28), "Ink-", DRAWN)
		screen.Name = `Screen{i + 2}`
		screen:SetAttribute("Screen", i + 2)
		screen:AddTag("Screen")
	end
	bench:stand(14, 0.5, 4, 0, 2.8, REAR + 5, "Maple")
	for side = -1, 1, 2 do
		bench:stand(0.6, 2.8, 3.6, side * 6.4, 0, REAR + 5, "Ebony", { Shadow = false })
	end
	bench:stand(5, 0.3, 1.6, 0, 3.3, REAR + 5.6, "Ebony", DRAWN)
	for i = 0, 5 do
		bench:stand(0.6, 0.12, 0.6, -1.9 + i * 0.76, 3.6, REAR + 5.6, if i == 2 then "Flag" else "Ivory-", DRAWN)
	end
	-- The chair.
	bench:disc(3, 0.5, CFrame.new(0, 1.9, REAR + 10), "Ebony", { Shadow = false })
	bench:disc(0.7, 1.7, CFrame.new(0, 0.85, REAR + 10), "Ebony+", DRAWN)
	bench:stand(2.8, 4, 0.6, 0, 2, REAR + 11.4, "Flag--", { Shadow = false })
	bench:stand(2, 0.8, 0.7, 0, 5.2, REAR + 11.3, "Ivory", DRAWN)
	local lamp = bench:stand(10, 0.4, 0.6, 0, 10.4, 2, "Sky+", NEON)
	Carpentry.light(lamp, "Sky", 1.3, 30)

	box(bench, 12, 8.5, "Flag--", "Ivory-", "SHOES\nSIZE: ROOK")
	box(bench:at(1, 0, 0), 20.5, 8.5, "Maple", "Walnut", "OLD GAMES\nDO NOT OPEN")
	bench:stand(6.4, 1.2, 12, -WIDE / 2 - 2.6, 19.8, 4, "Ivory-")
	bench:rod(0.5, Vector3.new(-WIDE / 2 - 5, 19.8, 4), Vector3.new(-WIDE / 2, 15, 4), "Brass", DRAWN)

	-- The Visitor's parking space, on the highest roof.
	local roof = bench:at(1, 29, MIDDLE)
	roof:slab(16, 16, 0, 0, 0.06, "Ebony", { Shadow = false, Material = Enum.Material.SmoothPlastic })
	for _, line in { { 14, 0.7, 0, -6.6 }, { 14, 0.7, 0, 6.6 }, { 0.7, 14, -6.6, 0 }, { 0.7, 14, 6.6, 0 } } do
		roof:slab(line[1], line[2], line[3], line[4], 0.12, "Mint", { Shadow = false })
	end
	-- An L, of course.
	roof:slab(2, 8, -2, -0.6, 0.12, "Mint", { Shadow = false })
	roof:slab(6, 2, 0, 4.4, 0.12, "Mint", { Shadow = false })
	roof:stand(0.4, 4, 0.4, 9.4, 0, -7, "Ebony")
	local park = roof:block(
		Vector3.new(6, 2.4, 0.3),
		CFrame.new(9.4, 5, -7) * CFrame.Angles(0, math.rad(35), 0),
		"Mint",
		{ Drawn = true }
	)
	for _, face in { Enum.NormalId.Front, Enum.NormalId.Back } do
		Signs.write(park, face, "VISITORS\nPARK HERE", { Lines = 2, Fill = 0.8 })
	end
end

-- What stands behind and between the houses.
local function yard(bench: Bench)
	Stationery.matchbox(bench:at(-39.5, 0, -18.4), 14, 5, 8, "Felt", "FILTERS")
	Stationery.matchbox(bench:at(0, 0, -26), 13, 6, 9, "Flag--", "LENS CAPS")
	Stationery.matchbox(bench:at(0, 0, -18.2), 13, 13, 7.6, "Ink+", "TRIPODS")
	Stationery.spool(bench:at(-19.6, 0, -8), 4, "Flag-")
	Stationery.spool(bench:at(19.4, 0, 9), 4, "Sky-")
	for i, at in { { -20, 1 }, { 20.4, -4 }, { 35, 24 }, { 46, 24.4 } } do
		local own = bench
			:at(at[1], 0, at[2], i * 17)
			:breakable({ Id = `RowCrate{i}`, Strength = 1, Flimsy = true, Look = "Wood" })
		Stationery.matchbox(
			own,
			5,
			4,
			4,
			({ "Maple", "Felt+", "Maple-", "Sky--" })[i],
			({ "TAPE", "CABLES", "SNACKS", "TAPE" })[i]
		)
	end
end

return function(folder: Instance, at: CFrame)
	local bench = Bench.new(folder, at, Config.Place.Seed)
	for side = -1, 1, 2 do
		bench:slab(
			14.6,
			DEEP,
			side * 19.6,
			MIDDLE,
			0,
			"Maple-",
			{ Shadow = false, Material = Enum.Material.WoodPlanks }
		)
	end
	for i = -1, 1 do
		bench:slab(34.4, 8, i * 34.6, -18, 0, "Felt+", { Shadow = false })
		bench:slab(34.4, 4, i * 34.6, 20, 0, "Maple", { Shadow = false, Material = Enum.Material.WoodPlanks })
	end
	cafe(bench:at(-39.5, 0, 0))
	studio(bench)
	corner(bench:at(39.5, 0, 0))
	yard(bench)
	Standing.piece(bench, "Knight", 6, CFrame.new(50, 0, -18) * CFrame.Angles(0, math.rad(120), 0), "Ebony")
end

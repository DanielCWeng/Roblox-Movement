--!strict
--[[
	Studio Row: three houses out of boxes, one against the other, each a storey higher than the last: 24, 32, 40. Below they are
	one large room, open to the avenue (+z) over its whole length; what each of them is stands along its back wall.
]]

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Carpentry = require("@game/ReplicatedStorage/Shared/MapKit/Carpentry")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local House = require("@game/ReplicatedStorage/Shared/MapKit/House")
local Signs = require("@game/ReplicatedStorage/Shared/MapKit/Signs")

type Bench = Bench.Bench

local DRAWN: Bench.Options = { Drawn = true, Shadow = false }
local NEON: Bench.Options = { Drawn = true, Shadow = false, Material = Enum.Material.Neon }
local WIDE = 26
local FRONT, REAR = 31, -31
local DEEP = FRONT - REAR
local WALL = 1.2
local STOREY = 8
local LOW = 24 -- the first roof
local ROOM = LOW - 1 -- of air in the large room
local ROOF: Bench.Options = { Material = Enum.Material.SmoothPlastic }

-- The ground floor of a house: back wall, floor and ceiling. ends: which side of it is an end of the row, and gets a wall;
-- to its neighbours it is open, with a post at the front.
-- section: its lid comes down when the walls are gone. Not where another box stands on it.
local function room(house: Bench, ends: number, paint: string, lid: string, section: string?)
	local bench = house:brittle({ Look = "Paper", Section = section, Role = if section then "Support" else nil })
	local top = house:brittle({ Look = "Wood", Section = section, Role = if section then "Load" else nil })
	for _, z in { -DEEP / 4, DEEP / 4 } do
		house:slab(WIDE, DEEP / 2 - 0.1, 0, z, 0, "Street", { Shadow = false, Material = Enum.Material.SmoothPlastic })
	end
	bench:stand(WIDE - 0.06, ROOM, WALL, 0, 0, REAR + WALL / 2, paint)
	if ends ~= 0 then
		bench:stand(WALL, ROOM, DEEP - WALL, ends * (WIDE - WALL) / 2, 0, WALL / 2, paint)
	end
	if ends <= 0 then
		bench:stand(1.6, ROOM, 1.6, WIDE / 2, 0, FRONT - 0.8, lid)
	end
	top:stand(WIDE - 0.06, 1, DEEP, 0, ROOM, 0, lid, ROOF)
	top:stand(WIDE - 0.06, 2.6, 0.5, 0, LOW - 2.6, FRONT + 0.25, lid)
end

-- A closed box on top of it.
local function box(house: Bench, y: number, paint: string, lid: string, label: string)
	local bench, top = house:brittle({ Look = "Paper" }), house:brittle({ Look = "Wood" })
	bench:stand(WIDE - 0.4, STOREY - 1, DEEP - 0.6, 0, y, 0, paint)
	top:stand(WIDE - 0.06, 1, DEEP, 0, y + STOREY - 1, 0, lid, ROOF)
	top:stand(WIDE - 0.06, 2, 0.5, 0, y + STOREY - 2, FRONT + 0.25, lid)
	top:stand(WIDE - 0.06, 2, 0.5, 0, y + STOREY - 2, REAR - 0.25, lid)
	for side = -1, 1, 2 do
		local face = bench:at(0, y, side * (DEEP / 2 - 0.3), if side > 0 then 180 else 0)
		local sticker = face:stand(15, STOREY - 3, 0.2, 2, 0.6, -0.06, "Ivory", DRAWN)
		Signs.write(sticker, Enum.NormalId.Front, label, { Lines = 2, Fill = 0.8 })
		face:stand(1, STOREY - 3, 0.24, -7.4, 0.6, -0.06, "Brass", DRAWN)
	end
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
	room(bench, -1, "Ivory-", "Flag-", "CafeRoof")
	local shade = bench:breakable({ Id = "CafeAwning", Strength = 1, Look = "Felt" })
	awning(shade, 25, 16)
	local name = bench:stand(20, 2.2, 0.3, 0, LOW - 2.4, FRONT + 0.7, "Ebony", DRAWN)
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
	local own = bench:at(-WIDE / 2 + WALL, 0, 2, -90)
	local board = Signs.board(own, 12, 8, CFrame.new(0, 7.6, -0.2), nil, { Frame = "Brass" })
	Signs.write(board, Enum.NormalId.Front, "THE ROOK\nIS FINE", { Lines = 2, Color = "Ink", Fill = 0.6 })
	for i = 0, 2 do
		own:rod(
			0.3,
			Vector3.new(-3 + i * 1.6, 3.3, -0.5),
			Vector3.new(-1.8 + i * 1.6, 3.3, -0.5),
			({ "Flag", "Felt", "Ink" })[i + 1],
			DRAWN
		)
	end
	-- Two tables beside the counter.
	for i = 0, 1 do
		local seat = bench
			:at(8.6, 0, REAR + 6 + i * 8)
			:breakable({ Id = `CafeTable{i + 1}`, Strength = 1, Flimsy = true, Look = "Wood" })
		seat:disc(4, 0.4, CFrame.new(0, 2.8, 0), "Ivory")
		seat:disc(0.6, 2.6, CFrame.new(0, 1.3, 0), "Ebony", { Shadow = false })
		seat:disc(2.4, 0.3, CFrame.new(0, 0.15, 0), "Ebony", DRAWN)
		seat:disc(0.8, 0.8, CFrame.new(0.8, 3.4, 0.4), "Ivory-", DRAWN)
	end
end

local function studio(bench: Bench)
	room(bench, 0, "Ink+", "Ink+")
	-- A ring lamp as big as a gate, on the wall behind whoever is on air.
	local ring = bench:at(0, 7.2, REAR + WALL + 0.8, 180)
	for i = 0, 17 do
		local turn = CFrame.Angles(0, 0, math.rad(i * 20))
		if i ~= 9 then -- open at the floor
			ring:block(Vector3.new(2.1, 0.9, 0.9), turn * CFrame.new(0, 5.7, 0), "Lamp+", NEON)
			ring:block(Vector3.new(2.4, 0.4, 1.3), turn * CFrame.new(0, 6.35, 0), "Ebony", DRAWN)
		end
	end
	local sign = bench:stand(9, 2.2, 0.8, 6.6, LOW - 2.4, FRONT + 0.7, "Ebony", { Drawn = true })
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
	local guest = Signs.board(bench, 11, 2, CFrame.new(-5.4, LOW - 1.4, FRONT + 0.7) * CFrame.Angles(0, math.pi, 0))
	Signs.write(guest, Enum.NormalId.Front, "Today's guest: you")
	local lamp = bench:stand(12, 0.4, 1.4, 0, ROOM - 0.4, 0, "Lamp+", NEON)
	Carpentry.light(lamp, "Lamp", 1.5, 38)

	box(bench, LOW, "Ink++", "Ink+", "CAMERA\n1 PIECE. MISSING: 1")
end

local function corner(bench: Bench)
	room(bench, 1, "Sky--", "Sky-")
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
	local lamp = bench:stand(12, 0.4, 1.4, 0, ROOM - 0.4, 0, "Sky+", NEON)
	Carpentry.light(lamp, "Sky", 1.4, 38)

	box(bench, LOW, "Sky-", "Sky--", "SHOES\nSIZE: ROOK")
	box(bench, LOW + STOREY, "Sky", "Sky--", "OLD GAMES\nDO NOT OPEN")

	-- The Visitor's parking space, on the highest roof.
	local roof = bench:at(0, LOW + STOREY * 2, 0)
	roof:slab(16, 16, 0, 0, 0.06, "Ebony", { Shadow = false, Material = Enum.Material.SmoothPlastic })
	for _, line in { { 14, 0.7, 0, -6.6 }, { 14, 0.7, 0, 6.6 }, { 0.7, 14, -6.6, 0 }, { 0.7, 14, 6.6, 0 } } do
		roof:slab(line[1], line[2], line[3], line[4], 0.12, "Mint", { Shadow = false })
	end
	-- An L, of course.
	roof:slab(2, 8, -2, -0.6, 0.12, "Mint", { Shadow = false })
	roof:slab(6, 2, 0, 4.4, 0.12, "Mint", { Shadow = false })
	local park = roof:block(
		Vector3.new(6, 2.4, 0.3),
		CFrame.new(0, 0.7, -10) * CFrame.Angles(math.rad(-50), math.pi, 0),
		"Mint",
		{ Drawn = true }
	)
	for _, face in { Enum.NormalId.Front, Enum.NormalId.Back } do
		Signs.write(park, face, "VISITORS\nPARK HERE", { Lines = 2, Fill = 0.8 })
	end
end

return function(folder: Instance, at: CFrame)
	local bench = Bench.new(folder, at, Config.Place.Seed)
	cafe(bench:at(-WIDE, 0, 0))
	studio(bench)
	corner(bench:at(WIDE, 0, 0))
	-- Behind them, up to the lowest roof.
	House.ramp(bench:at(0, 0, REAR - 7, 180), WIDE * 3, LOW, 14, "Walnut-", "Maple-")
end

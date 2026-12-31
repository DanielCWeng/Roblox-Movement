--!strict
--[[
	The Trophy Rotunda: a round hall under an open ring one can walk on, with a cup in the middle that is a little dented.
	Five ways in, six niches between them, and a seventh where the sixth way went to the edge of the table: one for each of the first seven characters.
]]

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Carpentry = require("@game/ReplicatedStorage/Shared/MapKit/Carpentry")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Standing = require("../Standing")
local Signs = require("@game/ReplicatedStorage/Shared/MapKit/Signs")

type Bench = Bench.Bench

local MARBLE = Enum.Material.Marble
local DRAWN: Bench.Options = { Drawn = true, Shadow = false }
local FLOOR: Bench.Options = { Shadow = false, Material = MARBLE }
local SHINE: Bench.Options = { Drawn = true, Reflectance = 0.28, Material = Enum.Material.Metal }
local OUTER, INNER = 28, 22
local RING = 18
local SEGMENTS = 24

-- Whose bust is what: a chess piece with the one thing one knows them by. Angles from +x, clockwise seen from above.
local BUSTS = {
	{ Id = "Gotham", Piece = "Rook", Paint = "Ivory", Angle = 30 },
	{ Id = "Witty", Piece = "Knight", Paint = "Mint", Angle = 90 },
	{ Id = "Magnus", Piece = "King", Paint = "Ebony", Angle = 150 },
	{ Id = "Hikaru", Piece = "Bishop", Paint = "Sky", Angle = 210 },
	{ Id = "Fischer", Piece = "Queen", Paint = "Ivory-", Angle = 270 },
	{ Id = "Niemann", Piece = "Pawn", Paint = "Brass", Angle = 330 },
	{ Id = "Polgar", Piece = "Queen", Paint = "Walnut", Angle = 0 },
}

local function around(angle: number): CFrame -- -z looks away from the middle
	return CFrame.Angles(0, math.rad(-angle - 90), 0)
end

local function floor(bench: Bench)
	bench:disc(OUTER * 2 + 1, 0.6, CFrame.new(0, -0.24, 0), "Ivory-", FLOOR)
	bench:disc(39, 0.6, CFrame.new(0, -0.18, 0), "Walnut-", FLOOR)
	bench:disc(37.6, 0.6, CFrame.new(0, -0.12, 0), "Ivory", FLOOR)
	-- A star of two squares, then two more.
	for i, paint in { "Brass-", "Maple" } do
		for turn = 0, 1 do
			local side = 24 - i * 5
			bench:block(
				Vector3.new(side, 0.6, side),
				CFrame.new(0, -0.2 + i * 0.1 + turn * 0.05, 0) * CFrame.Angles(0, math.rad(45 * turn + 22.5 * i), 0),
				paint,
				FLOOR
			)
		end
	end
end

local STONE: Bench.Brittle = { Look = "Stone" }

local function ring(hall: Bench)
	local bench = hall:brittle(STONE)
	for i = 0, 11 do
		local own = bench:on(around(15 + i * 30))
		Carpentry.column(own:at(0, 0, -25), 2.4, RING - 2, "Ivory", "Brass")
	end
	local long = OUTER * 2 * math.tan(math.pi / SEGMENTS) + 0.06
	for i = 0, SEGMENTS - 1 do
		local own = bench:on(around(i * 360 / SEGMENTS))
		-- Neighbours overlap at their corners, so every second one lies a hair lower.
		local top = RING - (i % 2) * 0.05
		own:stand(long, 2, OUTER - INNER, 0, top - 2, -(OUTER + INNER) / 2, "Ivory", { Material = MARBLE })
		own:stand(long, 0.7, 0.5, 0, top - 2.4, -OUTER, "Brass", DRAWN)
	end
end

local function cup(bench: Bench)
	bench:disc(11, 1, CFrame.new(0, 0.7, 0), "Walnut")
	bench:disc(8.4, 2, CFrame.new(0, 2.1, 0), "Walnut-")
	local plate = bench:block(Vector3.new(5, 1.2, 0.2), CFrame.new(0, 2.2, 4.15), "Brass", DRAWN)
	Signs.write(plate, Enum.NormalId.Back, "2nd place", { Fill = 0.8 })
	local back = bench:block(Vector3.new(0.2, 1.2, 5), CFrame.new(-4.15, 2.2, 0), "Brass", DRAWN)
	Signs.write(back, Enum.NormalId.Left, "2nd place", { Fill = 0.8 })

	-- Foot, stem, knob and bowl: discs and one half-sunk ball, like all our pieces.
	local y = 3.1
	local function up(width: number, high: number, paint: string?)
		bench:disc(width, high, CFrame.new(0, y + high / 2, 0), paint or "Brass", SHINE)
		y += high
	end
	up(5.6, 0.6)
	up(4.2, 0.5, "Brass-")
	up(1.8, 1.5)
	bench:ball(2.6, CFrame.new(0, y, 0), "Brass+", SHINE)
	up(1.6, 1)
	up(3.4, 0.6)
	up(5.4, 0.8)
	up(6.8, 1)
	up(7.6, 1.4)
	up(7.9, 1.6)
	up(8.8, 0.5, "Brass+")
	bench:disc(7.6, 0.06, CFrame.new(0, y, 0), "Walnut--", DRAWN)
	-- The dent, on the side one sees last.
	bench:ball(2.4, CFrame.new(3.4, y - 2.2, 1.6), "Brass-", DRAWN)
	for side = -1, 1, 2 do
		local last: Vector3? = nil
		for i = 0, 6 do
			local a = math.rad(-80 + i * 26.6)
			local at = Vector3.new(side * (3.7 + math.cos(a) * 2.4), y - 2.6 + math.sin(a) * 2, 0)
			if last then
				bench:rod(0.7, last, at, "Brass", SHINE)
			end
			last = at
		end
	end
	bench:disc(5, 9, CFrame.new(0, 5.6, 0), "Brass", { Hidden = true, Name = "Body" })
	local shine = bench:ball(1, CFrame.new(0, y + 1.4, 0), "Lamp", { Drawn = true, Transparency = 1 })
	Carpentry.light(shine, "Lamp", 1.2, 36)
end

-- One thing each, so that one knows who it is without reading.
local MARKS: { [string]: (Bench) -> () } = {
	Gotham = function(bench) -- a headset
		for side = -1, 1, 2 do
			bench:rod(1.1, Vector3.new(side * 1, 3.6, 0), Vector3.new(side * 1.5, 3.6, 0), "Ebony", DRAWN)
			bench:stand(0.25, 1.4, 0.5, side * 1.25, 3.8, 0, "Ebony", DRAWN)
		end
		bench:stand(2.75, 0.3, 0.5, 0, 5.1, 0, "Ebony", DRAWN)
	end,
	Witty = function(bench) -- antennae
		for side = -1, 1, 2 do
			bench:rod(0.16, Vector3.new(side * 0.3, 4.4, 0.4), Vector3.new(side * 1, 6.2, 0.3), "Mint-", DRAWN)
			bench:ball(0.6, CFrame.new(side * 1, 6.3, 0.3), "Mint+", DRAWN)
		end
	end,
	Magnus = function(bench) -- a yawn, a coffee
		bench:disc(0.9, 1, CFrame.new(1.7, 0.5, -0.9), "Ivory", DRAWN)
		bench:disc(0.7, 0.05, CFrame.new(1.7, 1, -0.9), "Walnut--", DRAWN)
	end,
	Hikaru = function(bench) -- a clock that has run ahead
		bench:stand(1.8, 1.1, 0.7, 1.5, 0, -1, "Ebony", DRAWN)
		bench:stand(1.4, 0.7, 0.1, 1.5, 0.2, -1.36, "Mint", DRAWN)
	end,
	Fischer = function(bench) -- a briefcase
		bench:stand(2.2, 1.5, 0.7, 1.4, 0, -1.1, "Walnut", DRAWN)
		bench:stand(0.8, 0.3, 0.2, 1.4, 1.5, -1.1, "Brass", DRAWN)
	end,
	Niemann = function(bench) -- bulbs
		for i = 0, 6 do
			local a = math.rad(i * 30)
			bench:ball(0.42, CFrame.new(math.cos(a) * 2, 2.8 + math.sin(a) * 2, 0.9), "Lamp+", {
				Drawn = true,
				Shadow = false,
				Material = Enum.Material.Neon,
			})
		end
	end,
	Polgar = function(bench) -- a red scarf in the wind
		bench:disc(1.5, 0.55, CFrame.new(0, 3.35, 0), "Flag-", DRAWN)
		local last = Vector3.new(0.5, 3.3, 0.5)
		for i = 1, 5 do
			local at = Vector3.new(0.5 + i * 0.46, 3.3 - i * 0.12 + math.sin(i * 1.3) * 0.22, 0.5 + i * 0.1)
			bench:rod(0.5 + i * 0.05, last, at, "Flag-", DRAWN)
			last = at
		end
	end,
}

local function niches(bench: Bench)
	local walls = bench:brittle(STONE)
	for _, plan in BUSTS do
		local own = bench:on(around(plan.Angle)):at(0, 0, -25, 180)
		local wall = walls:on(around(plan.Angle)):at(0, 0, -25, 180)
		wall:stand(9.4, 12, 1, 0, 0, 1.8, "Ivory-", { Material = MARBLE })
		wall:stand(10, 0.8, 1.6, 0, 12, 1.8, "Brass", DRAWN)
		own:stand(4.6, 3, 4, 0, 0, -0.6, "Walnut")
		own:stand(5.2, 0.5, 4.6, 0, 3, -0.6, "Maple", { Shadow = false })
		local bust = own:at(0, 3.5, -0.6)
		Standing.piece(
			bust,
			plan.Piece,
			5,
			CFrame.identity,
			plan.Paint,
			{ Trim = if plan.Paint == "Brass" then "Brass-" else nil }
		)
		MARKS[plan.Id](bust)
		local plate = own:block(Vector3.new(4.2, 1.1, 0.2), CFrame.new(0, 1.7, -2.65), "Brass", DRAWN)
		Signs.write(plate, Enum.NormalId.Front, Characters.get(plan.Id).Name :: any, { Fill = 0.76 })
		plate:AddTag("Interest")
		plate:SetAttribute("Kind", "Bust")
		plate:SetAttribute("Character", plan.Id)
		-- The same figure half sunk into the back of the niche, for those who come from outside.
		own:stand(5.4, 1.6, 2.2, 0, 0, 3.1, "Walnut", { Shadow = false })
		Standing.piece(wall, plan.Piece, 7.6, CFrame.new(0, 1.6, 2.5), plan.Paint, { Solid = false, Detail = 0.3 })
		local name = wall:block(Vector3.new(7, 1.3, 0.3), CFrame.new(0, 10.4, 2.4), "Brass", DRAWN)
		Signs.write(name, Enum.NormalId.Back, Characters.get(plan.Id).Name :: any, { Fill = 0.76 })
	end
end

local function smallCups(bench: Bench)
	for i, angle in { 120, 180, 300 } do
		local own = bench
			:on(around(angle + 11))
			:at(0, 0, -17.6)
			:breakable({ Id = `Cups{i}`, Strength = 1, Flimsy = true, Look = "Wood" })
		own:stand(8, 1.8, 2, 0, 0, 0, "Walnut")
		own:stand(8.4, 0.3, 2.4, 0, 1.8, 0, "Felt", { Shadow = false })
		for k = 0, 5 do
			local x = -3.4 + k * 1.36
			local high = 0.7 + (k * 7 % 3) * 0.3
			own:disc(0.7, 0.3, CFrame.new(x, 2.25, 0), "Ebony", DRAWN)
			own:disc(0.24, high, CFrame.new(x, 2.4 + high / 2, 0), "Brass", DRAWN)
			own:disc(0.9, 0.7, CFrame.new(x, 2.7 + high, 0), if k % 3 == 1 then "Ivory" else "Brass+", DRAWN)
		end
	end
	-- Rope on brass posts around the cup.
	for i = 0, 3 do
		local own =
			bench:on(around(i * 90 + 45)):breakable({ Id = `Rope{i + 1}`, Strength = 1, Flimsy = true, Look = "Wood" })
		for side = -1, 1, 2 do
			own:disc(0.4, 3, CFrame.new(side * 3.4, 1.7, -8.6), "Brass", { Shadow = false })
			own:disc(1.4, 0.3, CFrame.new(side * 3.4, 0.35, -8.6), "Brass-", DRAWN)
			own:ball(0.7, CFrame.new(side * 3.4, 3.3, -8.6), "Brass+", DRAWN)
			own:rod(0.4, Vector3.new(side * 3.4, 2.8, -8.6), Vector3.new(0, 2.1, -8.8), "Flag-", DRAWN)
		end
	end
end

-- x, z, height, number, paint.
local STEPS: { { any } } = { { 0, -13, 4, "3", "Maple" }, { 0, -5, 10, "1", "Ivory" }, { -9, -5, 7, "2", "Maple+" } }

-- The way onto the ring: a winners' podium in a line with it.
local function podium(bench: Bench)
	local own = bench:at(0, 0, -OUTER)
	for _, step in STEPS do
		local block = own:stand(9, step[3], 8, step[1], 0, step[2], step[5])
		own:stand(9.4, 0.5, 8.4, step[1], step[3] - 0.45, step[2], "Walnut", { Shadow = false })
		Signs.write(block, Enum.NormalId.Front, step[4], { Fill = 0.6 })
	end
end

return function(folder: Instance, at: CFrame)
	local bench = Bench.new(folder, at, Config.Place.Seed)
	floor(bench)
	ring(bench)
	cup(bench)
	niches(bench)
	smallCups(bench)
	podium(bench)
	-- The corners outside the circle.
	for x = -1, 1, 2 do
		for z = -1, 1, 2 do
			bench:slab(27.6, 27.6, x * 14, z * 14, -0.05, "Felt", { Shadow = false })
		end
	end
end

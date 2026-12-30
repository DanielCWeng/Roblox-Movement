--!strict
--[[
	The Cold Room: white, bare, too quiet. Owner: MAP. One table, two chairs, four lamps, a list of demands on the door.
	Everything rebounds from its walls. The swivel chair is turned by the clients; the writing on the wall by SecretSystem.
]]

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Carpentry = require("@game/ReplicatedStorage/Shared/MapKit/Carpentry")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Signs = require("@game/ReplicatedStorage/Shared/MapKit/Signs")
local Stationery = require("@game/ReplicatedStorage/Shared/MapKit/Stationery")

type Bench = Bench.Bench

local DRAWN: Bench.Options = { Drawn = true, Shadow = false }
local X, Z = 28, 22
local WALL = 2
local HIGH = 16
local DOOR = 10
local LAMP = 9.6

local DEMANDS = {
	"The hall is to be quiet.",
	"The hall is to be more quiet.",
	"The light is to come from above, and not from there.",
	"The chair turns.",
	"The other chair does not.",
	"The table is the width of the table.",
	"Nobody in the first row.",
	"Nobody in the second row either.",
	"The fan is off.",
	"The other fan is on.",
	"No crisps.",
	"The clock is to tick when I look at it.",
	"The curtain stays where it is. There is no curtain.",
	"See number one.",
}

local STONE: Bench.Brittle = { Look = "Stone" }

local function shell(hall: Bench)
	local bench = hall:brittle(STONE)
	for side = -1, 1, 2 do
		for i = -1, 1 do
			bench:stand(X * 2 / 3 - 0.06, HIGH - 1, WALL, i * X * 2 / 3, 0, side * (Z - WALL / 2), "Plaster")
		end
		local wall = side * (X - WALL / 2)
		local half = (Z * 2 - WALL * 2 - DOOR) / 2
		for z = -1, 1, 2 do
			bench:stand(WALL, HIGH - 1, half, wall, 0, z * (DOOR / 2 + half / 2), "Plaster")
		end
		bench:stand(WALL, HIGH - 1 - DOOR, DOOR, wall, DOOR, 0, "Plaster")
		Carpentry.frame(bench:at(side * X, 0, 0, 90), DOOR, DOOR, 0.7, "Ink+")
	end
	for x = -1, 1, 2 do
		bench:stand(X - 0.05, 1, Z * 2, x * X / 2, HIGH - 1, 0, "Plaster")
		for z = -1, 1, 2 do
			hall:slab(X - 0.08, Z - 0.08, x * X / 2, z * Z / 2, 0, "Plaster", { Shadow = false })
		end
	end
	-- One dark line around the whole room, inside and out: the only decoration.
	for side = -1, 1, 2 do
		bench:stand(X * 2 + 0.2, 0.6, 0.12, 0, HIGH - 2.2, side * (Z + 0.02), "Ink+", DRAWN)
		bench:stand(X * 2 - WALL * 2, 0.5, 0.1, 0, 0, side * (Z - WALL - 0.04), "Ink++", DRAWN)
	end
end

local function lamps(bench: Bench)
	for i, at in { { -13, -9 }, { 13, -9 }, { -13, 9 }, { 13, 9 } } do
		local own = bench:breakable({ Id = `ColdLamp{i}`, Strength = 1, Look = "Glass" })
		-- They hang low enough for somebody who jumps and hits.
		own:stand(8, 0.5, 3, at[1], LAMP, at[2], "Ink+", { Shadow = false })
		for x = -1, 1, 2 do
			own:stand(0.2, HIGH - 1.5 - LAMP, 0.2, at[1] + x * 3, LAMP + 0.5, at[2], "Ink+", DRAWN)
		end
		local tube = own:stand(7.2, 0.3, 2.2, at[1], LAMP - 0.25, at[2], "ColdLamp", {
			Shadow = false,
			Material = Enum.Material.Neon,
		})
		tube.Name = "Tube"
		tube:SetAttribute("Flickers", i == 2)
		Carpentry.light(tube, "ColdLamp", 1.5, 30, i == 1)
		own.Folder:AddTag("ColdLamp")
	end
end

local function middle(bench: Bench)
	bench:stand(5.4, 0.4, 5.4, 0, 2.7, 0, "Walnut-")
	bench:disc(1, 2.7, CFrame.new(0, 1.35, 0), "Ebony", { Shadow = false })
	bench:disc(3.4, 0.3, CFrame.new(0, 0.15, 0), "Ebony", DRAWN)
	local board = bench:stand(3.6, 0.14, 3.6, 0, 3.1, 0, "Ivory", DRAWN)
	Carpentry.checks(board, 8, "Ink")
	-- The chair that doesn't turn. The other one stands opposite and is the clients' (client/World/PropsSystem).
	local chair = bench:at(5.6, 0, 0, 90)
	chair:stand(2.4, 0.4, 2.4, 0, 1.6, 0, "Ink+", { Shadow = false })
	chair:stand(2.4, 2.8, 0.4, 0, 1.8, 1, "Ink+", { Shadow = false })
	for x = -1, 1, 2 do
		chair:stand(0.3, 1.6, 2, x, 0, 0, "Ebony", DRAWN)
	end
	local seat = bench:stand(2.6, 1.8, 2.6, -5.6, 0, 0, "Ebony", { Hidden = true, Name = "SwivelChair" })
	seat:AddTag("SwivelChair")

	-- Only readable in the dark. Transparency is the business of SecretSystem.
	local wall = bench:stand(34, 6, 0.05, 0, 5, -Z + WALL + 0.06, "Plaster", { Drawn = true, Transparency = 1 })
	wall.Name = "Writing"
	wall:AddTag("ColdWriting")
	local words =
		Signs.write(wall, Enum.NormalId.Back, "Good. Now we can play.", { Fill = 0.6, Glow = true, Color = "ColdLamp" })
	words.TextTransparency = 1
end

-- What tells from outside how warm it is in there. -z looks away from the house.
local function front(bench: Bench, side: number)
	local ice: Bench.Options = { Drawn = true, Shadow = false, Material = Enum.Material.Glass, Transparency = 0.25 }
	local name = bench:stand(26, 3, 0.4, 0, 11.6, -0.2, "Ink+", DRAWN)
	Signs.write(name, Enum.NormalId.Front, "THE COLD ROOM", { Color = "ColdLamp", Glow = true, Fill = 0.8 })
	for i = 0, 15 do
		-- Icicles, never two of a length next to each other; none where one walks in.
		local x = -Z + 1.4 + i * (Z * 2 - 2.8) / 15
		local long = 0.8 + (i * 7 % 5) * 0.5
		-- Short ones over the lettering.
		long = if math.abs(x) > 13.6 then long + 1.2 else math.min(long, 0.9)
		bench:rod(0.7, Vector3.new(x, HIGH - 0.4, -0.5), Vector3.new(x, HIGH - 0.4 - long * 0.5, -0.5), "Sky++", ice)
		bench:rod(
			0.36,
			Vector3.new(x, HIGH - 0.4 - long * 0.5, -0.5),
			Vector3.new(x, HIGH - 0.4 - long, -0.5),
			"Sky++",
			ice
		)
	end
	bench:stand(Z * 2 + 0.6, 0.7, 1.4, 0, HIGH - 0.6, -0.2, "Ivory++", { Drawn = true, Shadow = false })
	for i = 0, 6 do
		local wide = 3 + (i * 5 % 4)
		bench:disc(wide, 0.7, CFrame.new(-18 + i * 6, HIGH - 0.3, 0.2), "Ivory++", DRAWN)
	end
	-- A thermometer that has given up.
	local glass = bench:at(side * 15.4, 0, -0.3)
	glass:stand(3, 8, 0.4, 0, 1.6, 0, "Ivory", DRAWN)
	glass:stand(0.7, 6, 0.3, 0, 3, -0.2, "Sky+", DRAWN)
	glass:stand(0.7, 0.8, 0.34, 0, 3, -0.22, "Flag", DRAWN)
	glass:ball(1.3, CFrame.new(0, 2.7, -0.2), "Flag", DRAWN)
	for i = 0, 5 do
		glass:stand(if i == 3 then 1.1 else 0.6, 0.14, 0.1, 0.95, 3.6 + i, -0.22, "Ink", DRAWN)
	end
end

-- The room is a fridge, and from the long sides one sees it. -z looks away from the house.
local function back(bench: Bench, word: string?)
	local grille = bench:at(-9, 0, -0.3)
	grille:stand(26, 0.5, 0.5, 0, 2.6, 0, "Ink+", DRAWN)
	grille:stand(26, 0.5, 0.5, 0, 12, 0, "Ink+", DRAWN)
	for i = 0, 12 do
		grille:stand(0.2, 9, 0.2, -12 + i * 2, 2.9, 0, "Ink+", DRAWN)
	end
	-- One pipe, there and back again.
	for i = 0, 5 do
		local y = 3.8 + i * 1.5
		grille:rod(0.6, Vector3.new(-12.4, y, -0.4), Vector3.new(12.4, y, -0.4), "Ebony", DRAWN)
		if i < 5 then
			local x = if i % 2 == 0 then 12.4 else -12.4
			grille:rod(0.6, Vector3.new(x, y - 0.3, -0.4), Vector3.new(x, y + 1.8, -0.4), "Ebony", DRAWN)
		end
	end
	if not word then
		return
	end
	local board = bench:stand(16, 5, 0.1, 15, 6, -0.06, "Plaster", DRAWN)
	Signs.write(board, Enum.NormalId.Front, word, { Color = "Ink+", Fill = 0.9 })
	for i = 0, 3 do
		bench:stand(10, 0.4, 0.12, 15, 2.4 + i * 0.8, -0.06, "Ink+", DRAWN)
	end
end

local function outside(bench: Bench)
	for side = -1, 1, 2 do
		local text = "TERMS\n"
		for i, demand in DEMANDS do
			text ..= `\n{i}. {demand}`
		end
		local sheet = Signs.board(
			bench,
			5,
			8,
			CFrame.new(side * (X + 0.2), 5.4, side * 9.4) * CFrame.Angles(0, math.rad(-90) * side, 0),
			text,
			{ Frame = "Ink+", Text = { Lines = 16, Font = "Text", Fill = 0.92, Align = Enum.TextXAlignment.Left } }
		)
		sheet.Name = "Terms"
	end
	local drawn = bench:brittle(STONE)
	for side = -1, 1, 2 do
		front(drawn:at(side * X, 0, 0, side * -90), side)
	end
	back(drawn:at(0, 0, -Z), "QUIET.")
	back(drawn:at(0, 0, Z, 180))
	-- The way onto the roof: a box somebody left when they moved out.
	Stationery.matchbox(bench:at(-8, 0, Z + 5), 14, 8, 10, "Ivory-", "CHAIR (OLD)")
end

return function(folder: Instance, at: CFrame)
	local bench = Bench.new(folder, at, Config.Place.Seed)
	shell(bench)
	lamps(bench)
	middle(bench)
	outside(bench)
end

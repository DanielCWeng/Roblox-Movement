--!strict
--[[
	Stone Table Park: one lawn of felt, open to the Board. What stands on it stands at its edges: a low hill of coasters with a
	bandstand, two bottle-brush trees behind it, two pairs of dominoes like walls towards the avenue.
	The large stone table has been pushed away to the southern rim. Under it is a hatch (SecretSystem).
]]

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Carpentry = require("@game/ReplicatedStorage/Shared/MapKit/Carpentry")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Cut = require("@game/ReplicatedStorage/Shared/MapKit/Cut")
local Signs = require("@game/ReplicatedStorage/Shared/MapKit/Signs")
local Stationery = require("@game/ReplicatedStorage/Shared/MapKit/Stationery")

type Bench = Bench.Bench

local PLAN = Config.Place.Park
local DISTRICT = Config.Place.Districts.Park
local WIDE, DEEP = DISTRICT.Size[1], DISTRICT.Size[2]
local DRAWN: Bench.Options = { Drawn = true, Shadow = false }
local FELT = Enum.Material.Fabric
local STEP_RUN = 1.9 -- of the hill, for each stud up
local ROOF = 13 -- studs of air under the roof of the bandstand
local POSTS = 6
local STONE = "Ivory--"

local TREES = { { -56, 178 }, { 56, 178 } }
local TREE = 26
-- X, Z: the middle of a pair; Dots of its two tiles, from above.
local DOMINOES: { { X: number, Z: number, Dots: { { number } } } } =
	{ { X = -52, Z = 116, Dots = { { 6, 4 }, { 1, 5 } } }, { X = 52, Z = 116, Dots = { { 3, 3 }, { 5, 2 } } } }
local DOMINO = 24

local function lawn(bench: Bench)
	local count = 0
	Cut.even(-WIDE / 2, WIDE / 2, 32, function(x, width)
		Cut.even(-DEEP / 2, DEEP / 2, 32, function(z, depth)
			count += 1
			bench:slab(
				width - 0.1,
				depth - 0.1,
				x,
				z,
				0,
				if (count + math.floor(x / 32)) % 2 == 0 then "Felt" else "Felt+",
				{ Shadow = false }
			)
		end)
	end)
end

local function bandstand(own: Bench)
	local y, wide = PLAN.StageHeight, PLAN.StageWidth
	for i = 1, y do
		own:disc(
			wide + (y - i) * STEP_RUN * 2,
			1,
			CFrame.new(0, i - 0.5, 0),
			if i % 2 == 0 then "Felt-" else "Felt",
			{ Material = FELT, Shadow = false }
		)
	end
	own:disc(wide - 0.6, 0.3, CFrame.new(0, y - 0.09, 0), "Walnut", { Shadow = false })
	own:disc(
		wide - 2,
		0.3,
		CFrame.new(0, y - 0.03, 0),
		"Maple",
		{ Shadow = false, Material = Enum.Material.WoodPlanks }
	)
	local posts = own:brittle({ Look = "Wood", Section = "Bandstand", Role = "Support" })
	local top = own:brittle({ Look = "Wood", Section = "Bandstand", Role = "Load" })
	for i = 1, POSTS do
		local at = CFrame.Angles(0, math.rad((i - 0.5) * 360 / POSTS), 0) * CFrame.new(0, 0, -wide / 2 + 1.6)
		posts:disc(1.4, ROOF, at * CFrame.new(0, y + ROOF / 2, 0), "Ivory")
		posts:disc(2.4, 0.6, at * CFrame.new(0, y + 0.4, 0), "Brass", DRAWN)
		posts:disc(2.2, 0.6, at * CFrame.new(0, y + ROOF - 0.4, 0), "Brass", DRAWN)
	end
	-- A roof like a spinning top.
	for i, width in { 40, 34, 26, 17, 8 } do
		top:disc(
			width,
			1.3,
			CFrame.new(0, y + ROOF - 0.6 + i * 1.25, 0),
			if i % 2 == 1 then "Flag-" else "Ivory",
			{ Material = FELT }
		)
	end
	top:disc(38.4, 0.7, CFrame.new(0, y + ROOF + 0.1, 0), "Brass", DRAWN)
	top:ball(2.6, CFrame.new(0, y + ROOF + 7, 0), "Brass", { Drawn = true })
	local lamp = top:ball(
		2,
		CFrame.new(0, y + ROOF - 1.4, 0),
		"Lamp",
		{ Drawn = true, Shadow = false, Material = Enum.Material.Neon }
	)
	Carpentry.light(lamp, "Lamp", 1.6, 40)
end

-- A bottle brush on a wooden disc.
local function tree(bench: Bench, high: number, turn: number)
	bench:disc(high * 0.3, 0.8, CFrame.new(0, 0.4, 0), "Maple")
	bench:disc(high * 0.07, high * 0.3, CFrame.new(0, high * 0.15, 0), "Walnut-")
	local tiers = 5
	for i = 1, tiers do
		local share = (i - 1) / (tiers - 1)
		local width = high * (0.6 - 0.46 * share)
		local y = high * (0.3 + 0.64 * share)
		-- Three squares turned against each other are bristles enough.
		for k = 0, 2 do
			bench:block(
				Vector3.new(width, high * 0.1, width),
				CFrame.new(0, y + k * high * 0.028, 0) * CFrame.Angles(0, math.rad(turn + k * 30 + i * 13), 0),
				if k == 2 then "Felt++" elseif k == 1 then "Felt+" else "Felt",
				{ Material = FELT, Drawn = i > 2, Shadow = k == 0 }
			)
		end
	end
	bench:ball(1.8, CFrame.new(0, high * 1.02, 0), "Brass", { Drawn = true })
end

local function dominoes(bench: Bench)
	for _, plan in DOMINOES do
		for side = -1, 1, 2 do
			local dots = plan.Dots[if side < 0 then 1 else 2]
			local own = bench:at(plan.X + side * DOMINO / 4, 0, plan.Z):brittle({ Look = "Stone" })
			Stationery.dominoWall(own, DOMINO, dots[1], dots[2])
		end
	end
end

local function stoneTable(bench: Bench)
	local high, width = PLAN.TableHeight, 13
	bench:disc(width, 0.7, CFrame.new(0, high - 0.35, 0), STONE)
	bench:disc(width * 0.8, 0.4, CFrame.new(0, high - 0.8, 0), "Ivory-", { Shadow = false })
	bench:disc(width * 0.26, high - 0.8, CFrame.new(0, (high - 0.8) / 2, 0), STONE, { Shadow = false })
	bench:disc(width * 0.46, 0.4, CFrame.new(0, 0.2, 0), STONE, DRAWN)
	local board = bench:stand(width * 0.5, 0.08, width * 0.5, 0, high, 0, "Ivory", DRAWN)
	Carpentry.checks(board, 8, "Ebony+")
	Carpentry.inPlay(board, "Worry")
	local card = Signs.board(
		bench,
		4.4,
		1.5,
		CFrame.new(0, 5, -4.6) * CFrame.Angles(math.rad(12), 0, 0),
		"White to move and worry",
		{ Both = true, Text = { Lines = 2 } }
	)
	card.Name = "Card"
	local hatch = bench:slab(3.4, 3.4, 0, -3.4, 0.1, "Walnut-", { Shadow = false })
	hatch.Name = "Hatch"
	hatch:AddTag("Interest")
	hatch:SetAttribute("Kind", "Hatch")
end

return function(folder: Instance, at: CFrame)
	local bench = Bench.new(folder, at, Config.Place.Seed)
	lawn(bench)
	-- Everything else is planned in the coordinates of the town.
	local town = bench:at(-DISTRICT.At[1], 0, -DISTRICT.At[2])
	bandstand(town:at(PLAN.Stage[1], 0, PLAN.Stage[2]))
	for i, plan in TREES do
		local own = town:at(plan[1], 0, plan[2]):breakable({ Id = `ParkTree{i}`, Strength = 1, Look = "Felt" })
		tree(own, TREE, i * 25)
	end
	dominoes(town)
	stoneTable(town:at(PLAN.Table[1], 0, PLAN.Table[2]))
end

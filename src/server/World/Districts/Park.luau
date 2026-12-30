--!strict
--[[
	Stone Table Park: felt for grass, bottle brushes for trees, a saucer for a pond, and a hill of felt coasters with a bandstand.
	Owner: MAP. Under the largest stone table is a hatch (SecretSystem).
]]

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Carpentry = require("@game/ReplicatedStorage/Shared/MapKit/Carpentry")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Standing = require("../Standing")
local Signs = require("@game/ReplicatedStorage/Shared/MapKit/Signs")
local Stationery = require("@game/ReplicatedStorage/Shared/MapKit/Stationery")

type Bench = Bench.Bench

local DRAWN: Bench.Options = { Drawn = true, Shadow = false }
local FELT = Enum.Material.Fabric
local HILL = { X = 6, Z = 18, Steps = 9, Top = 14.4, Run = 1.9 }
local STONE = "Ivory--"

local function lawn(bench: Bench)
	for i = 0, 3 do
		for k = 0, 2 do
			bench:slab(
				30.7,
				33,
				-46.5 + i * 31,
				-33.3 + k * 33.3,
				0,
				if (i + k) % 2 == 0 then "Felt" else "Felt+",
				{ Shadow = false }
			)
		end
	end
	-- Paths of dominoes: from the Board to the hill, and across.
	local function tile(x: number, z: number, across: boolean, index: number)
		local slab = bench:slab(
			if across then 4.6 else 9.4,
			if across then 9.4 else 4.6,
			x,
			z,
			0.06 + (index % 2) * 0.03,
			"Ebony+",
			{ Shadow = false, Material = Enum.Material.SmoothPlastic, Vary = true }
		)
		local gui = Signs.canvas(slab, Enum.NormalId.Top, 5, "Pips")
		for half = 0, 1 do
			local count = (index * (3 + half * 2) + half) % 6 + 1
			for _, spot in Config.Place.Pips[count] :: { { number } } do
				local pip = Instance.new("Frame")
				pip.BorderSizePixel = 0
				pip.BackgroundColor3 = Color3.fromRGB(unpack(Config.Art.Colors.Ivory))
				pip.AnchorPoint = Vector2.new(0.5, 0.5)
				local a, b = 0.25 + half * 0.5 + spot[1] * 0.13, 0.5 + spot[2] * 0.27
				pip.Position = if across then UDim2.fromScale(b, a) else UDim2.fromScale(a, b)
				pip.Size = UDim2.fromOffset(4, 4)
				pip.Parent = gui
			end
		end
	end
	for i = 0, 6 do
		tile(8, -47.4 + i * 5, false, i)
	end
	for i = 0, 11 do
		if i ~= 6 then
			tile(-52 + i * 5 + (if i > 6 then 40 else 0), -14.6, true, i + 3)
		end
	end
end

local function hill(bench: Bench)
	local own = bench:at(HILL.X, 0, HILL.Z)
	for i = 1, HILL.Steps do
		local radius = HILL.Top + (HILL.Steps - i) * HILL.Run
		own:disc(
			radius * 2,
			1,
			CFrame.new(0, i - 0.5, 0),
			if i % 2 == 0 then "Felt" else "Felt+",
			{ Material = FELT, Shadow = false }
		)
	end
	local y = HILL.Steps
	own:disc(26, 0.3, CFrame.new(0, y + 0.1, 0), "Walnut", { Shadow = false })
	own:disc(24.6, 0.3, CFrame.new(0, y + 0.16, 0), "Maple", { Shadow = false, Material = Enum.Material.WoodPlanks })
	local posts = own:brittle({ Look = "Wood", Section = "Bandstand", Role = "Support" })
	local top = own:brittle({ Look = "Wood", Section = "Bandstand", Role = "Load" })
	for i = 0, 7 do
		local at = CFrame.Angles(0, math.rad(22.5 + i * 45), 0) * CFrame.new(0, 0, -12)
		posts:disc(0.9, 9.4, at * CFrame.new(0, y + 4.9, 0), "Ivory")
		posts:disc(1.7, 0.6, at * CFrame.new(0, y + 0.5, 0), "Brass", DRAWN)
		posts:disc(1.5, 0.5, at * CFrame.new(0, y + 9.2, 0), "Brass", DRAWN)
	end
	-- A roof like a spinning top.
	for i, width in { 28, 24, 19, 13, 7 } do
		top:disc(
			width,
			1.1,
			CFrame.new(0, y + 9.6 + i * 1.05, 0),
			if i % 2 == 1 then "Flag-" else "Ivory",
			{ Material = FELT }
		)
	end
	top:disc(26.4, 0.7, CFrame.new(0, y + 9.8, 0), "Brass", DRAWN)
	top:ball(2, CFrame.new(0, y + 16.2, 0), "Brass", { Drawn = true })
	local lamp = top:ball(
		1.6,
		CFrame.new(0, y + 8.6, 0),
		"Lamp",
		{ Drawn = true, Shadow = false, Material = Enum.Material.Neon }
	)
	Carpentry.light(lamp, "Lamp", 1.4, 30)
end

-- A bottle brush on a wooden disc.
local function tree(bench: Bench, high: number, turn: number)
	bench:disc(4.6, 0.8, CFrame.new(0, 0.4, 0), "Maple")
	bench:disc(3.6, 0.5, CFrame.new(0, 1, 0), "Walnut", { Drawn = true })
	bench:disc(1, high * 0.3, CFrame.new(0, high * 0.15, 0), "Walnut-")
	local tiers = 5
	for i = 1, tiers do
		local share = (i - 1) / (tiers - 1)
		local width = high * (0.6 - 0.46 * share)
		local y = high * (0.26 + 0.68 * share)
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
	bench:ball(1.4, CFrame.new(0, high * 1.02, 0), "Brass", { Drawn = true })
end

local function stoneTable(bench: Bench, width: number, id: string?)
	local own = if id then bench:breakable({ Id = id, Strength = 1, Look = "Stone" }) else bench
	local high = if id then 3 else 3.8
	own:disc(width, 0.7, CFrame.new(0, high - 0.35, 0), STONE)
	own:disc(width * 0.8, 0.4, CFrame.new(0, high - 0.8, 0), "Ivory-", { Shadow = false })
	own:disc(width * 0.26, high - 0.8, CFrame.new(0, (high - 0.8) / 2, 0), STONE, { Shadow = false })
	own:disc(width * 0.46, 0.4, CFrame.new(0, 0.2, 0), STONE, DRAWN)
	local board = own:stand(width * 0.5, 0.08, width * 0.5, 0, high, 0, "Ivory", DRAWN)
	Carpentry.checks(board, 8, "Ebony+")
	for i = 0, 3 do
		local at = CFrame.Angles(0, math.rad(45 + i * 90), 0) * CFrame.new(0, 0, -width / 2 - 2)
		own:disc(2, 1.7, at * CFrame.new(0, 0.85, 0), "Ivory-", { Shadow = false })
	end
end

-- What is left on the largest board: kind, height, x, z.
local ENDGAME: { { any } } =
	{ { "King", 1.6, -1.2, 0.4 }, { "Rook", 1.2, 1.2, -0.4 }, { "King", 1.6, 2, 2 }, { "Pawn", 0.9, -0.4, -2 } }

local function tables(bench: Bench)
	stoneTable(bench:at(-20, 0, -31), 5.6, "StoneTable1")
	stoneTable(bench:at(28, 0, -34), 5.6, "StoneTable2")
	stoneTable(bench:at(47, 0, -4, 20), 5.6, "StoneTable3")
	stoneTable(bench:at(-52, 0, 40, 10), 5.6, "StoneTable4")

	-- The largest one stays: there is something under it.
	local big = bench:at(-43, 0, 13)
	stoneTable(big, 13)
	for _, piece in ENDGAME do
		local dark = piece[3] > 1.5
		Standing.piece(
			big,
			piece[1],
			piece[2],
			CFrame.new(piece[3], 3.9, piece[4]),
			if dark then "Ebony" else "Ivory",
			{ Detail = 0.3, Solid = false }
		)
	end
	local card = Signs.board(
		big,
		4.4,
		1.5,
		CFrame.new(0, 5, -4.6) * CFrame.Angles(math.rad(12), 0, 0),
		"White to move and worry",
		{ Both = true, Text = { Lines = 2 } }
	)
	card.Name = "Card"
	local hatch = bench:at(-43, 0, 13):slab(3.4, 3.4, 0, -3.4, 0.1, "Walnut-", { Shadow = false })
	hatch.Name = "Hatch"
	hatch:AddTag("Interest")
	hatch:SetAttribute("Kind", "Hatch")
end

local function pond(bench: Bench)
	local own = bench:at(-41, 0, -32)
	own:disc(25, 0.4, CFrame.new(0, 0.12, 0), "Ivory", { Shadow = false, Material = Enum.Material.SmoothPlastic })
	for i = 0, 19 do
		own:on(CFrame.Angles(0, math.rad(i * 18), 0)):block(
			Vector3.new(4.2, 1, 1.4),
			CFrame.new(0, 0.55, -12.6) * CFrame.Angles(math.rad(-20), 0, 0),
			if i % 5 == 0 then "Sky-" else "Ivory+",
			{ Shadow = false, Material = Enum.Material.SmoothPlastic }
		)
	end
	local water = own:disc(24.4, 0.1, CFrame.new(0, 0.75, 0), "Sky", {
		Drawn = true,
		Shadow = false,
		Transparency = 0.35,
		Reflectance = 0.2,
		Material = Enum.Material.Glass,
	})
	water.Name = "Water"
	water:AddTag("Water")
	-- A sugar cube for an island, a spoon to sit on.
	own:stand(3, 2.4, 3, 3, 0.2, -2, "Ivory+")
	own:rod(0.9, Vector3.new(6, 1.6, 6), Vector3.new(18, 2.8, 13), "Brass", { Material = Enum.Material.Metal })
end

local function edges(bench: Bench)
	for i, plan in
		{
			{ -59, -10, 90 },
			{ -59, 26, 90 },
			{ 59, -26, 90 },
			{ 59, 14, 90 },
			{ 59, 36, 90 },
			{ -26, 47.6, 0 },
			{ 50, 47.6, 0 },
			{ -14, -47.6, 0 },
			{ 36, -47.6, 0 },
		}
	do
		local own = bench:at(plan[1], 0, plan[2], plan[3]):breakable({ Id = `Hedge{i}`, Strength = 1, Look = "Felt" })
		own:stand(11, 3.2, 2.6, 0, 0, 0, "Maple-", { Material = Enum.Material.Fabric })
		for k = -2, 2 do
			own:stand(
				1.9,
				0.6 + (k % 2) * 0.4,
				2.2,
				k * 2.1,
				3.1,
				0,
				"Felt+",
				{ Material = FELT, Drawn = true, Shadow = false }
			)
		end
	end
	for i, plan in { { 22, -20, 30 }, { -14, -16, -20 }, { 44, 30, 80 }, { -30, 34, -35 } } do
		local own = bench
			:at(plan[1], 0, plan[2], plan[3])
			:breakable({ Id = `ParkBench{i}`, Strength = 1, Flimsy = true, Look = "Wood" })
		Carpentry.seat(own, 8)
	end
	tree(bench:at(-55, 0, -47), 13, 0)
	tree(bench:at(-17, 0, -45), 17, 20)
	tree(bench:at(55, 0, -45), 16, 10)
	tree(bench:at(54, 0, 25), 19, 40)
	tree(bench:at(-55, 0, 25), 16, 5)
	tree(bench:at(-33, 0, 45), 20, 30)
	Stationery.button(bench:at(32, 0, -16), 7, "Flag--")
	Stationery.button(bench:at(50, 0, 12, 0), 5, "Brass-")
end

return function(folder: Instance, at: CFrame)
	local bench = Bench.new(folder, at, Config.Place.Seed)
	lawn(bench)
	hill(bench)
	tables(bench)
	pond(bench)
	edges(bench)
end

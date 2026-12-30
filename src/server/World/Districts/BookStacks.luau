--!strict
--[[
	Opening Theory: terraces of giant books at 5, 10, 16 and 24, joined by ramps of open pages, under a reading lamp.
	Owner: MAP. No real title and no real author anywhere. The ribbon at the top leads to the roof of the Playing Hall.
]]

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Carpentry = require("@game/ReplicatedStorage/Shared/MapKit/Carpentry")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Standing = require("../Standing")
local Signs = require("@game/ReplicatedStorage/Shared/MapKit/Signs")
local Stationery = require("@game/ReplicatedStorage/Shared/MapKit/Stationery")

type Bench = Bench.Bench

local DRAWN: Bench.Options = { Drawn = true, Shadow = false }
local PAPER: Bench.Options = { Shadow = false, Material = Enum.Material.SmoothPlastic }

-- x, z: middle; then size, underside, books from below. All titles are ours.
type Volume = { High: number, Title: string, Cover: string, Spine: string }
local function v(high: number, title: string, cover: string, spine: string): Volume
	return { High = high, Title = title, Cover = cover, Spine = spine }
end

local STACKS: { { X: number, Z: number, Wide: number, Deep: number, Y: number, Books: { Volume } } } = {
	{ X = 17, Z = 27, Wide = 26, Deep = 34, Y = 0, Books = { v(5, "1.e4 and Apologise", "Flag--", "Right") } },
	{
		X = -13,
		Z = 31,
		Wide = 34,
		Deep = 34,
		Y = 0,
		Books = { v(5, "Gambits I Regret", "Felt-", "Back"), v(5, "Gambits I Will Repeat", "Walnut", "Back") },
	},
	{
		X = -18,
		Z = -2,
		Wide = 24,
		Deep = 32,
		Y = 0,
		Books = {
			v(5, "Sidelines, Volume IX", "Ink", "Right"),
			v(5, "Main Lines (Abridged)", "Brass-", "Right"),
			v(6, "My System, Your Problem", "Felt", "Right"),
		},
	},
	{
		X = -16,
		Z = -33,
		Wide = 28,
		Deep = 30,
		Y = 0,
		Books = {
			v(8, "Endgames for People Who Resign", "Walnut-", "Right"),
			v(8, "A Pawn Is a Pawn Is a Queen", "Sky--", "Right"),
			v(8, "How to Lose in 200 Moves", "Flag--", "Right"),
		},
	},
	{ X = -18, Z = -39, Wide = 16, Deep = 12, Y = 24, Books = { v(2, "", "Brass-", "Right") } },
}

local function stacks(bench: Bench)
	for _, stack in STACKS do
		local y = stack.Y
		for i, book in stack.Books do
			local askew = if i == 1 then 0 else ((i * 7) % 3 - 1) * 0.35
			Stationery.book(bench:at(stack.X + askew, y, stack.Z), stack.Wide, book.High, stack.Deep, {
				Title = if book.Title ~= "" then book.Title else nil,
				Cover = book.Cover,
				Spine = (Enum.NormalId :: any)[book.Spine],
			})
			y += book.High
		end
	end
end

-- A sheet that leads from one terrace to the next; lines of a game on it.
local function page(bench: Bench, width: number, height: number, run: number)
	Carpentry.ramp(bench, width, height, run, "Ivory", PAPER)
	local slope = math.atan2(height, run)
	local long = math.sqrt(height * height + run * run)
	local sheet = bench:block(
		Vector3.new(width - 1, 0.06, long - 0.4),
		CFrame.new(0, height / 2, -run / 2) * CFrame.Angles(slope, 0, 0) * CFrame.new(0, 0.02, 0),
		"Ivory+",
		DRAWN
	)
	local gui = Signs.canvas(sheet, Enum.NormalId.Top, 12, "Lines")
	for i = 1, 7 do
		local line = Instance.new("Frame")
		line.BorderSizePixel = 0
		line.BackgroundColor3 = Config.Art.Colors and Color3.fromRGB(unpack(Config.Art.Colors.Maple))
		line.Position = UDim2.fromScale(0.1, i / 8)
		line.Size = UDim2.fromScale(if i % 3 == 0 then 0.5 else 0.8, 0.012)
		line.Parent = gui
	end
	for side = -1, 1, 2 do
		bench:block(
			Vector3.new(0.5, 0.16, long),
			CFrame.new(side * (width / 2 - 0.25), height / 2, -run / 2) * CFrame.Angles(slope, 0, 0),
			"Brass",
			DRAWN
		)
	end
end

local function ramps(bench: Bench)
	page(bench:at(20, 0, -6, 180), 12, 5, 16)
	page(bench:at(18, 5, 34, 90), 12, 5, 14)
	page(bench:at(-20, 10, 29, 0), 12, 6, 15)
	page(bench:at(-22, 16, 2, 0), 12, 8, 20)
end

-- The quick way: three steps in one line, for somebody who comes running from the Board.
local function shortcut(bench: Bench)
	Stationery.book(
		bench:at(21, 0, -36),
		10,
		8,
		16,
		{ Title = "Shortcuts", Cover = "Felt+", Spine = Enum.NormalId.Front }
	)
	Stationery.book(
		bench:at(7, 0, -36),
		18,
		8,
		16,
		{ Title = "Longcuts", Cover = "Walnut+", Spine = Enum.NormalId.Front }
	)
	Stationery.book(bench:at(7, 8, -36), 18, 8, 16, { Title = "Cuts", Cover = "Ink+", Spine = Enum.NormalId.Front })
end

-- A ribbon one can run on, out over the street.
local function ribbon(bench: Bench)
	local y = Config.Place.Ribbon.Height
	local from, to = -44, -76
	local x = -5
	bench:block(
		Vector3.new(4, 0.4, 8.3),
		CFrame.new(x, 25, -40.2) * CFrame.Angles(math.atan2(2, 8), 0, 0),
		"Flag-",
		{ Material = Enum.Material.Fabric }
	)
	local count = 4
	local each = (from - to) / count
	for i = 1, count do
		bench:stand(4, 0.4, each - 0.02, x, y - 0.4 - (i % 2) * 0.05, from - (i - 0.5) * each, "Flag-", {
			Material = Enum.Material.Fabric,
			Vary = true,
		})
	end
	for side = -1, 1, 2 do
		bench:wedge(
			Vector3.new(0.4, 2, 1.6),
			CFrame.new(x + side, y - 0.2, to - 0.8) * CFrame.Angles(0, 0, math.rad(90) * side),
			"Flag-",
			DRAWN
		)
	end
	-- A paper clip on the edge holds it.
	bench:stand(5, 0.3, 1, x, y + 0.02, -46, "Brass", DRAWN)
end

local function lamp(bench: Bench)
	local foot = Vector3.new(-26, 24, -22)
	bench:disc(6, 1, CFrame.new(foot) * CFrame.new(0, 0.5, 0), "Ebony")
	local elbow = foot + Vector3.new(0, 26, 3)
	local head = Vector3.new(-13, 47, -31)
	bench:rod(0.9, foot, elbow, "Brass", { Drawn = true })
	bench:ball(2, CFrame.new(elbow), "Ebony", { Drawn = true })
	bench:rod(0.9, elbow, head + Vector3.new(0, 3, 0), "Brass", { Drawn = true })
	bench:ball(2, CFrame.new(head + Vector3.new(0, 3, 0)), "Ebony", { Drawn = true })
	for i, width in { 4, 7, 10, 12.6, 15 } do
		bench:disc(
			width,
			1.5,
			CFrame.new(head + Vector3.new(0, 2.6 - i * 1.4, 0)),
			if i == 5 then "Felt-" else "Felt",
			{ Drawn = true }
		)
	end
	local bulb = bench:disc(9, 0.5, CFrame.new(head + Vector3.new(0, -5.2, 0)), "Lamp+", {
		Drawn = true,
		Shadow = false,
		Material = Enum.Material.Neon,
	})
	local shine = Instance.new("SpotLight")
	shine.Face = Enum.NormalId.Left -- a disc lies on its side: this one looks down
	shine.Angle = 110
	shine.Range = 60
	shine.Brightness = 3
	shine.Color = bulb.Color
	shine.Shadows = true
	shine.Parent = bulb
end

-- Loose pages: x, y, z and how far they are turned.
local PAGES: { { any } } = {
	{ 26, 5, 40, 12 },
	{ 8, 5, 15, 40 },
	{ -10, 10, 40, 70 },
	{ -9, 16, -8, 20 },
	{ -6, 24, -24, 35 },
	{ 12, 0, -24, 10 },
}

local function litter(bench: Bench)
	Stationery.pencil(bench:at(0, 0, 0), 2.6, Vector3.new(4, 1.3, -14), Vector3.new(29, 1.3, -20), "Brass")
	Stationery.pencil(bench:at(0, 0, 0), 2.2, Vector3.new(-3, 11.1, 44), Vector3.new(-26, 11.1, 40), "Felt+")
	for i, at in PAGES do
		local own = bench
			:at(at[1], at[2], at[3], at[4])
			:breakable({ Id = `Pages{i}`, Strength = 1, Flimsy = true, Look = "Paper" })
		for k = 0, 3 do
			own:block(
				Vector3.new(4, 0.25, 5.4),
				CFrame.new(0, 0.12 + k * 0.26, 0) * CFrame.Angles(0, math.rad(k * 19 - 20), 0),
				if k % 2 == 0 then "Ivory" else "Ivory+",
				{ Shadow = false }
			)
		end
	end
	-- An ink pot and its pen.
	local pot = bench:at(-6, 16, 6)
	pot:disc(3.6, 2.4, CFrame.new(0, 1.2, 0), "Ink-", { Material = Enum.Material.SmoothPlastic })
	pot:disc(2, 0.8, CFrame.new(0, 2.8, 0), "Brass", { Shadow = false })
	pot:rod(0.4, Vector3.new(0, 2.6, 0), Vector3.new(2.4, 9, 1.4), "Ivory", DRAWN)
	Standing.piece(bench, "Bishop", 6, CFrame.new(-26, 10, 44), "Ivory")
end

local function lastPage(bench: Bench)
	local y = 26
	local cover = bench:stand(10, 0.12, 8, -18, y, -39, "Ivory+", DRAWN)
	cover.Name = "LastPage"
	cover:AddTag("Interest")
	cover:SetAttribute("Kind", "LastPage")
	Signs.write(cover, Enum.NormalId.Top, "The Last\nPage", { Fill = 0.8, Lines = 2 })
end

return function(folder: Instance, at: CFrame)
	local bench = Bench.new(folder, at, Config.Place.Seed)
	for i = 0, 1 do
		for k = 0, 2 do
			bench:slab(
				29.6,
				31.6,
				-15 + i * 30,
				-32 + k * 32,
				0,
				if (i + k) % 2 == 0 then "Maple-" else "Walnut+",
				{ Shadow = false }
			)
		end
	end
	stacks(bench)
	ramps(bench)
	shortcut(bench)
	ribbon(bench)
	lamp(bench)
	litter(bench)
	lastPage(bench)
	local name = bench:at(29.4, 0, -9)
	name:stand(0.8, 7, 0.8, 0, 0, 0, "Walnut-")
	local sign =
		Signs.board(name, 15, 3.6, CFrame.new(0.6, 6.8, 0) * CFrame.Angles(0, math.rad(-90), 0), "OPENING THEORY")
	sign.Name = "Name"
end

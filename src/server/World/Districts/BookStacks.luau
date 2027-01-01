--!strict
--[[
	Opening Theory: three terraces of giant books, 12, 24 and 36 high, joined by ramps of open pages, under a reading lamp. Their
	backs are the wall on the western side of the avenue. No real title and no real author anywhere. A ribbon leads from the
	top over the street to the roof of the Playing Hall.
]]

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Carpentry = require("@game/ReplicatedStorage/Shared/MapKit/Carpentry")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Paint = require("@game/ReplicatedStorage/Shared/MapKit/Paint")
local Signs = require("@game/ReplicatedStorage/Shared/MapKit/Signs")
local Stationery = require("@game/ReplicatedStorage/Shared/MapKit/Stationery")

type Bench = Bench.Bench

local DRAWN: Bench.Options = { Drawn = true, Shadow = false }
local PAPER: Bench.Options = { Shadow = false, Material = Enum.Material.SmoothPlastic }

local WIDE, DEEP = 56, 32 -- of one terrace
local THICK = 12 -- of one book
local PAGE_WIDE, PAGE_RUN = 16, 24

-- From the south to the north, each terrace one book higher than the last; the lowest book first. All titles are ours.
type Volume = { Title: string, Cover: string }
local TERRACES: { { Volume } } = {
	{ { Title = "1.e4 and Apologise", Cover = "Flag--" } },
	{ { Title = "Gambits I Regret", Cover = "Felt-" }, { Title = "Gambits I Will Repeat", Cover = "Brass-" } },
	{
		{ Title = "How to Lose in 200 Moves", Cover = "Ink" },
		{ Title = "Endgames for People Who Resign", Cover = "Sky--" },
		{ Title = "My System, Your Problem", Cover = "Walnut" },
	},
}

local function middleOf(terrace: number): number
	return (2 - terrace) * DEEP
end

local function terraces(bench: Bench)
	for number, books in TERRACES do
		for i, book in books do
			Stationery.book(
				bench:at(0, (i - 1) * THICK, middleOf(number)),
				WIDE,
				THICK,
				DEEP - 0.1,
				{ Title = book.Title, Cover = book.Cover, Spine = Enum.NormalId.Right }
			)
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
		line.BackgroundColor3 = Paint.color("Maple")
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

-- One from the ground to the first terrace, then from each to the next, by turns on the far side and on the side of the avenue.
local function ramps(bench: Bench)
	for number = 1, #TERRACES do
		local x = if number % 2 == 1 then -16 else 16
		page(bench:at(x, (number - 1) * THICK, middleOf(number) + DEEP / 2 + PAGE_RUN), PAGE_WIDE, THICK, PAGE_RUN)
	end
end

-- A ribbon one can run on, out over the street.
local function ribbon(bench: Bench)
	local plan = Config.Place.Ribbon
	local hall = Config.Place.Districts.TournamentHall
	local from = -DEEP * 1.5
	local to = hall.At[2] + hall.Size[2] / 2 - 1.4 - bench.Origin.Z -- the beam over its front
	local long, count = from - to, 5
	local x = -8
	for i = 1, count do
		bench:stand(
			plan.Width,
			0.6,
			long / count - 0.02,
			x,
			plan.Height - 0.6,
			from - (i - 0.5) * long / count,
			"Flag-",
			{
				Material = Enum.Material.Fabric,
				Vary = true,
			}
		)
	end
	-- It goes on over the edge of the book a little, under a paper clip.
	bench:slab(
		plan.Width,
		8,
		x,
		from + 4,
		plan.Height + 0.05,
		"Flag-",
		{ Shadow = false, Material = Enum.Material.Fabric }
	)
	bench:stand(plan.Width + 1, 0.3, 1, x, plan.Height, from + 3, "Brass", DRAWN)
end

local function lamp(bench: Bench)
	local foot = Vector3.new(-25, #TERRACES * THICK, -20)
	bench:disc(6, 1, CFrame.new(foot) * CFrame.new(0, 0.5, 0), "Ebony")
	local elbow = foot + Vector3.new(0, 26, 3)
	local head = Vector3.new(-12, #TERRACES * THICK + 23, -30)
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

-- In the corner of the highest terrace.
local function lastPage(bench: Bench)
	local cover = bench:stand(10, 0.12, 8, 20, #TERRACES * THICK, -41, "Ivory+", DRAWN)
	cover.Name = "LastPage"
	cover:AddTag("Interest")
	cover:SetAttribute("Kind", "LastPage")
	Signs.write(cover, Enum.NormalId.Top, "The Last\nPage", { Fill = 0.8, Lines = 2 })
end

return function(folder: Instance, at: CFrame)
	local bench = Bench.new(folder, at, Config.Place.Seed)
	terraces(bench)
	-- The way down to the subway stands a stud and a half away: nobody fits in between.
	bench:stand(31, 7.7, 1.6, 12.5, 0, -DEEP * 1.5 - 0.6, "Flag--")
	ramps(bench)
	ribbon(bench)
	lamp(bench)
	lastPage(bench)
	-- The name over the first terrace, on the back of the second.
	local sign = Signs.board(
		bench,
		30,
		5,
		CFrame.new(0, THICK * 1.5, middleOf(1) - DEEP / 2 + 0.4) * CFrame.Angles(0, math.pi, 0),
		"OPENING THEORY"
	)
	sign.Name = "Name"
end

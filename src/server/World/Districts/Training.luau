--!strict
--[[
	The Practice Bays: four fields painted on the ground and ruled, so that one can see how far something reaches. No walls:
	who practises has as much room as everybody else.
	The dummies and partners come from Sparring; what the boards offer is the business of Modes and Screens.
]]

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Cut = require("@game/ReplicatedStorage/Shared/MapKit/Cut")
local Paint = require("@game/ReplicatedStorage/Shared/MapKit/Paint")
local Signs = require("@game/ReplicatedStorage/Shared/MapKit/Signs")

type Bench = Bench.Bench

local DRAWN: Bench.Options = { Drawn = true, Shadow = false }
local PLAN = Config.Place.Training
local WIDE, DEEP = PLAN.BaySize[1], PLAN.BaySize[2]
local GRID = 5 -- studs between two lines
local PAINTED = 0.05 -- a field lies on the planks like a sheet of paper

-- The floor of a bay: squares of 5 studs, and every 10 studs a number, counted from the dummy.
local function ruled(slab: BasePart)
	local gui = Signs.canvas(slab, Enum.NormalId.Top, 8, "Grid")
	local function line(at: UDim2, size: UDim2, strong: boolean)
		local frame = Instance.new("Frame")
		frame.BorderSizePixel = 0
		frame.BackgroundColor3 = Paint.color("Ivory")
		frame.BackgroundTransparency = if strong then 0.25 else 0.65
		frame.AnchorPoint = Vector2.new(0.5, 0.5)
		frame.Position = at
		frame.Size = size
		frame.Parent = gui
	end
	for i = -4, 4 do
		line(UDim2.new(0.5, i * GRID * 8, 0.5, 0), UDim2.new(0, 2, 1, 0), i == 0)
	end
	for i = -3, 3 do
		line(UDim2.new(0.5, 0, 0.5, i * GRID * 8), UDim2.new(1, 0, 0, 2), i == 0)
	end
	for i = -2, 2 do
		if i ~= 0 then
			local text = tostring(math.abs(i) * 10)
			Signs.label(
				gui,
				text,
				UDim2.new(0.5, i * 80 + 12, 0.5, -9),
				UDim2.fromOffset(20, 14),
				{ Font = "Clock", Color = "Ivory" }
			)
		end
	end
end

-- side: where its outer edge is, 1 south, -1 north. There stands its board.
local function bay(bench: Bench, index: number, name: string, side: number)
	bench:slab(WIDE, DEEP, 0, 0, PAINTED - 0.02, "Ivory", { Shadow = false })
	ruled(
		bench:slab(
			WIDE - 1,
			DEEP - 1,
			0,
			0,
			PAINTED,
			"Lawn",
			{ Shadow = false, Material = Enum.Material.SmoothPlastic }
		)
	)
	-- The word on the ground, read from outside.
	local word = bench:slab(24, 4.4, 0, side * (DEEP / 2 - 3.4), PAINTED + 0.03, "Ivory", { Shadow = false })
	local gui = Signs.canvas(word, Enum.NormalId.Top, 14, "Word")
	local label = Signs.label(gui, string.upper(name), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(0.9, 0.8))
	label.Rotation = if side > 0 then 0 else 180

	-- The board: whoever comes to it can choose what the dummy does. Nobody bumps into it.
	local post = bench:at(0, 0, side * (DEEP / 2 + 0.4), if side > 0 then 180 else 0)
	post:stand(0.6, 4, 0.6, 0, 0, 0.3, "Walnut-", DRAWN)
	local sheet = Signs.board(
		post,
		4.4,
		3,
		CFrame.new(0, 5, 0),
		`{name}\nBay {index}`,
		{ Text = { Lines = 2, Fill = 0.7 }, Frame = "Brass" }
	)
	sheet.Name = `BayBoard{index}`
	sheet:AddTag("Interest")
	sheet:SetAttribute("Kind", "Bay")
	sheet:SetAttribute("Bay", index)
end

-- Against the rim. The bench looks away from it.
local function props(bench: Bench)
	-- Where the block dummy gets its shield from.
	local tin = bench:at(12, 0, 1.1)
	tin:disc(6, 3.6, CFrame.new(0, 1.8, 0), "Ink+", { Material = Enum.Material.Metal })
	tin:disc(5.4, 0.06, CFrame.new(0, 3.62, 0), "Walnut--", DRAWN)
	for i = 0, 4 do
		local at = CFrame.Angles(0, math.rad(i * 72), 0) * CFrame.new(0, 3.7, -1.6)
		tin:disc(1.8, 0.4, at * CFrame.Angles(math.rad(12), 0, 0), "Maple", DRAWN)
	end
	local note = Signs.board(tin, 5, 1.8, CFrame.new(0, 6, 1), "Lid: borrowed", { Both = true })
	note.Name = "Note"
	tin:stand(0.3, 5, 0.3, 0, 0, 1, "Walnut-", DRAWN)

	-- The list of moves, in large print: a scoresheet that leans at the rim.
	local list = Signs.board(
		bench,
		11,
		11.4,
		CFrame.new(0, 6.6, 0.8) * CFrame.Angles(math.rad(6), 0, 0),
		nil,
		{ Frame = "Maple-" }
	)
	list.Name = "MoveList"
	list:AddTag("MoveList")
end

return function(folder: Instance, at: CFrame)
	local bench = Bench.new(folder, at, Config.Place.Seed)
	local district = Config.Place.Districts.Training
	local boards = { Shadow = false, Material = Enum.Material.SmoothPlastic }
	Cut.even(-district.Size[1] / 2, district.Size[1] / 2, 31, function(x, width)
		Cut.even(-district.Size[2] / 2, district.Size[2] / 2, 36, function(z, depth)
			bench:slab(width - 0.15, depth - 0.15, x, z, 0, "Street", boards)
		end)
	end)
	for index, plan in PLAN.Bays do
		local x, z = plan.At[1] - district.At[1], plan.At[2] - district.At[2]
		bay(bench:at(x, 0, z), index, plan.Dummy, if z < 0 then -1 else 1)
	end
	-- Over the street, at the wall of the house behind them (the Printer), beside its door.
	props(bench:at(-30, 0, 77))
end

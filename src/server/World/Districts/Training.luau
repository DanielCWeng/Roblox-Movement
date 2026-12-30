--!strict
--[[
	The Practice Bays: four fields with a ruled floor, so that one can see how far something reaches. Owner: MAP.
	The dummies and partners come from Sparring; what the boards offer is the business of Modes and Screens.
]]

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Carpentry = require("@game/ReplicatedStorage/Shared/MapKit/Carpentry")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Paint = require("@game/ReplicatedStorage/Shared/MapKit/Paint")
local Standing = require("../Standing")
local Signs = require("@game/ReplicatedStorage/Shared/MapKit/Signs")
local Stationery = require("@game/ReplicatedStorage/Shared/MapKit/Stationery")

type Bench = Bench.Bench

local DRAWN: Bench.Options = { Drawn = true, Shadow = false }
local PLAN = Config.Place.Training
local WIDE, DEEP = PLAN.BaySize[1], PLAN.BaySize[2]
local GRID = 5 -- studs between two lines
local LOW_WALL = 4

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

local function bay(bench: Bench, index: number, name: string, side: number)
	local slab = bench:slab(WIDE, DEEP, 0, 0, 0, "Felt-", { Shadow = false })
	ruled(slab)
	-- Low walls on three sides; the fourth, towards the path, is open.
	local low = bench:brittle({ Look = "Wood" })
	low:stand(WIDE + 2, LOW_WALL, 1, 0, 0, -side * (DEEP / 2 + 0.5), "Maple")
	low:stand(WIDE + 2, 0.4, 1.4, 0, LOW_WALL - 0.3, -side * (DEEP / 2 + 0.5), "Walnut", { Shadow = false })
	for x = -1, 1, 2 do
		low:stand(1, LOW_WALL, DEEP, x * (WIDE / 2 + 0.5), 0, 0, "Maple")
		low:stand(1.4, 0.4, DEEP, x * (WIDE / 2 + 0.5), LOW_WALL - 0.3, 0, "Walnut", { Shadow = false })
	end
	-- The word on the ground, read from the path.
	local word = bench:slab(24, 4.4, 0, side * (DEEP / 2 - 2.6), 0.06, "Ivory", { Shadow = false })
	local gui = Signs.canvas(word, Enum.NormalId.Top, 14, "Word")
	local label = Signs.label(gui, string.upper(name), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(0.9, 0.8))
	label.Rotation = if side > 0 then 0 else 180

	-- The board: whoever comes to it can choose what the dummy does.
	local post = bench:at(-WIDE / 2 + 4, 0, side * (DEEP / 2 - 1.2), if side > 0 then 180 else 0)
	post:stand(0.6, 4, 0.6, 0, 0, 0.3, "Walnut-", { Shadow = false })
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

local function props(bench: Bench)
	-- Where the block dummy gets its shield from.
	local tin = bench:at(49, 0, -0.4)
	tin:disc(4.4, 2.6, CFrame.new(0, 1.3, 0), "Ink+", { Material = Enum.Material.Metal })
	tin:disc(3.9, 0.06, CFrame.new(0, 2.62, 0), "Walnut--", DRAWN)
	for i = 0, 4 do
		local at = CFrame.Angles(0, math.rad(i * 72), 0) * CFrame.new(0, 2.7, -1.1)
		tin:disc(1.3, 0.3, at * CFrame.Angles(math.rad(12), 0, 0), "Maple", DRAWN)
	end
	local note = Signs.board(tin, 4, 1.4, CFrame.new(0, 4.6, 0.6), "Lid: borrowed", { Both = true })
	note.Name = "Note"
	tin:stand(0.3, 4, 0.3, 0, 0, 0.6, "Walnut-", DRAWN)

	-- The list of moves, in large print: a scoresheet on an easel at the entrance.
	local easel = bench:at(-50, 0, -0.4, 90)
	for side = -1, 1, 2 do
		easel:rod(
			0.5,
			Vector3.new(side * 3.6, 0, -0.8),
			Vector3.new(side * 2.4, 11.4, 0.6),
			"Walnut",
			{ Shadow = false }
		)
	end
	easel:rod(0.5, Vector3.new(0, 0, 3), Vector3.new(0, 11, 0.6), "Walnut", DRAWN)
	local list = Signs.board(
		easel,
		8.4,
		8.6,
		CFrame.new(0, 6.6, -0.7) * CFrame.Angles(math.rad(6), 0, 0),
		nil,
		{ Frame = "Maple-" }
	)
	list.Name = "MoveList"
	list:AddTag("MoveList")
	Standing.piece(bench, "Pawn", 5, CFrame.new(44, 0, 0.6), "Ivory")
	Stationery.clip(bench:at(38, 0, 0, 20), 5, "Brass")
end

return function(folder: Instance, at: CFrame)
	local bench = Bench.new(folder, at, Config.Place.Seed)
	for i = 0, 3 do
		for k = 0, 2 do
			bench:slab(26.8, 27.8, -40.5 + i * 27, -28 + k * 28, -0.06, "Maple-", {
				Vary = true,
				Shadow = false,
				Material = Enum.Material.WoodPlanks,
			})
		end
	end
	local middle = Config.Place.Districts.Training.At
	for index, plan in PLAN.Bays do
		local x, z = plan.At[1] - middle[1], plan.At[2] - middle[2]
		bay(bench:at(x, 0, z), index, plan.Dummy, if z < 0 then 1 else -1)
	end
	props(bench)
	local gate = bench:at(-53.4, 0, -41)
	for side = 0, 1 do
		Stationery.domino(gate:at(4 + side * 100, 0, 0, 0), 8, 3 + side, 5 - side)
	end
	local lamp = bench:stand(0.8, 12, 0.8, 0, 0, 0, "Walnut-")
	lamp.Name = "Post"
	for side = -1, 1, 2 do
		bench:stand(5, 0.4, 0.4, side * 2.4, 11.4, 0, "Walnut-", DRAWN)
		local bulb = bench:stand(
			1.6,
			1.8,
			1.6,
			side * 4.6,
			9.6,
			0,
			"Lamp",
			{ Drawn = true, Shadow = false, Material = Enum.Material.Neon }
		)
		if side > 0 then
			Carpentry.light(bulb, "Lamp", 1.2, 40)
		end
	end
end

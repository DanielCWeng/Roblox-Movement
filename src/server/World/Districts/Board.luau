--!strict
-- The Board: the open middle where the fights happen. docs/v3/MAP.md, section 2. Nothing stands on it.

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Grips = require("@game/ReplicatedStorage/Shared/Grips")
local Signs = require("@game/ReplicatedStorage/Shared/MapKit/Signs")

local PLAN = Config.Place.Board
local HALF = PLAN.Squares * PLAN.SquareSize / 2
local FRAME: Bench.Options = { Shadow = false, Material = Enum.Material.SmoothPlastic }

local function squares(bench: Bench.Bench)
	local size = PLAN.SquareSize
	for row = 1, PLAN.Squares do
		for column = 1, PLAN.Squares do
			local light = (row + column) % 2 == 0
			bench:slab(
				size - 0.08,
				size - 0.08,
				(column - 0.5) * size - HALF,
				(row - 0.5) * size - HALF,
				0,
				if light then "Light" else "Dark",
				{ Shadow = false, Material = Enum.Material.SmoothPlastic, Name = "Square" }
			)
		end
	end
end

-- One side of the frame with the corner to its left, seen from outside: letters or numbers from left to right. All of it is
-- level with the squares and the avenue.
local function side(bench: Bench.Bench, marks: { string })
	local width = PLAN.FrameWidth
	local z = HALF + width / 2
	local top = bench:slab(HALF * 2 - 0.1, width - 0.1, 0, z, 0, "Maple", FRAME)
	bench:slab(width - 0.1, width - 0.1, -z, z, 0, "Brass-", FRAME)
	local gui = Signs.canvas(top, Enum.NormalId.Top, 10, "Marks")
	for i, mark in marks do
		Signs.label(
			gui,
			mark,
			UDim2.fromScale((i - 0.5) / #marks, 0.5),
			UDim2.fromScale(0.1, 0.8),
			{ Color = "Walnut-" }
		)
	end
end

-- A lamp as they hang over tables in a chess club, from a ceiling nobody sees. y = 0 is its lower edge. Nothing bumps into it.
local function lamp(bench: Bench.Bench)
	local plan = PLAN.Lamps
	local drawn: Bench.Options = { Drawn = true, Shadow = false, Material = Enum.Material.SmoothPlastic }
	local shade = bench:disc(plan.Width, 1.6, CFrame.new(0, 0.8, 0), "Felt", drawn)
	bench:disc(plan.Width * 0.45, 1.6, CFrame.new(0, 2.4, 0), "Brass", drawn)
	bench:disc(plan.Width - 1.4, 0.3, CFrame.identity, "Lamp", {
		Drawn = true,
		Shadow = false,
		Material = Enum.Material.Neon,
	})
	bench:rod(0.35, Vector3.new(0, 3, 0), Vector3.new(0, plan.CordTo - plan.Height, 0), "Ebony", drawn)
	shade:AddTag(Grips.Tag)
	shade:SetAttribute("Arena", "Town") -- a cord holds only where its owner is
end

return function(folder: Instance, at: CFrame)
	local bench = Bench.new(folder, at, Config.Place.Seed)
	squares(bench)
	local letters = { "a", "b", "c", "d", "e", "f", "g", "h" }
	local numbers = { "1", "2", "3", "4", "5", "6", "7", "8" }
	local function backwards(list: { string }): { string }
		local out = {}
		for i = #list, 1, -1 do
			table.insert(out, list[i])
		end
		return out
	end
	side(bench, letters)
	side(bench:at(0, 0, 0, 90), numbers)
	side(bench:at(0, 0, 0, 180), backwards(letters))
	side(bench:at(0, 0, 0, 270), backwards(numbers))

	local lamps = PLAN.Lamps
	for _, x in { -lamps.At, lamps.At } do
		for _, z in { -lamps.At, lamps.At } do
			lamp(bench:at(x, lamps.Height, z))
		end
	end
end

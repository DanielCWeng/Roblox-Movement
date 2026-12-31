--!strict
-- The Board: the open middle where the fights happen. docs/v3/MAP.md, section 2. Nothing stands on it but the king.

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Grips = require("@game/ReplicatedStorage/Shared/Grips")
local Standing = require("../Standing")
local Signs = require("@game/ReplicatedStorage/Shared/MapKit/Signs")

local PLAN = Config.Place.Board
local HALF = PLAN.Squares * PLAN.SquareSize / 2
local STEP = 0.5
local BEVEL = 1
local ROOK, ROOK_AT = 8.4, 62
local LEAN = 9 -- degrees the crooked one leans to the south
local PLAIN: Bench.Options = { Shadow = false }
local FRAME: Bench.Options = { Shadow = false, Material = Enum.Material.Wood }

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
				if light then "Ivory" else "Walnut",
				{ Vary = true, Shadow = false, Material = Enum.Material.Wood, Name = "Square" }
			)
		end
	end
end

-- One side of the frame, seen from outside: letters or numbers from left to right.
local function side(bench: Bench.Bench, marks: { string })
	local width = PLAN.FrameWidth
	local long = HALF * 2 + width * 2
	local top = bench:stand(HALF * 2, STEP, width - BEVEL * 2, 0, 0, HALF + width / 2, "Maple", FRAME)
	bench:wedge(Vector3.new(HALF * 2, STEP, BEVEL), CFrame.new(0, STEP / 2, HALF + BEVEL / 2), "Maple+", FRAME)
	bench:wedge(
		Vector3.new(long, STEP, BEVEL),
		CFrame.new(0, STEP / 2, HALF + width - BEVEL / 2) * CFrame.Angles(0, math.pi, 0),
		"Maple-",
		FRAME
	)
	-- The corner block to the left, with a brass square let into it.
	bench:stand(
		width - BEVEL,
		STEP,
		width - BEVEL * 2,
		-HALF - (width - BEVEL) / 2,
		0,
		HALF + width / 2,
		"Maple-",
		FRAME
	)
	bench:slab(3, 3, -HALF - width / 2, HALF + width / 2, STEP + 0.05, "Brass", PLAIN)
	bench:slab(HALF * 2, 0.35, 0, HALF + BEVEL + 0.4, STEP + 0.04, "Walnut", PLAIN)

	local gui = Signs.canvas(top, Enum.NormalId.Top, 12, "Marks")
	for i, mark in marks do
		Signs.label(
			gui,
			mark,
			UDim2.fromScale((i - 0.5) / #marks, 0.56),
			UDim2.fromScale(0.1, 0.62),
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

	-- Four rooks at the corners look in at the fight. The crooked one is a secret (SecretSystem finds them by name).
	for i, corner in { { -1, -1 }, { 1, -1 }, { 1, 1 }, { -1, 1 } } do
		local crooked = corner[1] < 0 and corner[2] > 0
		local own = bench
			:at(corner[1] * ROOK_AT, 0, corner[2] * ROOK_AT, if crooked then 20 else 45)
			:breakable({ Id = `CornerRook{i}`, Strength = 2, Look = "Wood" })
		Standing.piece(own, "Rook", ROOK, CFrame.identity, if corner[1] == corner[2] then "Ivory" else "Ebony")
		own.Folder:AddTag("CornerRook")
		own.Folder:SetAttribute("Crooked", crooked)
		if crooked then
			local model = own.Folder :: Model
			model:PivotTo(CFrame.Angles(math.rad(LEAN), 0, 0) + model:GetPivot().Position)
		end
	end
end

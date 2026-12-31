--!strict
-- The House of Cards, in the middle of a square. It is there to be knocked down: with three of its six feet gone all of it falls.

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Paint = require("@game/ReplicatedStorage/Shared/MapKit/Paint")
local Signs = require("@game/ReplicatedStorage/Shared/MapKit/Signs")

type Bench = Bench.Bench

local PLAN = Config.Place.Districts.CardHouse
local LONG, WIDE, THICK = 20, 18, 0.6 -- of one card
local LEAN = math.rad(20)
local HALF, HIGH = math.sin(LEAN) * LONG, math.cos(LEAN) * LONG -- of two that lean on each other: half of the way between their feet, how high
local APART = HALF * 2 + 5.5 -- from pair to pair: somebody fits in between
local STOREYS = 3
local DECK = 22 -- of a card that lies on two pairs
local PIECES = { "♔", "♛", "♖", "♝", "♘", "♟" }

-- One side shows its back, the other what it is worth.
local function card(bench: Bench, size: Vector3, at: CFrame, back: Enum.NormalId, front: Enum.NormalId, worth: string)
	local part = bench:block(size, at, "Ivory-", { Material = Enum.Material.SmoothPlastic })
	local pattern = Instance.new("Frame")
	pattern.BorderSizePixel = 0
	pattern.BackgroundColor3 = Paint.color("Flag")
	pattern.AnchorPoint = Vector2.new(0.5, 0.5)
	pattern.Position = UDim2.fromScale(0.5, 0.5)
	pattern.Size = UDim2.fromScale(0.84, 0.86)
	pattern.Parent = Signs.canvas(part, back, 8, "Back")
	Signs.write(part, front, worth, { Fill = 0.6, Color = "Ebony" })
end

local function pair(bench: Bench, x: number, y: number, first: number)
	for side = -1, 1, 2 do
		card(
			bench,
			Vector3.new(THICK, LONG, WIDE),
			CFrame.new(x + side * HALF / 2, y + HIGH / 2, 0) * CFrame.Angles(0, 0, side * LEAN),
			if side < 0 then Enum.NormalId.Left else Enum.NormalId.Right,
			if side < 0 then Enum.NormalId.Right else Enum.NormalId.Left,
			PIECES[(first + side) % #PIECES + 1]
		)
	end
end

return function(folder: Instance, at: CFrame)
	local bench = Bench.new(folder, at, Config.Place.Seed)
	for side = -1, 1, 2 do
		local wide = PLAN.Size[1] / 2
		bench:slab(wide - 0.2, PLAN.Size[2], side * wide / 2, 0, 0, "Lawn", {
			Shadow = false,
			Material = Enum.Material.SmoothPlastic,
		})
	end
	local feet = bench:brittle({ Look = "Paper", Section = "CardHouse", Role = "Support" })
	local rest = bench:brittle({ Look = "Paper", Section = "CardHouse", Role = "Load" })
	local y = 0
	for storey = 1, STOREYS do
		local count = STOREYS - storey + 1
		for i = 1, count do
			pair(if storey == 1 then feet else rest, (i - (count + 1) / 2) * APART, y, i * 2 + storey)
		end
		y += HIGH + THICK
		for i = 1, count - 1 do
			card(
				rest,
				Vector3.new(DECK - 0.1, THICK, WIDE),
				CFrame.new((i - count / 2) * DECK, y - THICK / 2, 0),
				Enum.NormalId.Top,
				Enum.NormalId.Bottom,
				PIECES[i]
			)
		end
	end
end

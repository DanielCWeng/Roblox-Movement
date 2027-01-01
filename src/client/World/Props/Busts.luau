--!strict
--[[
	Busts: whoever came after the first seven stands in the Trophy Rotunda as well. The hall was built with seven niches and the
	map is full (docs/v3/MAP.md, section 8), so these stand on small pillars before its columns, and every client draws its own.
	Meeting one opens the page of that character, like the busts in the niches (server/World/Districts/TrophyHall).
]]

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Names = require("@game/ReplicatedStorage/Shared/Names")
local Paint = require("@game/ReplicatedStorage/Shared/MapKit/Paint")
local Pieces = require("../../Model/Pieces")
local Signs = require("@game/ReplicatedStorage/Shared/MapKit/Signs")

type Bench = Bench.Bench
type Bust = { Piece: string, Paint: string, Lies: boolean?, Mark: ((Bench) -> ())? }

local DRAWN: Bench.Options = { Drawn = true, Shadow = false }
local GLOW: Bench.Options = { Drawn = true, Shadow = false, Material = Enum.Material.Neon }
local HALL = Config.Place.Districts.TrophyHall.At
local NICHES = 7
-- Close before the columns: nobody gets caught between the two.
local OUT = 32.7 -- studs from the middle
-- In the order in which they are filled: two between the niches, where no column is, then at the columns.
local ANGLES = { 15, 345, 107.5, 252.5, 167.5, 47.5, 312.5 }
local PILLAR = 3.2
local HIGH = 3.6 -- the piece on it
local MEET = 7 -- studs

-- A chess piece with the one thing one knows them by.
local BUSTS: { [string]: Bust } = {
	Gukesh = {
		Piece = "Knight",
		Paint = "Ink",
		Mark = function(bench) -- his three lamps
			for i = -1, 1 do
				bench:ball(0.4, CFrame.new(i * 0.62, 0.2, -1.05), "Lamp+", GLOW)
			end
		end,
	},
	Botez = { Piece = "Queen", Paint = "Flag+", Lies = true }, -- it was on purpose
	Anna = {
		Piece = "Knight",
		Paint = "Ivory",
		Mark = function(bench) -- it has been dressed up: two horns, black patches, a bell
			for side = -1, 1, 2 do
				bench:rod(0.2, Vector3.new(side * 0.42, 3.3, 0.1), Vector3.new(side * 0.85, 3.85, 0.1), "Maple+", DRAWN)
				bench:ball(0.9, CFrame.new(side * 0.5, 2.3, 0.25), "Ebony", DRAWN)
			end
			bench:ball(0.6, CFrame.new(0, 1.35, -0.85), "Brass", DRAWN)
		end,
	},
	Tal = {
		Piece = "Rook",
		Paint = "Felt--",
		Mark = function(bench) -- a cape that stands open to both sides, and the lining is a chessboard
			for side = -1, 1, 2 do
				for column = 1, 2 do
					for row = 0, 3 do
						local isLight = (column + row + (if side > 0 then 1 else 0)) % 2 == 0
						bench:block(
							Vector3.new(0.52, 0.66, 0.1),
							CFrame.new(side * (0.55 + column * 0.42), 0.4 + row * 0.66, 0.62 - column * 0.16)
								* CFrame.Angles(0, math.rad(20 * side), 0),
							if isLight then "Ivory" else "Ebony",
							DRAWN
						)
					end
				end
				bench:block(
					Vector3.new(0.96, 0.12, 0.14),
					CFrame.new(side * 1.18, 0.05, 0.38) * CFrame.Angles(0, math.rad(20 * side), 0),
					"Lamp",
					GLOW
				)
			end
		end,
	},
	Pigeon = {
		Piece = "Pawn",
		Paint = "Sky--",
		Mark = function(bench) -- two eyes, a beak, and a crown that is too small
			for side = -1, 1, 2 do
				bench:ball(0.34, CFrame.new(side * 0.52, 3.05, -0.52), "Maple+", DRAWN)
			end
			bench:rod(0.26, Vector3.new(0, 2.86, -0.6), Vector3.new(0, 2.72, -1.2), "Ebony", DRAWN)
			bench:disc(0.7, 0.36, CFrame.new(0.14, 3.76, 0) * CFrame.Angles(0, 0, math.rad(-12)), "Brass", DRAWN)
		end,
	},
}

local function stand(bench: Bench, bust: Bust)
	local model = Pieces.piece(bust.Piece, HIGH, { Color = Paint.color(bust.Paint), Detail = 0.3 })
	model:PivotTo(
		bench:world(if bust.Lies then CFrame.new(1.5, 0.7, 0) * CFrame.Angles(0, 0, math.rad(90)) else CFrame.identity)
	)
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			part.Anchored = true
		end
	end
	model.Parent = bench.Folder
end

local function prompt(plate: BasePart, name: string)
	local meet = Instance.new("ProximityPrompt")
	meet.Name = "Bust"
	meet.ActionText = "Meet"
	meet.ObjectText = name
	meet.MaxActivationDistance = MEET
	meet.KeyboardKeyCode = Enum.KeyCode.E
	meet.GamepadKeyCode = Enum.KeyCode.ButtonL3
	meet.RequiresLineOfSight = false
	meet.Style = Enum.ProximityPromptStyle.Custom
	meet.Exclusivity = Enum.ProximityPromptExclusivity.OnePerButton
	meet.Parent = plate
end

return {
	At = Vector3.new(HALL[1], 6, HALL[2]),
	Range = 0, -- nothing on them moves
	Make = function(folder: Instance): (number, number) -> ()
		local hall = Bench.new(folder, CFrame.new(HALL[1], 0, HALL[2]), 1):model("Busts")
		local shown = 0
		for _, character in Characters.all() do
			local bust = BUSTS[character.Id]
			local angle = ANGLES[shown + 1]
			if not bust or character.Order <= NICHES or not angle then
				continue
			end
			shown += 1
			-- Its back to the column, its face to the middle.
			local own = hall:on(CFrame.Angles(0, math.rad(-angle - 90), 0)):at(0, 0, -OUT, 180)
			-- Solid for whoever sees it: walking is decided on the own machine.
			local pillar = own:disc(2.3, PILLAR, CFrame.new(0, PILLAR / 2, 0), "Walnut")
			pillar.CanQuery = false
			own:disc(2.8, 0.3, CFrame.new(0, PILLAR + 0.1, 0), "Maple", DRAWN)
			local top = own:at(0, PILLAR + 0.25, 0)
			stand(top, bust)
			if bust.Mark then
				bust.Mark(top)
			end
			local plate = own:block(Vector3.new(2.6, 0.7, 0.2), CFrame.new(0, 2.1, -1.15), "Brass", DRAWN)
			Signs.write(plate, Enum.NormalId.Front, character.Name :: any, { Fill = 0.8 })
			plate:SetAttribute("Character", character.Id)
			prompt(plate, Names.text(character.Name :: any))
			plate:AddTag("Interest") -- last: PromptSystem looks at it with everything on it
		end
		return function() end
	end,
}

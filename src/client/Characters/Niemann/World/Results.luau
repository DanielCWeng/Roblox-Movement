--!strict
--[[
	Results: the board over his stage. Six names on flaps, his own the last one, a line that says which round it is, light bulbs
	all the way round, and under it the four round lamps.
]]

local Build = require("../../../Model/Build")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local Flaps = require("@game/ReplicatedStorage/Shared/Core/Flaps")
local Glitter = require("../Glitter")
local Lamps = require("./Lamps")
local Marquee = require("../Marquee")
local Names = require("@game/ReplicatedStorage/Shared/Names")
local Sign = require("../Sign")

type Row = { Plate: BasePart, Name: TextLabel, Place: TextLabel, Says: string, Goal: string }
type Piece = { Part: BasePart, At: CFrame }
export type Results = {
	Rows: { Row },
	Head: TextLabel,
	Bulbs: { BasePart },
	Lamps: Lamps.Lamps,
	Pieces: { Piece }, -- everything, seen from the middle of the floor
	Center: CFrame,
	Rank: number, -- which row his name is in
	Shown: number, -- 0 dark to 1 lit
	Mood: Mood,
}
export type Mood = "Show" | "Red" | "Green"

local SELF = "Niemann"
local WIDE, HIGH, ROW = 60, 32, 4 -- studs
local MIDDLE = CFrame.new(0, 28, 66)
local BULBS_APART = 4.6
local PLATE, OWN = Color3.fromRGB(38, 25, 74), Color3.fromRGB(112, 38, 84)
local OFF, INK = Color3.fromRGB(16, 11, 30), Color3.fromRGB(54, 42, 78)
local LOST, WON = Color3.fromRGB(104, 24, 34), Color3.fromRGB(28, 88, 62)

local Results = {}

local function names(): { string }
	local list, own = {}, ""
	for _, character in Characters.all() do
		local name = string.upper(Names.text(character.Name))
		if character.Id == SELF then
			own = name
		else
			table.insert(list, name)
		end
	end
	table.insert(list, own)
	return list
end

local function paint(results: Results)
	local lit = results.Shown
	for i, row in results.Rows do
		local isOwn = i == results.Rank
		local plate = if isOwn then OWN else PLATE
		if results.Mood == "Red" then
			plate = LOST
		elseif results.Mood == "Green" and isOwn then
			plate = WON
		end
		row.Plate.Color = OFF:Lerp(plate, lit)
		local text = if isOwn then Marquee.Lit else Glitter.Ivory
		row.Name.TextColor3 = INK:Lerp(text, lit)
		row.Place.TextColor3 = INK:Lerp(text, lit * 0.8)
	end
	results.Head.TextColor3 = INK:Lerp(Marquee.Lit, lit)
	for _, bulb in results.Bulbs do
		Marquee.light(bulb, lit > 0.5, 0)
	end
end

-- share: 0 dark, 1 lit. mood: the colour it is lit in.
function Results.light(results: Results, share: number, mood: Mood?)
	results.Shown = share
	results.Mood = mood or "Show"
	paint(results)
end

function Results.say(results: Results, words: string)
	results.Head.Text = words
end

-- Every third bulb is brighter, and the next one a moment later.
function Results.run(results: Results, step: number)
	if results.Shown > 0.5 then
		for i, bulb in results.Bulbs do
			Marquee.light(bulb, true, if (i + step) % 3 == 0 then 1 else 0)
		end
	end
end

-- His name in that row, the others above and below, each `shift` places on. share: how far the letters have turned towards it.
function Results.rank(results: Results, rank: number, share: number?, shift: number?)
	local list, order = names(), {}
	local own = table.remove(list) :: string
	for i in list do
		order[i] = list[(i - 1 + (shift or 0)) % #list + 1]
	end
	table.insert(order, math.clamp(rank, 1, #order + 1), own)
	local turned = share or 1
	if results.Rank ~= rank and turned > 0.5 then
		results.Rank = rank
		paint(results)
	end
	Results.write(results, order, turned)
end

-- Other words in the rows, letter by letter; rows without any keep theirs.
function Results.write(results: Results, lines: { string }, share: number)
	for i, row in results.Rows do
		local goal = lines[i] or row.Goal
		if row.Goal ~= goal then
			row.Says, row.Goal = row.Goal, goal
		end
		row.Name.Text = Flaps.text(row.Says, row.Goal, share)
	end
end

-- side -1: the board stands behind -z.
function Results.new(folder: Instance, center: CFrame, simple: boolean, side: number?, rest: (number) -> ()): Results
	local turn = CFrame.Angles(0, if side == -1 then math.pi else 0, 0)
	local at = turn * MIDDLE
	local pieces: { Piece } = {}
	local function add(size: Vector3, offset: CFrame, color: Color3, options: Build.Options?): BasePart
		local o: any = options or {}
		o.Anchored, o.Shadow = true, false
		local part = Build.part(o.Shape or "Block", size, center * at * offset, color, o)
		part.Parent = folder
		table.insert(pieces, { Part = part, At = at * offset })
		return part
	end
	add(Vector3.new(WIDE + 3, HIGH + 3, 1.4), CFrame.new(0, 0, 1.2), Glitter.Raspberry)
	add(Vector3.new(WIDE + 0.6, HIGH + 0.6, 1), CFrame.new(0, 0, 0.8), OFF)
	local top = add(Vector3.new(WIDE - 2, 5, 0.6), CFrame.new(0, HIGH / 2 - 3, 0), OFF)
	local head = Sign.write(top, "ALL THE STARS ALIGNED", Marquee.Lit, { Glow = 1.6 })
	local rows: { Row } = {}
	for i, name in names() do
		local y = HIGH / 2 - 8 - (i - 1) * (ROW + 0.25)
		local plate = add(Vector3.new(WIDE - 2, ROW, 0.6), CFrame.new(0, y, 0), PLATE)
		local place = Sign.write(plate, tostring(i), Glitter.Ivory, {
			Glow = 1.4,
			At = UDim2.fromScale(0.06, 0.5),
			Fill = UDim2.fromScale(0.08, 0.86),
		})
		local label = Sign.write(plate, name, Glitter.Ivory, {
			At = UDim2.fromScale(0.55, 0.5),
			Fill = UDim2.fromScale(0.84, 0.86),
		})
		label.TextXAlignment = Enum.TextXAlignment.Left
		table.insert(rows, { Plate = plate, Name = label, Place = place, Says = name, Goal = name })
	end
	rest(12)
	local bulbs: { BasePart } = {}
	for _, place in Marquee.edge(WIDE + 2, HIGH + 2, if simple then BULBS_APART * 2 else BULBS_APART) do
		local bulb = add(Vector3.one * 1.2, place * CFrame.new(0, 0, 0.2), Marquee.Lit, { Shape = "Ball" } :: any)
		table.insert(bulbs, bulb)
		rest(1)
	end
	local lamps = Lamps.new(4, 7, 12.5, function(size, offset, color, options)
		return add(size, CFrame.new(0, 6 - MIDDLE.Y, -1) * offset, color, options)
	end)
	rest(16)
	local results: Results = {
		Rows = rows,
		Head = head,
		Bulbs = bulbs,
		Lamps = lamps,
		Pieces = pieces,
		Center = center,
		Rank = #rows,
		Shown = 1,
		Mood = "Show",
	}
	paint(results)
	return results
end

function Results.rows(results: Results): number
	return #results.Rows
end

-- Moves the whole board. offset: seen from the middle of the floor.
function Results.move(results: Results, offset: CFrame)
	for _, piece in results.Pieces do
		piece.Part.CFrame = results.Center * offset * piece.At
	end
end

return Results

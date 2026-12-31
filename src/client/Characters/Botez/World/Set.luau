--!strict
--[[
	Set: the inside of We Are Live. A dance floor, walls of messages and of votes by turns all round it, bars of sound between
	them that move with the music, lamps on a ring, and one ring light over everything instead of a moon. The same builder
	makes the half of a clash.
]]

local Build = require("../../../Model/Build")
local Chat = require("./Chat")
local ClientTypes = require("../../../ClientTypes")
local Look = require("../Look")
local Panel = require("./Panel")
local Paper = require("../../../Fx/Paper")
local Props = require("../Props")
local Quality = require("../../../Fx/Quality")
local RunService = game:GetService("RunService")

type Tile = { Part: BasePart, At: CFrame, Turn: number, Away: number, Edge: boolean }
type Bar = { Part: BasePart, At: CFrame, Index: number }
export type Set = {
	Center: CFrame,
	Folder: Folder,
	Side: number?,
	Tiles: { Tile },
	Bars: { Bar },
	Lamps: { BasePart },
	Walls: { Chat.Wall },
	Panels: { Panel.Panel },
	Parts: { { Part: BasePart, At: CFrame } }, -- everything that falls in the end
	Frozen: boolean, -- the music has stopped
	Gone: boolean,
	Color: Color3, -- of the edge of the floor: whose rule it is
	Began: number,
}

local NEON, SMOOTH = Enum.Material.Neon, Enum.Material.SmoothPlastic
local NIGHT, PLUM = Color3.fromRGB(26, 17, 40), Color3.fromRGB(48, 32, 72)
local FLOOR, FLOOR_LIGHT = Color3.fromRGB(58, 42, 84), Color3.fromRGB(82, 62, 112)
local CASE = Color3.fromRGB(34, 24, 50)
local WARM = Color3.fromRGB(255, 240, 224)
local CELL, REACH = 10, 6 -- studs of a square; squares from the middle to the edge
local EDGE = 50 -- studs: from here on the floor is an edge that shows whose rule it is
local FAR = 70 -- where the walls stand
local WALLS = 6
local WIDE, HIGH = 44, 25
local BARS = 5 -- between two walls
local TALL = 34
local TRUSS, TRUSS_HIGH, LAMPS = 36, 40, 8
local RING, RING_HIGH, RING_PIECES = 17, 58, 20
local MANY = 24 -- parts per frame while building
local CARDS: { Props.Mark } = { "Tower", "Horse", "Crown" }
local BEAT = 0.5 -- as long as theirs
local SPEAKS = 0.9 -- seconds from message to message

local Set = {}

local all: { [Instance]: Set } = {}

function Set.of(folder: Instance): Set?
	return all[folder]
end

local function level(set: Set, bar: Bar, t: number): number
	if set.Frozen then
		return 0.06
	end
	local beat = 1 - (t / BEAT) % 1
	local wave = 0.5 + 0.5 * math.sin(bar.Index * 0.9 + t * 3.1) * math.cos(bar.Index * 0.37 - t * 1.7)
	return 0.16 + 0.5 * wave + 0.3 * beat * beat * (if bar.Index % 3 == 0 then 1 else 0.5)
end

-- side: nil for all of it, 1 or -1 for the half behind +z or -z (a clash).
function Set.build(folder: Folder, center: CFrame, maid: ClientTypes.Maid, side: number?): Set
	local set: Set = {
		Center = center,
		Folder = folder,
		Side = side,
		Tiles = {},
		Bars = {},
		Lamps = {},
		Walls = {},
		Panels = {},
		Parts = {},
		Frozen = false,
		Gone = false,
		Color = Look.Teal,
		Began = os.clock(),
	}
	all[folder] = set
	local made = 0
	local function add(size: Vector3, at: CFrame, color: Color3, glows: boolean?): BasePart
		local part = Build.part("Block", size, center * at, color, {
			Material = if glows then NEON else SMOOTH,
			Anchored = true,
			Shadow = false,
		})
		part.Parent = folder
		table.insert(set.Parts, { Part = part, At = at })
		made += 1
		if made % MANY == 0 then
			task.wait()
		end
		return part
	end
	local function mine(z: number): boolean
		return not side or z * side > -1
	end
	-- The ground one really stands on is the server's, grey and out of sight: rubble takes its colour from it.
	local _, ground = Paper.floor(center.Position)
	local grey = ground and ground.Color
	if ground then
		ground.Color = FLOOR
	end
	maid:Add(function()
		all[folder] = nil
		if ground and grey then
			ground.Color = grey
		end
	end)

	for x = -REACH, REACH do
		for z = -REACH, REACH do
			local at = Vector3.new(x * CELL, 0, z * CELL)
			if at.Magnitude > REACH * CELL + 2 or not mine(at.Z) then
				continue
			end
			local where = CFrame.new(at.X, -0.98, at.Z)
			local edge = at.Magnitude > EDGE
			local part = add(
				Vector3.new(CELL - 0.16, 2, CELL - 0.16),
				where,
				if edge then PLUM elseif (x + z) % 2 == 0 then FLOOR else FLOOR_LIGHT
			)
			table.insert(set.Tiles, { Part = part, At = where, Turn = (x + z) % 2, Away = at.Magnitude, Edge = edge })
		end
	end

	-- Six walls: messages, votes, messages...
	for i = 0, WALLS - 1 do
		local turn = CFrame.Angles(0, i / WALLS * math.pi * 2, 0)
		local at = turn * CFrame.new(0, HIGH / 2 + 4, -FAR) * CFrame.Angles(0, math.pi, 0)
		if not mine(at.Position.Z) then
			continue
		end
		local votes = i % 2 == 0
		add(Vector3.new(WIDE + 2, HIGH + 2, 1), at * CFrame.new(0, 0, 0.9), CASE)
		add(
			Vector3.new(WIDE + 2, 0.7, 1.4),
			at * CFrame.new(0, HIGH / 2 + 1.3, 0.4),
			if votes then Look.Brass else Look.Pink,
			true
		)
		add(
			Vector3.new(WIDE + 2, 0.7, 1.4),
			at * CFrame.new(0, -HIGH / 2 - 1.3, 0.4),
			if votes then Look.Brass else Look.Teal,
			true
		)
		for x = -1, 1, 2 do
			add(Vector3.new(1.4, HIGH / 2 + 8, 1.4), at * CFrame.new(x * WIDE * 0.42, -HIGH / 2 - 4, 1.6), CASE)
		end
		local face = add(Vector3.new(WIDE, HIGH, 1), at, NIGHT)
		if votes then
			table.insert(set.Panels, Panel.new(face))
		else
			table.insert(set.Walls, Chat.wall(face, i * 9))
		end
	end
	for i = 0, WALLS - 1 do
		for b = 1, BARS do
			local turn = (i + 0.5) / WALLS * math.pi * 2 + (b - (BARS + 1) / 2) * 0.075
			local at = CFrame.Angles(0, turn, 0) * CFrame.new(0, 0, -FAR - 3)
			if mine(at.Position.Z) then
				local part = add(Vector3.new(3.8, TALL, 2.4), at, if b % 2 == 0 then Look.Pink else Look.Teal, true)
				table.insert(set.Bars, { Part = part, At = at, Index = i * BARS + b })
			end
		end
	end

	-- The ring of lamps, and the light over it
	for i = 1, 24 do
		local at = CFrame.Angles(0, i / 24 * math.pi * 2, 0) * CFrame.new(0, TRUSS_HIGH, -TRUSS)
		if mine(at.Position.Z) then
			add(Vector3.new(TRUSS * 2 * math.pi / 24 + 0.6, 1.2, 1.2), at, CASE)
		end
	end
	for i = 1, LAMPS do
		local at = CFrame.Angles(0, (i + 0.5) / LAMPS * math.pi * 2, 0) * CFrame.new(0, TRUSS_HIGH - 1.8, -TRUSS)
		if mine(at.Position.Z) then
			local aim = at * CFrame.Angles(math.rad(-52), 0, 0)
			add(Vector3.new(3, 3, 3.6), aim, CASE)
			table.insert(set.Lamps, add(Vector3.new(2.5, 2.5, 0.4), aim * CFrame.new(0, 0, 1.9), WARM, true))
		end
	end
	if side then
		return set
	end
	for i = 1, RING_PIECES do
		local at = CFrame.Angles(0, i / RING_PIECES * math.pi * 2, 0) * CFrame.new(0, RING_HIGH, -RING)
		add(Vector3.new(RING * 2 * math.pi / RING_PIECES + 0.4, 2, 3.4), at, WARM, true)
	end
	-- Night all round.
	add(Vector3.new(FAR * 2.8, 2, FAR * 2.8), CFrame.new(0, 96, 0), NIGHT, true)
	add(Vector3.new(FAR * 2.8, 2, FAR * 2.8), CFrame.new(0, -30, 0), NIGHT, true)
	local out = FAR + 24
	for i = 0, 11 do
		local at = CFrame.Angles(0, i / 12 * math.pi * 2, 0) * CFrame.new(0, 32, -out)
		add(Vector3.new(2 * out * math.tan(math.pi / 12) + 2, 128, 2), at, NIGHT, true)
		add(Vector3.new(2 * out * math.tan(math.pi / 12) + 2, 22, 1), at * CFrame.new(0, -24, 1.6), PLUM, true)
	end
	-- Their things, as big as houses: the decks behind the one end, three cards behind the other.
	if Quality.limits().Detail >= 0.6 then
		local decks = Props.decks(4.6)
		decks:PivotTo(center * CFrame.Angles(0, math.rad(30), 0) * CFrame.new(0, 0, -58) * CFrame.Angles(0, math.pi, 0))
		decks.Parent = folder
		for i = 1, #CARDS do
			local card = Props.card(CARDS[i], 20, if i == 2 then Look.Pink else Look.Teal)
			card:PivotTo(
				center
					* CFrame.Angles(0, math.rad(210 + (i - 2) * 12), 0)
					* CFrame.new(0, 10, -58)
					* CFrame.Angles(0, math.pi, math.rad((i - 2) * -8))
			)
			card.Parent = folder
		end
	end
	return set
end

-- One picture of it. t: seconds; the same t gives the same picture.
function Set.draw(set: Set, t: number)
	local parts, frames = {}, {}
	for _, bar in set.Bars do
		table.insert(parts, bar.Part)
		table.insert(frames, set.Center * bar.At * CFrame.new(0, TALL * (level(set, bar, t) - 0.5), 0))
	end
	workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
	-- The squares of the floor by turns, a breath lighter on each beat: enough to dance on, not enough to hide a tell.
	local beat = math.floor(t / BEAT) % 2
	local fades = (1 - (t / BEAT) % 1) ^ 2
	for _, tile in set.Tiles do
		if tile.Edge then
			tile.Part.Color = PLUM:Lerp(set.Color, if set.Frozen then 0.7 else 0.3 + 0.35 * fades)
		else
			local plain = if tile.Turn == 0 then FLOOR else FLOOR_LIGHT
			local on = not set.Frozen and tile.Turn == beat
			tile.Part.Color = if on then plain:Lerp(Look.Pink, 0.2 * fades) else plain
		end
	end
	for i, lamp in set.Lamps do
		lamp.Color = if set.Frozen then Look.Paper elseif (i + beat) % 2 == 0 then Look.Pink else Look.Teal
	end
end

-- Keeps it going while somebody is in it.
function Set.run(set: Set, maid: ClientTypes.Maid)
	local spoke = 0
	maid:Connect(RunService.RenderStepped, function()
		if set.Gone then
			return
		end
		local t = os.clock() - set.Began
		Set.draw(set, t)
		for _, panel in set.Panels do
			panel.Step()
		end
		if t - spoke > SPEAKS and not set.Frozen then
			spoke = t
			for _, wall in set.Walls do
				wall.Next()
			end
		end
	end)
end

function Set.say(set: Set, from: string, words: string, color: Color3)
	for _, wall in set.Walls do
		wall.Say(from, words, color)
	end
end

return Set

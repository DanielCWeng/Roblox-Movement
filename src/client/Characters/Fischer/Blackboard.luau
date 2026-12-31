--!strict
--[[
	Blackboard: a bare white room, as far as one needs it: a piece of wall, a long dark board on it with a white ledge along its
	foot, one half plain and one half with a faint grid, a dark carpet, and a paper cup. He sits down under it.
	The pivot is his place on the floor; the wall is behind it. It opens sideways from one white line, as everything of his does.
]]

local Build = require("../../Model/Build")
local Pool = require("../../Fx/Pool")

local WALL = Color3.fromRGB(232, 231, 226)
local DIM_WALL = Color3.fromRGB(64, 66, 72)
local SKIRTING = Color3.fromRGB(206, 205, 200)
local BOARD = Color3.fromRGB(38, 45, 43)
local GRID = Color3.fromRGB(74, 84, 81)
local LEDGE = Color3.fromRGB(246, 246, 243)
local CARPET = Color3.fromRGB(66, 67, 72)
local SPONGE = Color3.fromRGB(120, 112, 98)
local PAPER = Color3.fromRGB(240, 239, 233)

local FRONT = 1.1 -- studs from the middle of his place to the wall
local WALL_HIGH, WALL_THICK = 9.4, 0.4
local FOOT, HEAD = 4, 8.3 -- of the board
local FRAME = 0.12
local CELL = 0.62 -- of the grid
local HAIRLINE = 0.025
local CARPET_DEEP = 7.4

local Blackboard = {}

Blackboard.Wide = 19 -- studs of wall, unless there is less room
Blackboard.Ledge = FOOT

export type Room = {
	Place: (at: CFrame, open: number) -> (), -- open: 0 to 1, how far it has opened sideways
	Cup: (at: CFrame, size: number) -> (), -- the bottom of the cup
	Remove: () -> (),
}

type Piece = { Part: BasePart, Size: Vector3, At: Vector3 }

-- dim: a dark wall instead of the white one. Close by and under a lamp the white one is all one sees, and not him in his shirt.
function Blackboard.new(parent: Instance, wide: number?, dim: boolean?): Room
	local width = wide or Blackboard.Wide
	local boardWide = width - 3
	local frame = if dim then GRID else SKIRTING
	local pieces: { Piece } = {}
	local function add(size: Vector3, at: Vector3, color: Color3, material: Enum.Material?)
		local part =
			Build.part("Block", size, Pool.Away, color, { Anchored = true, Material = material, Shadow = false })
		part.Parent = parent
		table.insert(pieces, { Part = part, Size = size, At = at })
	end
	add(
		Vector3.new(width, WALL_HIGH, WALL_THICK),
		Vector3.new(0, WALL_HIGH / 2, FRONT + WALL_THICK / 2),
		if dim then DIM_WALL else WALL
	)
	add(Vector3.new(width, 0.42, 0.1), Vector3.new(0, 0.21, FRONT - 0.05), frame)
	add(
		Vector3.new(width, 0.06, CARPET_DEEP),
		Vector3.new(0, 0.03, FRONT - CARPET_DEEP / 2),
		CARPET,
		Enum.Material.Fabric
	)

	local middle, high = (FOOT + HEAD) / 2, HEAD - FOOT
	add(Vector3.new(boardWide + 2 * FRAME, high + 2 * FRAME, 0.06), Vector3.new(0, middle, FRONT - 0.03), frame)
	add(Vector3.new(boardWide, high, 0.06), Vector3.new(0, middle, FRONT - 0.06), BOARD, Enum.Material.Slate)
	-- The half with the grid is to the right of whoever looks at it, and its edge is a line of its own.
	local half = boardWide / 2
	for i = 0, math.floor(half / CELL) do
		local thick = if i == 0 then HAIRLINE * 2 else HAIRLINE
		add(Vector3.new(thick, high, 0.02), Vector3.new(-i * CELL, middle, FRONT - 0.095), GRID)
	end
	for i = 1, math.floor(high / CELL) do
		add(Vector3.new(half, HAIRLINE, 0.02), Vector3.new(-half / 2, FOOT + i * CELL, FRONT - 0.095), GRID)
	end
	add(Vector3.new(boardWide + 0.5, 0.14, 0.34), Vector3.new(0, FOOT - 0.07, FRONT - 0.17), LEDGE)
	add(Vector3.new(boardWide + 0.5, 0.12, 0.05), Vector3.new(0, FOOT + 0.02, FRONT - 0.32), LEDGE)
	-- What lies on it: two chalks, and the sponge.
	add(Vector3.new(0.34, 0.09, 0.09), Vector3.new(-2.5, FOOT + 0.05, FRONT - 0.2), PAPER)
	add(Vector3.new(0.22, 0.09, 0.09), Vector3.new(-3.1, FOOT + 0.05, FRONT - 0.17), PAPER)
	add(Vector3.new(0.62, 0.26, 0.26), Vector3.new(2.9, FOOT + 0.13, FRONT - 0.18), SPONGE, Enum.Material.Fabric)

	-- A cup is wider at the top.
	local cup = {}
	for i, step in { { 0.27, 0.16 }, { 0.32, 0.16 }, { 0.37, 0.16 }, { 0.42, 0.05 } } do
		local part = Build.disc(step[1], step[2], Pool.Away, PAPER, { Anchored = true, Shadow = false })
		part.Parent = parent
		cup[i] = { Part = part, Up = (i - 0.5) * 0.16 - (if i == 4 then 0.05 else 0), Size = part.Size }
	end

	return {
		Place = function(at, open)
			for _, piece in pieces do
				local part, size = piece.Part, piece.Size
				if open <= 0 then
					part.CFrame = Pool.Away
				else
					part.Size = Vector3.new(math.max(0.02, size.X * open), size.Y, size.Z)
					part.CFrame = at * CFrame.new(piece.At.X * open, piece.At.Y, piece.At.Z)
				end
			end
		end,
		Cup = function(at, size)
			for _, ring in cup do
				ring.Part.Size = ring.Size * math.max(size, 0.02)
				ring.Part.CFrame = if size <= 0
					then Pool.Away
					else at * CFrame.new(0, ring.Up * size, 0) * CFrame.Angles(0, 0, math.pi / 2)
			end
		end,
		Remove = function()
			for _, piece in pieces do
				piece.Part:Destroy()
			end
			for _, ring in cup do
				ring.Part:Destroy()
			end
		end,
	}
end

-- Where the cup is while he holds it. floor: his place; tip: degrees towards his mouth.
function Blackboard.held(hand: CFrame, floor: CFrame, tip: number): CFrame
	return CFrame.new(hand.Position) * floor.Rotation * CFrame.Angles(math.rad(tip), 0, 0) * CFrame.new(0, -0.36, -0.42)
end

return Blackboard

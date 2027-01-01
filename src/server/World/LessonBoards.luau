--!strict
--[[
	LessonBoards: a board of its own for everybody who learns, in the row behind the duels' (FarBoard): nobody walks through the
	lesson and the learner is in nobody's way. Bare and calm, in their character's colours, with a row of pawns looking on.
	Built when somebody needs one, and used again by the next.
]]

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local FarBoard = require("./FarBoard")
local Standing = require("./Standing")

type Built = { Model: Model, Squares: FarBoard.Squares }

local HALF = Config.Place.DuelBoards.Size / 2
local PAWNS, PAWN_HIGH = 8, 9
local BEHIND = 12 -- studs from the edge to the pawns

local LessonBoards = {}

local built: { [number]: Built } = {}
local taken: { [number]: boolean } = {}

function LessonBoards.middle(board: number): Vector3
	return FarBoard.middle(Config.Game.Duel.Boards + board)
end

local function build(board: number): Built
	local model = Instance.new("Model")
	model.Name = `LessonBoard{board}`
	model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	local bench = Bench.new(model, CFrame.new(LessonBoards.middle(board)), Config.Place.Seed + board)
	local one: Built = { Model = model, Squares = FarBoard.floor(bench) }
	for side = -1, 1, 2 do
		for i = 1, PAWNS do
			local x = (i - (PAWNS + 1) / 2) * Config.Place.DuelBoards.Size / PAWNS
			Standing.piece(
				bench,
				"Pawn",
				PAWN_HIGH,
				CFrame.new(x, -0.6, side * (HALF + BEHIND)),
				if side == 1 then "Ivory" else "Ebony",
				{ Solid = false }
			)
		end
	end
	return one
end

-- The next free one. There are as many as there are learners.
function LessonBoards.open(): number
	local board = 1
	while taken[board] do
		board += 1
	end
	taken[board] = true
	local one = built[board] or build(board)
	built[board] = one
	one.Model.Parent = workspace:FindFirstChild("Place") or workspace
	return board
end

function LessonBoards.paint(board: number, character: string)
	local colors = Characters.get(character).Colors
	FarBoard.paint(built[board].Squares, Color3.fromRGB(unpack(colors.Main)), Color3.fromRGB(unpack(colors.Ink)))
end

function LessonBoards.close(board: number)
	taken[board] = nil
	built[board].Model.Parent = nil
end

return LessonBoards

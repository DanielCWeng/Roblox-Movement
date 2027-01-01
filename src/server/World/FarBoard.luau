--!strict
--[[
	FarBoard: the floor of a board far away from the town, and the walls nobody sees round it. DuelBoards puts stands and a
	clock to it, LessonBoards next to nothing. They all lie in one row along x; docs/v3/MAP.md, section 7.
]]

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Config = require("@game/ReplicatedStorage/Shared/Config")

export type Squares = { Light: { BasePart }, Dark: { BasePart } }

local PLAN = Config.Place.DuelBoards
local SQUARES = 8
local STEP = PLAN.Size / SQUARES
local HALF = PLAN.Size / 2

local FarBoard = { Frame = 6 }

-- The duels have the first ones, whoever learns the ones behind them.
function FarBoard.middle(board: number): Vector3
	return Vector3.new(PLAN.First[1] + PLAN.Apart * (board - 1), PLAN.First[2], PLAN.First[3])
end

function FarBoard.floor(bench: Bench.Bench): Squares
	local squares: Squares = { Light = {}, Dark = {} }
	for row = 0, SQUARES - 1 do
		for column = 0, SQUARES - 1 do
			local x, z = (column + 0.5) * STEP - HALF, (row + 0.5) * STEP - HALF
			local light = (row + column) % 2 == 0
			local square = bench:slab(STEP, STEP, x, z, 0, if light then "Ivory" else "Walnut", { Shadow = false })
			table.insert(if light then squares.Light else squares.Dark, square)
		end
	end
	local frame = FarBoard.Frame
	-- What really carries them: see Depth in Config.Place.Table.
	local deep, wide = Config.Place.Table.Depth, PLAN.Size + frame * 2
	bench:stand(wide, deep, wide, 0, -0.1 - deep, 0, "Ebony", { Hidden = true, Name = "Ground" })
	for turn = 0, 3 do
		local side = bench:at(0, 0, 0, turn * 90)
		side:slab(
			PLAN.Size + frame * 2,
			frame,
			0,
			HALF + frame / 2,
			0.05 + (turn % 2) * 0.05,
			"Maple",
			{ Shadow = false }
		)
		side:slab(PLAN.Size, 0.5, 0, HALF + 0.4, 0.16, "Brass", { Shadow = false })
		side:stand(PLAN.Size + 4, PLAN.WallHeight, 2, 0, -1, HALF + 1.4, "Ebony", { Hidden = true, Name = "Wall" })
	end
	bench:stand(PLAN.Size + 4, 2, PLAN.Size + 4, 0, PLAN.WallHeight - 1, 0, "Ebony", { Hidden = true, Name = "Wall" })
	return squares
end

-- In the colours of two characters, taken back towards paper and wood, so that the fighters stay the strongest thing in the
-- picture.
function FarBoard.paint(squares: Squares, light: Color3, dark: Color3)
	local colors = Config.Art.Colors
	local ivory, ink = Color3.fromRGB(unpack(colors.Ivory)), Color3.fromRGB(unpack(colors.Ink))
	for _, part in squares.Light do
		part.Color = light:Lerp(ivory, 0.62)
	end
	for _, part in squares.Dark do
		part.Color = dark:Lerp(ink, 0.55)
	end
end

return FarBoard

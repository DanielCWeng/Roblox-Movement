--!strict
--[[
	Night: what stands still in the Deep Dark Forest: the board, the moon, the mist, the pieces he has given away, and the eyes.
]]

local Build = require("../../../Model/Build")
local Look = require("../Look")
local Pieces = require("../../../Model/Pieces")

export type Add = (kind: Build.Shape, size: Vector3, at: CFrame, color: Color3, glows: boolean?) -> BasePart
export type Pair = { Parts: { BasePart }, At: CFrame, Late: number }

local SOIL = Color3.fromRGB(20, 40, 36)
local MIST, NIGHT, ROOF = Color3.fromRGB(104, 146, 134), Color3.fromRGB(34, 62, 66), Color3.fromRGB(10, 24, 26)
local LOST = Color3.fromRGB(170, 188, 170)
local HIGH = 70
local SQUARE, SQUARES = 15, 8

local Night = {}

Night.Far = 122
-- From the first ring of trees to the third.
Night.Bark = { Color3.fromRGB(22, 38, 40), Color3.fromRGB(38, 66, 66), Color3.fromRGB(62, 98, 94) }
Night.Leaf = { Color3.fromRGB(12, 34, 32), Color3.fromRGB(24, 54, 52), Color3.fromRGB(46, 82, 78) }
Night.Moss, Night.Stone = Color3.fromRGB(44, 78, 66), Color3.fromRGB(128, 156, 132)

local FAR = Night.Far

-- turn: radians to the left of straight ahead. Its back is to the middle.
function Night.around(turn: number, out: number): CFrame
	return CFrame.Angles(0, turn, 0) * CFrame.new(0, 0, -out)
end
local around = Night.around

-- The pieces he has given away. They are all here, and they wait.
function Night.lostPieces(folder: Folder, center: CFrame, detail: number)
	local men: { { any } } =
		{ { "Rook", 26, 0.42 }, { "Knight", 24, 2.1 }, { "Bishop", 25, 3.75 }, { "Queen", 30, 5.35 } }
	for _, man in men do
		local kind, tall, turn = man[1], man[2], man[3]
		local model =
			Pieces.piece(kind, tall, { Color = LOST, Trim = MIST, Detail = if detail < 0.6 then 0.3 else 0.5 })
		for _, part in model:GetChildren() do
			if part:IsA("BasePart") then
				part.Anchored = true
			end
		end
		model:PivotTo(center * around(turn, 78) * CFrame.new(0, -2, 0) * CFrame.Angles(0, math.pi, 0))
		model.Parent = folder
		task.wait()
	end
end

function Night.eyes(add: Add, detail: number): { Pair }
	local list = {}
	for i = 1, if detail < 0.6 then 9 else 20 do
		local turn = i * 2.39996 -- never two in one line
		local at = around(turn, 72 + i % 3 * 6) * CFrame.new(0, 4 + (i * 7) % 23, 0)
		local size = 0.7 + i % 3 * 0.25
		local pair: Pair = { Parts = {}, At = at, Late = (i * 0.618) % 1 }
		for side = -1, 1, 2 do
			table.insert(
				pair.Parts,
				add(
					"Block",
					Vector3.new(size * 1.5, size, 0.4),
					at * CFrame.new(side * size * 1.5, 0, 0),
					Look.Ember,
					true
				)
			)
		end
		table.insert(list, pair)
	end
	return list
end

function Night.sky(add: Add)
	add("Block", Vector3.new(FAR * 2.3, 2, FAR * 2.3), CFrame.new(0, HIGH, 0), ROOF)
	add("Block", Vector3.new(FAR * 2.3, 2, FAR * 2.3), CFrame.new(0, -3.4, 0), SOIL)
	local wide = 2 * FAR * math.tan(math.pi / 12) + 2
	for i = 0, 11 do
		local at = around(i / 12 * math.pi * 2, FAR)
		add("Block", Vector3.new(wide, HIGH, 2), at * CFrame.new(0, HIGH / 2, 0), NIGHT, true)
		add("Block", Vector3.new(wide, 26, 2), at * CFrame.new(0, 12, 1.2), MIST:Lerp(NIGHT, 0.45), true)
		add("Block", Vector3.new(wide, 11, 2), at * CFrame.new(0, 4, 2.4), MIST, true)
	end
	-- The moon stands low, behind the trees and behind the queen.
	local moon = around(math.rad(16), FAR - 4) * CFrame.new(0, 45, 0)
	add("Cylinder", Vector3.new(1, 42, 42), moon * CFrame.Angles(0, math.pi / 2, 0), Look.Moon, true)
	add(
		"Cylinder",
		Vector3.new(1, 56, 56),
		moon * CFrame.new(0, 0, -1.4) * CFrame.Angles(0, math.pi / 2, 0),
		MIST,
		true
	)
end

function Night.board(add: Add, detail: number)
	local half = SQUARE * SQUARES / 2
	add("Block", Vector3.new(half * 2 + 4, 1.6, half * 2 + 4), CFrame.new(0, -1.75, 0), Night.Bark[1])
	for file = 1, SQUARES do
		for rank = 1, SQUARES do
			local x, z = (file - 0.5) * SQUARE - half, (rank - 0.5) * SQUARE - half
			local color = if (file + rank) % 2 == 0 then Night.Moss else Night.Stone
			add("Block", Vector3.new(SQUARE - 0.3, 2, SQUARE - 0.3), CFrame.new(x, -1, z), color)
		end
	end
	-- Leaves that have come down, all of them square.
	local random = Random.new(1960)
	for i = 1, if detail < 0.6 then 14 else 44 do
		local at = around(random:NextNumber(0, math.pi * 2), random:NextNumber(12, 62))
		local size = random:NextNumber(0.5, 1)
		local color = if i % 4 == 0 then Look.Ember elseif i % 4 == 1 then Look.Coal else Night.Leaf[2]
		add("Block", Vector3.new(size, 0.06, size), CFrame.new(at.X, 0.05, at.Z) * CFrame.Angles(0, i, 0), color)
	end
end

return Night

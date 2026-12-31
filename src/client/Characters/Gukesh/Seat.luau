--!strict
--[[
	Seat: the chair he sits on, the small table in front of it, and the row of pieces on that. In a fight they are made of light and last as long
	as he counts; in his emotes and scenes they are of wood.
]]

local Build = require("../../Model/Build")
local ClientTypes = require("../../ClientTypes")
local Look = require("./Look")
local Pieces = require("../../Model/Pieces")

type Add = (Vector3, CFrame, Color3, boolean?) -> ()

local WOOD, DARK = Color3.fromRGB(150, 92, 58), Color3.fromRGB(96, 56, 40)
local TOP = 2.62 -- studs: the table, under his hands when he sits and when he stands
local DEEP = -1.95 -- its middle, in front of him
local ROW: { { any } } = {
	{ "Rook", 0.95 },
	{ "King", 0.52 },
	{ "Knight", 0.15 },
	{ "Queen", -0.16 },
	{ "Bishop", -0.5 },
	{ "Rook", -0.95 },
}
local TALL: { [string]: number } = { King = 0.72, Queen = 0.66, Bishop = 0.54, Knight = 0.5, Rook = 0.46 }

local Seat = {}

Seat.Top = TOP
Seat.Deep = DEEP

local function build(name: string, light: boolean, make: (Add) -> ()): Model
	local parts: { BasePart } = {}
	make(function(size, at, color, glows)
		table.insert(
			parts,
			Build.part("Block", size, at, color, {
				Material = if glows then Enum.Material.Neon else Enum.Material.SmoothPlastic,
				Shadow = not light,
			})
		)
	end)
	local model = Build.model(name, parts)
	model.WorldPivot = CFrame.identity
	return model
end

-- The pivot of all of these is the floor under him, -z where he looks.
function Seat.chair(light: boolean): Model
	local frame = if light then Look.Gold else DARK
	local seat = if light then Look.Blue else WOOD
	return build("Seat", light, function(add)
		add(Vector3.new(1.5, 0.18, 1.4), CFrame.new(0, 1.6, 0.35), seat, light)
		add(Vector3.new(1.5, 0.5, 0.14), CFrame.new(0, 3.1, 1.06), seat, light)
		for side = -1, 1, 2 do
			add(Vector3.new(0.14, 3.4, 0.14), CFrame.new(side * 0.72, 1.7, 1.06), frame, light)
			add(Vector3.new(0.14, 1.5, 0.14), CFrame.new(side * 0.72, 0.75, -0.3), frame, light)
		end
	end)
end

function Seat.table(light: boolean): Model
	local frame = if light then Look.Gold else DARK
	return build("Table", light, function(add)
		add(Vector3.new(2.7, 0.14, 1.5), CFrame.new(0, TOP - 0.1, DEEP), if light then Look.Blue else WOOD, light)
		add(Vector3.new(2.8, 0.08, 1.6), CFrame.new(0, TOP - 0.2, DEEP), frame, light)
		for x = -1, 1, 2 do
			for z = -1, 1, 2 do
				add(
					Vector3.new(0.13, TOP - 0.2, 0.13),
					CFrame.new(x * 1.24, (TOP - 0.2) / 2, DEEP + z * 0.64),
					frame,
					light
				)
			end
		end
		-- One row of the board: that is where they go back to.
		for i = 0, 7 do
			for z = 0, 1 do
				add(
					Vector3.new(0.31, 0.03, 0.31),
					CFrame.new((i - 3.5) * 0.32, TOP - 0.01, DEEP + 0.16 - z * 0.32),
					if (i + z) % 2 == 0 then Look.Paper elseif light then Look.Ink else Look.Stone
				)
			end
		end
	end)
end

export type Row = { Place: (floor: CFrame) -> (), Lift: (index: number, at: CFrame?) -> () }

-- His pieces on the table. Lift(index, at) takes one of them somewhere else, nil puts it back.
function Seat.row(maid: ClientTypes.Maid, parent: Instance?): (Row, { { any } })
	local models: { Model } = {}
	local lifted: { [number]: CFrame } = {}
	for i, one in ROW do
		local model = Pieces.piece(one[1], TALL[one[1]], { Color = Look.Paper, Trim = Look.Gold, Detail = 0.4 })
		models[i] = Look.put(model, maid)
		if parent then
			model.Parent = parent
		end
	end
	return {
		Place = function(floor)
			for i, model in models do
				model:PivotTo(lifted[i] or floor * CFrame.new(ROW[i][2], TOP, DEEP))
			end
		end,
		Lift = function(index, at)
			lifted[index] = at :: any
		end,
	},
		ROW
end

return Seat

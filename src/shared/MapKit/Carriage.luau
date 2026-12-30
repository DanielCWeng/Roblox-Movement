--!strict
--[[
	Carriage: what is solid about the subway train: floor, roof, ends, and walls with six doors. Owner: MAP. The server
	builds it unseen at both stations and once more where its riders are on the way; the clients dress it.
	Coordinates of the train: x along the line, y = 0 its floor, the middle at the origin.
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")

export type Solid = {
	Kind: string, -- "Floor", "Roof", "End", "Wall", "Lintel", "Door"
	Size: Vector3,
	At: Vector3,
	Side: number, -- -1 or 1 along z; 0: both
}

local TRAIN = Config.Place.Subway.Train
local LONG, WIDE, ROOM, WALL = TRAIN.Length, TRAIN.Width, TRAIN.Room, TRAIN.Wall

local Carriage = {}

-- The stretches of a side wall between the doors, as { from, to } along x.
function Carriage.stretches(): { { number } }
	local list, from = {}, -LONG / 2 + WALL
	for _, x in TRAIN.Doors do
		table.insert(list, { from, x - TRAIN.DoorWidth / 2 })
		from = x + TRAIN.DoorWidth / 2
	end
	table.insert(list, { from, LONG / 2 - WALL })
	return list
end

function Carriage.solids(): { Solid }
	local solids: { Solid } = {
		{ Kind = "Floor", Size = Vector3.new(LONG, 1, WIDE), At = Vector3.new(0, -0.5, 0), Side = 0 },
		{
			Kind = "Roof",
			Size = Vector3.new(LONG, TRAIN.Height - ROOM, WIDE),
			At = Vector3.new(0, (TRAIN.Height + ROOM) / 2, 0),
			Side = 0,
		},
	}
	local function add(kind: string, size: Vector3, at: Vector3, side: number)
		table.insert(solids, { Kind = kind, Size = size, At = at, Side = side })
	end
	for finish = -1, 1, 2 do
		add("End", Vector3.new(WALL, ROOM, WIDE), Vector3.new(finish * (LONG - WALL) / 2, ROOM / 2, 0), 0)
	end
	for side = -1, 1, 2 do
		local z = side * (WIDE - WALL) / 2
		for _, stretch in Carriage.stretches() do
			local long = stretch[2] - stretch[1]
			add("Wall", Vector3.new(long, ROOM, WALL), Vector3.new(stretch[1] + long / 2, ROOM / 2, z), side)
		end
		for _, x in TRAIN.Doors do
			local high = ROOM - TRAIN.DoorHeight
			add("Lintel", Vector3.new(TRAIN.DoorWidth, high, WALL), Vector3.new(x, ROOM - high / 2, z), side)
			add(
				"Door",
				Vector3.new(TRAIN.DoorWidth, TRAIN.DoorHeight, WALL),
				Vector3.new(x, TRAIN.DoorHeight / 2, z),
				side
			)
		end
	end
	return solids
end

-- Is a body with its middle here inside a train whose floor's middle is at `train`? more: studs beyond its walls and under it.
function Carriage.holds(train: Vector3, at: Vector3, more: number?): boolean
	local own = at - train
	local reach = more or 0
	return math.abs(own.X) < LONG / 2 + reach
		and math.abs(own.Z) < WIDE / 2 - WALL / 2 + reach
		and own.Y > -reach
		and own.Y < TRAIN.Height + 6
end

return Carriage

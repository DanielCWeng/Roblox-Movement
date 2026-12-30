--!strict
--[[
	Underground: which room under the table a point is in. Owner: MAP. For the server and the clients.
	The rooms are those of Config.Place: stations, halls, stairs, tunnel, niches, the carriage, and the secret drawer.
]]

local Place = require("../Config/Place")

export type Room = {
	Kind: string, -- "Station", "Hall", "Stairs", "Tunnel", "Niche", "Lost", "Carriage", "Drawer"
	Station: number?, -- the one it belongs to
	Low: Vector3,
	High: Vector3,
}

local PLAN = Place.Subway
local LINE, STAIRS, TRAIN = PLAN.Line, PLAN.Stairs, PLAN.Train
local TABLE_TOP = -1 -- whoever is higher stands on the table

local Underground = {}

local rooms: { Room } = {}

local function add(
	kind: string,
	station: number?,
	x0: number,
	z0: number,
	x1: number,
	z1: number,
	low: number,
	high: number
)
	table.insert(rooms, {
		Kind = kind,
		Station = station,
		Low = Vector3.new(math.min(x0, x1), low, math.min(z0, z1)),
		High = Vector3.new(math.max(x0, x1), high, math.max(z0, z1)),
	})
end

for index, station in PLAN.Stations do
	local box = station.Box
	add("Station", index, box[1], box[2], box[3], box[4], LINE.Bed, PLAN.Ceiling)
end
for _, entrance in PLAN.Entrances do
	local hall = entrance.Hall
	add("Hall", entrance.Station, hall[1], hall[2], hall[3], hall[4], PLAN.Floor, PLAN.Ceiling)
	local top = entrance.Street[1] + entrance.Way * STAIRS.Apron
	local half = STAIRS.Width / 2
	local z = entrance.Street[2]
	add("Stairs", entrance.Station, top, z - half, top + entrance.Way * STAIRS.Run, z + half, PLAN.Floor, 0)
end
add("Tunnel", nil, LINE.From, LINE.Z - LINE.HalfWidth, LINE.To, LINE.Z + LINE.HalfWidth, LINE.Bed, LINE.TunnelCeiling)
for index, niche in PLAN.Niches do
	local edge = LINE.Z + niche.Side * LINE.HalfWidth
	local wide, deep = PLAN.NicheSize[1], PLAN.NicheSize[2]
	add(
		"Niche",
		nil,
		niche.X - wide / 2,
		edge,
		niche.X + wide / 2,
		edge + niche.Side * deep,
		LINE.Bed,
		LINE.Bed + PLAN.NicheHeight
	)
	if index == PLAN.LostProperty.Niche then
		local size = PLAN.LostProperty.Size
		local from = edge + niche.Side * deep
		add(
			"Lost",
			nil,
			niche.X - size[1] / 2,
			from,
			niche.X + size[1] / 2,
			from + niche.Side * size[2],
			LINE.Bed,
			LINE.Bed + PLAN.NicheHeight
		)
	end
end
do
	local x, z = PLAN.Carriage[1], PLAN.Carriage[2]
	local long, wide = TRAIN.Length / 2, TRAIN.Width / 2
	add("Carriage", nil, x - long, z - wide, x + long, z + wide, PLAN.Floor, PLAN.Floor + TRAIN.Height)
	local at, size = Place.Drawer.At, Place.Drawer.Size
	add(
		"Drawer",
		nil,
		at[1] - size[1] / 2,
		at[3] - size[3] / 2,
		at[1] + size[1] / 2,
		at[3] + size[3] / 2,
		at[2],
		at[2] + size[2]
	)
end

function Underground.rooms(): { Room }
	return rooms
end

local function nearestPoint(room: Room, at: Vector3): Vector3
	return at:Max(room.Low):Min(room.High)
end

-- The room this point is in, `margin` studs beyond its walls included. nil: on the table, or in the wood of it.
function Underground.at(at: Vector3, margin: number?): Room?
	if at.Y > TABLE_TOP then
		return nil
	end
	local reach = margin or 0
	for _, room in rooms do
		if (nearestPoint(room, at) - at).Magnitude <= reach then
			return room
		end
	end
	return nil
end

-- The room nearest to a point that is in none, and the point on its floor to come back to, `inside` studs from the walls.
-- Never on the track: from the tunnel one comes into a niche, in a station onto a platform.
function Underground.wayBack(at: Vector3, inside: number): (Room, Vector3)
	local best, distance = rooms[1], math.huge
	for _, room in rooms do
		local away = (nearestPoint(room, at) - at).Magnitude
		if room.Kind ~= "Stairs" and room.Kind ~= "Tunnel" and away < distance then
			best, distance = room, away
		end
	end
	local margin = Vector3.new(inside, 0, inside)
	local point = at:Max(best.Low + margin):Min(best.High - margin)
	if best.Station and best.Kind == "Station" then
		local own = point.Z - LINE.Z
		local platforms = PLAN.Stations[best.Station].Platforms
		local side = if table.find(platforms, math.sign(own)) then math.sign(own) else platforms[1]
		local z = LINE.Z + side * math.max(math.abs(own), LINE.HalfWidth + inside)
		return best, Vector3.new(point.X, PLAN.Floor, z)
	end
	return best, Vector3.new(point.X, best.Low.Y, point.Z)
end

-- On the line, where the train drives?
function Underground.onTrack(at: Vector3, margin: number): boolean
	return at.Y < PLAN.Floor - 0.5
		and at.X > LINE.From
		and at.X < LINE.To
		and math.abs(at.Z - LINE.Z) < LINE.HalfWidth + margin
end

return Underground

--!strict
--[[
	Underground: which room under the table a point is in. For the server and the clients.
	The rooms are those of Config.Place and Core/WaysDown: the hall of the subway with its stairs, and the secret drawer.
]]

local Place = require("../Config/Place")
local WaysDown = require("./WaysDown")

export type Room = {
	Kind: string, -- "Hall", "Tunnel", "Stairs", "Landing", "Corridor", "Lost", "Drawer"
	Low: Vector3,
	High: Vector3,
	Flight: WaysDown.Flight?, -- stairs: their ceiling goes down with them
}

local PLAN = Place.Subway
local LINE, HALL = PLAN.Line, PLAN.Hall
local TABLE_TOP = -1 -- whoever is higher stands on the table

local Underground = {}

local rooms: { Room } = {}

local function add(kind: string, box: WaysDown.Box, low: number, high: number, flight: WaysDown.Flight?)
	table.insert(rooms, {
		Kind = kind,
		Low = Vector3.new(box[1], low, box[2]),
		High = Vector3.new(box[3], high, box[4]),
		Flight = flight,
	})
end

add("Hall", HALL, LINE.Bed, PLAN.Ceiling)
for _, box in { { HALL[1] - PLAN.Tunnel.Open, HALL[1] }, { HALL[3], HALL[3] + PLAN.Tunnel.Open } } do
	local z0, z1 = LINE.Z - LINE.HalfWidth, LINE.Z + LINE.HalfWidth
	add("Tunnel", { box[1], z0, box[2], z1 }, LINE.Bed, PLAN.Floor + PLAN.Tunnel.Height)
end
for _, way in WaysDown.all() do
	for _, flight in way.Flights do
		local high = math.min(0, flight.Y + PLAN.Stairs.Headroom)
		add("Stairs", WaysDown.boxOf(flight), flight.Y - flight.Drop, high, flight)
	end
	for _, floor in way.Floors do
		add(floor.Kind, floor.Box, floor.Y, floor.Y + PLAN.Stairs.Headroom)
	end
end
do
	local lost = PLAN.LostProperty
	local door, room = lost.Door[1] / 2, lost.Size[1] / 2
	local from = HALL[4] + lost.Deep
	add("Lost", { lost.X - door, HALL[4], lost.X + door, from }, PLAN.Floor, PLAN.Floor + lost.Door[2])
	add("Lost", { lost.X - room, from, lost.X + room, from + lost.Size[2] }, PLAN.Floor, PLAN.Floor + lost.Door[2])
	local at, size = Place.Drawer.At, Place.Drawer.Size
	local half, deep = size[1] / 2, size[3] / 2
	add("Drawer", { at[1] - half, at[3] - deep, at[1] + half, at[3] + deep }, at[2], at[2] + size[2])
end

function Underground.rooms(): { Room }
	return rooms
end

local function nearestPoint(room: Room, at: Vector3): Vector3
	return at:Max(room.Low):Min(room.High)
end

-- The box around a flight of stairs also holds what lies on top of their ceiling.
local function isOverStairs(room: Room, at: Vector3, slack: number): boolean
	local flight = room.Flight
	if not flight then
		return false
	end
	return at.Y > WaysDown.stepsAt(flight, at.X, at.Z) + PLAN.Stairs.Headroom + slack
end

-- margin: studs around the rooms that still count.
function Underground.at(at: Vector3, margin: number?): Room?
	if at.Y > TABLE_TOP then
		return nil
	end
	local slack = margin or 0
	for _, room in rooms do
		if (nearestPoint(room, at) - at).Magnitude <= slack and not isOverStairs(room, at, slack) then
			return room
		end
	end
	return nil
end

-- -1 north or 1 south: the side of the track somebody is on, or nearer to.
function Underground.sideOf(at: Vector3): number
	return if at.Z < LINE.Z then -1 else 1
end

-- The room nearest to a point that is in none, and the point on its floor to come back to, `inside` studs from the walls.
-- Never on the track or in its tunnels, but on the platform beside it.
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
	if best.Kind == "Hall" then
		local away = math.max(math.abs(point.Z - LINE.Z), LINE.HalfWidth + inside)
		return best, Vector3.new(point.X, PLAN.Floor, LINE.Z + Underground.sideOf(point) * away)
	end
	return best, Vector3.new(point.X, best.Low.Y, point.Z)
end

-- Down on the bed, where the train drives? at: the feet.
function Underground.onTrack(at: Vector3, margin: number): boolean
	return at.Y < PLAN.Floor - 0.5
		and math.abs(at.X) < HALL[3] + PLAN.Tunnel.Deep
		and math.abs(at.Z - LINE.Z) < LINE.HalfWidth + margin
end

return Underground

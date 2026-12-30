--!strict
--[[
	A station: platforms as wide as a street on one or both sides of the track, vaulted, lit by strips of warm light. Owner: MAP.
	In the middle of a platform nothing stands: what there is stands along the wall, and most of it breaks.
]]

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Carpentry = require("@game/ReplicatedStorage/Shared/MapKit/Carpentry")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Kiosk = require("./Kiosk")
local Paint = require("@game/ReplicatedStorage/Shared/MapKit/Paint")
local Posters = require("./Posters")
local Signs = require("@game/ReplicatedStorage/Shared/MapKit/Signs")
local Stationery = require("@game/ReplicatedStorage/Shared/MapKit/Stationery")
local Tiles = require("./Tiles")

type Bench = Bench.Bench

local PLAN = Config.Place.Subway
local LINE = PLAN.Line
local BED = LINE.Bed - PLAN.Floor
local TUNNEL = LINE.TunnelCeiling - PLAN.Floor
local DRAWN: Bench.Options = { Drawn = true, Shadow = false }
local GLOW: Bench.Options = { Drawn = true, Shadow = false, Material = Enum.Material.Neon }
local LAMP = 12 -- studs of light: the most that ART.md allows in one piece

-- Where ribs hold up the table: beside the passages to the halls, not in them.
local RIBS: { { number } } = { { -160.2, -136.5, -112.5, -80.4 }, { 141, 165 } }
-- Rows of lamps along the platforms, and which of them is a real light: the station, the row, the side.
local ROWS = { 4, 3 }
local LIT: { { { number } } } = { { { 1, -1 }, { 2, 1 }, { 4, -1 } }, { { 2, -1 } } }

-- What stands along the walls. X along the line; Side: which platform.
type Thing = { Kind: string, X: number, Side: number, Word: string? }
local THINGS: { { Thing } } = {
	{
		{ Kind = "Poster", X = -166, Side = -1, Word = "Pawns" },
		{ Kind = "Name", X = -149, Side = -1 },
		{ Kind = "Seat", X = -149, Side = -1 },
		{ Kind = "Poster", X = -108, Side = -1, Word = "Gap" },
		{ Kind = "Seat", X = -93, Side = -1 },
		{ Kind = "Name", X = -91.8, Side = -1 },
		{ Kind = "Poster", X = -75, Side = -1, Word = "Gym" },
		{ Kind = "Sugar", X = -67, Side = -1 },
		{ Kind = "Bin", X = -102.5, Side = -1 },
		{ Kind = "Poster", X = -108, Side = 1, Word = "Draw" },
		{ Kind = "Seat", X = -124, Side = 1 },
		{ Kind = "Name", X = -124, Side = 1 },
		{ Kind = "Kiosk", X = -98, Side = 1 },
		{ Kind = "Poster", X = -85.6, Side = 1, Word = "Rook" },
		{ Kind = "Seat", X = -74, Side = 1 },
		{ Kind = "Luggage", X = -166, Side = 1 },
	},
	{
		{ Kind = "Name", X = 129.6, Side = -1 },
		{ Kind = "Seat", X = 130, Side = -1 },
		{ Kind = "Poster", X = 170, Side = -1, Word = "Pieces" },
		{ Kind = "Seat", X = 178, Side = -1 },
		{ Kind = "Luggage", X = 123, Side = -1 },
		{ Kind = "Poster", X = 128, Side = 1, Word = "Gap" },
		{ Kind = "Name", X = 153, Side = 1 },
		{ Kind = "Poster", X = 178, Side = 1, Word = "Passing" },
	},
}

local makers: { [string]: (Bench, Thing, { [string]: any }, string) -> () } = {
	Poster = function(wall, thing)
		Posters.hang(wall:at(0, 0, -0.1), thing.Word :: string)
	end,
	Name = function(wall, _, station)
		wall:stand(20, 4, 0.4, 0, 7.4, 0, "Brass-", DRAWN)
		local board = wall:stand(19.2, 3.2, 0.4, 0, 7.8, -0.16, "Ebony", DRAWN)
		Signs.write(board, Enum.NormalId.Front, string.upper(station.Name), { Color = "Ivory", Fill = 0.84 })
	end,
	Seat = function(wall, _, _, id)
		Carpentry.seat(wall:at(0, 0, -1.7):breakable({ Id = id, Strength = 1, Flimsy = true, Look = "Dominoes" }), 9)
	end,
	Bin = function(wall, _, _, id)
		local own = wall:at(0, 0, -2):breakable({ Id = id, Strength = 1, Flimsy = true, Look = "Wood" })
		Stationery.spool(own, 3.2, "Felt+")
	end,
	Sugar = function(wall, _, _, id)
		-- A machine that sells one cube at a time.
		local own = wall:at(0, 0, -1.9):breakable({ Id = id, Strength = 1, Look = "Glass" })
		own:stand(5, 8.6, 3.2, 0, 0, 0, "Flag--", { Material = Enum.Material.SmoothPlastic })
		own:stand(4.2, 4.6, 0.2, 0, 3.2, -1.6, "Lamp+", GLOW)
		for row = 0, 1 do
			for i = -1, 1 do
				own:stand(0.9, 0.9, 0.5, i * 1.3, 3.7 + row * 1.9, -1.8, "Ivory+", DRAWN)
			end
		end
		local word = own:stand(4.4, 1.2, 0.2, 0, 7.1, -1.66, "Ebony", DRAWN)
		Signs.write(word, Enum.NormalId.Front, "SUGAR", { Color = "Lamp", Glow = true })
		own:stand(2.4, 0.9, 0.3, 0, 1.2, -1.6, "Ebony", DRAWN)
	end,
	Kiosk = function(wall, _, _, id)
		Kiosk(wall:at(0, 0, -3), id)
	end,
	Luggage = function(wall, _, _, id)
		local own = wall:at(0, 0, -2.6, 12):breakable({ Id = id, Strength = 1, Flimsy = true, Look = "Wood" })
		Stationery.matchbox(own, 5, 3, 3.4, "Felt-", "AWAY")
		Stationery.matchbox(own:at(-0.4, 3, 0, -18), 3.6, 2, 2.6, "Flag--")
	end,
}

-- A chess clock that hangs over the platform and counts down to the next train. client/World/SubwaySystem writes on it.
local function clock(bench: Bench, index: number)
	bench:stand(10, 3.8, 1.8, 0, 12.6, 0, "Walnut", { Drawn = true, Shadow = false })
	bench:stand(10.6, 0.4, 2.2, 0, 12.4, 0, "Brass", DRAWN)
	for side = -1, 1, 2 do
		bench:stand(0.3, 3.2, 0.3, side * 4, 16.4, 0, "Brass-", DRAWN)
		bench:stand(1.6, if side < 0 then 0.3 else 0.7, 1.1, side * 2.4, 16.4, 0, "Brass", DRAWN)
	end
	local board = bench:stand(9.2, 3, 2, 0, 13, 0, "Ebony", DRAWN)
	board:SetAttribute("Station", index)
	board:AddTag("SubwayClock")
	for _, face in { Enum.NormalId.Front, Enum.NormalId.Back } do
		local gui = Signs.canvas(board, face, 32, "Clock")
		gui.LightInfluence = 0
		Signs.label(
			gui,
			"0:00",
			UDim2.fromScale(0.27, 0.5),
			UDim2.fromScale(0.46, 0.8),
			{ Font = "Clock", Color = "Lamp", Name = "Time" }
		)
		Signs.label(
			gui,
			"next train to\nsomewhere",
			UDim2.fromScale(0.75, 0.5),
			UDim2.fromScale(0.44, 0.76),
			{ Font = "Text", Color = "Ivory", Name = "Where", Lines = 2 }
		)
	end
end

local function platform(bench: Bench, box: { number }, side: number, color: string)
	local x0, x1 = box[1], box[3]
	local edge = LINE.Z + side * LINE.HalfWidth
	local wall = if side < 0 then box[2] else box[4]
	Tiles.floor(bench, x0, math.min(edge, wall), x1, math.max(edge, wall), -BED + 0.4, color)
	-- Striped like the crossings of the Express: from here on it is your own fault.
	Tiles.cut(x0, x1, 40, function(x, long)
		local strip = bench:slab(long, 1.2, x, edge + side * 0.6, 0.05, "Ivory", { Shadow = false })
		local gui = Signs.canvas(strip, Enum.NormalId.Top, 5, "Stripes")
		for i = 0, math.floor(long / 4) - 1 do
			local bar = Instance.new("Frame")
			bar.BorderSizePixel = 0
			bar.BackgroundColor3 = Paint.color("Flag")
			bar.Position = UDim2.fromOffset(i * 20, 0)
			bar.Size = UDim2.new(0, 10, 1, 0)
			bar.Parent = gui
		end
	end)
end

-- The wall behind a platform, with the passages to the halls, or the wall across the track.
local function longWall(bench: Bench, index: number, side: number)
	local station = PLAN.Stations[index]
	local box, color = station.Box, Tiles.Colors[index]
	local wall = bench:at(0, 0, if side < 0 then box[2] else box[4], if side < 0 then 180 else 0)
	-- Turned round, its x runs the other way.
	local function own(x: number): number
		return if side < 0 then -x else x
	end
	local from, to = math.min(own(box[1]), own(box[3])), math.max(own(box[1]), own(box[3]))
	local passage: { number }? = nil
	for _, entrance in PLAN.Entrances do
		if entrance.Station == index and entrance.Platform == side then
			local a, b = own(entrance.Hall[1]), own(entrance.Hall[3])
			passage = { math.min(a, b), math.max(a, b) }
		end
	end
	if passage then
		Tiles.wallWithPassage(wall, from, to, passage[1], passage[2], color)
	else
		Tiles.wall(wall, from, to, color)
	end
	if not table.find(station.Platforms, side) then
		Tiles.cut(from, to, 40, function(x, long)
			wall:stand(long, -BED, 1.5, x, BED, 0.75, "Ink-")
		end)
	end
	for number, thing in THINGS[index] do
		if thing.Side == side then
			makers[thing.Kind](wall:at(own(thing.X), 0, 0), thing, station, `Station{index}{thing.Kind}{number}`)
		end
	end
end

-- Where the line ends: a wall, and a buffer that somebody has hit.
local function deadEnd(bench: Bench, from: number, to: number, color: string)
	Tiles.wall(bench, from, to, color)
	bench:stand(LINE.HalfWidth * 2, -BED, 1.5, 0, BED, 0.75, "Ink-")
	for side = -1, 1, 2 do
		bench:stand(1, 3.4, 1.4, side * 4, BED, -1.8, "Walnut-", { Shadow = false })
	end
	bench:stand(11, 1.3, 1, 0, -1.4, -2.4, "Flag", { Shadow = false })
	bench:disc(1.6, 1, CFrame.new(0, 6.4, -0.4) * CFrame.Angles(math.pi / 2, 0, 0), "Flag", GLOW)
	local word = bench:stand(12, 2.2, 0.3, 0, 8, 0, "Ivory", DRAWN)
	Signs.write(word, Enum.NormalId.Front, "END OF THEORY", { Fill = 0.8 })
end

-- A mouth of dark wood, a rook's crown on it.
local function portal(bench: Bench, from: number, to: number, color: string)
	local half = LINE.HalfWidth
	Tiles.wall(bench, from, -half, color)
	Tiles.wall(bench, half, to, color)
	Tiles.wall(bench, -half, half, color, TUNNEL)
	for side = -1, 1, 2 do
		if (side < 0 and from < -half - 1) or (side > 0 and to > half + 1) then
			bench:stand(1.8, TUNNEL + 1.4, 1.2, side * (half + 0.9), 0, -0.3, "Walnut-", { Shadow = false })
		end
	end
	bench:stand(half * 2, 1.4, 1.2, 0, TUNNEL, -0.3, "Walnut-", DRAWN)
	for i = -2, 2 do
		bench:stand(2, 1.4, 1.2, i * 3.6, TUNNEL + 1.4, -0.3, "Walnut-", DRAWN)
	end
	local lamp = bench:ball(1.4, CFrame.new(0, TUNNEL + 4.2, -0.7), "Mint", GLOW)
	lamp.Name = "Signal"
	lamp:AddTag("SubwaySignal")
end

return function(bench: Bench, station: any, index: number)
	local box, color = station.Box, Tiles.Colors[index]
	local x0, z0, x1, z1 = box[1], box[2], box[3], box[4]
	for _, side in station.Platforms do
		platform(bench, box, side, color)
		local wall = if side < 0 then z0 else z1
		clock(bench:at(station.X, 0, (wall + LINE.Z + side * LINE.HalfWidth) / 2, 90), index)
	end
	longWall(bench, index, -1)
	longWall(bench, index, 1)
	Tiles.ceiling(bench, x0 - 1.5, z0 - 1.5, x1 + 1.5, z1 + 1.5)

	-- The two ends. The other station lies behind the portal.
	local other = PLAN.Stations[3 - index]
	for finish = -1, 1, 2 do
		local x = if finish < 0 then x0 else x1
		local own = bench:at(x, 0, LINE.Z, if finish < 0 then -90 else 90)
		-- Seen from inside, x runs southwards at the western end and northwards at the eastern one.
		local south, north = z1 - LINE.Z, z0 - LINE.Z
		local from, to = if finish < 0 then north else -south, if finish < 0 then south else -north
		if (other.X - station.X) * finish > 0 then
			portal(own, from, to, color)
		else
			deadEnd(own, from, to, color)
		end
	end

	for _, x in RIBS[index] do
		Tiles.rib(bench:at(x, 0, (z0 + z1) / 2, 90), -(z1 - z0) / 2, (z1 - z0) / 2, "Walnut-")
	end
	for row = 1, ROWS[index] do
		local x = x0 + (x1 - x0) * (row - 0.5) / ROWS[index]
		for _, side in station.Platforms do
			local lamp = Tiles.lamp(bench:at(x, 0, LINE.Z + side * 12.4), LAMP, Tiles.High - 2.4)
			for _, lit in LIT[index] do
				if lit[1] == row and lit[2] == side then
					Carpentry.light(lamp, "Lamp", PLAN.Lamps.Brightness, PLAN.Lamps.Range)
				end
			end
		end
	end
end

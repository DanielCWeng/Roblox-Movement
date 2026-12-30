--!strict
--[[
	Fittings: what stands along the walls and between the columns of the hall. The middle of a platform stays free, and
	nearly everything here breaks.
]]

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Carpentry = require("@game/ReplicatedStorage/Shared/MapKit/Carpentry")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Kiosk = require("./Kiosk")
local Posters = require("./Posters")
local Signs = require("@game/ReplicatedStorage/Shared/MapKit/Signs")
local Stationery = require("@game/ReplicatedStorage/Shared/MapKit/Stationery")

type Bench = Bench.Bench

local PLAN = Config.Place.Subway
local DRAWN: Bench.Options = { Drawn = true, Shadow = false }
local GLOW: Bench.Options = { Drawn = true, Shadow = false, Material = Enum.Material.Neon }

-- X along the line; Side: which wall. Off: studs from the wall, for what stands in the open between two columns.
type Thing = { Kind: string, X: number, Side: number, Off: number?, Word: string? }
local THINGS: { Thing } = {
	{ Kind = "Poster", X = -184, Side = -1, Word = "Pawns" },
	{ Kind = "Seat", X = -172, Side = -1 },
	{ Kind = "Poster", X = -140, Side = -1, Word = "Gap" },
	{ Kind = "Kiosk", X = -104, Side = -1 },
	{ Kind = "Poster", X = -88, Side = -1, Word = "Gym" },
	{ Kind = "Seat", X = -66, Side = -1 },
	{ Kind = "Poster", X = -12, Side = -1, Word = "Bishop" },
	{ Kind = "Seat", X = 2, Side = -1 },
	{ Kind = "Sugar", X = 26, Side = -1 },
	{ Kind = "Bin", X = 33, Side = -1 },
	{ Kind = "Poster", X = 56, Side = -1, Word = "Move" },
	{ Kind = "Luggage", X = 72, Side = -1 },
	{ Kind = "Poster", X = 184, Side = -1, Word = "Pieces" },
	{ Kind = "Seat", X = 180, Side = -1, Off = 40 },
	{ Kind = "Seat", X = -20, Side = -1, Off = 41 },
	{ Kind = "Seat", X = 100, Side = -1, Off = 41 },
	{ Kind = "Seat", X = -100, Side = 1, Off = 41 },
	{ Kind = "Seat", X = 20, Side = 1, Off = 41 },
	{ Kind = "Seat", X = -180, Side = 1, Off = 41 },
	{ Kind = "Luggage", X = -184, Side = 1 },
	{ Kind = "Poster", X = -108, Side = 1, Word = "Draw" },
	{ Kind = "Seat", X = -92, Side = 1 },
	{ Kind = "Sugar", X = -66, Side = 1 },
	{ Kind = "Bin", X = -58, Side = 1 },
	{ Kind = "Poster", X = -20, Side = 1, Word = "Rook" },
	{ Kind = "Poster", X = 34, Side = 1, Word = "Queen" },
	{ Kind = "Kiosk", X = 62, Side = 1 },
	{ Kind = "Seat", X = 94, Side = 1 },
	{ Kind = "Poster", X = 108, Side = 1, Word = "Passing" },
	{ Kind = "Luggage", X = 170, Side = 1 },
}

-- The bench stands at the wall and looks away from it.
local makers: { [string]: (Bench, Thing, string) -> () } = {
	Poster = function(wall, thing)
		Posters.hang(wall:at(0, 0, -0.1), thing.Word :: string)
	end,
	Seat = function(wall, _, id)
		Carpentry.seat(wall:at(0, 0, -1.7):breakable({ Id = id, Strength = 1, Flimsy = true, Look = "Dominoes" }), 10)
	end,
	Bin = function(wall, _, id)
		local own = wall:at(0, 0, -2):breakable({ Id = id, Strength = 1, Flimsy = true, Look = "Wood" })
		Stationery.spool(own, 3.2, "Felt+")
	end,
	Sugar = function(wall, _, id)
		-- A machine that sells one cube at a time.
		local own = wall:at(0, 0, -1.9):breakable({ Id = id, Strength = 1, Look = "Glass" })
		own:stand(5, 8.6, 3.2, 0, 0, 0, "Flag--", { Material = Enum.Material.SmoothPlastic })
		own:stand(4.2, 4.6, 0.2, 0, 3.2, -1.6, "Lamp+", GLOW)
		for i = -1, 1 do
			own:stand(0.9, 0.9, 0.5, i * 1.3, 3.7 + (i + 1) % 2 * 1.9, -1.8, "Ivory+", DRAWN)
		end
		local word = own:stand(4.4, 1.2, 0.2, 0, 7.1, -1.66, "Ebony", DRAWN)
		Signs.write(word, Enum.NormalId.Front, "SUGAR", { Color = "Lamp", Glow = true })
		own:stand(2.4, 0.9, 0.3, 0, 1.2, -1.6, "Ebony", DRAWN)
	end,
	Kiosk = function(wall, _, id)
		Kiosk(wall:at(0, 0, -3), id)
	end,
	Luggage = function(wall, _, id)
		local own = wall:at(0, 0, -2.6, 12):breakable({ Id = id, Strength = 1, Flimsy = true, Look = "Wood" })
		Stationery.matchbox(own, 5, 3, 3.4, "Felt-", "AWAY")
		own:at(-0.4, 3, 0, -18):stand(3.6, 2, 2.6, 0, 0, 0, "Flag--", { Material = Enum.Material.SmoothPlastic })
	end,
}

return function(bench: Bench)
	for number, thing in THINGS do
		local north = thing.Side < 0
		local z = (if north then PLAN.Hall[2] else PLAN.Hall[4]) - thing.Side * (thing.Off or 0)
		makers[thing.Kind](bench:at(thing.X, 0, z, if north then 180 else 0), thing, `Subway{thing.Kind}{number}`)
	end
end

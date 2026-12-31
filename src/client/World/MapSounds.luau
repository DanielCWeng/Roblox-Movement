--!strict
--[[
	MapSounds: every sound that only the map has. What is louder where is said here, how it is played in
	AmbienceSystem and CueSystem.

	Ids: free sounds by Pro Sound Effects (Roblox user 7462895450) from the Creator Store, each looked up by title in
	December 2026 (page: create.roblox.com/store/asset/<id>). Nobody has heard them yet: choose by ear, change freely.
	If one doesn't load, that place is quiet and nothing else happens.
]]

export type Bed = {
	Id: number,
	Pitch: number?,
	Usual: number, -- volume wherever `In` doesn't say anything else
	In: { [string]: number }, -- by district of Config.Place
	High: number?, -- volume this many studs up and higher (HighAt), whatever is below
}

-- The houses of the outer ring one can walk into: whatever is outside is quiet in there.
local ROOMS = {
	"CardIndex",
	"Radio",
	"Typewriter",
	"ChessComputer",
	"Suitcase",
	"BiscuitTin",
	"Printer",
	"Camera",
	"DigitalClock",
	"Encyclopedia",
}
local function indoors(volume: number, others: { [string]: number }): { [string]: number }
	for _, room in ROOMS do
		others[room] = volume
	end
	return others
end

local MapSounds = {
	HighAt = 48, -- studs over the table at which one hears the height
	LowAt = 20, -- and from which on it begins

	Echo = "Hangar", -- under the table everything sounds like this (Enum.ReverbType)

	-- Loops that lie under everything.
	Beds = {
		Birds = { -- outside the study's window
			Id = 9112749254,
			Usual = 0.09,
			In = indoors(0.03, { Park = 0.2, TournamentHall = 0.03, ColdHall = 0, StudioRow = 0.05, Subway = 0 }),
			High = 0.12,
		},
		Wind = {
			Id = 9112777807,
			Usual = 0.04,
			In = indoors(0.01, { TournamentHall = 0.02, ColdHall = 0, Subway = 0.1 }),
			High = 0.32,
		},
		Coughs = { Id = 9114011338, Usual = 0, In = { TournamentHall = 0.22, TrophyHall = 0.05 } }, -- a hall that thinks
		Cafe = { Id = 9112862744, Usual = 0, In = { StudioRow = 0.16 } },
		Fan = { Id = 9125446564, Usual = 0, In = { ColdHall = 0.4 }, Pitch = 0.9 },
		Depths = { Id = 9125446564, Usual = 0, In = { Subway = 0.22 }, Pitch = 0.5 }, -- the same fan, very far down
	} :: { [string]: Bed },

	Subway = { Id = 9112879154, Volume = 1, Range = 420 }, -- on the train under the table: the same rails, lower, heard through the whole hall
	Rails = { Id = 9112879154, Volume = 0.7, Range = 190 }, -- on the tram itself

	-- Single sounds. Range in studs.
	Once = {
		Tick = { Id = 9119717523, Volume = 0.16, Pitch = 0.62, Range = 60 },
		TramBell = { Id = 9125390319, Volume = 0.7, Pitch = 0.8, Range = 150 },
		SubwayBell = { Id = 9125390319, Volume = 0.7, Pitch = 0.62, Range = 180 },
		TowerBell = { Id = 9113803913, Volume = 1, Pitch = 0.85, Range = 600 },
		Scribble = { Id = 9117277530, Volume = 0.6, Pitch = 1, Range = 50 },
		Sketch = { Id = 9116493294, Volume = 0.35, Pitch = 1, Range = 40 },
		Page = { Id = 9118835414, Volume = 0.8, Pitch = 0.8, Range = 50 },
		Shimmer = { Id = 9119447936, Volume = 0.45, Pitch = 1, Range = 60 },
		PieceFalls = { Id = 9126267420, Volume = 0.5, Pitch = 1.35, Range = 90 },
		PiecePut = { Id = 9126267420, Volume = 0.3, Pitch = 1.05, Range = 60 },
		Wings = { Id = 9113444620, Volume = 0.4, Pitch = 1.2, Range = 60 },
	} :: { [string]: { Id: number, Volume: number, Pitch: number, Range: number } },
}

return MapSounds

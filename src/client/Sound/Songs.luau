--!strict
--[[
	Songs: the game's music as patterns for the Sequencer. Owner: CORE_KIT. docs/v3/ART.md, section 9.
	Until there are licensed recordings everything is played on what a chess room has: wood, a bell, a clock, a big drum.
	Notes are semitones above the sound as it was recorded. Nobody has heard these yet: change them by ear.
]]

local Sequencer = require("./Sequencer")

local WOOD = 9126267420
local CLICK = 9119717523
local BELL = 9113804436
local DRUM = 9120871244
local LOW = 9119661508
local AIR = 9120728815

local MINOR = { 0, 2, 3, 5, 7, 8, 10, 12, 15 } -- 1 to 9
local MAJOR = { 0, 2, 4, 5, 7, 9, 11, 12, 16 }
local BLUES = { 0, 3, 5, 6, 7, 10, 12, 15, 17 }

return {
	-- A slow double bass and brushes, quiet enough to hear steps. With more fighters near, a hi-hat, then a drum.
	Town = {
		Bpm = 84,
		Swing = 0.3,
		Tracks = {
			{ Id = LOW, Volume = 0.32, Pitch = 1.5, Notes = BLUES, Lines = { "1.....3...4.....", "5.....4...3...1." } },
			{ Id = AIR, Volume = 0.12, Pitch = 1.6, Lines = { "....x.......x..." } },
			{
				Id = BELL,
				Volume = 0.1,
				Pitch = 1.5,
				Notes = BLUES,
				Lines = { "................", "........7...6...", "................", "....5.....8....." },
			},
			{ Id = CLICK, Volume = 0.14, Pitch = 1.8, Lines = { "x.o.x.o.x.o.x.oo" }, From = 2 },
			{ Id = WOOD, Volume = 0.2, Pitch = 0.8, Lines = { "x..x..x...x.x..." }, From = 3 },
		},
	},
	-- The clock runs and the bass walks.
	Duel = {
		Bpm = 116,
		Tracks = {
			{ Id = CLICK, Volume = 0.3, Lines = { "x...o...x...o..." } },
			{
				Id = LOW,
				Volume = 0.4,
				Pitch = 1.5,
				Notes = MINOR,
				Lines = { "1...3...5...6...", "7...6...5...3...", "4...5...6...7...", "5...5...4...2..." },
			},
			{ Id = WOOD, Volume = 0.25, Lines = { "....x.......x.o." } },
			{ Id = DRUM, Volume = 0.3, Pitch = 1.3, Lines = { "x.......x......." }, From = 2 },
		},
	},
	-- The last fifteen seconds of a duel: the same in double time.
	DuelEnd = {
		Bpm = 152,
		Tracks = {
			{ Id = CLICK, Volume = 0.4, Lines = { "x.o.x.o.x.o.x.o." } },
			{
				Id = LOW,
				Volume = 0.45,
				Pitch = 1.5,
				Notes = MINOR,
				Lines = { "1.3.5.6.7.6.5.3.", "4.5.6.7.5.4.3.2." },
			},
			{ Id = WOOD, Volume = 0.3, Lines = { "..x...x...x...xx" } },
			{ Id = DRUM, Volume = 0.35, Pitch = 1.3, Lines = { "x...x...x...x..." } },
		},
	},
	-- The tune of the town on a toy piano.
	Select = {
		Bpm = 92,
		Swing = 0.3,
		Tracks = {
			{
				Id = BELL,
				Volume = 0.22,
				Pitch = 2,
				Notes = BLUES,
				Lines = { "1.....3...4.....", "5.....4...3...1.", "1.....3...7...6.", "5...4...3.1....." },
			},
			{ Id = WOOD, Volume = 0.18, Pitch = 1.4, Lines = { "x...o...x...o..." } },
		},
	},
	-- For a character that brings no music.
	Awakening = {
		Bpm = 138,
		Tracks = {
			{ Id = DRUM, Volume = 0.55, Pitch = 1.1, Lines = { "x.....x.x......." } },
			{ Id = WOOD, Volume = 0.4, Lines = { "....x.......x.xx" } },
			{ Id = CLICK, Volume = 0.25, Lines = { "x.x.x.x.x.x.x.x." } },
			{ Id = LOW, Volume = 0.5, Pitch = 1.5, Notes = MINOR, Lines = { "1..1..1.3...5...", "6..6..5.3...2..." } },
		},
	},
	-- Two Boards: nothing but drums. One side asks, the other answers.
	Clash = {
		Bpm = 120,
		Tracks = {
			{ Id = DRUM, Volume = 0.6, Pitch = 1, Lines = { "x...x.x.........", "x...x.xx........" } },
			{ Id = DRUM, Volume = 0.6, Pitch = 1.35, Lines = { "........x...x.x.", "........x.x.x.xx" } },
			{ Id = WOOD, Volume = 0.35, Pitch = 0.7, Lines = { "....x.......x..." } },
			{ Id = LOW, Volume = 0.35, Pitch = 1.1, Notes = MINOR, Lines = { "1...............", "2..............." } },
		},
	},
	-- Its last three seconds: both at once, twice as fast.
	ClashEnd = {
		Bpm = 240,
		Tracks = {
			{ Id = DRUM, Volume = 0.6, Pitch = 1, Lines = { "x...x.x.x...x.x." } },
			{ Id = DRUM, Volume = 0.55, Pitch = 1.35, Lines = { "..x...x...x...x." } },
			{ Id = WOOD, Volume = 0.4, Pitch = 0.9, Lines = { "x...x...x...x..." } },
			{ Id = LOW, Volume = 0.4, Pitch = 1.4, Notes = MINOR, Lines = { "1.......2.......", "3.......4......." } },
		},
	},
	-- Won.
	Fanfare = {
		Bpm = 120,
		Tracks = {
			{
				Id = BELL,
				Volume = 0.4,
				Pitch = 1.5,
				Notes = MAJOR,
				Lines = { "1.1.3.5...3.8...", "................" },
				Bars = { 1, 2, 2, 2 },
			},
			{ Id = DRUM, Volume = 0.4, Lines = { "x.x.x...x...x...", "................" }, Bars = { 1, 2, 2, 2 } },
		},
	},
} :: { [string]: Sequencer.Song }

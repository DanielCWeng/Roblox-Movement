--[[
	Fake: fills ClientState and Vitals the way the modes and a fight would, so that every screen can be looked at and tested
	without either. The longest names a player can have and the longest texts the data files hold are in here on purpose.
]]

local Fake = {}

Fake.LongName = "Wolfeschlegelsteinhau" -- 20 letters is what Roblox allows; one more to be sure
Fake.UserIds = { 101, 102, 103, 104, 105, 106, 107, 108, 109 }

local function row(id, name, character, knockouts, falls, streak, rank, title, rating, place)
	return {
		UserId = id,
		Name = name,
		Character = character,
		Knockouts = knockouts,
		Falls = falls,
		Streak = streak,
		Rank = rank,
		Title = title,
		Rating = rating,
		Place = place,
	}
end

function Fake.players(ownId: number, ownName: string)
	return {
		row(ownId, ownName, "Gotham", 12, 7, 3, "Knight", "Handshake", 1048, "Town"),
		row(101, Fake.LongName, "Fischer", 31, 4, 12, "Grandmaster", "Looked Under the Table", 1914, "Town"),
		row(102, "knightowl", "Witty", 18, 9, 2, "Bishop", "Paper Crown", 1320, "Town"),
		row(103, "rook_fan", "Gotham", 9, 11, 0, "Pawn", "", 987, "Duel"),
		row(104, "a_player", "Magnus", 7, 7, 1, "Rook", "Half a Point Each", 1555, "Duel"),
		row(105, "Queenside_Quinn", "Niemann", 6, 3, 4, "Queen", "", 1240, "Training"),
		row(106, "tempo", "Hikaru", 2, 14, 0, "Pawn", "", 820, "Town"),
		row(107, "zwischenzug_zoe", "Hikaru", 1, 2, 0, "Knight", "", 1000, "Choosing"),
	}
end

function Fake.profile()
	return {
		Pawns = 1240,
		Xp = 5210,
		Level = 12,
		LevelXp = 260,
		LevelCost = 700,
		RankName = "Bishop",
		Knockouts = 212,
		Falls = 180,
		Assists = 40,
		BestStreak = 7,
		Duels = { Won = 9, Lost = 6, Drawn = 1, Rating = 1048 },
		Characters = {
			Gotham = { Knockouts = 140, Falls = 90, Deeds = {} },
			Witty = { Knockouts = 12, Falls = 20, Deeds = {} },
		},
		LastCharacter = "Gotham",
		Titles = { "PaperCrown", "Handshake" },
		Title = "PaperCrown",
		Owned = { "Think", "TitleSky", "KoStamp", "ColorsGotham", "TrailNotes" },
		Worn = { KnockoutEffect = "KoStamp", TitleColor = "TitleSky" },
		Wheel = { "Wave", "Bow", "Clap", "Handshake", "Think" },
		Settings = {},
		TutorialDone = true,
		Lessons = { Gotham = "Done" },
		Combos = { Gotham = 3 },
		FirstSteps = { "Combo", "Knockout", "Awaken", "Inside", "Another", "Strongest" },
		FirstWith = "Gotham",
	}
end

function Fake.newcomer()
	local profile = Fake.profile()
	profile.Knockouts, profile.Falls, profile.Characters = 0, 0, {}
	profile.Combos, profile.FirstSteps, profile.TutorialDone = {}, {}, false
	return profile
end

Fake.Tasks = {
	{ Id = "Knockouts", Text = "Get 10 K.O.s", Progress = 6, Goal = 10, Paid = false },
	{ Id = "Characters", Text = "Get a K.O. with 3 different characters", Progress = 3, Goal = 3, Paid = true },
	{ Id = "Express", Text = "Make the Rook Express hit an opponent", Progress = 0, Goal = 1, Paid = false },
}

function Fake.boards()
	local function board(top: number, step: number)
		local lines = {}
		for i = 1, 50 do
			lines[i] = {
				Name = if i == 2 then Fake.LongName else `player_{i * 37 % 100}`,
				Value = math.max(1, top - i * step),
			}
		end
		return lines
	end
	return { Knockouts = board(24310, 411), Streak = board(83, 1), Rating = board(2310, 17) }
end

-- First in the bay, with a partner in it.
function Fake.training()
	return {
		InBay = 1,
		Mine = true,
		Dummy = "Sparring",
		Difficulty = "Normal",
		Character = "Fischer",
		Options = { NoCooldowns = true },
	}
end

function Fake.knockout(now: number)
	return {
		By = 101,
		ByName = Fake.LongName,
		Move = "TheRook",
		Damage = 74,
		Left = 18,
		ReadyAt = now + 3,
		Moves = {
			{ Name = "THE ROOOOK! (thrown)", Damage = 28 },
			{ Name = "Punches", Damage = 24 },
			{ Name = "Counter-Gambit", Damage = 22 },
		},
		Tip = "You still had 8 s on your clock. Dash while you are knocked down to get up at once.",
	}
end

function Fake.duel(stage: string, now: number, more: { [string]: any }?)
	local duel = { Id = 1, Stage = stage, Opponent = 101, EndsAt = now + 60, Score = { 1, 0 } } :: any
	for name, value in more or {} do
		duel[name] = value
	end
	return duel
end

-- A fighter in the middle of things.
function Fake.vitals(real: any, change: { [string]: any }?)
	local vitals = table.clone(real)
	vitals.Alive = true
	vitals.Health = 64
	vitals.MaxHealth = 100
	vitals.Eval = 46
	vitals.EvalText = "+4.6"
	vitals.ClockSeconds = 7.4
	vitals.ClockText = "0:07.4"
	vitals.Guard = 0.35
	vitals.Slots = table.clone(real.Slots)
	if vitals.Slots[2] then
		vitals.Slots[2] = table.clone(vitals.Slots[2])
		vitals.Slots[2].ReadyIn = 4.2
	end
	vitals.Statuses = { { Id = "Slowed", SecondsLeft = 2 }, { Id = "Pinned", SecondsLeft = 1 } }
	for name, value in change or {} do
		vitals[name] = value
	end
	return vitals
end

return Fake

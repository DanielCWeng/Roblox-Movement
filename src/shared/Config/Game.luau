--!strict
--[[
	Game: everything around the fight: spawning, streaks, duels, levels, prices, saving. Described in docs/v3/GAME.md.
	Nothing here makes anybody stronger; what can be earned or bought is only for show.
]]

local Game = {}

Game.Server = { MaxPlayers = 20, PreferredPlayers = 16, PrivateMaxPlayers = 20 }

Game.Spawn = {
	SafeSeconds = 4, -- ends early when you attack
	RespawnSeconds = 3, -- while the K.O. card is shown; "Again" skips to it after MinSeconds
	MinSeconds = 1.2,
	MinEnemyDistance = 45,
	FirstCharacter = "Gotham",
	ChangeOutOfCombatSeconds = 5, -- changing character without a K.O. needs this long without a hit
}

-- Leaving inside this time after a hit counts as a K.O. for whoever hit you.
Game.CombatLogSeconds = 10

Game.Streaks = {
	CrownAt = 5, -- the paper crown; everybody sees where you are
	Announce = { 3, 5, 10, 15, 25 },
	BountyPer = 5, -- Pawns for ending a streak, per K.O. in it
	BountyMax = 100,
}

-- Rank by K.O.s, shown on the player list.
Game.Ranks = {
	{ Name = "Pawn", At = 0 },
	{ Name = "Knight", At = 50 },
	{ Name = "Bishop", At = 200 },
	{ Name = "Rook", At = 500 },
	{ Name = "Queen", At = 1000 },
	{ Name = "King", At = 2500 },
	{ Name = "Grandmaster", At = 10000 },
}

Game.Duel = {
	RequestSeconds = 15, -- to answer
	RequestCooldownSeconds = 8, -- before asking the same player again
	RequestRange = 25, -- for holding E next to somebody; the player list has no range
	BestOf = 3,
	RoundSeconds = 99,
	CountdownSeconds = 3,
	BetweenRoundsSeconds = 3,
	ResultSeconds = 12, -- to choose a rematch
	SafeSecondsAfter = 4,
	Boards = 4, -- more than this and a duel waits for a free board
	StartEval = 0, -- both start empty; Eval carries over between rounds
	SuddenDeathSeconds = 20, -- time ran out: both lose their whole health over this time, until one falls
	MaxRematches = 5,
	DrawnRoundsAreADraw = 2, -- both fell on the same tick this often
	Rating = { Start = 1000, Floor = 100, K = 32, KAfter = 16, KAfterGames = 30, SamePlayerPerDay = 3 },
}

Game.Xp = {
	Knockout = 50,
	Assist = 20,
	DuelWin = 120,
	DuelLoss = 40,
	Task = 150,
	SamePlayerFull = 5, -- K.O.s on the same player per 10 minutes that count fully; then a tenth
	LevelBase = 200, -- level n to n + 1 costs LevelBase + LevelStep * n
	LevelStep = 40,
}

Game.Pawns = {
	Knockout = 5,
	Assist = 2,
	DuelWin = 15,
	DuelLoss = 5,
	Task = 50,
	LevelUp = 100,
	FirstDay = 100,
	Secret = 200,
	Tutorial = 150,
}

-- Three a day, picked by the date, the same for everybody. Counted by the server.
Game.Tasks = {
	{ Id = "Knockouts", Text = "Score 10 K.O.s", Goal = 10 },
	{ Id = "Parries", Text = "Parry 8 attacks", Goal = 8 },
	{ Id = "Dodges", Text = "Perfect-dodge 5 attacks", Goal = 5 },
	{ Id = "Duels", Text = "Finish 3 duels", Goal = 3 },
	{ Id = "Assists", Text = "Get 6 assists", Goal = 6 },
	{ Id = "Characters", Text = "Score a K.O. with 3 characters", Goal = 3 },
	{ Id = "Strings", Text = "Land 20 full M1 strings", Goal = 20 },
	{ Id = "Awakenings", Text = "Awaken 4 times", Goal = 4 },
	{ Id = "Express", Text = "Send somebody into the Rook Express", Goal = 1 },
	{ Id = "Streak", Text = "Reach a streak of 4", Goal = 4 },
}
Game.TasksPerDay = 3

--[[
	The Pawn Shop sells the things in Config.Goods for Pawns, the currency you earn by playing. What costs Robux has no
	id until the owner makes the product; anything without an id simply isn't offered. No random boxes, ever.
]]
Game.Products = {
	PawnsSmall = { Id = nil :: number?, Pawns = 500 },
	PawnsMedium = { Id = nil :: number?, Pawns = 1500 },
	PawnsLarge = { Id = nil :: number?, Pawns = 4000 },
}
Game.Passes = {
	Supporter = { Id = nil :: number? }, -- a brass name plate and three title colours
	PrivateOptions = { Id = nil :: number? },
}

-- Roblox badges. Without an id the game still shows its own card and simply skips the Roblox one.
Game.Badges = {
	Welcome = { Id = nil :: number?, Name = "First Move", Task = "Join the game" },
	Tutorial = { Id = nil :: number?, Name = "Learned the Rules", Task = "Finish the lesson" },
	FirstKnockout = { Id = nil :: number?, Name = "Took a Piece", Task = "Score your first K.O." },
	FirstDuel = { Id = nil :: number?, Name = "Shook Hands", Task = "Win a duel" },
	Crown = { Id = nil :: number?, Name = "Paper Crown", Task = "Reach a streak of 5" },
	DoubleKingWalk = { Id = nil :: number?, Name = "Half a Point Each", Task = "Be part of a Double King Walk" },
	FullBoard = { Id = nil :: number?, Name = "All Six", Task = "Score a K.O. with every character" },
	Secrets = { Id = nil :: number?, Name = "Looked Under the Table", Task = "Find all five secrets" },
}

Game.Emotes = {
	WheelSlots = 8,
	CancelOnMove = true,
	CooldownSeconds = 1.5,
	CharacterUnlocks = { 0, 0, 10, 25 }, -- K.O.s with a character for each of its four own emotes
	JoinRange = 8,
}

-- Titles that belong to no character. Ranks are titles too, under their own names.
Game.Titles = {
	{ Id = "PaperCrown", Name = "Paper Crown", Task = "Reach a streak of 5" },
	{ Id = "Handshake", Name = "Handshake", Task = "Win a duel" },
	{ Id = "HalfPoint", Name = "Half a Point Each", Task = "Be part of a Double King Walk" },
	{ Id = "UnderTable", Name = "Looked Under the Table", Task = "Find all five secrets" },
}

-- Full-screen menus protect you, but not as a way out of a fight.
Game.MenuSafe = { AfterCombatSeconds = 5, MaxSeconds = 30 }

-- Hardly anybody here: partners walk round the Board until enough people have come.
Game.LonelyServer =
	{ FewerThan = 3, AfterSeconds = 20, Partners = { "Clockwork Bishop", "Clockwork Rook" }, LeaveAt = 4 }

Game.Tutorial = { OfferSeconds = 12, HelpAfterSeconds = 10, MaxSecondsPerStep = 40 }

Game.Data = {
	StoreName = "Players",
	Version = 1,
	LoadTimeoutSeconds = 20, -- after that you play with an empty profile that is never saved
	LeaderboardRefreshSeconds = 90,
	LeaderboardSize = 50,
}

-- What a new player starts with. MODES owns the shape; add fields, never rename them.
Game.NewProfile = {
	Pawns = 0,
	Xp = 0,
	Knockouts = 0,
	Falls = 0,
	Assists = 0,
	BestStreak = 0,
	Duels = { Won = 0, Lost = 0, Drawn = 0, Rating = 1000 },
	-- Deeds: progress towards each title, or the keys already counted.
	Characters = {} :: { [string]: { Knockouts: number, Falls: number, Deeds: { [string]: any } } },
	LastCharacter = "Gotham",
	Titles = {} :: { string }, -- earned, by id
	Title = "", -- worn
	Owned = {} :: { string },
	Worn = {} :: { [string]: string }, -- kind of goods to id; costume colours by "CostumeColors/<character>"
	Wheel = { "Wave", "Bow", "Clap", "Handshake" },
	Tasks = { Day = 0, Progress = {} :: { [string]: number }, Paid = {} :: { string } },
	Badges = {} :: { string },
	Secrets = {} :: { string },
	Settings = {} :: { [string]: any },
	TutorialDone = false,
}

Game.PrivateServer = {
	Options = {
		{ Id = "CooldownRate", Name = "Skill cooldowns", Choices = { 1, 1.5, 3 } :: { any } },
		{ Id = "EvalRate", Name = "Eval gain", Choices = { 1, 2, 5 } },
		{ Id = "Health", Name = "Health", Choices = { 1, 1.5, 2 } },
		{ Id = "Bots", Name = "Sparring partners", Choices = { 0, 2, 4, 6 } },
		{ Id = "Breakables", Name = "Things break", Choices = { true, false } :: { any } },
	},
	NoRewards = true, -- no XP, Pawns or rating in a private server with changed options
}

return Game

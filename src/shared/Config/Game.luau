--!strict
--[[
	Game: everything around the fight: spawning, streaks, duels, levels, prices, saving. Described in docs/v3/GAME.md.
	Nothing here makes anybody stronger; what can be earned or bought is only for show.
]]

local Game = {}

Game.Server = {
	MaxPlayers = 20,
	PreferredPlayers = 16,
	PrivateMaxPlayers = 20,
	ClosingSeconds = 10, -- the card "this server closes" before everybody has to leave
	-- Only a client that sends broken messages by the thousand is asked to leave; a bad connection never gets near this.
	KickAfterRefused = 1500, -- within RefusedWindowSeconds
	RefusedWindowSeconds = 10,
}

-- From joining to playing.
Game.Join = {
	WaitForProfileSeconds = 2, -- the first body waits this long for the saved character, then it comes without
	ReadyWithinSeconds = 15, -- a client that never says it is ready counts as ready
	TitleSeconds = 12, -- the first visit's title goes on by itself
}

Game.Introduction = {
	IsOn = true, -- off: after the title straight into the town, as whoever they would have been
	-- Marked in the first choice. By how clear their buttons are and by how a beginner does with them on the bench
	-- (tests/stress/mashing); why these: docs/v3/GAME.md, section 3.
	GoodToStart = { "Gotham", "Magnus", "Anna" },
}

Game.Spawn = {
	SafeSeconds = 4, -- ends early when you attack
	RespawnSeconds = 3, -- while the K.O. card is shown; "Again" skips to it after MinSeconds
	MinSeconds = 1.2,
	MinEnemyDistance = 70, -- the nearest spawn point that is this far from everybody else
	FirstCharacter = "Gotham", -- the body that waits while somebody new makes their choice
	PartnerStuds = 24, -- from the first partner: where somebody comes out of their first lesson
	ChangeOutOfCombatSeconds = 5, -- changing character without a K.O. needs this long without a hit
}

-- Leaving inside this time after a hit counts as a K.O. for whoever hit you.
Game.CombatLogSeconds = 10

-- The K.O. card and its one sentence (GAME.md, section 5).
Game.KnockoutCard = {
	Lines = 3, -- the moves that hurt most
	EscapeClock = 6, -- seconds on the clock from which not escaping is worth a word
	WhiffSeconds = 1.5, -- a big move that hit nothing this long before
	GuardBreakSeconds = 4,
	QuietAfterFalls = 50, -- with this character
	Punches = "Punches",
	-- What isn't a move of anybody, by the word the fight uses for it.
	Sources = {
		RookExpress = "The Rook Express",
		Pendulum = "The pendulum",
		Wall = "A wall",
		Zugzwang = "Zugzwang",
		Flagfall = "Running out of time",
		DoubleKingWalk = "Double King Walk",
		Reset = "Resetting your character",
		Subway = "The Bishop Line",
		OffTheMap = "Falling off the map",
		Left = "Leaving the game",
		Other = "Something on the map",
	} :: { [string]: string },
	Tips = {
		GuardBroken = "Your block broke because it was hit too often. Dash to the side before that happens.",
		FromBehind = "You were hit from behind. A block only protects your front, so turn around.",
		CantBlock = "You can't block {Move}. Dash away from it instead.",
		Escape = "You still had {Seconds} s on your clock. Dash while you are knocked down to get up at once.",
		Awakening = "Your awakening bar was full. Press {Awaken} to awaken next time.",
		Whiff = "Your {Move} missed, and your opponent used that moment to hit you.",
		TwoAttackers = "Two opponents hit you at once. In that case you can dash even while you are stunned.",
	},
}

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
	RequestHoldSeconds = 30, -- how long it waits unseen for somebody to finish their fight
	RequestRange = 12, -- studs, for holding E next to somebody; the player list has no range
	RequestHeldSeconds = 0.4, -- a shorter press joins an emote
	BestOf = 3,
	RoundSeconds = 99,
	CountdownSeconds = 3,
	AfterEntranceSeconds = 0.4, -- between the last picture of somebody's entrance and the first punch
	BetweenRoundsSeconds = 3,
	StandAgainSeconds = 0.35, -- a loser with something to say is back on their mark; so long until everybody has seen them arrive
	ResultSeconds = 12, -- to choose a rematch
	SafeSecondsAfter = 4,
	Boards = 4, -- more than this and a duel waits for a free board
	StartEval = 0, -- both start empty; Eval carries over between rounds
	SuddenDeathSeconds = 20, -- time ran out: both lose their whole health over this time, until one falls
	MaxRematches = 5,
	DrawnRoundsAreADraw = 2, -- both fell on the same tick this often
	CalmSeconds = 3, -- without a blow, before one is taken out of town to a board
	CurtainSeconds = 1.2, -- before the countdown: the board comes up, they bow
	SceneWaitSeconds = 12, -- a round's end waits at most this long for a finisher to play out
	WarnSeconds = 15, -- the last seconds of a round have their own music
	WaitGuessSeconds = 90, -- how long a duel is thought to go on for "Board free in about"
	AheadHealth = 60, -- "Totally Winning": lost after having been this far ahead
	GiantHealth = 40, -- "The Bigger They Are", "It Was Lost", "Part of the Trick": won after the other one had been this far ahead
	LastHealth = 10, -- "A Full Piece Down": won a round with less than this
	Rating = { Start = 1000, Floor = 100, K = 32, KAfter = 16, KAfterGames = 30, SamePlayerPerDay = 3 },
}

Game.Xp = {
	Knockout = 50,
	Assist = 20,
	Partner = 25, -- a partner made of clockwork; counts fully as often as the same player does
	DuelWin = 120,
	DuelLoss = 40,
	Task = 150,
	SamePlayerFull = 5, -- K.O.s on the same player per SamePlayerSeconds that count fully
	SamePlayerSeconds = 600,
	SamePlayerRest = 0.1, -- what the others are worth; they don't count towards the rank either
	LevelBase = 200, -- level n to n + 1 costs LevelBase + LevelStep * n
	LevelStep = 40,
}

Game.Pawns = {
	Knockout = 5,
	Assist = 2,
	Partner = 3,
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
	{ Id = "Knockouts", Text = "Get 10 K.O.s", Goal = 10 },
	{ Id = "Parries", Text = "Parry 8 attacks", Goal = 8 },
	{ Id = "Dodges", Text = "Dodge 5 attacks at the last moment", Goal = 5 },
	{ Id = "Duels", Text = "Finish 3 duels", Goal = 3 },
	{ Id = "Assists", Text = "Get 6 assists", Goal = 6 },
	{ Id = "Characters", Text = "Get a K.O. with 3 different characters", Goal = 3 },
	{ Id = "Strings", Text = "Land all 4 punches in a row 20 times", Goal = 20 },
	{ Id = "Awakenings", Text = "Awaken 4 times", Goal = 4 },
	{ Id = "Express", Text = "Knock an opponent in front of the Rook Express", Goal = 1 },
	{ Id = "Streak", Text = "Get 4 K.O.s without being knocked out", Goal = 4 },
}
Game.TasksPerDay = 3

--[[
	The first evening: something to go for from the first minute on, one after the other in the strip at the top. Each is
	done once and paid once, in any order. Today's tasks only show up when these are over. The words: Screens/Words.
]]
Game.FirstSteps = {
	{ Id = "Combo", Pawns = 50 }, -- the first combo of any character, on somebody who fights
	{ Id = "Knockout", Pawns = 50 },
	{ Id = "Awaken", Pawns = 50 },
	{ Id = "Inside", Pawns = 100 },
	{ Id = "Another", Pawns = 50 }, -- a K.O. with a second character
	{ Id = "Strongest", Pawns = 150 }, -- a K.O. against a partner on the last step of the ladder
}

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
	Tutorial = { Id = nil :: number?, Name = "Learned the Rules", Task = "Finish the tutorial" },
	FirstKnockout = { Id = nil :: number?, Name = "Took a Piece", Task = "Get your first K.O." },
	FirstDuel = { Id = nil :: number?, Name = "Shook Hands", Task = "Win a duel" },
	Crown = { Id = nil :: number?, Name = "Paper Crown", Task = "Get 5 K.O.s without being knocked out" },
	DoubleKingWalk = {
		Id = nil :: number?,
		Name = "Half a Point Each",
		Task = "Run into another Bored King while you both use King Walk",
	},
	FullBoard = { Id = nil :: number?, Name = "Everybody Once", Task = "Get a K.O. with every character" },
	Secrets = { Id = nil :: number?, Name = "Looked Under the Table", Task = "Find all nine secrets" },
}

Game.Emotes = {
	WheelSlots = 8,
	CancelOnMove = true,
	CooldownSeconds = 1.5,
	MoveStuds = 1.5, -- from here on it counts as walking away
	PeaceSeconds = 1, -- since the last blow
	-- Emotes somebody else can join: how many, and how many studs apart they stand. One stands opposite, more in a row.
	Joinable = {
		Handshake = { Others = 1, Apart = 3 },
		TrioBow = { Others = 3, Apart = 3.2 },
		KingShuffle = { Others = 1, Apart = 5.5 },
		GiftBox = { Others = 1, Apart = 4.5 },
		SignAutograph = { Others = 1, Apart = 4 },
	} :: { [string]: { Others: number, Apart: number } },
	CharacterLocks = { 10, 25 }, -- K.O.s with a character for the last two of its own emotes; the others are free
	JoinRange = 8,
}

-- Titles that belong to no character. Ranks are titles too, under their own names.
Game.Titles = {
	{ Id = "PaperCrown", Name = "Paper Crown", Task = "Get 5 K.O.s without being knocked out" },
	{ Id = "Handshake", Name = "Handshake", Task = "Win a duel" },
	{ Id = "HalfPoint", Name = "Half a Point Each", Task = "Run into another Bored King while you both use King Walk" },
	{ Id = "UnderTable", Name = "Looked Under the Table", Task = "Find all nine secrets" },
}

-- Full-screen menus protect you, but not as a way out of a fight.
Game.MenuSafe = { AfterCombatSeconds = 5, MaxSeconds = 30, AgainAfterSeconds = 20 }

-- Hardly anybody here: partners walk round the Board until enough people have come.
Game.LonelyServer = {
	FewerThan = 3,
	AfterSeconds = 3, -- nobody should stand on an empty board and wonder what this is
	LeaveAt = 4,
	-- Neither is who somebody new begins as: two alike in one fight are hard to tell apart.
	-- How strong they are depends on whom they fight: Modes/Ladder.
	Partners = {
		{ Name = "Clockwork Bishop", Character = "Fischer", At = { -30, 0 } },
		{ Name = "Clockwork Rook", Character = "Magnus", At = { 30, 0 } },
	},
}

-- The lesson (GAME.md, section 8). What happens in it: Core/LessonPlan. Everybody who learns has a board of their own.
Game.Tutorial = {
	Punches = 3, -- to begin with
	PauseSeconds = 1, -- between two steps: the praise
	OverSeconds = 2.4, -- the last line, before the town
	Tries = 2, -- that come to nothing; then a clockwork double shows it once
	ShowAfterSeconds = 14, -- for whoever doesn't try at all
	MaxSecondsPerStep = 14, -- after it has been shown; then it goes on all the same
	EarlySeconds = 0.22, -- a second press is asked for so long before its time: one has to see it first
	TrySeconds = 2.2, -- a move that has done nothing by then has missed
	ShowSeconds = 5, -- at most
	ShowComboSeconds = 10,
	PayShare = 0.5, -- of the steps somebody has done themselves; skipping through it is worth nothing
	OfferSeconds = 12, -- the one line about a character who is new to you
	WalkFromStuds = 24, -- the first step: from so far away one walks to the king
	WalkPastDegrees = 20, -- and looks so far past him at first
	WalkToStuds = 6,
	WalkSeconds = 30, -- whoever hasn't come by then is let through
	WaitForBoardSeconds = 3, -- for a slow line; then it begins all the same

	-- Where the king stands, in studs. A move that reaches further than CloseReach gets him at a share of its reach.
	CloseReach = 9,
	CloseStuds = 4.5,
	ReachShare = 0.5,
	FarStuds = 18,
	AgainSeconds = 1.5, -- so long a second press is asked for
	HurtShare = 0.5, -- health at the beginning of a step about healing
	HealBelow = 0.5, -- share of health at which learner and king are patched up
	LeastEval = 30, -- what R costs is always there
	MostEval = 60, -- and the awakening waits for its step
	King = {
		HopHeight = 5,
		OffStuds = 2.5, -- so far from where he belongs he hops back
		OffDegrees = 40, -- or so far out of the learner's picture
		AfterSeconds = 1, -- but not at once: they may be on their way
		StrikeEverySeconds = 2.6,
		StrikeStuds = 7,
		BusyEverySeconds = 0.5,
		RunSeconds = 1.6,
	},
	DoubleStuds = 4, -- beside the learner
	LowerEyeStuds = 2.5, -- the camera looks from further down: the fighters stand higher and the prompt has room below them
	AsideDegrees = 50, -- a try that missed while one looked further away from the king than this: "face the king"
}

--[[
	The first combo (Core/FirstCombo) is taught in the fights themselves: the next button lights up when it would land.
	With each character until it has been landed Times times, or for the first Fights that ended with a K.O., one way or the
	other. The setting "ComboHelp" switches it off.
]]
Game.Coach = {
	Times = 3,
	Fights = 10,
	EarlyFrames = 12, -- before a press comes out it may already be made: Feel.Buffer holds it
	StampDamage = 34, -- any combo that has done this much gets the big word
}

Game.Roster = { EverySeconds = 1 }
Game.Practice = {
	LookEverySeconds = 0.2, -- who stands in which bay
	BackSeconds = 0.6, -- after a domain the bay waits this long: on a slow line a player still reports from inside
	TidyAfterSeconds = 15, -- an empty bay goes back to what its sign says
	Options = { "NoCooldowns", "FullMeter", "EndlessAwakening" },
}

Game.Data = {
	StoreName = "Players",
	Version = 1,
	LoadTimeoutSeconds = 20, -- after that you play with an empty profile that is never saved
	LeaderboardRefreshSeconds = 90,
	LeaderboardWriteSeconds = 300,
	LeaderboardSize = 50,
	KeepReceipts = 100, -- the latest purchases, so that none is paid out twice
	SaveWaitSeconds = 15, -- a purchase waits this long to be really saved; otherwise Roblox asks again
}

-- What a new player starts with. It is saved: add fields, never rename them.
Game.NewProfile = {
	Version = 1,
	Visits = 0,
	LastDay = 0, -- UTC day of the last visit
	Pawns = 0,
	Xp = 0,
	Knockouts = 0,
	Falls = 0,
	Assists = 0,
	BestStreak = 0,
	Duels = { Won = 0, Lost = 0, Drawn = 0, Rating = 1000, Rated = 0 },
	RatedToday = { Day = 0, With = {} :: { [string]: number } }, -- rated duels against each user id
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
	FirstSteps = {} :: { string }, -- of Game.FirstSteps, by id
	FirstWith = "", -- the character of the first K.O.
	Combos = {} :: { [string]: number }, -- how often the first combo of a character has landed, up to Coach.Times
	Secrets = {} :: { string },
	Receipts = {} :: { string }, -- purchases that have been paid out; never sent to the client
	Settings = {} :: { [string]: any },
	TutorialDone = false, -- any lesson; it is paid once
	Lessons = {} :: { [string]: string }, -- by character: "Offered" or "Done"
}

Game.PrivateServer = {
	Options = {
		{ Id = "CooldownRate", Name = "Skill cooldowns", Choices = { 1, 1.5, 3 } :: { any } },
		{ Id = "EvalRate", Name = "How fast the awakening bar fills", Choices = { 1, 2, 5 } },
		{ Id = "Health", Name = "Health", Choices = { 1, 1.5, 2 } },
		{ Id = "Bots", Name = "Practice partners", Choices = { 0, 2, 4, 6 } },
		{ Id = "Breakables", Name = "Walls and objects can break", Choices = { true, false } :: { any } },
	},
	NoRewards = true, -- no XP, Pawns or rating in a private server with changed options
}

return Game

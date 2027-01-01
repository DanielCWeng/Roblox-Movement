--!strict
--[[
	Words: every sentence of the interface, in one place so that it can be translated. The names and hints of moves, goods,
	settings and characters are in their own data files. Which words we use and which never: docs/v3/GAME.md, section 12.
]]

local Words = {}

-- Everywhere
Words.Back = "Back"
Words.Close = "Close"
Words.Somebody = "Somebody"
Words.You = "you"
Words.NoAnswer = "No answer from the server. Try again."
Words.Keys = { Backspace = "Bksp", M1 = "M1" }
Words.KeysInTexts = { G = "Awaken", R = "Special" } :: { [string]: string } -- what the character files call them
Words.Pawns = "Pawns"
Words.Level = "Level"
Words.Seconds = "s"
Words.None = "Nothing here yet."
function Words.hiddenName(number: number): string
	return `Player {number}`
end

-- Loading and title
Words.Logo = { "Chess", "Shenanigans" }
Words.LoadingTips = {
	"Blocks only cover the front.",
	"A parry is a block pressed at the last moment.",
	"Down on the floor? A dash spends clock and gets you up.",
	"Hold jump on the last punch and they fly.",
	"A dash goes through one hit. Pick which.",
	"There is a second jump in the air. It can go another way than the first.",
	"When the tall bar is full, awaken. You hit harder and get new moves.",
	"Skills marked CAN'T BLOCK can still be jumped, dodged or interrupted.",
	"Healing starts when nobody has hit you for a while.",
	"Ending a long streak pays by the K.O.",
	"The Rook Express is a train. It does not stop for you.",
}
Words.Setting = "Setting up the board"
Words.PressAnything = "Press anything"
Words.TapAnywhere = "Tap anywhere"
function Words.welcomeBack(rank: string): string
	return `Welcome back, {rank}`
end

-- The first choice
Words.Introduction = {
	Title = "Who do you want to play first?",
	Later = "You learn them in a minute, and you can change whenever you like.",
	Good = "Good to start with",
	Begin = "Begin",
	JustPlay = "Play without a lesson",
	Easy = "Easy",
	Medium = "Medium",
	Hard = "Hard",
} :: { [string]: string }

-- HUD
Words.Today = "Today"
Words.DashUp = "up again"
Words.DashUpTouch = "Dash: up again"
Words.Burst = "break out"
Words.Awaken = "Set the board"
Words.Inside = "Pull them in"
Words.Hits = "hits"
Words.HoldToSkip = "Hold to skip"
Words.Tap = "tap"
Words.Refused = {
	Cooldown = "Not ready yet",
	Busy = "One thing at a time",
	Stunned = "You are stunned",
	Airborne = "Only on the ground",
	Meter = "The bar isn't full",
	NoTarget = "Nobody in your sights",
	Nothing = "Nothing to use it on",
	NotNow = "Not now",
	Locked = "Not here",
	Pinned = "Pinned: you can't dash",
	Zugzwang = "Zugzwang: any move costs you",
	Misfire = "Wrong button. That's the storm.",
	DomainUsed = "Once per board",
	DomainsFull = "Every board is taken",
	NobodyNear = "Nobody near",
	GotAway = "They got away",
	JustCameBack = "They have only just come out of one",
	FistsOnly = "Only fists in here",
	NoDomain = "This one has no inside",
	Missing = "Not on the board",
	Traded = "Traded off",
	Shuffled = "Resting",
	KingTooFar = "Your king is too far away",
	SisterDown = "Your sister has to get up first",
	InSaddle = "No block in the saddle",
	NotDown = "You are standing",
	Dead = "",
	Menu = "Close the menu first",
	Block = "Let go of the block first",
	NoTime = "Not enough on your clock",
	TooEarly = "Not yet",
	Unescapable = "No way out of this one",
} :: { [string]: string }
Words.Status = {
	Zugzwang = { Name = "Zugzwang", Hint = "Any move costs you. Stand still, or pay." },
	Pinned = { Name = "Pinned", Hint = "You can't dash." },
	Slowed = { Name = "Slowed", Hint = "Your feet are heavy." },
	Misfire = { Name = "Misfire", Hint = "Your next skill slips out of your hands." },
	Traded = { Name = "Traded", Hint = "One of your skills is off the board." },
	Shuffled = { Name = "Shuffled", Hint = "Your skills lie on each other's buttons. Look before you press." },
} :: { [string]: { Name: string, Hint: string } }

-- Touch
Words.Touch = {
	M1 = "Punch",
	Block = "Block",
	Dash = "Dash",
	Jump = "Jump",
	Lock = "Lock",
	Skill1 = "Skill 1",
	Skill2 = "Skill 2",
	Skill3 = "Skill 3",
	Skill4 = "Skill 4",
	Special = "Special",
	Awaken = "Awaken",
} :: { [string]: string }
Words.ThrowIt = "Throw it"
Words.MoveButtons = "Drag a button to where your thumb is."
Words.ButtonsBack = "All back"
Words.Done = "Done"

-- Announcements
function Words.streak(count: number): string
	return `Streak {count}`
end
function Words.streakOf(name: string): string
	return `{name} won't sit down`
end
Words.StreakMine = "Nobody has an answer"
function Words.crownOn(name: string): string
	return `{name} wears the crown`
end
Words.CrownMine = "The crown is yours"
Words.CrownFalls = "The crown is on the floor"
Words.CrownHint = "Take it off them for extra Pawns"
Words.Crown = "Crown"
Words.Takes = "takes"
Words.FinalScore = "fell on their own"

-- Toasts
Words.LevelUp = "Level"
Words.NewTitle = "New title"
Words.NewBadge = "Badge"
Words.Secret = "Secret"
function Words.secretOf(found: number, of: number): string
	return `{found} of {of} found`
end
Words.Secrets = {
	UnderTheTable = "Lost pieces",
	TowerWeights = "Dead weight",
	WrongRook = "J'adoube",
	ColdLight = "Now we can play",
	LastPage = "The last page",
	Promotion = "Pawn no more",
	MateInOne = "Back-rank mate",
	Stalemate = "Half a point each",
	Resigned = "Never resign",
} :: { [string]: string }
Words.Reasons = {
	Knockout = "K.O.",
	Partner = "Clockwork beaten",
	Assist = "Assist",
	DuelWin = "Duel won",
	DuelLoss = "Duel played",
	Task = "Task done",
	LevelUp = "Level up",
	FirstDay = "First game today",
	Secret = "Secret found",
	Tutorial = "Lesson finished",
	Bounty = "Streak ended",
	FirstStep = "First steps",
} :: { [string]: string }

-- The strip that says what to do now. {Button}: its key, or its name on touch. Now: once the bar is there.
Words.FirstSteps = {
	Combo = "Land one combo: press what lights up",
	Knockout = "Knock somebody out",
	Awaken = "Hit and get hit: fill the tall bar",
	Inside = "Awaken again and press {Awaken} twice",
	Another = "Win a fight as somebody else: {Characters}",
} :: { [string]: string }
Words.FirstStepsNow = {
	Awaken = "Your bar is full: press {Awaken}",
	Inside = "Stand close to somebody and press {Awaken}",
}
function Words.strongest(rung: number, of: number): string
	return if rung < of
		then `Beat clockwork {rung} of {of}. It gets stronger`
		else `Beat clockwork {of} of {of}, the strongest`
end
function Words.stepDone(pawns: number): string
	return `Done. +{pawns} Pawns`
end
function Words.getEven(name: string): string
	return `Get even with {name}`
end

-- The first combo: Screens/Coach over the health bar, and the word when one has landed
function Words.coachLine(nth: number, of: number): string
	return if nth <= 1 then "Your first combo" elseif nth >= of then "Once more" else `Again, {nth} of {of}`
end
function Words.coachWaits(seconds: number): string
	return `Combo back in {seconds}`
end
Words.ComboStamp = "Combo"
function Words.comboDamage(damage: string): string
	return `{damage} damage`
end
function Words.comboBeats(string: number): string
	return `Four punches do {string}`
end
Words.ComboLearnt = "You know it now"

-- When you knock somebody out
Words.KnockoutStamp = "K.O.!"
Words.EvenStamp = "Even!"

-- K.O. card
Words.KnockedOut = "K.O."
function Words.takenBy(name: string): string
	return `{name} got you`
end
function Words.leftWith(health: number, isClose: boolean): string
	return if isClose then `So close. They had {health} health left.` else `They had {health} health left.`
end
Words.Alone = "The board wins"
Words.WhatHurt = "What hurt"
Words.QueenGone = "The queen. I didn't need her."
-- What you say to that. Now and then it is your character's own line instead (Lines.Knockout).
Words.LastWords = {
	Words.QueenGone,
	"It was a sacrifice. I just don't know for what.",
	"I saw it. Right after I let go of the piece.",
	"In my head this was winning.",
	"Mouse slip. With my whole body.",
	"I had a plan. So did they.",
	"There was a mate in one. It wasn't mine.",
	"I know this position. I always lose it.",
	"Plenty of time left. No pieces, but plenty of time.",
	"I offer a draw. Hello?",
	"I'll find the right move tonight at three.",
}
Words.Again = "Again"
Words.GetEven = "Get even"
Words.Change = "Change"
Words.Watch = "Watch"

-- Signs and bubbles in the world
Words.Arbiter = { -- on the paper sign that comes out of the floor of the Playing Hall
	"SHH",
	"You touched it, you move it.",
	"Quiet. Somebody is losing.",
	"Hit the clock, not each other.",
	"Please resign more quietly.",
	"No clapping before move ten.",
	"That is not how a knight moves.",
	"First warning. Of very many.",
	"A draw? In this noise?",
	"Whose shoe is on my board?",
	"One hand. One move. One clock.",
}
Words.Viewers = { -- the chat of the streamer
	"!!",
	"forced",
	"ROOK?",
	"book move",
	"gg",
	"no way",
	"he saw it",
	"one more",
	"wait what",
	"GO GO GO",
	"sac it",
	"clean",
	"??",
	"best move",
	"I'm calm",
	"so close",
	"free queen",
	"it's a fork",
	"takes takes",
	"draw? NO",
	"flag them",
	"+9, sure",
	"I'm 400, hi",
	"pawn power",
	"undo undo",
	"mate in 27",
}
Words.Guesses = { -- in Guess the Rating
	"2400?",
	"1200",
	"300!!",
	"900, easy",
	"is this a 5?",
	"grandma: 1100",
	"higher!",
	"lower!!",
	"600",
	"my cat is 450",
	"no rating",
	"1850",
	"it's me",
}
Words.Comfort = { -- what the chat says to somebody who has his face in his hands
	"it's fine",
	"we saw it",
	"all of us",
	"clip saved",
	"rook was free",
	"both rooks",
	"love you coach",
	"do it again",
}
Words.Shouts = { -- single words that stand in the air over a hit
	Takes = { "takes", "takes", "TAKES!" },
	Premoved = "PREMOVED",
	Unmoved = { "No.", "Hm.", "No.", "Also no." }, -- while he walks through somebody's punches
}
Words.RookViewers = { "ROOOOK", "THE ROOK", "!!", "ROOK", "HE DID IT", "ROOOOOK", "again!" }

-- Menu
Words.Menu = {
	Fight = "Fight on",
	Players = "Players",
	Characters = "Characters",
	Moves = "Moves",
	Tasks = "Tasks",
	Titles = "Titles",
	Shop = "Shop",
	Boards = "Boards",
	Settings = "Settings",
	Lesson = "Lesson",
	PrivateServer = "My server",
	Emotes = "Emotes",
	Training = "Training",
}
Words.Pages = {
	Menu = "Menu",
	Players = "Players",
	Characters = "Characters",
	Moves = "Moves",
	Tasks = "Today's tasks",
	Titles = "Titles",
	Shop = "Pawn Shop",
	Boards = "Boards",
	Settings = "Settings",
	PrivateServer = "My server",
	Training = "Training bay",
	Emotes = "Emotes",
}

-- Characters and moves
Words.Fight = "Fight"
Words.Play = "Play this one"
Words.Playing = "You are playing this one"
function Words.waitForFight(seconds: number): string
	return `In a fight. {seconds} s`
end
Words.Difficulty = { "Very easy", "Easy to play", "Takes practice", "Hard to play", "Very hard" }
Words.ChangeCharacter = "Change character"
Words.PressToAwaken = "Awaken!"
Words.PressForDomain = "Domain!"
Words.PressForUltimate = "Finish!" -- for who has a last blow instead of a domain
Words.Stats = { Health = "Health", Speed = "Speed", Punches = "4 punches", Skills = "4 skills" }
Words.ChooseHint = "Changes at once. Your things stay yours."
Words.Domain = "Inside"
Words.FirstAwakening = "Set the board"
Words.Kits = { "Normal", "Awakened" }
Words.Passive = "Always on"
Words.PunchesName = "Punches"
Words.PunchesHint = "Four in a row. Hold jump on the last one to launch, or land it from the air to slam."
Words.SecondJump = {
	Name = "Second jump",
	Hint = "Jump again in the air, once each time you leave the floor. It ends a fall, and you can turn with it.",
}
Words.Look = "Look"
Words.OwnColors = "Own colours"
Words.PointAtMove = "Pick a move to see it."
Words.MovesTabs = { "Moves", "Combos", "Words", "Effects" }
Words.Combo = "Combo"
function Words.record(knockouts: string, falls: string): string
	return `{knockouts} K.O.s with them  ·  {falls} falls`
end
function Words.damage(amount: number): string
	return `{amount} damage`
end
function Words.cooldown(seconds: number): string
	return `{seconds} s`
end
Words.InTheAir = "In the air"
Words.PressAgain = "Press again"
Words.WithButton = "With"
Words.LastPunch = { Uppercut = "Hold jump", Downslam = "From the air" }

-- Players and duels
Words.Columns = { Rank = "Rank", Name = "Name", Knockouts = "K.O.s", Streak = "Streak", Rating = "Rating" }
Words.Duel = "Duel"
Words.MuteRequests = "Mute requests"
Words.Unmute = "Hear requests"
Words.DuelAsked = "Asked"
Words.WantsDuel = "wants a duel"
Words.ShakeHands = "Shake hands"
Words.NotNow = "Not now"
function Words.waitingFor(name: string): string
	return `Waiting for {name}`
end
Words.WaitForAnswer = "They have fifteen seconds."
Words.TakeBack = "Never mind"
Words.WaitForBoard = "Every board is taken. You're next."
Words.StartClocks = "Start the clocks."
function Words.round(number: number): string
	return `Round {number}`
end
Words.RoundWon = "Your round"
Words.RoundLost = "Their round"
Words.RoundDrawn = "Nobody's round"
Words.RoundsScore = "Rounds"
Words.SuddenDeath = "Flags are falling"
Words.Scores = { Won = "1-0", Lost = "0-1", Drawn = "½-½" } :: { [string]: string }
Words.Results = { Won = "You won", Lost = "They won", Drawn = "Half a point each" } :: { [string]: string }
Words.DuelRating = "Duel rating"
Words.NotRated = "Not rated"
Words.Rematch = "Rematch"
Words.RematchAsked = "They want another one"
Words.RematchWaiting = "Asked. Waiting for them."
Words.BackToTown = "Back to town"
Words.OnlyYou = "Only you here so far. Sparring partners are in the training bays."

-- Watching
Words.Watching = "Watching"
Words.Next = "Next"
Words.Previous = "Previous"
Words.BackIn = "Back in"

-- Training
Words.DummyDoes = "The dummy will"
Words.Partner = "Spar with a partner"
Words.StopPartner = "Send away"
Words.PartnerPlays = "Partner plays"
Words.ForMe = "For me"
Words.Show = "Show me"
Words.TrainingOptions = { NoCooldowns = "No cooldowns", FullMeter = "Full bar", EndlessAwakening = "Stay awakened" }
Words.TrainingShows = { Frames = "Frame bar", Hitboxes = "Hit areas", Numbers = "Numbers" }
Words.Together = "Practise together"
Words.TogetherNote = "Your hits don't count, theirs neither."
Words.LastTwo = { "you", "before" }
Words.FrameWords = { Startup = "wind-up", Active = "hits", Recovery = "recovery" }
function Words.frameGain(frames: number): string
	return if frames >= 0 then `Hit: free {frames} frames before them` else `Hit: free {-frames} frames after them`
end
Words.FramesEmpty = "Hit the dummy: your last two moves show up here."
Words.FramesNoHit = "It didn't hit anything."
Words.Lessons = "Learn it"
Words.TryIt = "Try it"
Words.Stop = "Stop"
Words.ComboDone = "That's the whole thing."
function Words.brokeAt(step: number, of: number): string
	return `Broke at {step} of {of}`
end
Words.NotYourBay = "Somebody was here first. They say what the dummy does; the rest is yours."
Words.DuelPartner = "Duel this partner"
Words.TogetherAsk = "Ask who else is in here"
Words.TogetherAsked = "Asked. Waiting for them."
Words.TogetherYes = "You practise together"

-- Lesson
Words.Learn = "Learn"
function Words.learn(name: string): string
	return `Learn {name}`
end
function Words.newTo(name: string): string
	return `{name} is new to you. Learn them in a minute?`
end
Words.ShowMe = "Show me"
Words.Skip = "Skip"
Words.SkipAll = "Skip all"
Words.YourTurn = "Your turn" -- over a partner who is out of breath
Words.StepDone = "That's it."
Words.StepGaveUp = "That comes with time."
Words.EndLesson = "End lesson"
Words.LessonFirst = "End the lesson first"
function Words.thatIs(name: string): string
	return `That's {name}.`
end
Words.LessonOver = "Now do it to somebody who hits back."
-- The steps about a move have their sentence in the character's data.
Words.LessonSteps = {
	Punch = "Punch the king three times.",
	Combo = "Stay close, and press what lights up.",
	Guard = "He hits back. Hold block, or dash away.",
	Awaken = "Your bar is full. Awaken.",
} :: { [string]: string }
Words.LessonHelp = {
	Punch = "Walk right up to him first.",
	Skill = "Look at the king and press what lights up.",
	Combo = "Keep walking at him, and don't wait between two blows.",
	Guard = "Look at him. A block doesn't cover your back.",
	Awaken = "It makes you stronger for a while.",
	Awakened = "Look at the king and press what lights up.",
} :: { [string]: string }
Words.LessonWatch = "Watch. Then it's your turn."
Words.LessonHow = {
	Hold = "Hold it down",
	Release = "Now let go",
	Again = "Press again",
	Two = "Two buttons, one right after the other",
}
function Words.firstThen(first: string, second: string): string
	return `First {first}, then {second}`
end

-- Tasks, titles, shop, boards
Words.TasksNote = "New ones every day, the same for everybody."
Words.TaskPaid = "Paid"
function Words.taskPays(pawns: number, xp: number): string
	return `{pawns} Pawns, {xp} XP`
end
Words.TitleNone = "No title"
Words.TitleWorn = "On your name plate"
Words.TitleWear = "Wear"
Words.TitleGroups = { Ranks = "Ranks", Deeds = "Deeds" }
function Words.atKnockouts(count: string): string
	return `{count} K.O.s`
end
Words.NextRank = "Next"
Words.ShopTabs = {
	{ Kind = "Emote", Name = "Emotes" },
	{ Kind = "CostumeColors", Name = "Costumes" },
	{ Kind = "KnockoutEffect", Name = "K.O.s" },
	{ Kind = "WalkTrail", Name = "Trails" },
	{ Kind = "TitleColor", Name = "Titles" },
}
Words.Buy = "Buy"
Words.Wear = "Wear"
Words.Task = "Task"
function Words.earnedBy(task: string): string
	return `Free. {task}`
end
Words.TakeOff = "Take off"
Words.Owned = "Yours"
Words.WornNow = "On"
Words.PutOnWheel = "Put on the wheel"
function Words.tooExpensive(missing: string): string
	return `{missing} more Pawns`
end
Words.Passes =
	{ Supporter = "Supporter: brass name plate", PrivateOptions = "All rules of my server" } :: { [string]: string }
Words.ShopNote = "Only looks. Nothing here hits harder."
Words.BoardTabs = { Knockouts = "K.O.s", Streak = "Best streak", Rating = "Duel rating" }
Words.BoardOrder = { "Knockouts", "Streak", "Rating" }
Words.BoardEmpty = "The board is still being chalked."

-- Emotes
Words.WheelHint = "Pick one"
Words.WheelEdit = "Change the wheel"
Words.WheelEditing = "Pick a square, then what goes on it."
Words.WheelEmpty = "Empty"
function Words.wheelPlace(name: string): string
	return `Pick a square for {name}.`
end
function Words.emoteNeeds(knockouts: number, character: string): string
	return if knockouts == 1 then `1 more K.O. with {character}` else `{knockouts} more K.O.s with {character}`
end

-- Somebody close by
Words.JoinIn = "Join in"
Words.HoldForDuel = "Hold: ask for a duel"

-- Settings
Words.SettingsPages = {
	{ Id = "Controls", Name = "Controls" },
	{ Id = "Picture", Name = "Picture" },
	{ Id = "Sound", Name = "Sound" },
	{ Id = "Others", Name = "Others" },
}
Words.SettingHints = {
	ShiftLock = "You walk sideways and look where the camera looks.",
	LockOnStun = "Off: a hit lets go of the lock.",
	HeadFollow = "How much the picture moves with your head.",
	Flashes = "Off keeps every flash dim.",
	Effects = "Less is faster on old phones.",
	Scenes = "Short: under 3 seconds. Off: your own view.",
	ColorBlind = "Orange and blue instead of red and green.",
	Streamer = "Everybody else becomes a number.",
	AimHelp = "Turns a punch a little towards who you look at.",
	AutoVault = "Low walls don't stop you.",
	OwnFace = "Your own hair and face on every character.",
} :: { [string]: string }
Words.Normal = "Back to normal"
Words.Edit = "Move them"
Words.PrivateNote = "With changed rules nobody earns anything here."
Words.On = "On"
Words.Off = "Off"
Words.None0 = "None"

-- Trouble
Words.Problems = {
	Profile = {
		Title = "Your things didn't load",
		Text = "You can play, but nothing will be saved this time. Leaving and joining again usually helps.",
		Button = "Play anyway",
	},
	Closing = {
		Title = "This table is closing",
		Text = "The server stops in a moment. Your things are saved. Join again and you are back in.",
		Button = "All right",
	},
	Lost = {
		Title = "The line went quiet",
		Text = "Nothing has come from the server for a while. If it doesn't come back, leave and join again.",
		Button = "Wait",
	},
} :: { [string]: { Title: string, Text: string, Button: string } }

return Words

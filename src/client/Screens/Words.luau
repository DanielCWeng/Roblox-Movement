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
Words.NoAnswer = "The server didn't answer. Please try again."
Words.Keys = { Backspace = "Bksp", M1 = "M1" }
-- What the character files call the buttons
Words.KeysInTexts = {
	["1"] = "Skill1",
	["2"] = "Skill2",
	["3"] = "Skill3",
	["4"] = "Skill4",
	G = "Awaken",
	R = "Special",
} :: { [string]: string }
Words.Pawns = "Pawns"
Words.Level = "Level"
Words.Seconds = "s"
Words.None = "There is nothing here yet."
function Words.hiddenName(number: number): string
	return `Player {number}`
end

-- Loading and title
Words.Logo = { "Chess", "Shenanigans" }
Words.LoadingTips = {
	"A block only protects your front, so turn towards the opponent who is hitting you.",
	"Start to block just before a punch hits you. That is a parry, and it stuns your opponent.",
	"If you are knocked down, press dash to get up at once. This uses up 6 seconds of your clock.",
	"Hold jump during your fourth punch to send your opponent up into the air.",
	"Dash to the side just before an attack hits you, and it will miss.",
	"You can jump a second time in the air. Use it to change direction or to get away.",
	"When your awakening bar is full, you can awaken. You hit harder and get new skills for a while.",
	"You can't block a skill that says CAN'T BLOCK, but you can dodge it or hit your opponent first.",
	"If nobody has hit you for 6 seconds, you slowly heal. Run away when you are low on health.",
	"You get extra Pawns for knocking out a player who is on a streak.",
	"Stay off the tracks when you hear the Rook Express. The train doesn't stop for anybody.",
}
Words.Setting = "Setting up the board"
Words.PressAnything = "Press any key to start"
Words.TapAnywhere = "Tap anywhere to start"
function Words.welcomeBack(rank: string): string
	return `Welcome back, {rank}!`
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
Words.DashUp = "get up"
Words.DashUpTouch = "Dash to get up"
Words.Burst = "break out"
Words.Hits = "hits"
Words.HoldToSkip = "Hold to skip"
Words.Tap = "tap"
Words.Refused = {
	Cooldown = "This skill isn't ready yet",
	Busy = "Finish your current move first",
	Stunned = "You can't do this while you are stunned",
	Airborne = "You have to stand on the ground",
	Meter = "Your awakening bar isn't full enough",
	NoTarget = "Look at an opponent first",
	Nothing = "There is nothing to use this on",
	NotNow = "You can't do this right now",
	Locked = "You can't use this here",
	Pinned = "You are pinned and can't dash",
	Zugzwang = "Zugzwang: this cost you health",
	Misfire = "Your skill failed",
	DomainUsed = "You can only open one domain per awakening",
	DomainsFull = "There are too many domains open right now",
	NobodyNear = "There is no opponent close to you",
	GotAway = "Your opponent got away",
	JustCameBack = "They have only just left another domain",
	FistsOnly = "You can only punch in here",
	NoDomain = "This character has no domain",
	Missing = "This isn't here right now",
	Traded = "Traded",
	Shuffled = "Locked",
	KingTooFar = "Your king is too far away",
	SisterDown = "Your sister has to get up first",
	InSaddle = "You can't block while you ride",
	NotDown = "You can only do this when you are knocked down",
	Dead = "",
	Menu = "Close the menu first",
	Block = "Stop blocking first",
	NoTime = "You don't have enough time on your clock",
	TooEarly = "You have to wait a moment",
	Unescapable = "You can't escape from this move",
} :: { [string]: string }
Words.Status = {
	Zugzwang = {
		Name = "Zugzwang",
		Hint = "You lose 10 health if you attack, dash or block now. Just walk until it is over.",
	},
	Pinned = { Name = "Pinned", Hint = "You can't dash, and you only walk at half speed." },
	Slowed = { Name = "Slowed", Hint = "You move 30% slower." },
	Misfire = {
		Name = "Misfire",
		Hint = "Your next skill will fail and go on a short cooldown. Use one you don't need.",
	},
	Traded = { Name = "Traded", Hint = "You can't use one of your skills for a few seconds." },
	Shuffled = {
		Name = "Shuffled",
		Hint = "Your four skills have changed places. Look at the buttons before you press one.",
	},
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
Words.MoveButtons = "Drag the buttons to where you want them."
Words.ButtonsBack = "Reset all"
Words.Done = "Done"

-- Announcements
function Words.streak(count: number): string
	return `{count} K.O. streak`
end
function Words.streakOf(name: string): string
	return `{name} can't be stopped`
end
Words.StreakMine = "Nobody can stop you"
function Words.crownOn(name: string): string
	return `{name} is wearing the crown`
end
Words.CrownMine = "You are wearing the crown"
Words.CrownFalls = "The crown has fallen"
Words.CrownHint = "Knock them out to get extra Pawns"
Words.Crown = "Crown"
Words.Takes = "takes"
Words.FinalScore = "knocked themselves out"

-- Toasts
Words.LevelUp = "Level"
Words.NewTitle = "New title"
Words.NewBadge = "New badge"
Words.Secret = "Secret found"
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
	Partner = "Practice partner beaten",
	Assist = "Assist",
	DuelWin = "Duel won",
	DuelLoss = "Duel played",
	Task = "Task done",
	LevelUp = "Level up",
	FirstDay = "First game of the day",
	Secret = "Secret found",
	Tutorial = "Tutorial finished",
	Bounty = "Streak ended",
	FirstStep = "First goal reached",
} :: { [string]: string }

-- The strip that says what to do now. {Button}: its key, or its name on touch. Now: once the bar is there.
Words.FirstSteps = {
	Combo = "Land one combo: press what lights up",
	Knockout = "Knock out an opponent",
	Awaken = "Fight to fill your awakening bar",
	Inside = "Awaken, then press {Awaken} again near an opponent",
	Another = "Press {Characters} and win a fight with a new character",
} :: { [string]: string }
Words.FirstStepsNow = {
	Awaken = "Your awakening bar is full. Press {Awaken} to awaken",
	Inside = "Get close to an opponent and press {Awaken} again",
}
function Words.strongest(rung: number, of: number): string
	return if rung < of then `Beat practice partner {rung} of {of}` else `Beat the strongest practice partner`
end
function Words.stepDone(pawns: number): string
	return `Well done! You got {pawns} Pawns`
end
function Words.getEven(name: string): string
	return `Get revenge on {name}`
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
	return `{name} knocked you out`
end
function Words.leftWith(health: number, isClose: boolean): string
	return if isClose then `That was close! They only had {health} health left.` else `They had {health} health left.`
end
Words.Alone = "You were knocked out"
Words.WhatHurt = "What hit you hardest"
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
Words.Again = "Fight again"
Words.GetEven = "Get revenge"
Words.Change = "Change character"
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
	Fight = "Keep fighting",
	Players = "Players",
	Characters = "Characters",
	Moves = "Moves",
	Tasks = "Tasks",
	Titles = "Titles",
	Shop = "Shop",
	Boards = "Boards",
	Settings = "Settings",
	Lesson = "Tutorial",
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
Words.Play = "Play this character"
Words.Playing = "You are playing this character"
function Words.waitForFight(seconds: number): string
	return `Wait {seconds} s`
end
Words.Difficulty = { "Very easy", "Easy to play", "Takes practice", "Hard to play", "Very hard" }
Words.ChangeCharacter = "Change character"
Words.PressToAwaken = "Awaken!"
Words.PressForDomain = "Domain!"
Words.PressForUltimate = "Finish!" -- for who has a last blow instead of a domain
Words.Stats = { Health = "Health", Speed = "Speed", Punches = "4 punches", Skills = "4 skills" }
Words.ChooseHint = "You change at once and keep everything you own."
Words.Domain = "Domain"
Words.Kits = { "Normal", "Awakened" }
Words.Passive = "Works all the time"
Words.PunchesName = "Punches"
Words.PunchesHint =
	"Punch up to four times in a row. Hold jump on the last punch to send your opponent into the air, or hit while you are falling to slam them to the floor and break their block."
Words.SecondJump = {
	Name = "Second jump",
	Hint = "Press jump again in the air to jump a second time. You can do this once before you land, and you can change direction.",
}
Words.Look = "Look"
Words.OwnColors = "Own colours"
Words.PointAtMove = "Choose a move to see what it does."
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
function Words.pressAgain(key: string): string
	return `Press {key} again`
end
function Words.pressDuring(key: string): string
	return `Press {key} during the move`
end
Words.LastPunch = { Uppercut = "Hold jump", Downslam = "While falling" }

-- Players and duels
Words.Columns = { Rank = "Rank", Name = "Name", Knockouts = "K.O.s", Streak = "Streak", Rating = "Rating" }
Words.Duel = "Duel"
Words.MuteRequests = "Block duel requests"
Words.Unmute = "Allow duel requests"
Words.DuelAsked = "Asked"
Words.WantsDuel = "wants to duel you"
Words.ShakeHands = "Accept"
Words.NotNow = "Not now"
function Words.waitingFor(name: string): string
	return `Waiting for {name}`
end
Words.WaitForAnswer = "They have 15 seconds to answer."
Words.TakeBack = "Cancel"
Words.WaitForBoard = "All boards are in use. Yours is the next one."
Words.StartClocks = "Start the clocks!"
function Words.round(number: number): string
	return `Round {number}`
end
Words.RoundWon = "You won the round"
Words.RoundLost = "You lost the round"
Words.RoundDrawn = "The round is a draw"
Words.RoundsScore = "Rounds"
Words.SuddenDeath = "Time is up! You both lose health"
Words.Scores = { Won = "1-0", Lost = "0-1", Drawn = "½-½" } :: { [string]: string }
Words.Results =
	{ Won = "You won the duel", Lost = "You lost the duel", Drawn = "The duel is a draw" } :: { [string]: string }
Words.DuelRating = "Duel rating"
Words.NotRated = "Not rated"
Words.Rematch = "Rematch"
Words.RematchAsked = "Your opponent wants a rematch"
Words.RematchWaiting = "Waiting for your opponent's answer"
Words.BackToTown = "Back to town"
Words.OnlyYou = "You are the only player here right now. You can fight practice partners in the training bays."

-- Watching
Words.Watching = "Watching"
Words.Next = "Next"
Words.Previous = "Previous"
Words.BackIn = "Stop watching"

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
Words.TasksNote = "Everybody gets the same new tasks every day."
Words.TaskPaid = "Done"
function Words.taskPays(pawns: number, xp: number): string
	return `{pawns} Pawns, {xp} XP`
end
Words.TitleNone = "No title"
Words.TitleWorn = "You are wearing this title"
Words.TitleWear = "Wear"
Words.TitleGroups = { Ranks = "Ranks", Deeds = "Challenges" }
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
	return `{task} to get this for free`
end
Words.TakeOff = "Take off"
Words.Owned = "Yours"
Words.WornNow = "Wearing"
Words.PutOnWheel = "Put on emote wheel"
function Words.tooExpensive(missing: string): string
	return `You need {missing} more Pawns`
end
Words.Passes =
	{ Supporter = "Supporter: get a brass name plate", PrivateOptions = "Change all rules of your server" } :: { [string]: string }
Words.ShopNote = "Everything here only changes how you look. It doesn't make you stronger."
Words.BoardTabs = { Knockouts = "K.O.s", Streak = "Best streak", Rating = "Duel rating" }
Words.BoardOrder = { "Knockouts", "Streak", "Rating" }
Words.BoardEmpty = "The list is still loading. Please come back in a moment."

-- Emotes
Words.WheelHint = "Choose an emote"
Words.WheelEdit = "Change your emotes"
Words.WheelEditing = "Choose a square, and then choose the emote you want to put there."
Words.WheelEmpty = "Empty"
function Words.wheelPlace(name: string): string
	return `Choose a square for {name}.`
end
function Words.emoteNeeds(knockouts: number, character: string): string
	return if knockouts == 1 then `Get 1 more K.O. with {character}` else `Get {knockouts} more K.O.s with {character}`
end

-- Somebody close by
Words.JoinIn = "Join in"
Words.HoldForDuel = "Hold to ask for a duel"

-- Settings
Words.SettingsPages = {
	{ Id = "Controls", Name = "Controls" },
	{ Id = "Picture", Name = "Picture" },
	{ Id = "Sound", Name = "Sound" },
	{ Id = "Others", Name = "Others" },
}
Words.SettingHints = {
	ShiftLock = "Your character always faces the same way as the camera.",
	LockOnStun = "If this is off, shift lock turns off when you are hit.",
	HeadFollow = "How much the camera moves when your character's head moves.",
	Flashes = "Turn this off to make all bright flashes weaker.",
	Effects = "Choose Low if the game is slow on your device.",
	Shuffles = "If this is off, your skills are locked for a moment instead.",
	Scenes = "Short scenes take less than 3 seconds. If you turn them off, the camera stays with you.",
	ColorBlind = "Uses orange and blue instead of red and green.",
	Streamer = "Shows other players as numbers instead of their names.",
	AimHelp = "Turns your punches a little towards the opponent you are looking at.",
	AutoVault = "You climb over low walls when you run into them.",
	OwnFace = "Every character has the hair and face of your own avatar.",
} :: { [string]: string }
Words.Normal = "Reset to normal"
Words.Edit = "Move the buttons"
Words.PrivateNote = "If you change a rule, nobody earns XP, Pawns or rating on this server."
Words.On = "On"
Words.Off = "Off"
Words.None0 = "None"

-- Trouble
Words.Problems = {
	Profile = {
		Title = "Your progress didn't load",
		Text = "You can play, but nothing you earn now will be saved. Leave the game and join again to fix this.",
		Button = "Play anyway",
	},
	Closing = {
		Title = "This server is closing",
		Text = "Your progress is saved. Join the game again to play on another server.",
		Button = "OK",
	},
	Lost = {
		Title = "Connection lost",
		Text = "The server hasn't answered for a while. If it doesn't come back, leave the game and join again.",
		Button = "Wait",
	},
} :: { [string]: { Title: string, Text: string, Button: string } }

return Words

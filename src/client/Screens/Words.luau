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
	Later = "We'll teach you how to play in about a minute. You can switch characters at any time.",
	Good = "Good for beginners",
	Begin = "Start",
	JustPlay = "Skip the tutorial",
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
	Combo = "Press the buttons that turn red to land a combo on an opponent",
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
function Words.coachLine(nth: number, of: number, touch: boolean): string
	local goal = if nth <= 1
		then "to land your first combo"
		elseif nth >= of then "to land the combo one last time"
		else `to land the combo again ({nth} of {of})`
	return if touch then `Tap the red buttons in order {goal}` else `Press these buttons in order {goal}`
end
function Words.coachWaits(seconds: number): string
	return `You can try the combo again in {seconds} s`
end
Words.ComboStamp = "Combo"
function Words.comboDamage(damage: string): string
	return `{damage} damage`
end
function Words.comboBeats(string: number): string
	return `Four punches only do {string} damage`
end
Words.ComboLearnt = "You've learned this combo"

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
Words.DummyDoes = "Choose what the dummy does"
Words.Partner = "Fight a practice partner"
Words.StopPartner = "Stop"
Words.PartnerPlays = "Your partner plays"
Words.ForMe = "Training options"
Words.Show = "Show on screen"
Words.TrainingOptions = {
	NoCooldowns = "My skills have no cooldowns",
	FullMeter = "My awakening bar is always full",
	EndlessAwakening = "My awakening never ends",
}
Words.TrainingShows = {
	Frames = "The timing of my last two moves",
	Hitboxes = "The area each move hits",
	Numbers = "Damage numbers",
}
Words.Together = "Practise with another player"
Words.TogetherNote = "You can't knock each other out."
Words.LastTwo = { "you", "before" }
Words.FrameWords = { Startup = "wind-up", Active = "hits", Recovery = "recovery" }
function Words.frameGain(frames: number): string
	return if frames >= 0
		then `If this hits, you can move {frames} frames before your opponent`
		else `If this hits, your opponent can move {-frames} frames before you`
end
Words.FramesEmpty = "Hit the dummy to see the timing of your last two moves here."
Words.FramesNoHit = "This move didn't hit anything."
Words.Lessons = "Tutorials"
Words.TryIt = "Practise it"
Words.Stop = "Stop"
Words.ComboDone = "Well done! You landed the whole combo."
function Words.brokeAt(step: number, of: number): string
	return `The combo ended at step {step} of {of}. Start again.`
end
Words.NotYourBay = "Another player was here first, so only they can choose what the dummy does."
Words.DuelPartner = "Start a duel with this partner"
Words.TogetherAsk = "Ask the other player to practise with you"
Words.TogetherAsked = "Waiting for the other player to accept"
Words.TogetherYes = "You are practising together"

-- The lesson. Every step: what to press, as "Press X to ...", and under it one line that says what it does or when to use it.
-- The line about a move is in the character's data. {press} and {key}: see Shared/LessonText
Words.Learn = "Learn"
function Words.learn(name: string): string
	return `Learn to play {name}`
end
function Words.newTo(name: string): string
	return `You haven't played {name} before. Do you want to learn how in about a minute?`
end
Words.ShowMe = "Yes, teach me"
Words.NotNowLesson = "No thanks"
Words.Skip = "Skip this step"
Words.SkipAll = "End the tutorial"
Words.YourTurn = "Your turn" -- over a partner who is out of breath
Words.EndLesson = "End the tutorial"
Words.LessonFirst = "End the tutorial first"
Words.Lesson = {
	Use = "{Press} {key} to use {move}",
	UseAgain = "{Press} {key} once more to use {move} again",
	Hold = "Hold {key} to use {move}",
	Release = "Let go of {key} now!",
	Again = "{Press} {key} again now!",
	After = "{Press} {first}, then {press} {key} to use {move}",
	AfterQuickly = "{Press} {first}, then quickly {press} {key} to use {move}",
	ComboTouch = "Tap each button when it turns red to land a combo",
	AfterTouch = "Tap each button when it turns red to use {move}",
	Watch = "Watch how it's done, then try it yourself.",
	GaveUp = "No problem, you can practise this later.",
	Over = "You've finished the tutorial!",
	Steps = {
		Combo = "Press these buttons in order to land a combo",
		Guard = "Hold {key} to block the king's punch",
		Awaken = "{Press} {key} to awaken",
	},
	Notes = {
		Punch = "Walk right up to him and hit him three times.",
		Combo = "Stay close to the king and don't pause between the buttons.",
		Guard = "Keep facing the king, because a block only protects your front.",
		Awaken = "Your awakening bar is full. You'll be stronger and have new moves for a while.",
	},
	Walk = {
		Mouse = {
			Say = "Use W A S D to walk to the king",
			Note = "Hold the right mouse button and move the mouse to look around.",
		},
		Gamepad = { Say = "Use the left stick to walk to the king", Note = "Use the right stick to look around." },
		Touch = {
			Say = "Drag the red stick to walk to the king",
			Note = "Drag anywhere on the right side of the screen to look around.",
		},
	},
	Punch = {
		Mouse = "Left click to punch the king",
		Gamepad = "Press {key} to punch the king",
		Touch = "Tap {key} to punch the king",
	},
	Praise = { "Nice!", "Great!", "Well done!", "Perfect!", "Good job!" },
	-- Why the last try came to nothing (server/Modes/LessonTry), and what to do about it
	Why = {
		Far = "You were too far away. Walk closer and {press} {key} again.",
		Aside = "You weren't facing the king. Look at him and {press} {key} again.",
		Missed = "You missed the king. Stay close to him and {press} {key} again.",
		Again = "You have to {press} {key} a second time when the prompt tells you to.",
		Early = "The king didn't hit you in time. {Press} {key} again just before he punches.",
		Back = "The king hit you from behind. Turn to face him and hold {key} again.",
		LetGo = "You let go too early. Hold {key} until the bar around it is full.",
		Late = "You waited too long between two buttons. Start the combo again.",
		Order = "You pressed the wrong button. Start the combo again.",
	},
}
function Words.lessonOver(name: string): string
	return `You know how to play {name} now. Good luck in your first real fight!`
end
function Words.studsAway(studs: number): string
	return `{studs} studs`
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

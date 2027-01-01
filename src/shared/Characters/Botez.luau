--!nonstrict
-- Botez: two sisters, one player. Who is out, and when they change. Design and lore: docs/v3/characters/botez.md
local Types = require("../Types")

return Types.character({
	Id = "Botez",
	Order = 9,
	Name = { Parody = "Queen Sisters", Real = "Botez Sisters" },
	Role = "Tag team",
	Tagline = "Oh no, my queen!",
	Plays = "Play two sisters and swap between them.",
	Difficulty = 4,
	Health = 100,
	Walk = 17,
	Sprint = 27,
	Colors = { Main = { 238, 84, 150 }, Accent = { 38, 186, 176 }, Ink = { 38, 24, 56 } },
	Meter = "Eval",
	SecondJump = {
		Name = "Leg Up",
		Hint = "Press jump again in the air and you step on your sister's hands. Nobody knows how she got there.",
	},
	Passive = {
		Name = "Tag Team",
		Hint = "You play two sisters, and each of them has her own skills. Press R to clap, and the other sister comes in. If you were punching, she goes on with the next punch.",
		Params = {
			-- Where the one who rests waits: shared/Core/Across.
			Sister = {
				Across = 7, -- studs behind whoever they are fighting: a punch reaches that far
				Sees = 26, -- studs from the one who is out to an enemy worth going round
				Beside = 6, -- nobody there: at her side
				Behind = 2.5,
				Speed = 30, -- studs per second
				Leash = 44, -- farther than this she is simply there again
			},
		},
	},
	M1 = {
		Hint = "The little sister boxes, fast and close. The big sister kicks, and her kicks reach a little farther.",
	},
	Styles = { -- who is out; the clap changes it
		Younger = {
			Name = "Little Sister",
			Slots = { "RoundOne", "TheDrop", "SoundCheck", "Gambit" },
			M1 = { Shape = { Kind = "Box", Size = { 7, 7, 7 }, Offset = { 0, 0, -4 } }, StartupAdd = -1, Guard = 9 },
		},
		Elder = {
			Name = "Big Sister",
			Slots = { "EveryCard", "TheBluff", "CardTrick", "Gambit" },
			M1 = { Shape = { Kind = "Box", Size = { 7, 7, 8.6 }, Offset = { 0, 0, -4.8 } }, Guard = 12 },
		},
	},
	Beside = "Elder",
	Slots = { "RoundOne", "TheDrop", "SoundCheck", "Gambit" },
	Special = "Clap",
	Awakening = {
		Name = "Both of Us",
		Hint = "Both sisters fight at once: you control one and the other helps you. Every time they hit in turns, a lamp lights up. When all eight are lit, hit with skill 1 or 2 for a last blow together.",
		Slots = { "BothSides", "CatchHer", "Remix", "DoubleGambit" },
		Special = "YourTurn",
		Opens = "Awakening",
		Params = {
			-- Each has a small bar of her own. A blow costs her bar all of it and their health this much, for the one who is steered
			-- and for the other one. The bench turns on this number: with 0.5 they won 12 of 14 awakened fights, with 0.75 11,
			-- with 0.9 36 of 50, with 1 4 of 18.
			SisterHealth = 32,
			SteeredPart = 0.95,
			SharedPart = 0.5,
			UpAgainSeconds = 6, -- the other one gets her up, unless she falls as well
			UpAgainShare = 0.6,
			StaggerFrames = 40, -- the one beside you, after a blow
			-- The one who isn't steered: one plain blow at a time, with a wind-up anybody can read.
			Alone = {
				EverySeconds = 2.6,
				WindUpFrames = 28,
				Sees = 34,
				ThrowsFrom = 14, -- the elder; closer than that she kicks
				Hit = { Damage = 3, Stun = 24, Stop = 3, Guard = 10, Shake = "Light" }, -- 4 won too much
				Reach = 7.5,
				CardSpeed = 95,
			},
			Turns = 8, -- lamps: one for each blow that comes from the other sister than the last
			TurnsDamage = 34,
			TurnsDown = 60,
			LastMoves = { "BothSides", "CatchHer", "RoundOne", "EveryCard" },
		},
	},
	Domain = {
		Id = "WeAreLive",
		Name = "We Are Live",
		Hint = "You are all in a live stream. Every 6 seconds the chat picks one of two new rules. One of them helps you and the other helps your opponents. Every hit brings votes for your side, so keep attacking.",
		Seconds = 24,
		Params = {
			OpenDamage = 8, -- the first wave of messages
			VoteSeconds = 6, -- a vote is open while the rule before it holds
			FloorRadius = 46,
			VotesPerHit = 30, -- of a hundred to begin with
			-- Left helps the sisters, right the guests. A draw goes left: it's their channel.
			Rules = {
				{ Left = "Encore", Right = "GuestStar" },
				{ Left = "FreezeDance", Right = "FastForward" },
				{ Left = "SpotOn", Right = "TeaBreak" },
			},
			Encore = { Damage = 1.25 }, -- the sisters' punches
			GuestStar = { Damage = 1.25 }, -- everything the guests do
			FreezeDance = { At = { 1.8, 4.2 }, WarnSeconds = 0.8, HoldSeconds = 0.6, Damage = 7, Studs = 2.5 },
			FastForward = { Speed = 1.3 }, -- the guests' feet
			SpotOn = { Radius = 8, Speed = 11, Damage = 1.3 }, -- hits on whoever stands in the light that goes after them
			TeaBreak = { PerSecond = 2 }, -- for the guests
		},
	},
	Lesson = {
		Awakened = "BothSides",
		Moves = {
			RoundOne = { Say = "You'll throw three quick punches and knock your opponent down." },
			TheDrop = { Say = "Stand close to your opponent. This slow blast goes through their block." },
			SoundCheck = { Say = "Three waves of sound will hit your opponent, even from far away." },
			Gambit = { Say = "You'll throw a queen. It is slow, but it is your hardest hit, so aim well." },
			Clap = { Say = "You'll swap places with your opponent, and your sister takes over.", Times = 2 },
			BothSides = { Say = "Both sisters will attack your opponent at once, one from each side." },
		},
	},
	Moves = {
		----------------------------------------------------------------------------------------
		-- The little sister: decks, bass, gloves
		----------------------------------------------------------------------------------------
		SoundCheck = {
			Name = "Sound Check",
			Does = "Three waves of sound",
			Hint = "Send three waves of sound forward, one after the other, up to 34 studs far. The last one pushes your opponent away. They can be blocked.",
			Kind = "SoundCheck",
			Startup = 16,
			Active = 34,
			Recovery = 12,
			Cooldown = 11,
			Hits = {
				{ Damage = 3, Stun = 30, Stop = 3, Guard = 10, Shake = "Light" },
				{ Damage = 3, At = 15, Stun = 30, Stop = 3, Guard = 10, Shake = "Light" },
				{
					Damage = 5,
					At = 30,
					Stun = 34,
					Stop = 6,
					Guard = 15,
					Push = { Distance = 6, Frames = 10 },
					Shake = "Medium",
				},
			},
			Family = "Projectile",
			Speed = { Startup = 0.5, Active = 0.45 },
			Params = { Speed = 78, Range = 34, Radius = 2.4 },
		},
		TheDrop = {
			Name = "The Drop",
			Does = "Slow blast around you",
			Hint = "After a short silence the bass throws everyone within 13 studs into the air. It is slow and can't be blocked. Your opponent can jump just before it or run away.",
			Kind = "TheDrop",
			Startup = 36,
			Active = 6,
			Recovery = 26,
			Cooldown = 18,
			Hit = {
				Damage = 13,
				Down = 58,
				Stop = 11,
				Launch = { Distance = 5, Height = 14 },
				Shape = { Kind = "Sphere", Radius = 13 },
				Blockable = false,
				Parryable = false,
				Shake = "Heavy",
			},
			Family = "Area",
			Speed = { Startup = 0.25, Active = 0 },
			Labels = { "CAN'T BLOCK", "JUMP IT" },
			Finisher = true,
			Params = { JumpGraceSeconds = 0.25 }, -- how long it waits for a jump that is still on its way here
		},
		RoundOne = {
			Name = "Round One",
			Does = "Three quick punches",
			Hint = "Slip under a punch and hit your opponent left, right and with a hook that knocks them down. It can be blocked.",
			Kind = "Strike",
			Startup = 14,
			Active = 24,
			Recovery = 15,
			Cooldown = 12,
			Hits = {
				{
					Damage = 3,
					Stun = 34,
					Stop = 3,
					Guard = 10,
					Shape = { Kind = "Box", Size = { 7, 7, 7.5 }, Offset = { 0, 0, -4 } },
				},
				{ Damage = 3, At = 9, Stun = 34, Stop = 3, Guard = 10 },
				{
					Damage = 6,
					At = 20,
					Down = 46,
					Stop = 9,
					Guard = 20,
					Launch = { Distance = 12, Height = 5 },
					Shake = "Medium",
				},
			},
			Motion = {
				-- To them, also from above, where a rush would go over their heads.
				{ Kind = "Zip", At = 6, Speed = 105, Distance = 14, Short = 3.4, Exit = 4, Level = true },
				{ Kind = "Step", At = 30, Frames = 5, Distance = 2.4 },
			},
			IFrames = { From = 3, To = 11 },
			Evasive = true,
			Finisher = true,
			Params = { Range = 20, AimDegrees = 40 },
		},
		----------------------------------------------------------------------------------------
		-- The big sister: cards, two signs, everything she has
		----------------------------------------------------------------------------------------
		CardTrick = {
			Name = "Card Trick",
			Does = "Cards that explode later",
			Hint = "Throw three cards that stick to what they hit and explode together a second later. Your opponent has to block at that moment. You can keep punching after a hit.",
			Kind = "CardTrick",
			Startup = 13,
			Active = 6,
			Recovery = 13,
			Cooldown = 11,
			Hit = { Damage = 1, Stun = 14, Stop = 1, Guard = 3, Shake = "Tiny" },
			Whole = 12, -- three that stick, and all three going off
			Family = "Projectile",
			Speed = { Startup = 0.8, Active = 0.7 },
			Labels = { "KEEPS M1" },
			Params = {
				Cards = 3,
				FanDegrees = 5,
				Speed = 125,
				Range = 60,
				Radius = 1.1,
				FuseSeconds = 1,
				MostStuck = 6,
				-- For each card that sits on somebody, all of them in one blow.
				PerCard = 3,
				Burst = { Damage = 3, Stun = 36, Stop = 7, Guard = 18, Shake = "Medium" },
				FloorRadius = 5.5, -- a card in the floor or a wall: whoever is this near
			},
		},
		TheBluff = {
			Name = "The Bluff",
			Does = "Slow hit, or a grab",
			Hint = "While your sign shows a tower, your opponent can block the blow. Press 2 again early to turn it into a horse, which grabs opponents who block. If they step up to you, the grab misses.",
			Kind = "TheBluff",
			Startup = 40,
			Active = 8,
			Recovery = 20,
			Cooldown = 15,
			Again = { Move = "BluffOther", From = 6, To = 18 },
			Hit = {
				Damage = 13,
				Down = 52,
				Stop = 10,
				Guard = 30,
				Launch = { Distance = 16, Height = 6 },
				Shape = { Kind = "Box", Size = { 8, 8, 9 }, Offset = { 0, 0, -4.5 } },
				Parryable = false,
				Shake = "Medium",
			},
			Speed = { Startup = 0.55, Active = 0.2, Recovery = 0.2 },
			Motion = { { Kind = "Rush", At = 34, Frames = 7, Distance = 10, Exit = 0, StopAtTarget = true } },
			Labels = { "WATCH THE SIGN" },
			Finisher = true,
			Params = {
				Range = 20,
				AimDegrees = 40,
				DecideAt = 18, -- the last frame on which the sign can still turn: 22 are left to answer it
				-- The horse: takes hold of whoever only stands or blocks.
				Horse = {
					Damage = 13,
					Down = 52,
					Stop = 9,
					Launch = { Distance = 14, Height = 8 },
					Shape = { Kind = "Box", Size = { 8, 8, 9 }, Offset = { 0, 0, -4.5 } },
					Blockable = false,
					Parryable = false,
					Shake = "Medium",
				},
				SteppedIn = 1.6, -- studs nearer after that frame, of their own will
				CaughtFrames = 54, -- she has been called: a free hit
			},
		},
		BluffOther = {
			Name = "The Bluff, turned",
			Hint = "The tower turns into a horse, and the blow becomes a grab that can't be blocked. Use it when your opponent is already blocking. If they step in close, it misses and you are open.",
			Kind = "TheBluff",
			Startup = 40,
			Active = 8,
			Recovery = 20,
		},
		EveryCard = {
			Name = "Everything",
			Does = "Throw all cards up close",
			Hint = "Step forward and throw two hands full of cards at the opponent right in front of you. They fly away from you and fall down. It can be blocked.",
			Kind = "Strike",
			Startup = 24,
			Active = 8,
			Recovery = 26,
			Cooldown = 16,
			Hit = {
				Damage = 14,
				Down = 54,
				Stop = 11,
				Guard = 35,
				Launch = { Distance = 18, Height = 6 },
				Shape = { Kind = "Box", Size = { 9, 8, 10 }, Offset = { 0, 0, -5 } },
				Shake = "Heavy",
			},
			Speed = { Startup = 0.3, Active = 0 },
			Motion = { { Kind = "Rush", At = 17, Frames = 8, Distance = 11, Exit = 0, StopAtTarget = true } },
			Finisher = true,
			Params = {
				Range = 18,
				AimDegrees = 40,
			},
		},
		----------------------------------------------------------------------------------------
		-- Both
		----------------------------------------------------------------------------------------
		Gambit = {
			Name = "The Gambit",
			Does = "Throw a giant queen",
			Hint = "Throw a queen that is bigger than you are. It is your hardest hit, but it is slow and can be blocked. If you miss, anybody can pick her up and throw her.",
			Kind = "Gambit",
			Startup = 34,
			Active = 2,
			Recovery = 28,
			Cooldown = 22,
			Hit = {
				Damage = 21,
				Down = 64,
				Stop = 13,
				Guard = 70,
				Launch = { Distance = 26, Height = 9 },
				Parryable = false,
				Shake = "Heavy",
			},
			Family = "Projectile",
			Speed = { Startup = 0.3, Active = 0, Recovery = 0.2 },
			Labels = { "COMES BACK" },
			Finisher = true,
			Params = {
				Speed = 74,
				Range = 110,
				Radius = 3,
				Gravity = 42,
				Lift = 5, -- degrees over where the camera looks
				LiesSeconds = 9,
				PickWithin = 9, -- studs
				PickHeldSeconds = 0.35,
				CarrySeconds = 5, -- then she is put down for good
				Back = {
					Damage = 16,
					Down = 56,
					Stop = 11,
					Guard = 50,
					Launch = { Distance = 20, Height = 8 },
					Shake = "Heavy",
				},
			},
		},
		Clap = {
			Name = "Clap",
			Does = "Swap places and change sister",
			Hint = "Look at an opponent and clap to swap places with them. Your other sister comes in at the same time. If nobody is in sight, only the sisters change.",
			Kind = "Clap",
			Startup = 4,
			Active = 6,
			Recovery = 3,
			Cooldown = 6,
			Speed = { Startup = 1, Active = 1, Recovery = 1 },
			Facing = { Startup = "Camera", Active = "Camera", Recovery = "Camera" },
			Params = {
				CutsInto = { "Hit" },
				ChangeFrames = 11, -- what it takes in all, close by; the routes in shared/Combos count with it
				Range = 40,
				AimDegrees = 22,
				-- From the clap until they change places: the farther, the longer they have to dodge out of the ring.
				Near = 12,
				NearFrames = 4,
				FarFrames = 34,
				AloneCooldown = 3, -- nobody in sight: only the sisters change
			},
		},
		----------------------------------------------------------------------------------------
		-- Awakened: both are out
		----------------------------------------------------------------------------------------
		BothSides = {
			Name = "From Both Sides",
			Does = "Attack from two sides at once",
			Tag = "Both Sides",
			Hint = "One sister attacks your opponent from the front and the other from behind. A block only covers one side, so your opponent has to get out of the middle.",
			Kind = "BothSides",
			Cut = true,
			Startup = 22,
			Active = 26,
			Recovery = 16,
			Cooldown = 13,
			Hits = {
				{ Damage = 4, Stun = 34, Stop = 4, Guard = 15, Shape = { Kind = "Sphere", Radius = 7 } },
				{ Damage = 4, Stun = 34, Stop = 4, Guard = 15 },
				{
					Damage = 7,
					Down = 52,
					Stop = 11,
					Guard = 30,
					Launch = { Distance = 8, Height = 12 },
					Shake = "Heavy",
				},
			},
			Facing = { Startup = "Target", Active = "Target" },
			Motion = { { Kind = "Rush", At = 14, Frames = 8, Distance = 24, Exit = 0, StopAtTarget = true } },
			Labels = { "TARGET" },
			Finisher = true,
			Params = { Range = 28, AimDegrees = 35, SecondAfter = 8, LastAfter = 12, Apart = 5 },
		},
		CatchHer = {
			Name = "Catch Her!",
			Does = "Throw your sister",
			Hint = "Throw your sister at your opponent. She lands right next to them, so both of you can keep punching. Your opponent can block her or step aside.",
			Kind = "CatchHer",
			Startup = 22,
			Active = 10,
			Recovery = 14,
			Cooldown = 12,
			Hit = { Damage = 11, Stun = 50, Stop = 9, Guard = 35, Shake = "Medium" },
			Family = "Projectile",
			Speed = { Startup = 0.3, Active = 0.3 },
			Labels = { "KEEPS M1" },
			Finisher = true,
			Params = { Speed = 92, Range = 66, Radius = 2.2, Gravity = 30, Lift = 4, Beside = 3 },
		},
		Remix = {
			Name = "Remix",
			Does = "Four rings to jump over",
			Hint = "Send four rings of sound over the floor, one every half second. They can't be blocked, so your opponent has to jump over each of them.",
			Kind = "Remix",
			Startup = 26,
			Active = 30,
			Recovery = 14,
			Cooldown = 17,
			Hit = {
				Damage = 4,
				Stun = 20,
				Stop = 4,
				Blockable = false,
				Parryable = false,
				Shake = "Medium",
			},
			Family = "Area",
			Speed = { Startup = 0.3, Active = 0.5 },
			Labels = { "CAN'T BLOCK", "JUMP IT" },
			Params = {
				Rings = 4,
				From = 3,
				To = 26, -- studs
				Frames = 26, -- a ring takes from there to there
				EverySeconds = 0.5,
				Thick = 2.4,
				JumpGraceSeconds = 0.25,
			},
		},
		DoubleGambit = {
			Name = "Double Gambit",
			Does = "Throw two giant queens",
			Hint = "Both of you throw a giant queen, one after the other and from two places. They can be blocked. If a queen misses, anybody can pick her up and throw her.",
			Kind = "DoubleGambit",
			Startup = 34,
			Active = 26,
			Recovery = 22,
			Cooldown = 19,
			Hits = {
				{
					Damage = 15,
					Down = 60,
					Stop = 11,
					Guard = 50,
					Launch = { Distance = 12, Height = 8 },
					Parryable = false,
					Shake = "Heavy",
				},
				{
					Damage = 15,
					Down = 60,
					Stop = 12,
					Guard = 50,
					Launch = { Distance = 24, Height = 9 },
					Grounded = true,
					Parryable = false,
					Shake = "Heavy",
				},
			},
			Family = "Projectile",
			Speed = { Startup = 0.3, Active = 0, Recovery = 0.2 },
			Labels = { "COMES BACK" },
			Finisher = true,
			Params = { SecondAfter = 24, AimDegrees = 40 }, -- the queens themselves are those of the Gambit
		},
		YourTurn = {
			Name = "Your Turn",
			Does = "Swap places and change sister",
			Hint = "Look at an opponent and clap. You now control the other sister, and she stands where your opponent was. If nobody is in sight, you only change sisters.",
			Kind = "Clap",
			Startup = 4,
			Active = 6,
			Recovery = 3,
			Cooldown = 4,
			Speed = { Startup = 1, Active = 1, Recovery = 1 },
			Facing = { Startup = "Camera", Active = "Camera", Recovery = "Camera" },
			Params = {
				CutsInto = { "Hit" },
				ChangeFrames = 11, -- what it takes in all, close by; the routes in shared/Combos count with it
				Range = 40,
				AimDegrees = 22,
				-- From the clap until they change places: the farther, the longer they have to dodge out of the ring.
				Near = 12,
				NearFrames = 4,
				FarFrames = 34,
				AloneCooldown = 2, -- nobody in sight: only the sisters change
			},
		},
		Domain = {
			Name = "We Are Live",
			Hint = "Press G again while you are awakened and an opponent is close to you.",
			Kind = "Domain",
			Startup = 75,
			Active = 1,
			Recovery = 0,
		},
	},
	Scenes = {
		Domain = {
			Full = 8.55,
			Short = 2.85,
			WindUp = 1.25,
			Marks = { Swap = 1.25, Rule = 6.3, Return = 7.85 },
			ShortMarks = { Swap = 1.25, Rule = 2.4, Return = 2.45 },
		},
		Awakening = { Full = 4.7, Short = 2.7, Marks = {}, ShortMarks = {} },
		Finisher = { Full = 5, Short = 2.7, Marks = { Hit = 3.2 }, ShortMarks = { Hit = 1.4 } },
		InTurns = { Full = 4.9, Short = 2.8, Marks = { Hit = 3.3 }, ShortMarks = { Hit = 1.65 } },
		Strike = { Full = 1.45, Cut = true, Marks = {}, ShortMarks = {} },
		Answer = { Full = 1.35, Cut = true, Marks = {}, ShortMarks = {} },
		LastHit = { Full = 1.5, Cut = true, Marks = {}, ShortMarks = {} },
		Entrance = { Full = 1.6, Cut = true, Marks = {}, ShortMarks = {} },
		Victory = { Full = 1.6, Cut = true, Marks = {}, ShortMarks = {} },
		Defeat = { Full = 3.15, Cut = true, Skit = true, Marks = {}, ShortMarks = {} },
	},
	Lines = {
		Awakening = "Fine. Both of us.",
		DomainOpen = "Hi chat!",
		QueenMissed = "Oh no. My queen.",
		QueenHit = "That was on purpose!",
		QueenBack = "Hey! That's ours!",
		TheDrop = "Wait for it...",
		BluffCalled = "Okay, that was obvious.",
		BluffLied = "You believed the sign?",
		CatchHer = "Catch!",
		BothSides = "Left. No, my left!",
		SisterDown = "Get up, get up!",
		SisterUp = "Told you I had this.",
		TurnsReady = "Perfect turns.",
		InTurns = "Mine! Yours! Mine!",
		Finisher = "Has anybody seen our queen?",
		Win = "I did that. No, I did.",
		Knockout = "That was her idea.",
	},
	Meets = {
		Gotham = "He talks more than both of us.",
		Hikaru = "Two against one. Still not fair to us.",
		Magnus = "Is he asleep? Clap once.",
		Witty = "You give knights away? Watch this.",
		Fischer = "One chair. There are two of us.",
		Niemann = "Nice entrance. We have a bigger one.",
		Polgar = "She never lost hers on purpose.",
		Gukesh = "He hasn't blinked. Clap again.",
		Botez = "There can't be four of us.",
		Tal = "He gives his queen away on purpose? Show-off.",
		Anna = "Who's driving? You or the cow?",
		Pigeon = "At least it doesn't blame its sister.",
	},
	Emotes = {
		{ Id = "WhoseFault", Name = "Your Fault", Hint = "Each sister points at the other one and says it was her." },
		{
			Id = "GlovesOn",
			Name = "Gloves On",
			Hint = "You put on your gloves, because round two has already started.",
		},
		{ Id = "HighFive", Name = "High Five", Hint = "The sisters need three tries to hit each other's hand." },
		{
			Id = "SearchParty",
			Name = "Lost Queen",
			Hint = "You look for your queen. She was huge, so she must be here.",
		},
	},
	Titles = {
		{ Id = "OhNoMyQueen", Name = "Oh No. My Queen.", Task = "Miss with The Gambit 50 times", Goal = 50 },
		{
			Id = "TradingPlaces",
			Name = "Trading Places",
			Task = "Swap places with an opponent 100 times",
			Goal = 100,
		},
		{
			Id = "NobodySaw",
			Name = "Nobody Saw It Coming",
			Task = "Turn The Bluff into a horse and land it 30 times",
			Goal = 30,
		},
		{
			Id = "PerfectTurns",
			Name = "Perfect Turns",
			Task = "Light all eight lamps and land the last blow",
			Goal = 1,
		},
	},
	Sparring = {
		Range = 5,
		Openers = { "SoundCheck", "RoundOne", "CardTrick" },
		Punishes = { "RoundOne", "TheDrop", "EveryCard", "Gambit" },
		Finishers = { "RoundOne", "Gambit", "EveryCard" },
	},
})

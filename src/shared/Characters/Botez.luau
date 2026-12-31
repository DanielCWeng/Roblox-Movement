--!nonstrict
-- Botez: two sisters, one player. Who is out, and when they change. Design and lore: docs/v3/characters/botez.md
local Types = require("../Types")

return Types.character({
	Id = "Botez",
	Order = 9,
	Name = { Parody = "Queen Sisters", Real = "Botez Sisters" },
	Role = "Tag team",
	Tagline = "Oh no. My queen.",
	Plays = "Two sisters. A clap swaps places.",
	Difficulty = 4,
	Health = 100,
	Walk = 17,
	Sprint = 27,
	Colors = { Main = { 238, 84, 150 }, Accent = { 38, 186, 176 }, Ink = { 38, 24, 56 } },
	Meter = "Eval",
	SecondJump = {
		Name = "Leg Up",
		Hint = "Jump again in the air: the other one is already under her foot. Ask her how.",
	},
	Passive = {
		Name = "On the Beat",
		Hint = "A ring closes twice a second. What the little sister lands as it shuts is a quarter harder. A clap starts it anew.",
		Params = {
			BeatSeconds = 0.5,
			WindowFrames = 5, -- before and after the beat
			Share = 0.25, -- more damage on it
			MostExtra = 3,
			StunFrames = 6, -- and so much longer
			Moves = { "SoundCheck", "RoundOne" }, -- besides her punches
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
	M1 = { Hint = "The little one boxes, close and quick. The big one kicks, a step farther out." },
	Styles = { -- who is out; the clap changes it
		Younger = {
			Name = "Little Sis",
			Slots = { "SoundCheck", "TheDrop", "RoundOne", "Gambit" },
			M1 = { Shape = { Kind = "Box", Size = { 7, 7, 7 }, Offset = { 0, 0, -4 } }, StartupAdd = -1, Guard = 9 },
		},
		Elder = {
			Name = "Big Sis",
			Slots = { "CardTrick", "TheBluff", "EveryCard", "Gambit" },
			M1 = { Shape = { Kind = "Box", Size = { 7, 7, 8.6 }, Offset = { 0, 0, -4.8 } }, Guard = 12 },
		},
	},
	Beside = "Elder",
	Slots = { "SoundCheck", "TheDrop", "RoundOne", "Gambit" },
	Special = "Clap",
	Awakening = {
		Name = "Both of Us",
		Hint = "Both are out: you steer one, the other fights along. R changes which. Take turns hitting and all lamps light up.",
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
				Hit = { Damage = 3, Stun = 24, Stop = 3, Guard = 10, KeepsString = true, Shake = "Light" }, -- 4 won too much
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
		Hint = "A stream, with you in it. The chat votes between two rules, for everybody. Every hit is a vote for your side.",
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
	Moves = {
		----------------------------------------------------------------------------------------
		-- The little sister: decks, bass, gloves
		----------------------------------------------------------------------------------------
		SoundCheck = {
			Name = "Sound Check",
			Does = "Three waves of sound",
			Hint = "Three waves out of the decks, in rhythm. The last one pushes.",
			Kind = "SoundCheck",
			Startup = 16,
			Active = 34,
			Recovery = 12,
			Cooldown = 11,
			Hits = {
				{ Damage = 3, Stun = 30, Stop = 3, Guard = 10, KeepsString = true, Shake = "Light" },
				{ Damage = 3, At = 15, Stun = 30, Stop = 3, Guard = 10, KeepsString = true, Shake = "Light" },
				{
					Damage = 5,
					At = 30,
					Stun = 34,
					Stop = 6,
					Guard = 15,
					Push = { Distance = 6, Frames = 10 },
					KeepsString = true,
					Shake = "Medium",
				},
			},
			Family = "Projectile",
			Speed = { Startup = 0.5, Active = 0.45 },
			Params = { Speed = 78, Range = 34, Radius = 2.4 },
		},
		TheDrop = {
			Name = "The Drop",
			Does = "Big slow blast around her",
			Hint = "Everything goes quiet. Then the bass lifts everybody near her off the floor. Be in the air already.",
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
			Hint = "Slips under a punch, then left, right, hook. She has really been in that ring.",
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
			Does = "Cards that go off later",
			Hint = "Three cards that stick to whatever they hit, and go off together on the beat after next. Block then.",
			Kind = "CardTrick",
			Startup = 13,
			Active = 6,
			Recovery = 13,
			Cooldown = 11,
			Hit = { Damage = 1, Stun = 14, Stop = 1, Guard = 3, KeepsString = true, Shake = "Tiny" },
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
				Beats = 2, -- until they go off
				MostStuck = 6,
				-- For each card that sits on somebody, all of them in one blow.
				PerCard = 3,
				Burst = { Damage = 3, Stun = 36, Stop = 7, Guard = 18, KeepsString = true, Shake = "Medium" },
				FloorRadius = 5.5, -- a card in the floor or a wall: whoever is this near
			},
		},
		TheBluff = {
			Name = "The Bluff",
			Does = "Fake: high or low",
			Hint = "A sign goes up. Tower: block it. Horse (pull back for it): step in. Press again and she plays the other one.",
			Kind = "TheBluff",
			Startup = 40,
			Active = 8,
			Recovery = 20,
			Cooldown = 15,
			Again = { Move = "BluffOther", From = 6, To = 32 },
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
			Labels = { "TWO SIGNS" },
			Finisher = true,
			Params = {
				Range = 20,
				AimDegrees = 40,
				DecideAt = 32, -- the frame after which it is what it is
				TellFrames = 12, -- bluffing, the corner of her mouth gives it away for so long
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
				PullsBack = 0.4, -- of the stick, away from where she looks: the horse
			},
		},
		BluffOther = {
			Name = "The Bluff (the other one)",
			Hint = "What she plays isn't what the sign says. Look at her face, not at the sign.",
			Kind = "TheBluff",
			Startup = 40,
			Active = 8,
			Recovery = 20,
		},
		EveryCard = {
			Name = "Everything",
			Does = "All cards at once, close",
			Hint = "Both hands full, thrown at once. The less health she has, the harder it is, but that only once until you fall.",
			Kind = "EveryCard",
			Startup = 24,
			Active = 8,
			Recovery = 26,
			Cooldown = 16,
			Hit = {
				Damage = 9,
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
				Most = 13, -- more damage, at FullAt of her health or less
				FullAt = 0.25,
			},
		},
		----------------------------------------------------------------------------------------
		-- Both
		----------------------------------------------------------------------------------------
		Gambit = {
			Name = "The Gambit",
			Does = "Thrown queen, very hard",
			Hint = "They throw the queen, bigger than they are. Nothing hits harder. Miss, and anybody can throw her back.",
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
			Does = "Swap places with them",
			Hint = "One clap and the sisters change places. Keep it held and you change places with them instead.",
			Kind = "Clap",
			Startup = 4,
			Active = 9,
			Recovery = 3,
			Cooldown = 5,
			Speed = { Startup = 1, Active = 1, Recovery = 1 },
			Facing = { Startup = "Camera", Active = "Camera", Recovery = "Camera" },
			Labels = { "HOLD" },
			Params = {
				CutsInto = { "Hit" },
				Held = "ClapOther",
				HoldFrames = 9, -- let go before this and it is only the sisters
				ChangeFrames = 10, -- what a quick tap takes in all; the routes in shared/Combos count with it
				InTimeCooldown = 2.5, -- clapped as the ring shut
				Range = 40,
				AimDegrees = 22,
			},
		},
		ClapOther = {
			Name = "Clap (with them)",
			Hint = "A ring under both of you first, then you stand where they stood. A dodge at the right moment stays put.",
			Kind = "ClapOther",
			Startup = 34,
			Active = 2,
			Recovery = 9,
			Speed = { Startup = 0.5, Active = 0.5 },
			Facing = { Startup = "Target", Active = "Target", Recovery = "Target" },
			Params = { Range = 46, AimDegrees = 40, Cooldown = 12 },
		},
		----------------------------------------------------------------------------------------
		-- Awakened: both are out
		----------------------------------------------------------------------------------------
		BothSides = {
			Name = "From Both Sides",
			Does = "Both sisters at once",
			Tag = "Both Sides",
			Hint = "One from the front, one from behind, and both arrive at once. A block only helps on one side: get out.",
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
			Does = "Throws her sister",
			Hint = "Throws her sister at them. She lands on her feet, and right beside them. Block it, or step aside.",
			Kind = "CatchHer",
			Startup = 22,
			Active = 10,
			Recovery = 14,
			Cooldown = 12,
			Hit = { Damage = 11, Stun = 50, Stop = 9, Guard = 35, KeepsString = true, Shake = "Medium" },
			Family = "Projectile",
			Speed = { Startup = 0.3, Active = 0.3 },
			Labels = { "KEEPS M1" },
			Finisher = true,
			Params = { Speed = 92, Range = 66, Radius = 2.2, Gravity = 30, Lift = 4, Beside = 3 },
		},
		Remix = {
			Name = "Remix",
			Does = "Four rings, jump them",
			Hint = "Four beats, four rings of sound over the floor, with cards riding on them. Jump every one.",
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
				KeepsString = true,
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
				Thick = 2.4,
				JumpGraceSeconds = 0.25,
			},
		},
		DoubleGambit = {
			Name = "Double Gambit",
			Does = "Two thrown queens",
			Hint = "A queen each, one after the other and from two places. If both miss, both can come back.",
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
			Does = "Swap places with them",
			Hint = "Now you are the other one. Held, you change places with them.",
			Kind = "Clap",
			Startup = 4,
			Active = 9,
			Recovery = 3,
			Cooldown = 2.4,
			Speed = { Startup = 1, Active = 1, Recovery = 1 },
			Facing = { Startup = "Camera", Active = "Camera", Recovery = "Camera" },
			Labels = { "HOLD" },
			Params = {
				CutsInto = { "Hit" },
				Held = "ClapOther",
				HoldFrames = 9,
				ChangeFrames = 10,
				InTimeCooldown = 1.2,
				Range = 40,
				AimDegrees = 22,
			},
		},
		Domain = {
			Name = "We Are Live",
			Hint = "Awakened, press G again.",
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
		EveryCard = "Everything I have!",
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
		{ Id = "WhoseFault", Name = "Your Fault", Hint = "It was her. It was her." },
		{ Id = "GlovesOn", Name = "Gloves On", Hint = "Round two. The bell has already gone." },
		{ Id = "HighFive", Name = "High Five", Hint = "On the third try." },
		{ Id = "SearchParty", Name = "Lost Queen", Hint = "She must be here somewhere. She was huge." },
	},
	Titles = {
		{ Id = "OhNoMyQueen", Name = "Oh No. My Queen.", Task = "Miss with The Gambit 50 times", Goal = 50 },
		{ Id = "InTime", Name = "In Time", Task = "Clap on the beat 100 times", Goal = 100 },
		{
			Id = "NobodySaw",
			Name = "Nobody Saw It Coming",
			Task = "Land 30 bluffs that the sign didn't show",
			Goal = 30,
		},
		{ Id = "PerfectTurns", Name = "Perfect Turns", Task = "Light all eight lamps and land the last one", Goal = 1 },
	},
	Sparring = {
		Range = 5,
		Openers = { "SoundCheck", "RoundOne", "CardTrick" },
		Punishes = { "RoundOne", "TheDrop", "EveryCard", "Gambit" },
		Finishers = { "RoundOne", "Gambit", "EveryCard" },
	},
})

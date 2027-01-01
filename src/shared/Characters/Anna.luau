--!nonstrict
-- Anna: a young woman and her cow. On foot she sends it, in the saddle she is it. Design and lore: docs/v3/characters/anna.md
local Types = require("../Types")

return Types.character({
	Id = "Anna",
	Order = 13,
	Name = { Parody = "Cow and Company", Real = "Anna Cramling" },
	Role = "Rider",
	Tagline = "Good game! Mind the cow.",
	Plays = "Has a cow. Rides it.",
	Difficulty = 1,
	Health = 110,
	Walk = 16,
	Sprint = 26,
	Colors = { Main = { 116, 186, 244 }, Accent = { 255, 178, 190 }, Ink = { 34, 30, 44 } },
	Meter = "Eval",
	SecondJump = {
		Name = "Over the Moon",
		Hint = "Jump again in the air: there is a small moon to step on. The cow knows it from a nursery rhyme.",
	},
	Passive = {
		Name = "Good Game",
		Hint = "After a knockdown she offers her hand. Both stand still for a moment and both heal. Nobody has to take it.",
		Params = {
			Range = 10,
			OfferSeconds = 4, -- from the moment they are on their feet again
			StillSeconds = 0.8, -- both of them, for that long
			StillStuds = 0.6, -- as far as somebody may shift and still be standing still
			Heal = 6,
			Meter = 8, -- hers alone
			AgainSeconds = 12, -- the same two
		},
	},
	M1 = {
		Hint = "On foot she swings the big bell. In the saddle the cow does it: slower, harder and a step farther out.",
		Hits = {
			[1] = { Startup = 11, Damage = 3, Stun = 36 },
			[2] = { Startup = 11, Damage = 4, Stun = 38 },
			[3] = { Startup = 12, Damage = 4, Stun = 42 },
			[4] = { Startup = 15, Damage = 5 },
		},
	},
	Styles = {
		-- On foot there is no style: the bell. The saddle changes the punches, the first skill, R, and what her body can do.
		Riding = {
			Name = "In the Saddle",
			Slots = { "Headbutt", "Moo", "TwoKnights", "MilkBreak" },
			M1 = {
				Shape = { Kind = "Box", Size = { 8, 8, 9.5 }, Offset = { 0, 0, -5 } },
				StartupAdd = 2,
				DamageAdd = 0.5,
				Guard = 13,
			},
			-- What the saddle does to the body: shared/Core/Stature.
			Stature = {
				Girth = 1.3, -- as wide as the others are, times this
				TurnDegrees = 230, -- a second, while she runs
				NoBlock = true,
				EyeStuds = 2.3, -- the camera looks from so much higher
			},
		},
	},
	Slots = { "TheCow", "Moo", "TwoKnights", "MilkBreak" },
	Special = "HopOn",
	Awakening = {
		Name = "Full Herd",
		Hint = "The rest of them come over the hill. You stay in the saddle and nothing throws you off. Every skill is a herd.",
		Slots = { "Stampede", "HerdMoo", "FourKnights", "MilkRound" },
		Special = "OverTheMoon",
		Opens = "Awakening",
	},
	Domain = {
		Id = "TheMeadow",
		Name = "The Meadow",
		Hint = "Midsummer, and the sun doesn't set. Cows run along the lanes of the board. A lane trembles first: leave it.",
		Seconds = 18,
		Params = {
			OpenDamage = 8, -- the first cow is already in the picture
			FloorRadius = 44,
			Lanes = 8, -- files and ranks of the board that is mown into the grass
			LaneStuds = 10,
			FirstAfter = 1.2,
			EverySeconds = 3.2,
			WarnSeconds = 1.25, -- grass trembles, bells ring
			TwoFrom = 3, -- from this stampede on there are two lanes at once
			CowSpeed = 74,
			Hit = {
				Damage = 7,
				Down = 46,
				Stop = 8,
				Guard = 30,
				Launch = { Distance = 12, Height = 9 },
				Parryable = false,
				Shake = "Medium",
			},
			-- She can jump on: in the way of a cow she isn't hit but carried.
			LiftSeconds = 2.4,
			LiftSpeed = 1.35,
			LiftDamage = 1.25, -- her next blow in that time
			LiftCooldown = 1.5, -- seconds off everything that is still cooling down
		},
	},
	Lesson = {
		Awakened = "Stampede",
		Moves = {
			TheCow = { Say = "Your cow will run over everyone in front of you." },
			Moo = { Say = "You'll push away everyone who is standing close to you." },
			TwoKnights = { Say = "Two knights will jump at opponents on both sides of you." },
			MilkBreak = { Say = "Stay close to the milk bucket, and it will slowly heal you.", Hurt = true },
			HopOn = { Say = "You'll ride your cow, which is faster. {Press} {key} again to get off.", Times = 2 },
			Stampede = { Say = "Seven cows will charge forward, and you'll ride in the middle." },
		},
	},
	Moves = {
		----------------------------------------------------------------------------------------
		-- On foot
		----------------------------------------------------------------------------------------
		TheCow = {
			Name = "The Cow",
			Does = "The cow runs them over",
			Hint = "She whistles, and one hit doesn't stop her. The cow comes from behind and takes everybody along. Step aside or block.",
			Kind = "TheCow",
			Startup = 20,
			Active = 4,
			Recovery = 12,
			Cooldown = 11,
			Hits = {
				{ Damage = 5, Stun = 40, Stop = 4, Guard = 30, Parryable = false, Shake = "Light" },
				{
					Damage = 10,
					Down = 50,
					Stop = 9,
					Guard = 20,
					Launch = { Distance = 15, Height = 8 },
					Parryable = false,
					Shake = "Medium",
				},
			},
			Family = "Summon",
			Armour = { From = 3, To = 20, Hits = 1, Damage = 0.6 }, -- one blow doesn't take the fingers out of her mouth
			Speed = { Startup = 0.5, Active = 0.4, Recovery = 0.7 },
			Labels = { "ARMOUR" },
			Finisher = true,
			Params = {
				Behind = 11, -- studs behind her that it comes from
				Length = 44,
				Speed = 74,
				Half = 3.4, -- to either side of its middle
				Ahead = 5.5, -- whom it carries is this far in front of its middle
				WallReach = 5,
			},
		},
		----------------------------------------------------------------------------------------
		-- In the saddle
		----------------------------------------------------------------------------------------
		Headbutt = {
			Name = "Headbutt",
			Does = "Mounted: long charge",
			Hint = "The cow lowers her head, thinks about it, and goes. Far, and hard to argue with. Sidestep it.",
			Kind = "Headbutt",
			Startup = 20,
			Active = 12,
			Recovery = 20,
			Cooldown = 10,
			Hit = {
				Damage = 14,
				Down = 52,
				Stop = 11,
				Guard = 45,
				Launch = { Distance = 20, Height = 7 },
				Shape = { Kind = "Box", Size = { 8, 8, 10 }, Offset = { 0, 0, -5 } },
				Shake = "Heavy",
			},
			Speed = { Startup = 0.25, Active = 0 },
			Motion = { { Kind = "Rush", At = 21, Frames = 12, Distance = 22, Exit = 6, StopAtTarget = true } },
			Armour = { From = 8, To = 32, Hits = 1, Damage = 0.6 },
			Labels = { "ARMOUR" },
			Finisher = true,
			Params = { Range = 24, AimDegrees = 30 },
		},
		----------------------------------------------------------------------------------------
		-- On foot and in the saddle
		----------------------------------------------------------------------------------------
		Moo = {
			Name = "Moo",
			Does = "Pushes everybody away",
			Hint = "A ring of sound that pushes everybody back. A block that has been up for a while doesn't survive it.",
			Kind = "Moo",
			Startup = 15,
			Active = 10,
			Recovery = 14,
			Cooldown = 11,
			Hit = {
				Damage = 7,
				Stun = 32,
				Stop = 5,
				Guard = 30,
				Push = { Distance = 11, Frames = 14 },
				Shape = { Kind = "Sphere", Radius = 11 },
				Parryable = false,
				Shake = "Medium",
			},
			Family = "Area",
			Speed = { Startup = 0.5, Active = 0.3 },
			Labels = { "TIRES BLOCKS" },
			Params = {
				HeldSeconds = 0.8, -- a block that is older breaks
				SaddleRadius = 14, -- nearer to the cow's own lungs
			},
		},
		TwoKnights = {
			Name = "Two Knights",
			Does = "Knights jump at both sides",
			Hint = "They leap out to both sides and gallop back to her. Between them is a bad place. Jump, or stand a few steps in front of her.",
			Kind = "TwoKnights",
			Startup = 14,
			Active = 38,
			Recovery = 8,
			Cooldown = 14,
			Hit = {
				Damage = 12,
				Stun = 54,
				Stop = 9,
				Guard = 35,
				Parryable = false,
				Shake = "Medium",
			},
			Family = "Summon",
			Speed = { Startup = 0.5, Active = 0.45, Recovery = 0.8 },
			Labels = { "JUMP IT", "KEEPS M1" },
			Finisher = true,
			Params = {
				Side = 18, -- studs to the left and to the right, a knight's jump each
				OutFrames = 14,
				StandFrames = 10, -- they turn round, and paw the ground
				BackFrames = 13,
				Half = 4.2, -- the lane of a knight, before and behind its middle
				Beside = 3.6, -- where they stop, and with them whoever they bring
				JumpGraceSeconds = 0.2,
			},
		},
		MilkBreak = {
			Name = "Milk Break",
			Does = "Heals you while it stands",
			Hint = "Puts down a bucket and heals while it stands. Anybody can knock it over, and spilt milk is slippery.",
			Kind = "MilkBreak",
			Startup = 20,
			Active = 6,
			Recovery = 10,
			Cooldown = 20,
			Speed = { Startup = 0.4, Active = 0.3, Recovery = 0.8 },
			Family = "Summon",
			Params = {
				Ahead = 3.5,
				Seconds = 8,
				PerSecond = 1.6,
				Near = 16, -- she has to stay this near to it
				Sip = 2, -- at once
				Radius = 1.6,
				PuddleRadius = 9,
				PuddleSeconds = 6,
				-- Whoever runs or dashes over it. Walking is safe, and so are four hooves and the one who knows where it is.
				RunsFrom = 19, -- studs per second
				Slip = { Damage = 3, Down = 40, Stop = 4, Launch = { Distance = 6, Height = 2 }, Shake = "Light" },
			},
		},
		HopOn = {
			Name = "Hop On",
			Does = "Ride the cow",
			Hint = "The cow comes by and you are up: faster, hard to trip, and blows do less. Also large, no block, and wide in the turns.",
			Kind = "HopOn",
			Startup = 16,
			Active = 2,
			Recovery = 4,
			Cooldown = 3,
			Speed = { Startup = 0.9, Active = 1, Recovery = 1 },
			Facing = { Startup = "Camera", Active = "Camera", Recovery = "Camera" },
			Params = {
				Pace = 1.18,
				Weight = 0.88, -- of every blow she takes up there; half a ton of cow takes the rest
				SmallBlow = 10, -- a blow under this doesn't trip her
				SmallStun = 26, -- it only holds her up
				Patience = 26, -- damage in the saddle until even small ones throw her
				PatienceSeconds = 5, -- unhurt, and the cow has forgotten it
				ThrownCooldown = 9, -- until she may get on again
				ThrownDown = 44, -- on the floor at least so long
			},
		},
		HopOff = {
			Name = "Hop Off",
			Hint = "You slide down and she keeps going, into whoever is in front. Follow her: they are open for a punch.",
			Kind = "HopOff",
			Startup = 9,
			Active = 6,
			Recovery = 6,
			Cooldown = 3,
			Hit = {
				Damage = 5,
				Stun = 46,
				Stop = 6,
				Guard = 20,
				Push = { Distance = 4, Frames = 8 },
				Parryable = false,
				Shake = "Light",
			},
			Family = "Summon",
			Labels = { "KEEPS M1" },
			Speed = { Startup = 0.8, Active = 0.8, Recovery = 1 },
			Params = { Length = 26, Speed = 66, Half = 3.1, Behind = 0, OnCooldown = 4 },
		},
		----------------------------------------------------------------------------------------
		-- Awakened: the whole herd
		----------------------------------------------------------------------------------------
		Stampede = {
			Name = "Stampede",
			Does = "Seven cows in a row",
			Hint = "Seven cows shoulder to shoulder, and you in the middle. A block holds one of them. Get above it or out of it.",
			Kind = "Stampede",
			Cut = true,
			Startup = 32,
			Active = 44,
			Recovery = 14,
			Cooldown = 15,
			Hits = {
				{ Damage = 4, Stun = 44, Stop = 5, Guard = 60, Parryable = false, Shake = "Medium" },
				{
					Damage = 16,
					Down = 58,
					Stop = 12,
					Guard = 30,
					Launch = { Distance = 24, Height = 11 },
					Parryable = false,
					Shake = "Heavy",
				},
			},
			Family = "Summon",
			Speed = { Startup = 0.3, Active = 0 },
			Motion = { { Kind = "Rush", At = 33, Frames = 44, Distance = 40, Exit = 10 } },
			Finisher = true,
			Params = {
				Behind = 14,
				Length = 66,
				Speed = 72,
				Half = 9,
				Ahead = 6,
				WallReach = 6,
				Height = 6, -- above this one is above it
			},
		},
		HerdMoo = {
			Name = "All Together Now",
			Does = "Three rings, breaks blocks",
			Tag = "All Moo",
			Hint = "One after the other, then all at once. Three rings, and the last one carries you off. No block outlasts it.",
			Kind = "HerdMoo",
			Startup = 20,
			Active = 46,
			Recovery = 14,
			Cooldown = 14,
			Hits = {
				{ Damage = 4, Stun = 34, Stop = 4, Guard = 30, Parryable = false, Shake = "Light" },
				{ Damage = 4, Stun = 34, Stop = 4, Guard = 30, Parryable = false, Shake = "Light" },
				{
					Damage = 8,
					Down = 48,
					Stop = 9,
					Guard = 45,
					Launch = { Distance = 22, Height = 8 },
					Parryable = false,
					Shake = "Heavy",
				},
			},
			Family = "Area",
			Speed = { Startup = 0.5, Active = 0.5 },
			Labels = { "TIRES BLOCKS" },
			Finisher = true,
			Params = { At = { 0, 18, 40 }, Radius = { 12, 14, 17 }, HeldSeconds = 0.5 },
		},
		FourKnights = {
			Name = "Four Knights",
			Does = "Knights from four sides",
			Hint = "Now they come from all four sides, straight at her. The diagonals are free, and so is the air.",
			Kind = "FourKnights",
			Startup = 16,
			Active = 36,
			Recovery = 10,
			Cooldown = 14,
			Hits = {
				{ Damage = 4, Stun = 40, Stop = 4, Guard = 40, Parryable = false, Shake = "Light" },
				{
					Damage = 12,
					Down = 60,
					Stop = 11,
					Guard = 20,
					Launch = { Distance = 3, Height = 14 },
					Parryable = false,
					Shake = "Heavy",
				},
			},
			Family = "Summon",
			Speed = { Startup = 0.5, Active = 0.45 },
			Labels = { "JUMP IT" },
			Finisher = true,
			Params = {
				Side = 24,
				OutFrames = 14,
				StandFrames = 8,
				BackFrames = 14,
				Half = 3.4,
				Beside = 3.6,
				JumpGraceSeconds = 0.2,
			},
		},
		MilkRound = {
			Name = "A Round for Everybody",
			Does = "Wave of milk, heals you",
			Tag = "Milk Round",
			Hint = "A churn as tall as you, tipped over. The wave runs along the floor and takes your feet away. She drinks first.",
			Kind = "MilkRound",
			Startup = 26,
			Active = 8,
			Recovery = 16,
			Cooldown = 17,
			Hit = {
				Damage = 10,
				Down = 54,
				Stop = 7,
				Launch = { Distance = 12, Height = 5 },
				Blockable = false,
				Parryable = false,
				Shake = "Medium",
			},
			Family = "Area",
			Speed = { Startup = 0.3, Active = 0.2 },
			Labels = { "CAN'T BLOCK", "JUMP IT" },
			Params = {
				Heal = 8,
				From = 4,
				Length = 44,
				Speed = 58,
				Half = 8,
				JumpGraceSeconds = 0.25,
				PuddleRadius = 8,
				PuddleSeconds = 5,
			},
		},
		OverTheMoon = {
			Name = "Over the Moon",
			Does = "The cow falls on them",
			Hint = "The cow jumps. You see her shadow for a second. Then you see the cow. Don't stand in the shadow.",
			Kind = "OverTheMoon",
			Startup = 18,
			Active = 52,
			Recovery = 20,
			Cooldown = 13,
			Hit = {
				Damage = 16,
				Down = 58,
				Stop = 13,
				Guard = 60,
				Launch = { Distance = 12, Height = 9 },
				Shape = { Kind = "Sphere", Radius = 11 },
				Grounded = true,
				Parryable = false,
				Shake = "Heavy",
			},
			Family = "Area",
			Speed = { Startup = 0.2, Active = 0, Recovery = 0.2 },
			Facing = { Startup = "Camera", Active = "Locked" },
			Motion = {
				{ Kind = "Leap", At = 19, Frames = 46, Distance = 34, Height = 26, Side = 0, Beside = true },
			},
			IFrames = { From = 22, To = 52 },
			Labels = { "HITS FLOOR" },
			Finisher = true,
			Params = { Range = 40, AimDegrees = 35, LandFrames = 46 },
		},
		Domain = {
			Name = "The Meadow",
			Hint = "Awakened, press G again.",
			Kind = "Domain",
			Startup = 75,
			Active = 1,
			Recovery = 0,
		},
	},
	Scenes = {
		Domain = {
			Full = 8.3,
			Short = 2.85,
			WindUp = 1.25,
			Marks = { Swap = 1.75, Rule = 6.2, Return = 7.6 },
			ShortMarks = { Swap = 1.45, Rule = 2.4, Return = 2.45 },
		},
		Awakening = { Full = 4.8, Short = 2.7, Marks = {}, ShortMarks = {} },
		Finisher = { Full = 5, Short = 2.7, Marks = { Hit = 3.1 }, ShortMarks = { Hit = 1.4 } },
		Strike = { Full = 1.45, Cut = true, Marks = {}, ShortMarks = {} },
		Answer = { Full = 1.35, Cut = true, Marks = {}, ShortMarks = {} },
		LastHit = { Full = 1.5, Cut = true, Marks = {}, ShortMarks = {} },
		Entrance = { Full = 1.6, Cut = true, Marks = {}, ShortMarks = {} },
		Victory = { Full = 1.6, Cut = true, Marks = {}, ShortMarks = {} },
	},
	Lines = {
		Awakening = "Oh! That's much better. Thanks, Mum.",
		Mother = "Have you looked at this one?",
		DomainOpen = "Welcome to the meadow!",
		TheCow = "Excuse us!",
		HopOn = "Up we go!",
		HopOff = "You go ahead.",
		Thrown = "Ow! Sorry, Rosa.",
		Moo = "She has something to say.",
		TwoKnights = "Both of them. Always both.",
		Bucket = "Milk break!",
		Spilt = "No use crying over it.",
		Offer = "Good game?",
		Taken = "Good game!",
		Stampede = "Sorry! Sorry! Coming through!",
		HerdMoo = "All together now!",
		FourKnights = "The more the merrier.",
		MilkRound = "This one's on us!",
		OverTheMoon = "Look up, please!",
		Lift = "Thanks for the lift!",
		Finisher = "Good game! Oh. Rosa, no.",
		Win = "That was so much fun. Again?",
		Knockout = "Beaten by my own opening. Again.",
	},
	Meets = {
		Gotham = "You can say anything about me. Not about the cow.",
		Hikaru = "Do you also play it with four hooves?",
		Magnus = "Is this seat taken? She needs two.",
		Witty = "She has met stranger visitors than you.",
		Fischer = "A chair! She'd like to try it.",
		Niemann = "You don't have to talk. She doesn't either.",
		Polgar = "My mum says hi. She means it.",
		Botez = "Two against two. She counts.",
		Gukesh = "She doesn't blink either. This may take a while.",
		Pigeon = "Every park has one. You're the one.",
		Tal = "You give pieces away? She'd like the hay.",
		Anna = "Two cows. Somebody has to go first.",
	},
	Emotes = {
		{ Id = "Handshake", Name = "Good Game", Hint = "A hand, held out for as long as it takes." },
		{ Id = "BellSolo", Name = "Bell Solo", Hint = "One bell, one tune. The cow has heard it before." },
		{ Id = "GroomTheCow", Name = "Brush Her", Hint = "She only pretends not to like it." },
		{ Id = "Picnic", Name = "Picnic", Hint = "A blanket, a bun, and somebody who wants the bun." },
	},
	Titles = {
		{ Id = "GoodGame", Name = "Good Game!", Task = "Shake hands with 25 people you knocked down", Goal = 25 },
		{ Id = "ComingThrough", Name = "Coming Through", Task = "Take 100 people along with The Cow", Goal = 100 },
		{ Id = "SpiltMilk", Name = "Spilt Milk", Task = "Make 30 people slip on it", Goal = 30 },
		{ Id = "OwnOpening", Name = "Beaten by Her Own Cow", Task = "Lose to another cow", Goal = 1 },
	},
	Sparring = {
		Range = 5,
		Openers = { "TheCow", "Moo", "Headbutt", "OverTheMoon" },
		Punishes = { "Headbutt", "Moo", "TheCow", "OverTheMoon" },
		Finishers = { "TheCow", "Headbutt" },
		-- How far away it is worth a try. What runs by itself has its way in Params, where nobody looks for a reach.
		Reach = {
			TheCow = 16,
			-- When it is time for these two: server/Characters/Anna/Habits.
			TwoKnights = 0,
			MilkBreak = 0,
			HerdMoo = 12,
			FourKnights = 12,
			MilkRound = 26,
			Stampede = 34,
		},
	},
})

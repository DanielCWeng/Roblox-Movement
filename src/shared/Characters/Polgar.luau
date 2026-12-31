--!nonstrict
-- Polgar: attack on two cords, swinging, giants. Design and lore: docs/v3/characters/polgar.md
local Types = require("../Types")

-- How she hangs on a cord: Core/Rope reads these on her own screen, for partners and in the server's check.
local ROPE = {
	Range = 62, -- studs from her to where it may catch
	Least = 9, -- the shortest the cord gets, and the lowest over her that a place may be
	PullLeast = -1.5, -- how much lower a place may be that she is only pulled to: never the floor she stands on
	Share = 0.84, -- of its length is left once it has been reeled in
	ReelSpeed = 30, -- studs per second
	Clearance = 5.2, -- studs over the floor in the lowest point of the swing
	Gravity = 118, -- less than the usual: long arcs
	Push = 58, -- studs per second squared, from the stick
	Kick = 16, -- studs per second towards where she looks, when it catches
	TopSpeed = 66,
	Drag = 0.1, -- share of the speed lost in a second
	JumpOff = 34, -- studs per second upwards when she jumps off
	LetGo = 8, -- and when she only lets go while rising
}

return Types.character({
	Id = "Polgar",
	Order = 7,
	Name = { Parody = "Crown Taker", Real = "Judit Polgár" },
	Role = "Attacker",
	Tagline = "No quiet moves.",
	Difficulty = 4,
	Health = 95,
	Walk = 17.5,
	Sprint = 28,
	Colors = { Main = { 200, 48, 66 }, Accent = { 226, 168, 104 }, Ink = { 44, 24, 30 } },
	Meter = "Eval",
	SecondJump = {
		Name = "Cord Hop",
		Hint = "Jump again in the air: a short cord straight up, one pull, and she lets it go.",
	},
	Passive = {
		Name = "Giant Slayer",
		Hint = "Whoever has more health than she has takes more from her: up to a fifth. The sign over them says how much.",
		Params = {
			PerHealth = 0.004, -- more damage for every point they are ahead of her
			Most = 0.2,
			ShowFrom = 0.04, -- less than this isn't worth a sign
			ShowWithin = 60, -- studs
		},
	},
	M1 = {
		Hint = "Two slim blades, always a step forward. A little longer than fists.",
		Hits = {
			[1] = { Startup = 10, Damage = 3, Stun = 35 },
			[2] = { Startup = 10, Damage = 3, Stun = 37 },
			[3] = { Startup = 11, Damage = 3, Stun = 42 },
			[4] = { Startup = 15, Damage = 4 },
		},
		Shape = { Kind = "Box", Size = { 7, 7, 7.6 }, Offset = { 0, 0, -4.3 } },
	},
	Slots = { "NoQuietMoves", "WallBreaker", "Hook", "MindGame" },
	Special = "CrownOff",
	Awakening = {
		Name = "Twelve and a Half",
		Hint = "Every hit scores: a big one a point, a small one a half. At 12½, land 1, 3 or R and it is over for them.",
		Slots = { "ThirteenRounds", "EveryWall", "WholeStreet", "WebOfThreats" },
		Special = "CrownsOff",
		Params = {
			Goal = 12.5,
			BigFrom = 8, -- damage of a blow that counts a whole point
			TwelveDamage = 38, -- what the scene at 12½ does; it may end the fight
			TwelveDown = 60,
			LastMoves = { "ThirteenRounds", "WholeStreet", "HookZip", "CrownsOff", "CrownsFall" },
		},
	},
	Domain = {
		Id = "HallOfKings",
		Name = "The Hall of Kings",
		Hint = "Seven giant kings, threads from crown to crown. She swings, you don't. Every hit of hers fells a king.",
		Seconds = 14,
		Params = {
			Kings = 7,
			KingHeight = 30,
			CrownShare = 0.94, -- of the height: where a cord catches
			KingsAt = 0.82, -- share of the floor's radius, as big as it is when their turn comes (Core/KingRing)
			FloorFrom = 48,
			FloorTo = 22, -- once the last one has fallen
			OpenDamage = 8, -- the first king falls when it opens
			FallDamage = 3, -- on top of the blow that felled it, to whoever took that blow
			LastDamage = 9, -- the last one falls into the middle: everybody who doesn't block
			BetweenSeconds = 0.8, -- two kings never fall sooner after each other
			StandsUpAgain = 1, -- kings a parry against her puts back
			SwingCooldown = 0.35,
		},
	},
	Moves = {
		NoQuietMoves = {
			Name = "No Quiet Moves",
			Hint = "In on a cord, two cuts on the way, and your punches go on where they were.",
			Kind = "NoQuietMoves",
			Startup = 13,
			Active = 22,
			Recovery = 14,
			Cooldown = 14,
			Hits = {
				{
					Damage = 4,
					Stun = 40,
					Stop = 4,
					Guard = 12,
					Shape = { Kind = "Box", Size = { 7, 7, 7 }, Offset = { 0, 0, -3.6 } },
				},
				{ Damage = 6, At = 11, Stun = 44, Stop = 7, Guard = 18, KeepsString = true, Shake = "Medium" },
			},
			Motion = { { Kind = "Zip", At = 7, Speed = 125, Distance = 27, Short = 3.4, Exit = 12, Level = true } },
			Chain = { From = 34, Into = { "M1", "Skill" } },
			Labels = { "KEEPS M1" },
			Params = { Range = 32, AimDegrees = 30, CutFrames = 9 }, -- so long the first cut looks for somebody
		},
		WallBreaker = {
			Name = "Wall Breaker",
			Hint = "Both cords, full speed, straight through blocks and walls. Step aside or parry.",
			Kind = "WallBreaker",
			Startup = 26,
			Active = 26,
			Recovery = 20,
			Cooldown = 17,
			Hit = {
				Damage = 12,
				Down = 50,
				Stop = 10,
				Guard = 100,
				Launch = { Distance = 20, Height = 5 },
				Shape = { Kind = "Box", Size = { 7, 8, 7 }, Offset = { 0, 0, -3 } },
				BreaksGuard = true,
				Shake = "Medium",
			},
			Facing = { Startup = "Camera" },
			Speed = { Startup = 0.2 },
			Motion = { { Kind = "Rush", At = 26, Frames = 26, Distance = 46, Exit = 20, Steer = 40 } },
			Finisher = true,
			Labels = { "BREAKS BLOCK", "BREAKS WALLS" },
			Params = {
				BreakPower = 2,
				BreakAhead = 7, -- studs in front of her that give way
				BreakRadius = 4.6,
			},
		},
		Hook = {
			Name = "Hook",
			Hint = "Tap: the cord pulls you to them. Hold: it takes a wall or a roof, and you swing. Jump to fly off.",
			Kind = "Hook",
			Startup = 9,
			Active = 4,
			Recovery = 16,
			Cooldown = 13,
			Hold = "HookSwing",
			Speed = { Startup = 0.8, Active = 0.6 },
			Labels = { "HOLD" },
			Params = {
				Range = 45,
				AimDegrees = 14,
				Tap = "HookZip", -- somebody in the sights
				TapWall = "HookPull", -- nobody, but a wall or a roof
				MissCooldown = 5,
				Swings = 2, -- for each time off the ground
				BetweenSeconds = 0.35, -- two swings in the same air
				SwingCooldown = 4, -- once she is down again
				Rope = ROPE,
			},
		},
		HookZip = {
			Name = "Hook (to them)",
			Hint = "The cord has them. They see it: a block or a dash still saves them.",
			Kind = "HookZip",
			Startup = 7,
			Active = 26,
			Recovery = 14,
			Hit = {
				Damage = 8,
				Stun = 40,
				Stop = 6,
				Guard = 18,
				Shape = { Kind = "Sphere", Radius = 7.5 },
				KeepsString = true,
				Shake = "Light",
			},
			Facing = { Startup = "Target", Active = "Target" },
			Motion = { { Kind = "Zip", At = 7, Speed = 135, Distance = 48, Short = 4.2 } },
			Chain = { From = 12, Into = { "M1", "Skill" } },
			Params = { Range = 48, Reach = 6.5 },
		},
		HookPull = {
			Name = "Hook (to a wall)",
			Hint = "Nobody there: the cord takes the wall and you go to it. Jump on from there.",
			Kind = "HookPull",
			Startup = 4,
			Active = 22,
			Recovery = 2,
			Loose = true,
			Motion = { { Kind = "Zip", At = 4, Speed = 110, Distance = 40, Short = 2.6, Exit = 26 } },
			Speed = { Active = 0.5 },
			Params = { Cooldown = 6 },
		},
		HookSwing = {
			Name = "Hook (swing)",
			Hint = "The stick pushes, the cord carries. Let go whenever you like: you keep the speed.",
			Kind = "HookSwing",
			Startup = 1,
			Active = 150,
			Recovery = 1,
			Loose = true,
			Facing = { Startup = "Travel", Active = "Travel" },
			Motion = { { Kind = "Swing", At = 1 } },
			Params = { Rope = ROPE },
		},
		MindGame = {
			Name = "Mind Game",
			Hint = "Looks like a dive and isn't. Whoever blocks or dashes has her behind them. Whoever stands still, hasn't.",
			Kind = "MindGame",
			Startup = 24,
			Active = 10,
			Recovery = 26,
			Cooldown = 16,
			Hit = {
				Damage = 14,
				Down = 48,
				Stop = 10,
				Guard = 30,
				Launch = { Distance = 12, Height = 5 },
				Shape = { Kind = "Sphere", Radius = 7 },
				Shake = "Medium",
			},
			Facing = { Startup = "Target", Active = "Target" },
			Motion = { { Kind = "Rush", At = 17, Frames = 7, Distance = 9, Exit = 0, StopAtTarget = true } },
			Labels = { "TARGET" },
			Finisher = true,
			Params = {
				Range = 30,
				AimDegrees = 25,
				WatchFrom = 12, -- from this frame on she sees what they do
				DashFrames = 13, -- after a dash she waits for its end
				Behind = 4, -- studs behind them
				CutFrames = 9, -- from being there to the cut: the last chance to turn round
				AfterCut = 18,
			},
		},
		CrownOff = {
			Name = "Off with the Crown",
			Tag = "The Crown",
			Hint = "The spinning cut. From behind it takes nearly twice as much.",
			Kind = "CrownOff",
			Startup = 14,
			Active = 16,
			Recovery = 18,
			Cooldown = 10,
			Air = "CrownFall",
			Hits = {
				{ Damage = 3, Stun = 34, Stop = 3, Guard = 10, Shape = { Kind = "Sphere", Radius = 7.5 } },
				{
					Damage = 6,
					At = 10,
					Down = 46,
					Stop = 9,
					Guard = 20,
					Launch = { Distance = 10, Height = 7 },
					Shake = "Medium",
				},
			},
			Motion = { { Kind = "Leap", At = 9, Frames = 18, Distance = 9, Height = 2.6, StopAtTarget = true } },
			Labels = { "FROM BEHIND +7" },
			Finisher = true,
			Params = { BehindDamage = 7, CutFrames = 6 },
		},
		CrownFall = {
			Name = "Off with the Crown (from above)",
			Hint = "Out of the air: she spins down along the line you look. Best straight out of a swing.",
			Kind = "CrownFall",
			Startup = 8,
			Active = 40,
			Recovery = 16,
			Hit = {
				Damage = 9,
				Down = 46,
				Stop = 9,
				Guard = 28,
				Launch = { Distance = 10, Height = 5 },
				Shape = { Kind = "Sphere", Radius = 7 },
				Grounded = true,
				Shake = "Medium",
			},
			Motion = { { Kind = "Dive", At = 8, Speed = 78, Forward = 62 } },
			Labels = { "FROM BEHIND +7", "HITS FLOOR" },
			Finisher = true,
			Params = { BehindDamage = 7 },
		},
		ThirteenRounds = {
			Name = "Thirteen Rounds",
			Hint = "Six cuts from six sides, all in one breath. The last one throws.",
			Kind = "ThirteenRounds",
			Startup = 15,
			Active = 54,
			Recovery = 16,
			Cooldown = 13,
			Every = 9,
			Hit = {
				Damage = 2,
				Stun = 30,
				Stop = 2,
				Guard = 10,
				Shape = { Kind = "Sphere", Radius = 7 },
				Shake = "Light",
			},
			Facing = { Startup = "Target", Active = "Target" },
			Motion = { { Kind = "Zip", At = 9, Speed = 170, Distance = 32, Short = 4.5 } },
			IFrames = { From = 16, To = 60 },
			Finisher = true,
			Params = {
				Range = 32,
				AimDegrees = 40,
				Hits = 6,
				Near = 12, -- studs: she has got to them
				Last = { Damage = 8, Down = 52, Stop = 11, Launch = { Distance = 18, Height = 7 } },
			},
		},
		EveryWall = {
			Name = "No Wall Holds",
			Hint = "The long way through everything. It turns with the camera and ends in a blow all around.",
			Kind = "WallBreaker",
			Cut = true,
			Startup = 24,
			Active = 38,
			Recovery = 20,
			Cooldown = 16,
			Hit = {
				Damage = 14,
				Down = 56,
				Stop = 12,
				Guard = 100,
				Launch = { Distance = 26, Height = 8 },
				Shape = { Kind = "Box", Size = { 9, 9, 8 }, Offset = { 0, 0, -3 } },
				BreaksGuard = true,
				Shake = "Heavy",
			},
			Speed = { Startup = 0.2 },
			Motion = { { Kind = "Rush", At = 24, Frames = 38, Distance = 72, Exit = 20, Steer = 110 } },
			Finisher = true,
			Labels = { "BREAKS BLOCK", "BREAKS WALLS" },
			Params = {
				BreakPower = 2,
				BreakAhead = 9,
				BreakRadius = 6,
				-- All around where she comes to a stop, for whoever she hasn't hit on the way.
				Burst = {
					Damage = 9,
					Down = 46,
					Stop = 8,
					Radius = 12,
					Guard = 40,
					Launch = { Distance = 14, Height = 7 },
				},
			},
		},
		WholeStreet = {
			Name = "The Whole Street",
			Hint = "Tap: a cord for each of up to four, and they come to you. Hold: swing, four times in one jump.",
			Kind = "Hook",
			Startup = 14,
			Active = 20,
			Recovery = 16,
			Cooldown = 12,
			Hold = "HookSwing",
			Family = "Area",
			Hits = {
				{ Damage = 5, Stun = 44, Stop = 4, Guard = 20, Parryable = false },
				{
					Damage = 10,
					At = 16,
					Down = 50,
					Stop = 10,
					Guard = 25,
					Launch = { Distance = 12, Height = 10 },
					Shape = { Kind = "Sphere", Radius = 9 },
					Shake = "Heavy",
				},
			},
			Labels = { "HOLD" },
			Params = {
				Range = 45,
				AimDegrees = 40,
				MaxTargets = 4,
				EndDistance = 5,
				PullFrames = 11,
				MissCooldown = 5,
				Swings = 4,
				BetweenSeconds = 0.3,
				SwingCooldown = 2.5,
				Rope = ROPE,
			},
		},
		WebOfThreats = {
			Name = "Everything Is a Threat",
			Tag = "A Threat",
			Hint = "Threads all over the floor, and then they snap shut on everybody who moves, blocks or dashes. Stand still.",
			Kind = "WebOfThreats",
			Startup = 20,
			Active = 46,
			Recovery = 16,
			Cooldown = 17,
			Family = "Area",
			Hit = {
				Damage = 17,
				Stun = 50,
				Stop = 9,
				Blockable = false,
				Parryable = false,
				Shake = "Heavy",
			},
			Speed = { Startup = 0.2, Active = 0.3 },
			Labels = { "CAN'T BLOCK" },
			Params = {
				Radius = 22,
				WarnFrames = 40, -- the threads lie and tremble
				WatchFrames = 9, -- so long before they close, moving counts
				Moved = 4, -- of these frames; less is somebody who has just stopped
				StillSpeed = 3, -- studs per second that still count as standing
			},
		},
		CrownsOff = {
			Name = "All the Crowns",
			Hint = "Three turns of both blades, all the way round. From behind still nearly twice as much.",
			Kind = "CrownOff",
			Startup = 14,
			Active = 28,
			Recovery = 18,
			Cooldown = 10,
			Air = "CrownsFall",
			Hits = {
				{ Damage = 4, Stun = 36, Stop = 3, Guard = 12, Shape = { Kind = "Sphere", Radius = 10 } },
				{ Damage = 4, At = 10, Stun = 36, Stop = 3, Guard = 12 },
				{
					Damage = 8,
					At = 21,
					Down = 52,
					Stop = 11,
					Guard = 25,
					Launch = { Distance = 16, Height = 9 },
					Shake = "Heavy",
				},
			},
			Motion = { { Kind = "Leap", At = 9, Frames = 28, Distance = 14, Height = 3.4, StopAtTarget = true } },
			Labels = { "FROM BEHIND +7" },
			Finisher = true,
			Params = { BehindDamage = 7, CutFrames = 6 },
		},
		CrownsFall = {
			Name = "All the Crowns (from above)",
			Hint = "The same way down, twice as wide where it lands.",
			Kind = "CrownFall",
			Startup = 8,
			Active = 40,
			Recovery = 16,
			Hit = {
				Damage = 14,
				Down = 52,
				Stop = 11,
				Guard = 35,
				Launch = { Distance = 14, Height = 7 },
				Shape = { Kind = "Sphere", Radius = 11 },
				Grounded = true,
				Shake = "Heavy",
			},
			Motion = { { Kind = "Dive", At = 8, Speed = 84, Forward = 68 } },
			Labels = { "FROM BEHIND +7", "HITS FLOOR" },
			Finisher = true,
			Params = { BehindDamage = 7 },
		},
		Domain = {
			Name = "The Hall of Kings",
			Hint = "Awakened, press G again.",
			Kind = "Domain",
			Startup = 75,
			Active = 1,
			Recovery = 0,
		},
	},
	Scenes = {
		Domain = {
			Full = 8.4,
			Short = 2.85,
			WindUp = 1.25,
			Marks = { Swap = 1.75, Rule = 6.5, Return = 7.65 },
			ShortMarks = { Swap = 1.45, Rule = 2.4, Return = 2.45 },
		},
		Awakening = { Full = 4.4, Short = 2.7, Marks = {}, ShortMarks = {} },
		Finisher = { Full = 4.3, Short = 2.6, Marks = { Hit = 2.35 }, ShortMarks = { Hit = 1.35 } },
		Twelve = { Full = 5.1, Short = 2.8, Marks = { Hit = 3.25 }, ShortMarks = { Hit = 1.55 } },
		Strike = { Full = 1.45, Cut = true, Marks = {}, ShortMarks = {} },
		Answer = { Full = 1.3, Cut = true, Marks = {}, ShortMarks = {} },
		LastHit = { Full = 1.5, Cut = true, Marks = {}, ShortMarks = {} },
		Entrance = { Full = 1.5, Cut = true, Marks = {}, ShortMarks = {} },
		Victory = { Full = 1.5, Cut = true, Marks = {}, ShortMarks = {} },
	},
	Lines = {
		Awakening = "Twelve and a half would do.",
		DomainOpen = "All kings. All in reach.",
		WallBreaker = "Nice wall.",
		EveryWall = "They always call it a wall.",
		MindGame = "You thought about it. That was the move.",
		MindGameStill = "Hm. Good.",
		WebOfThreats = "Everything is a threat. Even this.",
		TwelveReady = "Twelve and a half.",
		Twelve = "Gold. By half a point.",
		LastKing = "And the hall is empty.",
		Finisher = "Check.",
		Win = "I only looked for the attack.",
		Knockout = "Good attack. I'd have played it too.",
	},
	Meets = {
		Gotham = "You give up rooks. I like you already.",
		Witty = "Sacrifice first, count later. Finally.",
		Magnus = "You are the biggest one here. Good.",
		Hikaru = "You're fast. I don't wait either.",
		Fischer = "I solved your puzzles at breakfast.",
		Niemann = "Speak up. The board is over here.",
		Polgar = "Then one of us has to defend.",
		Tal = "Attack against attack. Leave a light on.",
		Gukesh = "Think as long as you like. I'm already here.",
		Botez = "I have two sisters. I know how this ends.",
		Anna = "I played your mother. Say hello.",
		Pigeon = "No plan at all. I have never been so careful.",
	},
	Emotes = {
		{ Id = "ScarfThrow", Name = "Scarf", Hint = "Over the shoulder. The game may begin." },
		{ Id = "BlindFold", Name = "Without Looking", Hint = "Plays a game with the scarf over her eyes. Wins it." },
		{ Id = "CrownSpin", Name = "One Crown More", Hint = "Spins it on a finger. It isn't hers." },
		{ Id = "KitchenBoard", Name = "Kitchen Table", Hint = "Sits down to a board and saves you a chair." },
	},
	Titles = {
		{ Id = "NoQuiet", Name = "No Quiet Moves", Task = "Land 100 full strings after No Quiet Moves", Goal = 100 },
		{
			Id = "WallCame",
			Name = "The Wall Came Down",
			Task = "Go through a wall with Wall Breaker, 50 times",
			Goal = 50,
		},
		{ Id = "GoldByHalf", Name = "By Half a Point", Task = "Reach 12½ and land the last one", Goal = 1 },
		{
			Id = "OutOfReach",
			Name = "The Bigger They Are",
			Task = "Win a duel after being 40 health behind",
			Goal = 1,
			Duel = true,
		},
	},
	Sparring = {
		Range = 5,
		Openers = { "NoQuietMoves", "Hook", "MindGame" },
		Punishes = { "CrownOff", "NoQuietMoves" },
		Finishers = { "CrownOff", "WallBreaker" },
	},
})

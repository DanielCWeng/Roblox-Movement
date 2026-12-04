--!strict
--[[
	CONFIG: every tunable number in the game lives here.

	How to tune (no programming needed):
	  1. Open this file (ReplicatedStorage > Shared > Config in Studio, or src/shared/Config.luau in the repo).
	  2. Change a number. Each value has a comment saying what it does and which unit it uses.
	  3. Stop and press Play again.

	Units used in this file:
	  - "f"  = frames at 60 fps (1 frame = 16.7 ms). 6f = 0.1 seconds.
	  - "s"  = seconds.
	  - "studs" = Roblox distance units (a default character is about 5 studs tall).
	  - Colours are {R, G, B} from 0 to 255.
	  - Vectors are {X, Y, Z}. In hitbox offsets, negative Z means "in front of the character".

	This module is pure data: it must never use Roblox APIs, so the Lune unit tests can load it.
]]

local Config = {}

-- Everything is measured in frames at this rate. Do not change this unless you also rescale every frame value.
Config.FPS = 60

--------------------------------------------------------------------------------------------------
-- FIGHTERS (shared by every character unless a character overrides it)
--------------------------------------------------------------------------------------------------
Config.Fighter = {
	MaxHealth = 100,
	WalkSpeed = 18, -- normal running speed (studs per second)
	JumpPower = 50,
	BlockWalkSpeed = 7, -- speed while holding block
	StunWalkSpeed = 3, -- speed while in hitstun
	AttackWalkSpeed = 6, -- speed during an attack's startup/active/recovery
	HurtboxHalfSize = { 1.6, 2.6, 1.2 }, -- half-size of the box around a character that attacks must touch
	-- Players do not physically bump into each other (lets dashes pass through, like most battlegrounds games).
	FightersCollideWithEachOther = false,
}

--------------------------------------------------------------------------------------------------
-- M1 COMBO (left click). Spec: docs/mvp.md section 2.
--------------------------------------------------------------------------------------------------
Config.M1 = {
	-- The next M1 must be pressed within this many frames of the last hit's active frames ending, or the combo resets.
	ChainWindowFrames = 20,
	-- If you click this many frames (or fewer) before your current swing ends, the click is remembered and fires
	-- the moment the swing ends. Makes mashing feel responsive instead of eating inputs.
	InputBufferFrames = 8,
	-- After hit 4 you cannot start a new string for this long (stops infinite loops).
	StringEndCooldownFrames = 30,
	-- Holding left click keeps chaining.
	HoldToChain = true,
	-- Landing all 4 hits of one string on the same target shows the "Best" badge (star).
	CleanComboAnnotation = true,

	Hits = {
		{
			Name = "Jab",
			Startup = 5,
			Active = 3,
			Recovery = 8,
			Hitstun = 14,
			Damage = 4,
			HitstopFrames = 3,
			Shake = "Light",
			KnockbackSpeed = 8, -- studs per second push on the target
			KnockbackFrames = 6,
			LungeSpeed = 10, -- small forward step for the attacker during startup (studs per second)
			GuardDamage = 18, -- how much a blocked hit fills the target's guard meter
			EloDrop = 50, -- rating drop inside Guess the Elo
			Hitbox = { Size = { 5, 5, 5 }, Offset = { 0, 0, -3 } },
		},
		{
			Name = "Cross",
			Startup = 5,
			Active = 3,
			Recovery = 8,
			Hitstun = 14,
			Damage = 4,
			HitstopFrames = 3,
			Shake = "Light",
			KnockbackSpeed = 8,
			KnockbackFrames = 6,
			LungeSpeed = 10,
			GuardDamage = 18,
			EloDrop = 50,
			Hitbox = { Size = { 5, 5, 5 }, Offset = { 0, 0, -3 } },
		},
		{
			Name = "Hook",
			Startup = 6,
			Active = 3,
			Recovery = 10,
			Hitstun = 16,
			Damage = 4,
			HitstopFrames = 3,
			Shake = "Light",
			KnockbackSpeed = 10,
			KnockbackFrames = 6,
			LungeSpeed = 10,
			GuardDamage = 18,
			EloDrop = 60,
			Hitbox = { Size = { 6, 5, 5 }, Offset = { 0, 0, -3 } },
		},
		{
			Name = "Launcher",
			Startup = 8,
			Active = 4,
			Recovery = 18,
			Hitstun = 0, -- hit 4 ragdolls instead of hitstun
			Damage = 6,
			HitstopFrames = 6,
			Shake = "Light",
			KnockbackSpeed = 55, -- launch away
			KnockupSpeed = 28, -- launch upward
			KnockbackFrames = 10,
			LungeSpeed = 14,
			Ragdoll = true,
			RagdollFrames = 40, -- the "short ragdoll" after the launcher
			BreaksGuard = true, -- hit 4 breaks block
			GuardDamage = 0,
			EloDrop = 100,
			Hitbox = { Size = { 6, 6, 6 }, Offset = { 0, 0, -3.5 } },
		},
	},

	-- Hit 4 changes with what you're doing when you press it (combat systems v2):
	--   on the ground  -> the Launcher above (ground knockdown)
	--   while jumping  -> Uppercut (launches them up; you rise with it)
	--   while falling  -> Downslam (slams them into the floor)
	-- Same frame data as the Launcher; only the hit changes. Hits 1-3 are the same in the air.
	Air = {
		RisingMinSpeed = 1, -- going up faster than this (studs/s) while off the ground counts as "jumping"
		GroundProbeStuds = 1.0, -- floor this close under your feet still counts as "on the ground"
		Uppercut = {
			Name = "Uppercut",
			Startup = 8,
			Active = 4,
			Recovery = 18,
			Hitstun = 0,
			Damage = 6,
			HitstopFrames = 6,
			Shake = "Light",
			KnockbackSpeed = 6, -- barely pushes them away...
			KnockupSpeed = 55, -- ...but launches them high
			KnockbackFrames = 10,
			LungeSpeed = 6,
			LiftSpeed = 34, -- you rise with them (studs per second, during the swing's startup + active frames)
			Ragdoll = true,
			RagdollFrames = 40,
			BreaksGuard = true,
			GuardDamage = 0,
			EloDrop = 100,
			Hitbox = { Size = { 6, 8, 6 }, Offset = { 0, 1, -3 } },
		},
		Downslam = {
			Name = "Downslam",
			Startup = 8,
			Active = 4,
			Recovery = 18,
			Hitstun = 0,
			Damage = 6,
			HitstopFrames = 7,
			Shake = "Medium",
			KnockbackSpeed = 4,
			KnockupSpeed = -70, -- negative = straight down into the floor
			KnockbackFrames = 8,
			LungeSpeed = 6,
			Ragdoll = true,
			RagdollFrames = 50,
			BreaksGuard = true,
			GuardDamage = 0,
			EloDrop = 100,
			Hitbox = { Size = { 6, 9, 6 }, Offset = { 0, -2, -3 } },
		},
	},
}

--------------------------------------------------------------------------------------------------
-- FORWARD DASH ATTACK. The forward dash (Q or Q+W) travels (Config.Dash.Front) and ends in this strike.
-- If the strike is blocked, the dasher is stuck long enough to be punished.
--------------------------------------------------------------------------------------------------
Config.DashAttack = {
	ActiveFrames = 4, -- the strike, right after the dash's travel
	RecoveryFrames = 12,
	Damage = 5,
	Hitstun = 18,
	HitstopFrames = 5,
	Shake = "Light",
	KnockbackSpeed = 16,
	KnockbackFrames = 8,
	GuardDamage = 25,
	EloDrop = 60,
	Hitbox = { Size = { 6, 6, 6 }, Offset = { 0, 0, -3 } },
	-- Blocked: the dasher is stunned this long (after the block's hitstop). The blocker recovers much sooner, so
	-- they get a free punish. A unit test checks the punish window is longer than the fastest M1's startup.
	BlockedStunFrames = 28,
}

--------------------------------------------------------------------------------------------------
-- HITSTOP (both fighters freeze on impact). The most important feel lever.
--------------------------------------------------------------------------------------------------
Config.Hitstop = {
	-- Hitstop for M1s lives on each M1 hit above. These are the other tiers from the spec.
	SkillFrames = 10, -- default for skills that don't set their own (spec: 8-12f)
	FinisherFrames = 20,
	BlockedMultiplier = 0.5, -- blocked hits freeze for half as long
	ParryFrames = 8, -- freeze when a parry lands
	-- If true, the attacker's move timeline pauses during hitstop (recovery is pushed back by the freeze).
	PausesAttackerTimeline = true,
}

--------------------------------------------------------------------------------------------------
-- BLOCK, PARRY, GUARD BREAK
--------------------------------------------------------------------------------------------------
Config.Block = {
	DamageReduction = 0.8, -- block cuts damage by 80%
	FrontArcDegrees = 200, -- block only works against attacks from inside this arc in front of you
	GuardMeterMax = 100,
	GuardRegenDelaySeconds = 1.0, -- after you stop blocking, the meter waits this long before draining
	GuardRegenPerSecond = 35, -- how fast the guard meter empties again
	GuardBreakStunFrames = 60, -- stun when your guard breaks (spec: 60f)
}

Config.Parry = {
	WindowFrames = 6, -- the first 6 frames of a block press are a parry (spec)
	AttackerStunFrames = 30, -- a successful parry stuns the attacker for 30f (spec)
	-- Anti-mash: if you press block again within this many frames of releasing it, that press gets no parry window.
	RepressLockoutFrames = 20,
}

--------------------------------------------------------------------------------------------------
-- KNOCKBACK, RAGDOLL, GET-UP
--------------------------------------------------------------------------------------------------
Config.Ragdoll = {
	DefaultFrames = 40, -- ragdoll length when a move doesn't set its own
	GetUpFrames = 18, -- the get-up animation (invulnerable, cannot act)
	WakeUpIFrames = 30, -- invulnerable for 30f after getting up (spec), cancelled if you attack
	-- Hits on a ragdolled fighter still deal damage but never extend the ragdoll (anti-juggle).
	HitsExtendRagdoll = false,
}

--------------------------------------------------------------------------------------------------
-- DASHES (Q + direction). Spec: docs/mvp.md section 3.
-- I-frame windows count frames from the start of the dash: frame 1 is the first frame.
--------------------------------------------------------------------------------------------------
Config.Dash = {
	Side = {
		TotalFrames = 16,
		RecoveryFrames = 4, -- last frames of the dash; never invulnerable
		IFrames = { From = 3, To = 12 },
		CooldownSeconds = 2.0,
		Distance = 16, -- studs travelled
	},
	Back = {
		TotalFrames = 14,
		RecoveryFrames = 5,
		IFrames = { From = 2, To = 9 },
		CooldownSeconds = 2.5,
		Distance = 14,
	},
	Front = {
		-- Only the travel. The forward dash then ends in a strike (Config.DashAttack above).
		TotalFrames = 10,
		RecoveryFrames = 0,
		IFrames = nil, -- front dash has NO i-frames: a risky gap-closer
		CooldownSeconds = 1.5,
		Distance = 20,
	},
	-- Anti-abuse: two side/back dashes "in a row" (the second starts within this many seconds of the first)
	-- put BOTH side and back dash on a shared cooldown.
	ConsecutiveWindowSeconds = 1.0,
	SharedCooldownSeconds = 3.0,
	-- Movement input needs to point this much forward/back to count as a front/back dash, otherwise it's a side dash.
	DirectionThreshold = 0.5,
}

--------------------------------------------------------------------------------------------------
-- PERFECT DODGE ("Brilliant dodge")
--------------------------------------------------------------------------------------------------
Config.PerfectDodge = {
	-- A dodge counts as perfect if it started at most this many frames before the hit would have landed.
	-- Raise to 6-8 if it feels impossible; lower to 3 to make it elite-only.
	WindowFrames = 4,
	SlowMoScale = 0.3, -- game speed during the slow-mo (0.3 = 30% speed)
	SlowMoSeconds = 0.3, -- real-time length of the slow-mo
	CooldownRefundSeconds = 0.5, -- refund on the dodge's cooldown
}

--------------------------------------------------------------------------------------------------
-- RAGDOLL ESCAPE + THE CLOCK (combat systems v2). Every fighter has a chess clock instead of an "evasive bar".
--   Knocked down (ragdolled)? Press Q (side dash: Q+A or Q+D; plain Q goes right) to escape: you spring up into a
--   side dash with its i-frames. An escape costs EscapeCostSeconds of your clock, so you need that much time left.
--   Landing a hit adds IncrementSeconds back (like a chess increment), and the clock slowly refills on its own.
--   Below LowTimeSeconds you're in a "time scramble": a ticking sound and faster music (Config.Sounds slots).
-- Some knockdowns can't be escaped: they are marked `Unescapable = true` on the move (THE ROOK, Counter-Gambit,
-- the Guess the Elo finisher). The plate over a knocked-down fighter says so.
--------------------------------------------------------------------------------------------------
Config.Clock = {
	StartSeconds = 10, -- everyone starts with a full clock
	MaxSeconds = 10, -- increments and refilling never go above this
	EscapeCostSeconds = 6, -- one ragdoll escape costs this much time
	IncrementSeconds = 0.5, -- added for every hit you land (blocked hits don't count)
	RefillPerSecond = 0.25, -- the clock also refills this fast on its own (0 = only increments refill it)
	LowTimeSeconds = 6, -- below this: time scramble (ticking + faster music). Same as the escape cost by default,
	-- so the ticking means "no escape left".
	EscapeEarliestFrames = 8, -- you can't escape in the first frames of a knockdown (after its hitstop)
	TickIntervalSeconds = 0.5, -- time-scramble tick rate
	ScrambleMusicSpeed = 1.25, -- music plays this much faster in a time scramble
	MusicFadeSeconds = 0.4,
}

--------------------------------------------------------------------------------------------------
-- EVAL BAR = the awakening meter (combat systems v2). It fills from damage you deal and dips a little when you
-- take damage. Full = "M1" (mate in one): press G to awaken. While awakened, G opens your domain.
--------------------------------------------------------------------------------------------------
Config.Eval = {
	Max = 100, -- a full bar
	PerDamageDealt = 1.25, -- bar gained per point of damage you deal (80 damage fills it)
	PerDamageTaken = 0.25, -- bar lost per point of damage you take (the bar "swings with the fight")
	DisplayMaxPawns = 9.9, -- the shown evaluation runs +0.0 ... +9.9, then "M1" when full
	MateText = "M1",
}

Config.Awakening = {
	DurationSeconds = 25, -- how long an awakening lasts
	CooldownMultiplier = 0.6, -- skill cooldowns started while awakened are this much shorter
	DomainsPerAwakening = 1, -- how many domains you can open in one awakening
	DomainRetrySeconds = 3, -- if your domain wind-up gets hit (cancelled), try again after this long
	AuraColor = { 255, 214, 110 },
}

--------------------------------------------------------------------------------------------------
-- ZUGZWANG: the only status effect. The target can't block for a while, so they have to act.
-- Knight Fork applies it (Characters.Gotham.KnightFork.Zugzwang).
--------------------------------------------------------------------------------------------------
Config.Zugzwang = {
	Seconds = 2.0,
	Color = { 200, 120, 255 },
	Text = "ZUGZWANG",
}

--------------------------------------------------------------------------------------------------
-- CHECKMATE FINISHERS: a K.O. plays a short king-topple. Two fighters who K.O. each other at (almost) the same
-- time get a "Stalemate" instead. No instant kills: this is only the presentation of a K.O.
--------------------------------------------------------------------------------------------------
Config.Checkmate = {
	StalemateWindowSeconds = 0.5, -- K.O.s this close together, by each other, are a double K.O. ("Stalemate")
	ToppleSeconds = 0.8, -- the king tips over this fast
	ShowSeconds = 2.2, -- how long the king and the text stay
	KingScale = 1.4,
	KingOffsetStuds = 4, -- the king appears this far beside the fallen fighter
	WhiteColor = { 236, 230, 214 },
	BlackColor = { 34, 32, 30 },
	SlowMoScale = 0.45,
	SlowMoSeconds = 0.35,
	CheckmateText = "CHECKMATE",
	StalemateText = "STALEMATE  ½-½",
}

--------------------------------------------------------------------------------------------------
-- NETWORKING / LAG COMPENSATION
--------------------------------------------------------------------------------------------------
Config.LagComp = {
	MaxRewindSeconds = 0.1, -- hits are checked against where the target was up to 100 ms ago
	HistorySeconds = 0.5, -- how much position history the server keeps per fighter
	-- Also test the target's current position (attacker-favoured "either counts").
	AlsoCheckCurrentPosition = true,
}

--------------------------------------------------------------------------------------------------
-- SCREEN SHAKE TIERS
--------------------------------------------------------------------------------------------------
Config.Shake = {
	Light = { Amplitude = 0.25, Frequency = 28, Seconds = 0.12 },
	Medium = { Amplitude = 0.6, Frequency = 22, Seconds = 0.25 },
	Heavy = { Amplitude = 1.3, Frequency = 16, Seconds = 0.5 },
	-- Shake is scaled down for hits you only watch (not involved in).
	BystanderScale = 0.4,
}

--------------------------------------------------------------------------------------------------
-- I-FRAME VISUAL TELL (afterimage + desaturation)
--------------------------------------------------------------------------------------------------
Config.Afterimage = {
	SpawnIntervalSeconds = 0.025, -- how often a ghost copy is left behind
	FadeSeconds = 0.22,
	StartTransparency = 0.45,
	Color = { 180, 200, 255 }, -- pale blue ghost
	DesaturateColor = { 150, 150, 160 }, -- silhouette tint while invulnerable
	DesaturateFillTransparency = 0.55,
}

--------------------------------------------------------------------------------------------------
-- CHESS ANNOTATION POP-UPS
--------------------------------------------------------------------------------------------------
Config.Annotations = {
	-- Ten badges in the style of Chess.com's Game Review icons (a filled circle with a white symbol).
	-- TEMPORARY look for the testing build: replace before any public release (see DECISIONS.md).
	-- Each badge shows either Text (drawn with the font) or Icon (drawn from code: Star, ThumbsUp, Tick, Book,
	-- Cross). Color is the circle; SymbolColor (optional) overrides the white symbol.
	Brilliant = { Text = "!!", Color = { 28, 196, 190 } }, -- teal: perfect dodge, THE ROOK lands
	Great = { Text = "!", Color = { 92, 140, 220 } }, -- blue: successful parry
	Best = { Icon = "Star", Color = { 128, 182, 76 } }, -- green: full 4-hit M1 combo lands clean
	Excellent = { Icon = "ThumbsUp", Color = { 118, 170, 70 } }, -- green: Knight Fork hits two targets
	Good = { Icon = "Tick", Color = { 150, 175, 120 } }, -- soft green: a hit fully blocked
	Book = { Icon = "Book", Color = { 168, 136, 101 } }, -- tan: first hit landed in a fight
	Inaccuracy = { Text = "?!", Color = { 240, 200, 60 }, SymbolColor = { 65, 36, 2 } }, -- yellow: passive tell
	Mistake = { Text = "?", Color = { 240, 150, 50 } }, -- orange: the attacker who got parried, Rook blocked
	Miss = { Icon = "Cross", Color = { 235, 100, 70 } }, -- reddish orange: a skill whiffs
	Blunder = { Text = "??", Color = { 225, 60, 60 } }, -- red: THE ROOK misses, getting guard-broken

	-- Look of every badge.
	SymbolColor = { 255, 255, 255 }, -- default symbol colour
	InnerRingColor = { 255, 255, 255 }, -- white ring around the circle
	InnerRingPixels = 2,
	OuterRingColor = { 22, 21, 18 }, -- dark outline outside the white ring (reads against bright effects)
	OuterRingPixels = 3,
	SymbolPadding = 0.15, -- gap between the symbol and the circle's edge (fraction of the circle)
	IconRows = 32, -- drawn icons are built from this many strips (more = smoother edges)
	IconInset = 0.05, -- drawn icons sit this much further in than text symbols

	-- Size and motion.
	SizeStuds = 2.4, -- badge diameter up close
	MinPixels = 40, -- never smaller than this on screen, however far away
	PopSeconds = 1.1, -- total time a badge is on screen
	PopInSeconds = 0.16, -- the bouncy pop-in at the start
	FadeFraction = 0.25, -- the last 25% of PopSeconds fades out
	RiseStuds = 1.6, -- how far it floats up while showing
	-- Where the badge sits, in camera space (always up and to the right of the head on screen).
	OffsetStuds = { 1.2, 1.9, 0 },
	-- Shift by the badge's own size so its lower-left corner sits on that point. If badges ever appear BELOW
	-- the head instead of above, flip the second number to -0.5.
	AnchorSizeOffset = { 0.5, 0.5 },
	-- Badges fired on the same character within this many seconds stack instead of overlapping.
	StackWindowSeconds = 0.3,
	StackStep = 1.1, -- each stacked badge sits this many badge-heights above the previous one

	-- "Book" fires on the first hit that lands in a fight. Two fighters who leave each other alone for this long
	-- start a new fight with their next exchange.
	BookNewFightAfterSeconds = 6,
}

--------------------------------------------------------------------------------------------------
-- CUTSCENES (shared camera/lock system)
--------------------------------------------------------------------------------------------------
Config.Cutscene = {
	MaxSeconds = 4.0, -- combat cutscenes must be shorter than this (spec). Enforced in code.
	LetterboxHeightScale = 0.11, -- black bars as a fraction of screen height
	LetterboxTweenSeconds = 0.12,
}

--------------------------------------------------------------------------------------------------
-- SLOW MOTION
--------------------------------------------------------------------------------------------------
Config.SlowMo = {
	DebugScale = 0.25, -- the debug overlay's slow-motion toggle
	ColorSaturation = -0.35, -- screen desaturation during gameplay slow-mo
}

--------------------------------------------------------------------------------------------------
-- UI
--------------------------------------------------------------------------------------------------
Config.UI = {
	SubtitleSeconds = 1.4, -- how long a voice-line subtitle stays on screen
	DamageNumberSeconds = 0.8,
}

--------------------------------------------------------------------------------------------------
-- CAMERA
--------------------------------------------------------------------------------------------------
Config.Camera = {
	DefaultFOV = 70,
	FovPunchDegrees = 8, -- quick zoom on big impacts
	FovPunchSeconds = 0.18,
}

--------------------------------------------------------------------------------------------------
-- INPUT (key names are Roblox KeyCode names)
--------------------------------------------------------------------------------------------------
Config.Keybinds = {
	M1 = "MouseButton1",
	Block = "F",
	Dash = "Q",
	Skill1 = "One",
	Skill2 = "Two",
	Skill3 = "Three",
	Skill4 = "Four",
	Special = "R", -- the character's special (Gotham: Takeback)
	Awakening = "G", -- awaken when the Eval bar says "M1"; while awakened, G opens the domain
	ToggleDummyMenu = "M",
	ToggleDebug = "P",
}

--------------------------------------------------------------------------------------------------
-- COMBO COUNTER / DPS (dummy display)
--------------------------------------------------------------------------------------------------
Config.ComboMeter = {
	ResetAfterSeconds = 1.2, -- combo counter resets if the target isn't hit for this long
	DpsWindowSeconds = 3.0, -- damage per second is averaged over this window
}

--------------------------------------------------------------------------------------------------
-- TRAINING DUMMIES. Two stand side by side: the "Training dummy" (idle; the dummy menu's behaviour modes drive
-- it) and the "Sparring dummy" (hold E to make it fight back; see Config.Sparring below).
--------------------------------------------------------------------------------------------------
Config.Dummy = {
	MaxHealth = 100, -- same HP scale as a character (combat systems v2)
	AutoHealAfterSeconds = 5, -- dummy refills HP if it hasn't been hit for this long (0 = never)
	RespawnAfterKOSeconds = 2,
	WalkSpeed = 14,
	-- Where each dummy stands, relative to the arena centre. 12 studs apart, so a Knight Fork landed between them
	-- hits both (its landing radius is 11).
	TrainingSpawnOffset = { -6, 0, -20 },
	SparringSpawnOffset = { 6, 0, -20 },
	ApproachDistance = 6, -- attacking modes walk to this range before swinging
	RangeToleranceStuds = 1.5, -- "close enough" slack when walking to a range
	Block = {
		-- Block mode: the dummy drops and re-raises its guard on this cycle so its parry window is visible.
		RepressIntervalSeconds = 2.5,
		ReleaseSeconds = 0.25,
	},
	Counter = {
		-- "Counter on hit 3": after taking hit 3 of a string, the dummy bursts out and swings back.
		StartupFrames = 16,
		ActiveFrames = 4,
		RecoveryFrames = 18,
		Damage = 8,
		Hitstun = 18,
	},
	DashSpam = {
		IntervalSeconds = 1.4, -- time between dashes
		Distance = 26, -- long dashes that pass through you
		TotalFrames = 18,
		PreferredRange = 14,
		MaxStartRangeMultiplier = 1.6, -- farther than PreferredRange x this: walk closer before dashing
	},
	Repeat = {
		IntervalSeconds = 1.6, -- time between repeated swings
		MoveId = "Strike", -- which dummy move it repeats
	},
	Projectile = {
		IntervalSeconds = 2.0,
		PreferredRange = 40,
		RangeToleranceStuds = 6,
	},
	-- Dummy-only moves (the dummy is built as a character too).
	Strike = {
		Startup = 12,
		Active = 4,
		Recovery = 16,
		Damage = 8,
		Hitstun = 18,
		HitstopFrames = 4,
		GuardDamage = 25,
		EloDrop = 75,
		KnockbackSpeed = 14,
		KnockbackFrames = 8,
		Hitbox = { Size = { 6, 6, 6 }, Offset = { 0, 0, -3.5 } },
		CooldownSeconds = 0,
	},
	Throw = {
		Startup = 14,
		Active = 1,
		Recovery = 16,
		Damage = 8,
		Hitstun = 16,
		HitstopFrames = 4,
		GuardDamage = 20,
		EloDrop = 75,
		SpeedStudsPerSecond = 70,
		RangeStuds = 90,
		RadiusStuds = 1.5,
		KnockbackSpeed = 12,
		KnockbackFrames = 8,
		CooldownSeconds = 0,
	},
}

--------------------------------------------------------------------------------------------------
-- SPARRING DUMMY (fights back). Hold E on it to start, hold E again to stop.
-- It presses the same buttons a player does (M1 combo, side/front dash, block), so every combat rule applies.
--------------------------------------------------------------------------------------------------
Config.Sparring = {
	DefaultDifficulty = "Normal", -- "Easy", "Normal" or "Hard" (the dummy menu can change it)
	-- How each difficulty plays.
	--   ReactionSeconds  delay before it responds to anything you do (random jitter is added on top)
	--   BlockChance / DashChance / ParryChance   when you attack: chance it blocks / side-dashes / parries.
	--                    Whatever is left over is the chance it just takes the hit.
	--   Aggression       how eagerly it attacks (2 = twice as eager: half the waiting between attacks)
	--   EscapeChance     when knocked down and its Clock allows it: chance it ragdoll-escapes (a reaction later)
	Difficulties = {
		Easy = { ReactionSeconds = 0.38, BlockChance = 0.15, DashChance = 0.07, ParryChance = 0.02, Aggression = 0.6, EscapeChance = 0.25 },
		Normal = { ReactionSeconds = 0.25, BlockChance = 0.30, DashChance = 0.15, ParryChance = 0.05, Aggression = 1.0, EscapeChance = 0.5 },
		Hard = { ReactionSeconds = 0.17, BlockChance = 0.40, DashChance = 0.20, ParryChance = 0.10, Aggression = 1.5, EscapeChance = 0.8 },
	},
	DifficultyOrder = { "Easy", "Normal", "Hard" }, -- order of the buttons in the dummy menu

	-- Reactions.
	ReactionJitter = 0.3, -- each reaction is the difficulty's ReactionSeconds +/- up to 30%
	MinReactionSeconds = 0.1, -- it never reacts faster than this, whatever the jitter
	-- Your attacks closer together than this count as one string: it makes one defence choice per string.
	NewExchangeAfterSeconds = 0.6,
	BlockHoldSeconds = 0.6, -- keeps its guard up this long after the last attack it saw
	ParryLeadSeconds = 0.05, -- a parry presses block this long before your hit is due (inside the 6f window)
	ParryReleaseSeconds = 0.2, -- ...and lets go after this long
	DefenceGiveUpSeconds = 0.5, -- a dash or parry it couldn't do within this long is dropped

	-- Spacing and offence.
	WalkSpeed = 16,
	AttackRangeStuds = 4.5, -- walks this close before swinging
	ChaseSlackStuds = 3, -- mid-combo, if you get this much farther than AttackRange it stops the string
	SpacingStuds = 10, -- between attacks it hangs around at this distance...
	SpacingToleranceStuds = 2, -- ...give or take this much, circling you
	StrafeStepStuds = 5, -- how far each circling step goes
	StrafeSwitchSeconds = { 0.8, 1.8 }, -- changes circling direction every so often (random in this range)
	NeutralSeconds = { 0.8, 2.0 }, -- waits this long (random, divided by Aggression) before going in again
	ApproachGiveUpSeconds = 3, -- stops chasing if it can't get in range in this long
	FrontDashMinStuds = 16, -- if you're farther than this when it goes in, it may front-dash to close the gap...
	FrontDashChance = 0.35, -- ...with this chance (multiplied by Aggression)
	ComboHits = 4, -- the full M1 string
	PostComboPauseSeconds = 0.6, -- after a combo it backs off and won't attack for this long (your turn)

	-- Turning it on and off.
	PromptHoldSeconds = 1.0, -- hold E this long
	PromptRangeStuds = 12,
	StopDistanceStuds = 60, -- turns itself off if you get farther than this
	HomeToleranceStuds = 1.5, -- "back at its spot"
	ReturnTimeoutSeconds = 6, -- if walking back takes longer than this, it snaps to its spot

	-- Look.
	BodyColor = { 128, 122, 116 }, -- dim, neutral grey wood
	LimbColor = { 160, 154, 146 },
	EyeOffColor = { 70, 70, 74 },
	EyeOnColor = { 255, 40, 40 },
	OutlineColor = { 255, 45, 45 }, -- red outline while active
}

--------------------------------------------------------------------------------------------------
-- DEBUG OVERLAY (developer only)
--------------------------------------------------------------------------------------------------
Config.Debug = {
	-- Outside Studio, only the place owner sees the debug tools unless this is true.
	AllowInLiveGame = false,
	ShowOverlayOnStart = true,
	ShowHitboxesOnStart = false,
	HitboxShowSeconds = 0.25, -- how long an attack hitbox stays drawn
	FrameBarPixelsPerFrame = 6,
	FrameBarColors = {
		Startup = { 80, 200, 90 }, -- green
		Active = { 230, 60, 60 }, -- red
		Recovery = { 70, 110, 220 }, -- dark blue
		IFrames = { 90, 200, 255 }, -- light blue highlight strip
		Hitstop = { 240, 240, 240 },
		Tell = { 240, 210, 40 }, -- extra startup added by Gotham's passive
	},
	HitboxColor = { 255, 40, 40 },
	HurtboxColor = { 60, 160, 255 },
}

--------------------------------------------------------------------------------------------------
-- ARENA ("the Studio")
--------------------------------------------------------------------------------------------------
Config.Arena = {
	Size = 160, -- square arena, studs per side
	SquaresPerSide = 8, -- the floor is a chessboard
	WallHeight = 30,
	LightColor = { 255, 240, 210 },
	Gold = { 212, 175, 55 },
	Black = { 28, 28, 30 },
	White = { 232, 228, 218 },
}

--------------------------------------------------------------------------------------------------
-- THE ROOK MODEL (a Staunton-style rook used by THE ROOOOK!, its shards and the Guess the Elo finisher)
--------------------------------------------------------------------------------------------------
Config.Rook = {
	Color = { 240, 190, 70 }, -- brighter, warmer gold than the arena trim
	ThrownMaterial = "Foil", -- material of the thrown rook, its shards and the finisher rook
	ThrownReflectance = 0.2,
	-- Soft gold glow so the thrown rook reads against the dark arena.
	HighlightColor = { 255, 214, 110 },
	HighlightFillTransparency = 0.85, -- 1 = no fill glow, 0 = solid
	OutlineColor = { 255, 226, 150 },
	OutlineTransparency = 0, -- solid outline
	LightColor = { 255, 205, 110 },
	LightBrightness = 2,
	LightRange = 12, -- studs
	RecessShade = 0.55, -- the hollow in the crown's top is the gold darkened to this fraction
	-- Silhouette, bottom to top, in studs before scale (diameter D, height H).
	Shape = {
		BasePlate = { D = 2.8, H = 0.3 },
		Flare = { DBottom = 2.6, DTop = 2.0, H = 0.4, Slices = 8 }, -- tapered ring built from stacked slices
		Collar = { D = 2.1, H = 0.14 },
		Body = { DBottom = 1.6, DTop = 1.9, H = 1.9, Slices = 10 }, -- narrower at the bottom
		Neck = { D = 2.2, H = 0.14 },
		Crown = { D = 2.5, H = 0.55, RecessDepth = 0.15, RimThickness = 0.3, RimSegments = 16 },
		Merlons = { Count = 6, H = 0.42, Width = 0.66, Depth = 0.36 },
	},
}

--------------------------------------------------------------------------------------------------
-- SOUNDS. Every slot is a placeholder you can swap for an uploaded asset id ("rbxassetid://123").
-- Voice lines are EMPTY on purpose: never use a real person's voice. Record a sound-alike, upload it, paste its id.
-- While a voice slot is empty, its line is shown as an on-screen subtitle so you can still see it fire.
--------------------------------------------------------------------------------------------------
Config.Sounds = {
	M1Swing = { Id = "rbxasset://sounds/swordslash.wav", Volume = 0.35, Pitch = 1.6 },
	M1Hit = { Id = "rbxasset://sounds/action_jump_land.mp3", Volume = 0.9, Pitch = 1.3 }, -- "thock" placeholder
	M1HitHeavy = { Id = "rbxasset://sounds/action_jump_land.mp3", Volume = 1.0, Pitch = 0.9 },
	Block = { Id = "rbxasset://sounds/button.wav", Volume = 0.6, Pitch = 0.7 },
	Parry = { Id = "rbxasset://sounds/electronicpingshort.wav", Volume = 0.8, Pitch = 1.4 },
	GuardBreak = { Id = "rbxasset://sounds/impact_explosion_03.mp3", Volume = 0.5, Pitch = 1.8 },
	DashWhoosh = { Id = "rbxasset://sounds/swordlunge.wav", Volume = 0.5, Pitch = 1.2 },
	PerfectDodge = { Id = "rbxasset://sounds/swordlunge.wav", Volume = 0.8, Pitch = 0.7 },
	ClockClick = { Id = "rbxasset://sounds/clickfast.wav", Volume = 0.9, Pitch = 1.0 },
	ChatPing = { Id = "rbxasset://sounds/electronicpingshort.wav", Volume = 0.35, Pitch = 2.0 },
	RookCast = { Id = "rbxasset://sounds/electronicpingshort.wav", Volume = 0.6, Pitch = 0.6 },
	RookImpact = { Id = "rbxasset://sounds/impact_explosion_03.mp3", Volume = 0.8, Pitch = 1.1 },
	RookShatter = { Id = "rbxasset://sounds/impact_explosion_03.mp3", Volume = 0.6, Pitch = 2.2 },
	KnightLand = { Id = "rbxasset://sounds/action_jump_land.mp3", Volume = 1.0, Pitch = 0.7 },
	Lightning = { Id = "rbxasset://sounds/electronicpingshort.wav", Volume = 0.6, Pitch = 0.5 },
	Glitch = { Id = "rbxasset://sounds/electronicpingshort.wav", Volume = 0.5, Pitch = 3.0 },
	GlassShatter = { Id = "rbxasset://sounds/impact_explosion_03.mp3", Volume = 1.0, Pitch = 1.6 },
	TellChime = { Id = "rbxasset://sounds/electronicpingshort.wav", Volume = 0.5, Pitch = 1.0 },
	-- Combat systems v2.
	ClockTick = { Id = "rbxasset://sounds/clickfast.wav", Volume = 0.55, Pitch = 1.5 }, -- time-scramble tick
	RagdollEscape = { Id = "rbxasset://sounds/swordlunge.wav", Volume = 0.7, Pitch = 0.9 },
	Takeback = { Id = "rbxasset://sounds/electronicpingshort.wav", Volume = 0.5, Pitch = 0.45 },
	CounterReady = { Id = "rbxasset://sounds/button.wav", Volume = 0.5, Pitch = 1.3 },
	CounterHit = { Id = "rbxasset://sounds/impact_explosion_03.mp3", Volume = 0.7, Pitch = 1.4 },
	Awaken = { Id = "rbxasset://sounds/electronicpingshort.wav", Volume = 0.9, Pitch = 0.35 },
	Zugzwang = { Id = "rbxasset://sounds/electronicpingshort.wav", Volume = 0.5, Pitch = 0.8 },
	KingTopple = { Id = "rbxasset://sounds/action_jump_land.mp3", Volume = 1.0, Pitch = 0.6 },
	DomainCancel = { Id = "rbxasset://sounds/impact_explosion_03.mp3", Volume = 0.5, Pitch = 2.6 },
	-- Background music: an EMPTY placeholder slot. Upload a track and paste its id; it loops quietly and plays
	-- faster (Config.Clock.ScrambleMusicSpeed) while you're in a time scramble.
	Music = { Id = "", Volume = 0.25, Pitch = 1 },

	-- Voice line placeholder slots (empty = subtitle only).
	VO_TheRook = { Id = "", Volume = 1, Pitch = 1, Subtitle = "THE ROOOOOK!" },
	VO_RookMiss = { Id = "", Volume = 1, Pitch = 1, Subtitle = "...oh no." },
	VO_HolyHell = { Id = "", Volume = 1, Pitch = 1, Subtitle = "HOLY HELL" },
	VO_KnightFork = { Id = "", Volume = 1, Pitch = 1, Subtitle = "Fork!" },
	VO_DomainCast = { Id = "", Volume = 1, Pitch = 1, Subtitle = "Welcome back to Guess the Elo." },
	VO_ThreeHundred = { Id = "", Volume = 1, Pitch = 1, Subtitle = "IT'S THREE HUNDRED?!" },
	VO_Awaken = { Id = "", Volume = 1, Pitch = 1, Subtitle = "Mate in one. Let's go." },
}

--------------------------------------------------------------------------------------------------
-- ANIMATION OVERRIDES
-- Every move animation is generated by code from the frame data. To use a hand-made animation instead,
-- upload it in Studio and paste its id here, e.g. M1_1 = "rbxassetid://1234567". Leave "" to keep the generated one.
-- The uploaded animation is automatically sped up/slowed down to match the frame data.
--------------------------------------------------------------------------------------------------
Config.AnimationOverrides = {
	Idle = "",
	M1_1 = "",
	M1_2 = "",
	M1_3 = "",
	M1_4 = "",
	M1_Uppercut = "",
	M1_Downslam = "",
	DashAttack = "",
	CounterStance = "",
	CounterStrike = "",
	DashSideLeft = "",
	DashSideRight = "",
	DashBack = "",
	DashFront = "",
	Block = "",
	Parry = "",
	GuardBroken = "",
	Hitstun = "",
	GetUp = "",
	RookThrow = "",
	RookFacepalm = "",
	EnPassantLeft = "",
	EnPassantRight = "",
	KnightFork = "",
	DomainCast = "",
	FinisherReaction = "",
	DummyStrike = "",
	DummyCounter = "",
	DummyThrow = "",
}

Config.Animation = {
	FadeInSeconds = 0.05,
	FadeOutSeconds = 0.08,
}

--------------------------------------------------------------------------------------------------
-- CHARACTERS
--------------------------------------------------------------------------------------------------
Config.Characters = {}

-- GothamChess. Design: characters/gotham.md. Spec numbers: docs/mvp.md section 4.
Config.Characters.Gotham = {
	-- Shown in the HUD. See docs/guardrails.md: switch to a parody name before any public release.
	DisplayName = "GothamChess",

	-- Passive: Internet's Chess Teacher.
	Passive = {
		TriggerOnUse = 3, -- the 3rd use of the same move in a row is telegraphed
		TellLeadSeconds = 0.4, -- the yellow outline + "?!" shows this long before the move fires
		ForgetAfterSeconds = 6, -- uses further apart than this don't count as "in a row"
		TrackRangeStuds = 60, -- only moves used near Gotham count as "used on him"
		KeepTellingWhileRepeating = true, -- the 4th, 5th... repeat are telegraphed too
		OutlineColor = { 240, 210, 40 },
	},

	-- Move 1: THE ROOOOK! (key 1)
	Rook = {
		StartupFrames = 18, -- deliberately slow and punishable (spec)
		ActiveFrames = 1, -- the release frame
		RecoveryFrames = 22,
		CooldownSeconds = 10,
		HpCostFraction = 0.10, -- costs 10% of CURRENT HP on cast (spec)
		MinHealthAfterCost = 1, -- the cost can never kill you
		Damage = 18,
		HitstopFrames = 12, -- spec
		Shake = "Medium",
		KnockbackSpeed = 45,
		KnockupSpeed = 22,
		KnockbackFrames = 10,
		RagdollFrames = 60, -- knockdown
		Unescapable = true, -- the sacrifice paid off: this knockdown can't be ragdoll-escaped
		GuardDamage = 45,
		EloDrop = 150,
		SpeedStudsPerSecond = 85, -- "medium speed"
		RangeStuds = 110,
		RadiusStuds = 2.5,
		SpawnOffset = { 1.5, 1.5, -2.5 }, -- where the rook leaves Gotham's hand
		CameraTrackFrames = 6, -- the caster's camera follows the rook for 6 frames (spec)
		HealStreamSeconds = 0.7,
		FacepalmFrames = 45, -- miss reaction length
	},

	-- Move 2: En Passant (key 2). A/D picks the diagonal; no input = forward-right.
	EnPassant = {
		TotalFrames = 20,
		RecoveryFrames = 6,
		IFrames = { From = 2, To = 14 }, -- spec
		CooldownSeconds = 7,
		DistanceStuds = 12, -- diagonal step length
		CaptureRadiusStuds = 8, -- an enemy dash/projectile this close during the i-frames gets captured
		CaptureCounterMaxRange = 120, -- the ghost pawn will chase a projectile's thrower up to this far
		CaptureDamage = 14, -- bonus damage on capture
		CaptureHitstopFrames = 10, -- spec
		CaptureSlowMoScale = 0.3,
		CaptureSlowMoSeconds = 0.2, -- spec
		CaptureStunFrames = 40,
		CaptureKnockbackSpeed = 30,
		CaptureKnockupSpeed = 12,
		CaptureKnockbackFrames = 8,
		CaptureGuardDamage = 50,
		CaptureEloDrop = 125,
		Shake = "Medium",
		-- Easter egg "En passant is forced": if an enemy dash or projectile came within CaptureRadiusStuds while
		-- En Passant was ready and you were free to use it, and you didn't, a "?" (Mistake) pops up over you.
		Forced = {
			Enabled = true,
			CooldownSeconds = 3, -- at most one "?" this often
			Text = "En passant is forced",
		},
	},

	-- Move 3: Knight Fork (key 3). A/D picks the side of the L; no input = right.
	KnightFork = {
		RiseFrames = 14, -- up-and-forward part of the L
		CutFrames = 8, -- sharp sideways cut
		ActiveFrames = 3, -- landing AoE
		RecoveryFrames = 16,
		CooldownSeconds = 9,
		ForwardStuds = 16,
		SideStuds = 8,
		RiseHeightStuds = 8,
		RadiusStuds = 11, -- landing AoE radius
		MaxTargets = 2, -- spec
		StunFrames = 45, -- spec
		Damage = 9,
		HitstopFrames = 9,
		Shake = "Medium",
		KnockbackSpeed = 6,
		KnockbackFrames = 6,
		GuardDamage = 30,
		EloDrop = 100,
		LightningSeconds = 0.5,
		Zugzwang = true, -- each target hit is put in Zugzwang (can't block for Config.Zugzwang.Seconds)
	},

	-- Move 4: Counter-Gambit (key 4). A counter stance: if a melee attack hits you during the window, you
	-- take nothing and hit back. Landing the counter resets its cooldown. Projectiles aren't countered.
	Counter = {
		StartupFrames = 2, -- guard comes up
		WindowFrames = 36, -- the counter window (36f = 0.6 s)
		WhiffRecoveryFrames = 16, -- nothing came: this recovery is your punishable mistake
		CooldownSeconds = 8, -- reset to 0 when a counter lands
		TriggerHitstopFrames = 8, -- both freeze for this long when the counter triggers
		Damage = 12,
		HitstopFrames = 12,
		Shake = "Medium",
		KnockbackSpeed = 40,
		KnockupSpeed = 18,
		KnockbackFrames = 10,
		RagdollFrames = 50,
		Unescapable = true, -- a read this good can't be ragdoll-escaped
		GuardDamage = 0,
		EloDrop = 120,
	},

	-- Special (key R): Takeback. During the wind-up of an M1 or a skill, R cancels it on the spot with no end lag
	-- and that skill is NOT put on cooldown (THE ROOK also refunds its HP cost). Without Takeback, a skill is
	-- committed once its wind-up starts (the touch-move rule).
	Takeback = {
		CooldownSeconds = 4,
		EvalCost = 5, -- Eval bar points it costs (out of Config.Eval.Max); usable at 0, it just can't go lower
	},

	-- Domain: Guess the Elo. Opened with G while awakened (Config.Awakening), once per awakening.
	Domain = {
		WindUpFrames = 75, -- 1.25 s wind-up. NOT invulnerable: getting hit during it cancels the domain.
		DurationSeconds = 20, -- spec
		RadiusStuds = 60, -- enemies inside this radius when the cast ends are trapped and rated
		TrapEnemies = true, -- an invisible wall keeps rated enemies inside
		WallSegments = 32, -- pieces in the invisible ring wall
		WallHeightStuds = 40,
		PushBackSpeed = 30, -- a dummy that ends up outside the ring is nudged back in at this speed...
		PushBackSeconds = 0.1, -- ...in bursts this long
		StartRating = 2000, -- spec
		WhiffDrop = 75, -- each attack the enemy whiffs (spec)
		MaxDropPerSecond = 250, -- cap (spec)
		CapWindowSeconds = 1.0,
		FinisherAt = 300, -- spec
		-- Damage multiplier tiers (Gotham vs the rated enemy). Spec: 2000-1500 x1.0, 1499-1000 x1.15,
		-- 999-500 x1.3, under 500 x1.5. A tier applies when rating >= Min.
		-- Color is the rating text's colour in that tier.
		Tiers = {
			{ Min = 1500, Multiplier = 1.0, Color = { 255, 255, 255 } },
			{ Min = 1000, Multiplier = 1.15, Color = { 255, 225, 90 } },
			{ Min = 500, Multiplier = 1.3, Color = { 255, 150, 60 } },
			{ Min = -math.huge, Multiplier = 1.5, Color = { 255, 70, 70 } },
		},
		FinisherDamage = 25, -- heavy damage; never lethal (it always leaves at least 1 HP: no lethal domains)
		FinisherHitstopFrames = 20, -- spec
		FinisherKnockbackSpeed = 30,
		FinisherKnockupSpeed = 30,
		FinisherKnockbackFrames = 10,
		FinisherRagdollFrames = 90, -- long enough to still be down when the cutscene's knockback lands (unescapable)
		FinisherSlowMoScale = 0.3,
		FinisherSlowMoSeconds = 0.4,
		EndAfterFinisher = true,
		ChatIntervalSeconds = 1.1, -- how often the fake chat posts a message
		BigHitDrop = 100, -- rating drops this big make chat react
		HeadsetColor = { 30, 30, 34 },
		ChatMaxLines = 9, -- lines visible in the stream chat column
		StudioTint = { 150, 110, 255 }, -- colour of the studio ring, glitch and lighting tint
		StudioTintStrength = 0.12, -- how strongly the world is tinted while the domain is up (0-1)
		FinisherText = "IT'S THREE HUNDRED?!",
		FinisherRookScale = 6, -- size of the rook that falls from the sky
		FinisherRookDropStuds = 90, -- how high above the enemy it starts
		ShatterShards = 18, -- glass shards on impact
	},
}

--------------------------------------------------------------------------------------------------
-- CUTSCENE SHOT LISTS (seconds). Every cutscene goes through the shared system and must stay under
-- Config.Cutscene.MaxSeconds. LockParticipants: everyone involved is frozen and invulnerable throughout.
--------------------------------------------------------------------------------------------------
Config.Cutscenes = {
	-- THE ROOOOK!: camera-only beat for the thrower (the throw happens before we know if it hits).
	RookTrack = {
		Letterbox = false,
		LockParticipants = false,
		Shots = { { Name = "TrackRook", Seconds = 6 / 60 } },
	},
	-- En Passant capture (~0.8s, spec).
	EnPassantCapture = {
		Letterbox = false,
		LockParticipants = true,
		Shots = {
			{ Name = "SnapSide", Seconds = 0.2 }, -- 0.2s slow-mo, camera snaps to the side
			{ Name = "GhostStrike", Seconds = 0.35 }, -- ghost pawn strikes from behind
			{ Name = "HolyHell", Seconds = 0.25 }, -- text pop + voice line
		},
	},
	-- Guess the Elo wind-up (1.25 s, combat systems v2). Nobody is locked or invulnerable: a hit on Gotham cancels
	-- it. Only Gotham's camera moves. Must add up to Characters.Gotham.Domain.WindUpFrames.
	DomainCast = {
		Letterbox = false,
		LockParticipants = false,
		Shots = {
			{ Name = "Headset", Seconds = 0.45 }, -- Gotham puts on a headset
			{ Name = "Glitch", Seconds = 0.45 }, -- the glitch builds
			{ Name = "Rating", Seconds = 0.35 }, -- over the shoulder at the enemy, just before the studio opens
		},
	},
	-- Counter-Gambit landing (~0.35 s): both fighters locked and invulnerable while Gotham hits back. No camera move.
	CounterStrike = {
		Letterbox = false,
		LockParticipants = true,
		Camera = false,
		Shots = {
			{ Name = "Read", Seconds = 0.12 }, -- the counter triggers
			{ Name = "Strike", Seconds = 0.23 }, -- the strike lands at the start of this shot
		},
	},
	-- The 300 finisher (~4s in the spec; kept under the 4s rule).
	Finisher = {
		Letterbox = true,
		LockParticipants = true,
		Shots = {
			{ Name = "Freeze", Seconds = 0.3 }, -- everything freezes
			{ Name = "Webcam", Seconds = 1.1 }, -- snap to the webcam: "IT'S THREE HUNDRED?!"
			{ Name = "SkyWhip", Seconds = 0.5 }, -- camera whips up to the sky
			{ Name = "RookFall", Seconds = 0.6 }, -- a giant rook falls
			{ Name = "Impact", Seconds = 0.8 }, -- hitstop, white flash, glass shatter
			{ Name = "Return", Seconds = 0.4 }, -- back to the arena
		},
	},
}

return Config

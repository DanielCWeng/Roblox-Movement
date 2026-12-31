--!strict
--[[
	Fight: the rules around the kits: health, the Eval bar, statuses, awakenings, domains, clashes, scenes, K.O.s.
	What each rule is for is explained in docs/v3/CHARACTERS.md (shared rules) and docs/v3/CUTSCENES.md.
]]

local Fight = {}

Fight.Health = {
	Base = 100, -- characters set their own, 90 to 110
	RegenDelaySeconds = 6, -- without giving or taking damage
	RegenPerSecond = 5, -- never in a duel
	KnockoutHeal = 25,
	HurtboxHalfSize = { 1.6, 2.7, 1.3 },
}

-- The fifty-point rule: a combo that has done this much ends itself. The victim drops and is safe until standing.
Fight.Combo = { DamageCap = 50, FreeFramesToReset = 40 }

-- Three punches on somebody set them up: a skill that lands before they are out of it is back sooner. The other half of
-- Feel.Miss: a skill thrown out blindly costs more, one that belongs to a combo costs less.
Fight.SetUp = { Punches = 3, CooldownLeft = 0.6 }

-- The Eval bar. Kept on a K.O.; emptied by awakening.
Fight.Eval = {
	Max = 100,
	PerDamageDealt = 0.625, -- a whole K.O. is about two thirds of the bar
	PerDamageTaken = 0.25,
	DisplayMaxPawns = 9.9,
	MateText = "MAX",
}

Fight.Awakening = {
	DurationSeconds = 40, -- a domain stops this clock
	Heal = 20,
	CooldownMultiplier = 0.75,
	DomainsPerAwakening = 1,
	DomainRetrySeconds = 4,
	PushRadius = 12, -- people this close are nudged back when it starts
}

Fight.Statuses = {
	-- Acting hurts: the next attack, dash or block costs Damage and staggers. Walking and waiting are free.
	Zugzwang = { Seconds = 2.5, Damage = 10, StaggerFrames = 20 },
	Pinned = { Seconds = 1.2, SpeedMultiplier = 0.5 }, -- no dashes
	Tilted = { Seconds = 5, DamageMultiplier = 0.8 },
	Slowed = { Seconds = 2, SpeedMultiplier = 0.7 },
	Misfire = { Seconds = 6, CooldownSeconds = 3 }, -- the next skill slips out of their hands
	Traded = { Seconds = 5 }, -- one skill slot is locked. Never M1, dash or block.
	-- The four skills lie on each other's buttons. Whoever has switched that off (Settings, Shuffles) keeps them where they are,
	-- but they rest for RestSeconds.
	Shuffled = { Seconds = 3.5, RestSeconds = 1.4 },
}

Fight.Domain = {
	WindUpSeconds = 1.25, -- a hit cancels it
	CastRadius = 40,
	FloorRadius = 60,
	MarkDistance = 16, -- where caster and victims stand when the world has changed
	ArcDegrees = 28, -- between two victims, on the circle around the caster
	SafeSecondsAfter = 0.3,
	ShellRadius = 18, -- what it looks like from outside
	ShellHeight = 18,
	ShellHealth = 100, -- people outside can break it
	CloseSeconds = 0.6, -- the world falls apart around them, then they are back
	EmptySeconds = 0.7, -- after the last one but the owner has gone; with CloseSeconds never more than 1.5
	DoubtSeconds = 1, -- a client whose picture disagrees with the server for so long believes the server
	ShellMapDamageMultiplier = 2,
	MinSecondsBetweenPerVictim = 20,
	Slots = 4, -- interiors that can be open at once
	MaxVictims = 6,
}

Fight.Clash = {
	WindowSeconds = 1.25,
	Range = 40,
	Seconds = 15,
	HitsToWin = 16, -- the seam moves 60 / 16 studs per hit
	WarnLead = 8,
	LoserRefund = 0.75,
	DamageShare = 0.4, -- of a punch; it never kills
	FinalSeconds = 3,
}

Fight.KingWalk = {
	ClashWindowSeconds = 1.5,
	ClashRange = 20,
	Heal = 15,
	TruceSeconds = 3,
	BurstRadius = 14,
	EndApart = 18,
	-- What the laughter does to whoever stands too close.
	Burst = { Damage = 5, Down = 45, Stop = 6, Launch = { Distance = 14, Height = 5 }, Shake = "Medium" },
}

Fight.Scenes = {
	MaxSeconds = 9,
	FullAgainAfterSeconds = 180, -- per caster and scene
	WatchdogSeconds = 0.5,
	LateSkipSeconds = 1,
	SkipHoldSeconds = 0.4, -- hold jump; with several players involved, all of them have to
	HandBack = { Full = 0.4, Short = 0.3, Cut = 0.15 }, -- seconds of the last shot; everybody can act from its start on
	LetterboxHeight = 0.11,
	LetterboxSeconds = 0.12,
	-- The scenes that belong to nobody, like Character.Scenes.
	Shared = {
		ClashOpen = {
			Full = 5.55,
			Short = 2.6,
			Marks = { Swap = 3.35, Return = 5.1 },
			ShortMarks = { Swap = 0.8, Return = 2.3 },
		},
		ClashEnd = {
			Full = 3.1,
			Short = 2.55,
			Marks = { Rule = 1.9, Return = 2.75 },
			ShortMarks = { Rule = 1.6, Return = 2.25 },
		},
		Collide = { Full = 1.5, Cut = true, Marks = { Return = 1.4 }, ShortMarks = {} }, -- a signature cut, see Fight.Cuts
		DoubleKingWalk = { Full = 6.85, Short = 2.9, Marks = { Hit = 4.85 }, ShortMarks = { Hit = 1.4 } },
	},
	BystanderRadius = 60,
}

-- Signature cuts: how seldom they come. server/Fight/Cuts
Fight.Cuts = {
	EverySeconds = 40, -- for each player, whatever cut it is
	SameEverySeconds = 100,
	AloneStuds = 35, -- a third fighter this close: no cut
	OtherVictoryShare = 0.3, -- of the duels won by somebody who has two pictures for it
	ClashFrames = 6, -- both blows within so many frames
	ClashMostFrames = 60, -- slow moves don't clash
	ClashStuds = 11,
	ClashApartStuds = 9,
	ClashApartFrames = 14,
}

Fight.Knockout = {
	AssistDamage = 20,
	CreditSeconds = 15, -- the K.O. goes to whoever did the most damage in this time
	CombatTagSeconds = 10,
	ToppleSeconds = 0.8,
	ShowSeconds = 2.2,
	SlowRate = 0.45,
	SlowSeconds = 0.35,
}

Fight.Minions = { PerOwner = 8, PerServer = 40 }

Fight.Outnumbered = { Radius = 30 }

return Fight

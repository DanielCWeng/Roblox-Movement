--!strict
--[[
	Practice: the dummies in the training bays and the sparring partner. The partner plays any character: its openers,
	punishes and finishers come from Sparring in the character's data file.
]]

local Practice = {}

Practice.Dummy = {
	Health = 100,
	AutoHealAfterSeconds = 5, -- full again when nobody has hit it for this long
	RespawnSeconds = 2,
	-- What a training dummy can be told to do. The interface lists them in this order.
	-- "Sparring" is not a mode of a dummy: a partner stands there instead.
	Modes = { "Stand", "Block", "Block after first hit", "Hit back", "Dash", "Throw", "Jump" },
	Block = { RepressIntervalSeconds = 2.5, ReleaseSeconds = 0.25 },
	HitBack = { IntervalSeconds = 1.6 },
	Throw = { IntervalSeconds = 2, Range = 60 }, -- the pawn itself: shared/Characters/Dummy
	Dash = { IntervalSeconds = 1.4, Room = 9 },
	Jump = { IntervalSeconds = 1.4, AgainAfterSeconds = 0.26 }, -- every other time a second one in the air
	HitBackRange = 7,
	GuardAfterHitSeconds = 1.6, -- "Block after first hit" lets go when nothing has come for this long
}

Practice.PartnerName = "Clockwork Bishop"
Practice.KingName = "The Lone King"

Practice.Sparring = {
	DefaultDifficulty = "Normal",
	-- ReactionSeconds: delay before it answers anything, with jitter. The three chances: what it does when you attack;
	-- the rest of the time it takes the hit. Aggression 2 waits half as long between attacks. WindedSeconds: so long it stands
	-- there open after its string, counted from when the other one is on their feet. MashBlockChance: on top of BlockChance,
	-- for whoever only hammers on the punch button; the answer has SoftHits punches.
	Difficulties = {
		-- For somebody's first fight: it comes at them and hits, but is easy to read and hardly defends itself.
		First = {
			ReactionSeconds = 0.5,
			BlockChance = 0.08,
			DashChance = 0,
			ParryChance = 0,
			Aggression = 0.55,
			EscapeChance = 0,
			SkillChance = 0.12,
			WindedSeconds = 1.6,
			MashBlockChance = 0.6,
			SoftHits = 2,
		},
		Easy = {
			ReactionSeconds = 0.38,
			BlockChance = 0.15,
			DashChance = 0.07,
			ParryChance = 0.02,
			Aggression = 0.6,
			EscapeChance = 0.25,
			SkillChance = 0.25,
			WindedSeconds = 1.1,
			MashBlockChance = 0.6,
			SoftHits = 3,
		},
		Normal = {
			ReactionSeconds = 0.25,
			BlockChance = 0.30,
			DashChance = 0.15,
			ParryChance = 0.05,
			Aggression = 1.0,
			EscapeChance = 0.5,
			SkillChance = 0.5,
		},
		Hard = {
			ReactionSeconds = 0.17,
			BlockChance = 0.40,
			DashChance = 0.20,
			ParryChance = 0.10,
			Aggression = 1.5,
			EscapeChance = 0.8,
			SkillChance = 0.75,
		},
	},
	DifficultyOrder = { "Easy", "Normal", "Hard" }, -- what one can choose in a bay

	--[[
		The partners who walk about the town grow with whoever they fight: a K.O. against them is one step up, one by them
		a step down (server/Modes/Ladder). They come to people by themselves, one at a time.
	]]
	Ladder = { "First", "Easy", "Normal", "Hard" },
	Roaming = {
		SightStuds = 90, -- the first spawn is 69 studs from where they stand
		LeashStuds = 105, -- from their own place: whoever goes exploring is left in peace
		BreathSeconds = 4, -- after a K.O. before the next one comes
		ProvokedSeconds = 10, -- hit one that is waiting for its turn and it won't wait
	},

	ReactionJitter = 0.3,
	MinReactionSeconds = 0.1,
	NewExchangeAfterSeconds = 0.6, -- attacks closer together than this are one string: one defence choice each
	BlockHoldSeconds = 0.6,
	ParryLeadSeconds = 0.05,
	ParryReleaseSeconds = 0.2,
	DefenceGiveUpSeconds = 0.5,

	WalkSpeed = 16,
	AttackRangeStuds = 4.5,
	PunchInsideStuds = 5, -- whoever has a longer punch begins farther out: so far inside its reach
	ChaseSlackStuds = 3,
	SpacingStuds = 10,
	SpacingToleranceStuds = 2,
	StrafeStepStuds = 5,
	StrafeSwitchSeconds = { 0.8, 1.8 },
	NeutralSeconds = { 0.8, 2.0 },
	ApproachGiveUpSeconds = 3,
	FrontDashMinStuds = 16,
	FrontDashChance = 0.35,
	JumpInFromStuds = 14, -- on its way in it may come over your head instead
	JumpInChance = 0.22, -- per approach, times Aggression
	JumpAgainChance = 0.6, -- of a jump that has a second one
	JumpAgainSeconds = { 0.16, 0.34 },
	ComboHits = 4,
	ForgetMashingSeconds = 4, -- after the last punch
	PostComboPauseSeconds = 0.6, -- your turn
	AwakenSeconds = { 0.8, 2.5 }, -- how long it waits with a full meter
	AimLagSeconds = 0.12, -- its aim follows you this much late
	ShuffleLearnSeconds = 1.8, -- so long its fingers go to where a skill was before they were shuffled
	SightStuds = 45, -- a partner without an opponent of its own takes on whoever comes this near

	PromptHoldSeconds = 1.0,
	PromptRangeStuds = 12,
	StopDistanceStuds = 60,
	HomeToleranceStuds = 1.5,
	ReturnTimeoutSeconds = 6,
}

return Practice

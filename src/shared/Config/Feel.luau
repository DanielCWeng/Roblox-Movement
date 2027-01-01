--!strict
--[[
	Feel: every number that decides how the game feels to control. The reasons are in docs/v3/FEEL.md.

	Units: f = frames at 60 per second. s = seconds. Speeds are studs per second. A fighter is about 5.4 studs tall.
	Change a number here, press Play, feel the difference. Nothing else needs editing.
]]

local Feel = {}

Feel.FPS = 60

Feel.Walk = {
	Speed = 17,
	BackwardsSpeed = 14, -- walking away from where you face (only possible with the lock on)
	SprintSpeed = 27,
	SprintDelaySeconds = 0.25, -- walk this long before the sprint builds up by itself
	SprintConeDegrees = 55, -- with the lock on, only moving this close to straight ahead sprints
	Acceleration = 130, -- standing to walking in 0.13 s
	SprintAcceleration = 40, -- walking to sprinting in 0.25 s
	Deceleration = 190, -- walking to standing in 0.09 s
	AirAcceleration = 45, -- a jump keeps the speed it had
	TurnDegreesPerSecond = 720, -- body turn with the lock off
	ReverseKeep = 0.6, -- speed kept when you reverse direction: a small skid
	BrakeSeconds = 0.1, -- slide after letting go of the stick at a sprint
	SlowInSeconds = 0.08, -- easing into a slowdown (attack, block)
	SlowOutSeconds = 0.18, -- and back out of it
	BodyRadius = 2.2, -- fighters don't collide; closer than this they drift apart
	MakeRoomSpeed = 14, -- at most this fast
	PersonalSpace = 3.8, -- steps and slides stop this far from whoever is in front: any closer and two fighters are one blob
	StepUp = 1.4, -- things this high are walked and dashed up; higher ones are hopped over
	StepDown = 1.3, -- and over an edge no deeper than this the feet stay on the ground
}

Feel.Jump = {
	Power = 44, -- 4.9 studs high, 0.45 s in the air
	CoyoteFrames = 6, -- you can still jump this long after walking off an edge
	BufferFrames = 8, -- a press this long before landing jumps on landing
	HardLandingStuds = 14, -- falls higher than this land in a crouch, or a roll if you are moving
	HardLandingFrames = 10,
	RollKeepsSpeed = true,
	-- The second jump, in the air. It ends a fall, and the stick turns the flight.
	Air = {
		PerJump = 1, -- between two floors, like the dash
		Power = 40.5, -- 4.2 studs: 85 % of the first
		TurnShare = 0.7, -- this much of the speed goes where the stick points; the rest keeps its way
		LandingFrames = 5, -- a press this short before the floor waits for it and is a jump from the ground
		Fov = 3, -- degrees the view opens for a moment
		CameraLag = 0.35, -- share of the leap that the view stays behind at first, and comes after softly
		CameraLagSharpness = 9,
	},
}

-- Sprinting into something low goes over it without a key press. Off during fights in a duel arena or a domain.
Feel.Vault = {
	MaxHeight = 4.5, -- hop over
	MaxClimbHeight = 8.5, -- grab the edge and pull up
	MaxDepth = 5,
	EavesStuds = 3, -- a roof that sticks out this far over its wall can still be climbed
	VaultFrames = 16,
	ClimbFrames = 28,
	MinSpeed = 20,
	GiveUpStuds = 1.2, -- as far behind the way it should have gone, the body is stopped by something and falls
	RetrySeconds = 1.5, -- an edge that didn't let one over isn't tried again before this
	SameEdgeStuds = 3,
}

-- A body that hangs in the air because things on both sides hold it is let go to the nearest free side.
Feel.Release = {
	Seconds = 0.4, -- after this long without getting away
	Studs = 1, -- getting away is farther than this. The top of a jump takes 0.2 s
	StandsSeconds = 0.15, -- a floor under the feet for this long counts; less is trembling
	Reach = 5, -- how far aside a free place is looked for
	Lift = 5, -- and how far up
	Frames = 14,
	-- The net under everything else: whoever has pressed a direction for so long without getting away, on a floor or not,
	-- and doesn't simply run against a wall, is let go as well.
	PushedSeconds = 1.5,
	WallBehind = 2, -- studs of room to the back that somebody has who only runs against a wall
}

-- Whoever runs into an edge with one shoulder is moved past it.
Feel.Slip = {
	StoppedSpeed = 6, -- studs per second: whoever gets on slower than this has something in the way
	Reach = 2.75, -- studs to the side: more than that is a wall, not an edge
	Shoulder = 1.05, -- half a body, and a hair
	Ahead = 1.6, -- studs there must be free
	Speed = 16, -- studs per second to the side
}

-- Share of the walking speed you keep, when a move does not set its own.
Feel.SpeedDuring = { M1 = 0.55, Skill = 0.35, Recovery = 0.55, Block = 0.45, Hitstun = 0, Counter = 0 }

--[[
	M1 string. From the contact of one hit to the contact of the next, the attacker needs:
	  Active + Recovery of this hit + Startup of the next hit.
	Stun must always be at least SpareFrames longer than that, or the string is not a combo online (tests check it).
]]
Feel.M1 = {
	SpareFrames = 10,
	ChainWindowFrames = 36, -- press the next one this long after a swing ends, or the string starts over
	StringEndLockFrames = 120, -- after hit 4: whoever only hammers on the button stands there for two seconds
	BlockedRecoveryMultiplier = 2, -- a blocked swing recovers this much slower: the blocker gets a turn
	StepStuds = 2.2, -- the step forward, added to the speed you already have
	StepFrames = 8,
	PullStuds = 1, -- a landed hit draws the victim this much toward the ideal punching distance
	IdealDistance = 4,
	Hits = {
		{ Name = "One", Startup = 11, Active = 3, Recovery = 10, Damage = 3, Stun = 36, Stop = 3, Guard = 10 },
		{ Name = "Two", Startup = 11, Active = 3, Recovery = 10, Damage = 3, Stun = 38, Stop = 3, Guard = 10 },
		{ Name = "Three", Startup = 12, Active = 3, Recovery = 12, Damage = 4, Stun = 42, Stop = 4, Guard = 10 },
		{ Name = "Four", Startup = 15, Active = 4, Recovery = 24, Damage = 4, Stun = 0, Stop = 7, Guard = 25 },
	},
	Shape = { Kind = "Box", Size = { 7, 7, 7 }, Offset = { 0, 0, -4 } },
	-- Hit 4 decides what happens to them.
	Finishers = {
		Launcher = { Launch = { Distance = 14, Height = 4 }, Down = 50 },
		-- Holding jump when hit 4 starts. You rise with them.
		Uppercut = { Launch = { Distance = 4, Height = 12 }, Down = 62, Rise = 9 },
		-- Falling when hit 4 starts. Beats block and reaches fighters on the floor.
		-- You hang in the air during the wind-up (Hop) and come down with the hit.
		Downslam = {
			Launch = { Distance = 2, Height = -1 },
			Down = 56,
			BreaksGuard = true,
			Grounded = true,
			Stop = 9,
			Hop = { Frames = 15, Distance = 2, Height = 2 },
			-- Then straight down with the fists ahead, from as high as two jumps go. The blow stays open longer than the
			-- way down takes: the server sees a player's body land a few frames after the button that sent it there.
			Dive = { Speed = 90, Forward = 6 },
			Active = 12,
			Recovery = 16,
		},
	},
	RisingMinSpeed = 1,
	GroundProbeStuds = 1,
}

-- A skill struck with one's own body that got through to nobody leaves its owner open for longer: so many times its recovery.
-- Without this a skill thrown out blindly costs nothing but its cooldown.
Feel.Miss = { RecoveryMultiplier = 2, MostFrames = 24 }

--[[
	Dash speed over time: speed(u) = (Distance / T - Exit) * (Sharpness + 1) * (1 - u) ^ Sharpness + Exit
	It covers Distance exactly, starts fastest and ends at walking or sprinting speed.
]]
Feel.Dash = {
	Side = { Distance = 17, Frames = 18, ExitSpeed = 17, Sharpness = 1, IFrames = { From = 2, To = 12 }, Cooldown = 2 },
	Back = { Distance = 15, Frames = 16, ExitSpeed = 14, Sharpness = 1, IFrames = { From = 2, To = 9 }, Cooldown = 2 },
	Front = {
		Distance = 24,
		Frames = 20,
		ExitSpeed = 27,
		Sharpness = 1,
		Cooldown = 5,
		MinFrames = 6, -- the strike never comes sooner, so it can be seen
		StopShort = 4, -- stops this far from the first fighter in its path and strikes there
		ReachSlack = 1.5, -- the server lets it strike this much earlier: both saw the other a little off
		Strike = {
			Active = 4,
			Recovery = 14,
			WhiffRecovery = 22,
			Damage = 5,
			Stun = 36,
			Stop = 5,
			Guard = 20,
			BlockedStun = 30, -- the dasher is open this long if it is blocked
			Shape = { Kind = "Box", Size = { 7, 7, 7 }, Offset = { 0, 0, -4 } },
		},
	},
	-- Your front dash is not ready and someone runs from you: Q with W catches up instead. No strike.
	Chase = {
		Distance = 20,
		Frames = 18,
		ExitSpeed = 27,
		Sharpness = 1,
		Cooldown = 1.2,
		StopShort = 3.8,
		ConeDegrees = 15,
		Range = 60,
		RunnerSpeed = 8,
	},
	-- Side and back dash share one cooldown. The front dash has its own.
	SteerDegreesPerSecond = { Side = 180, Back = 180, Front = 120, Chase = 200 },
	SteerUntil = 0.75, -- part of the dash during which it can be steered
	FrontConeDegrees = 50, -- stick within this of forward = front dash; within the same of back = back dash
	NoDirection = "Front",
	PerJump = 1, -- dashes in the air; they stop a rise, then you fall as usual
	CancelStartupFrames = 6, -- a side or back dash may cancel the first frames of your own M1 or skill
}

-- Aiming a cord (Control/Grip) and checking it (server). How it swings is in the move that throws it (Core/Rope).
Feel.Cord = {
	-- Lines felt from the body when the middle of the screen has nothing to swing from: degrees over the horizon, one row a
	-- frame, and degrees to the sides of where the camera looks.
	Rises = { 14, 26, 40, 54, 68 },
	Asides = { -32, -16, 0, 16, 32 },
	BestRise = 42, -- the angle that makes the best swing; looking higher asks for a higher place
	RiseWeight = 0.5, -- degrees too high or too low count half as much as degrees to the side
	LongEnough = 45, -- studs: longer cords swing further, up to here
	LengthWeight = 0.3, -- degrees a stud of it is worth
	KeepDegrees = 14, -- so much better something else has to be before the mark moves
	MostDegrees = 34, -- further off than this isn't where anybody looked
	TaggedDegrees = 26, -- places put up for it: this far from the middle of the screen
	Slack = 10, -- studs a body may be elsewhere on the server
	AfterSeconds = 1.1, -- how long the speed of a swing is still allowed after it
}

Feel.PerfectDodge = {
	WindowFrames = 9, -- from the moment the dash reaches the server
	SlowRate = 0.35,
	SlowSeconds = 0.35, -- only the two fighters involved
	CounterDamage = 1.5, -- your next hit within CounterSeconds
	CounterSeconds = 2,
	CounterMaxBonus = 8,
	RefundsDash = true,
}

Feel.Block = {
	FrontArcDegrees = 180,
	SkillChip = 0.25, -- blocked skills still do this share of their damage; blocked M1s do nothing
	GuardMeterMax = 100,
	GuardRegenDelaySeconds = 1.5,
	GuardRegenPerSecond = 30,
	GuardBreakStunFrames = 60,
	M1BlockstunFrames = 10,
	SkillBlockstunFrames = 16, -- you stay in the block, you just can't act out of it
	RaiseFrames = 0, -- the guard is up the frame it arrives
}

Feel.Parry = {
	WindowFrames = 9, -- counted from the moment the press reaches the server, so ping never shortens it
	AttackerStunFrames = 42,
	StopFrames = 8,
	RepressLockoutFrames = 24, -- pressing again sooner gives a block without a parry
}

Feel.Hitstop = {
	BlockedMultiplier = 0.6,
	CrowdMultiplier = 0.6, -- when three or more fighters are within CrowdRadius
	CrowdRadius = 20,
	MaxFrames = 14,
	CreepSpeed = 0.06, -- the attacker's pose keeps creeping instead of stopping dead
	ShakeStuds = 0.35, -- the victim's picture shakes, the body does not
}

Feel.Ragdoll = {
	SlamSpeed = 90, -- studs per second downwards, for a launch with a height below 0
	DefaultFrames = 45,
	MinFrames = 12,
	GetUpFrames = 16, -- cannot be hurt, cannot act
	WakeUpIFrames = 30, -- cannot be hurt; attacking ends it
	LandingSteerStuds = 5, -- holding a direction moves where you land
	HitsExtendRagdoll = false,
	GroundedHitsPerKnockdown = 1,
}

-- Your chess clock pays for getting up early.
Feel.Clock = {
	StartSeconds = 10,
	MaxSeconds = 10,
	EscapeCostSeconds = 6,
	IncrementSeconds = 0.5, -- per landed move, not per hit of a barrage
	RefillPerSecond = 0.3,
	LowTimeSeconds = 6,
	EscapeEarliestFrames = 10,
	EscapeIFrames = 14,
}

-- "Simul": two different enemies hit you within WindowSeconds, so you may burst out even while stunned.
Feel.Simul = {
	WindowSeconds = 1.75,
	OpenSeconds = 1.5,
	Heal = 10,
	RefillClock = true,
	Radius = 12,
	PushStuds = 8,
	CooldownSeconds = 12,
}

-- One buffer for everything: move ends, stun ends, cooldown ends, get-up ends, scene ends.
-- Slack: the server waits this much longer, because a press may have overtaken what it waits for on the way.
Feel.Buffer = { Frames = 12, Slack = 6 }

Feel.Network = {
	SmoothingSeconds = 0.1, -- how far behind other players are drawn
	BodyDelaySeconds = 0.03, -- by how much a body's movement reaches the server later than its player's buttons
	PlacedSlackSeconds = 0.08, -- how much longer than the ping a teleported body may still be heard of from its old place
	MaxRewindSeconds = 0.35, -- attacks are judged where the attacker saw the target
	HistorySeconds = 0.6,
	AlsoCheckCurrentPosition = true,
	MaxLateDefenceSeconds = 0.25, -- a block or dash made before the hit could be seen still counts, up to this ping
	LateDefenceSlackFrames = 3, -- pings are only known roughly
	CorrectionSeconds = 0.12, -- a wrong prediction eases back
	SnapStuds = 8, -- unless it is wronger than this
	InputsPerSecond = 25,
	OldKitSeconds = 0.4, -- after the buttons have changed a press may still mean what they were
	EitherWayStuds = 5, -- this close to the floor the player's screen decides whether they stand or fly
}

-- The server's check that a body only moves as fast as it was allowed to. Walking counts as sprinting; dashes, pushes and
-- moves add what they cover.
Feel.MoveBudget = {
	Slack = 1.15,
	CapStuds = 30, -- what a body that stood still may cover at once: a second of lag at a sprint
	DebtStuds = 25, -- this far beyond everything allowed is no accident
	FreeRise = 60, -- studs per second upwards that never count: jumps, steps, ragdolls
	AfterCorrectionSeconds = 0.6,
	-- Upwards: one jump, one more in the air, a climb beside a wall, and whatever the server lifts them.
	Rise = {
		Slack = 2,
		GraceSeconds = 0.6, -- so long the button may arrive after the body that has already jumped
		MemorySeconds = 0.35,
		LiftSeconds = 1.5,
		FloorStuds = 2.6, -- the lowest point of a jump on the spot is seldom seen: this near was on the floor
		WallStuds = 3,
		EdgeStuds = 2, -- so far over the edge of a wall that is being climbed the feet may be
	},
	-- In the air and not coming down: nobody we haven't lifted stays up for long. A flight with both jumps takes under a second.
	Hang = {
		Seconds = 4,
		DropStuds = 6, -- whoever has fallen this far is falling
		NewsSeconds = 0.25, -- without news of the body for longer, the time doesn't count
	},
}

Feel.Camera = {
	FieldOfView = 70, -- players can set 60 to 100
	SprintFov = 6,
	SprintFovSeconds = 0.25,
	FrontDashFov = 9,
	SideDashFov = 3,
	HitFov = { Light = -3, Medium = -6, Heavy = -7 }, -- a quick push in when your own blow or theirs lands; none for Tiny
	HitFovSeconds = 0.18,
	FovInFrames = 2,
	MaxFovAdd = 12,
	Distance = 12.5,
	MinDistance = 0.5,
	MaxDistance = 26,
	ShoulderOffset = { 2.4, 1.1 }, -- right, up, with the lock on: far enough to see past oneself whom one is punching
	ShoulderSharpness = 14, -- how fast the shoulder moves in and out
	HeadFollow = 0.5, -- 0 = off, 1 = glued to the head. A setting.
	HeadFollowSharpness = 10,
	WallRadius = 0.4,
	WallEaseSharpness = 9, -- in front of a wall at once, back out again gently
	WallLeapStuds = 1.5, -- a view that goes back by more than this in one frame comes from a wall, not from a wheel
	GlassFrom = 0.25, -- transparency from which a part is no wall for the camera; Roblox's own one draws the line there too
	SceneBlendSeconds = 0.35,
	-- After a scene: a way home longer than this, or a turn wider than this, is a cut and not a flight.
	CutHomeStuds = 18,
	CutHomeDegrees = 100,
	AroundHeadStuds = 3.5, -- the flight home passes the own head at least this far away
}

Feel.Shake = {
	Tiny = { Amplitude = 0.15, Frequency = 30, Seconds = 0.12 }, -- M1 1 to 3
	Light = { Amplitude = 0.36, Frequency = 26, Seconds = 0.2 }, -- M1 4, blocks, parries
	Medium = { Amplitude = 0.55, Frequency = 22, Seconds = 0.26 }, -- skills
	Heavy = { Amplitude = 1.2, Frequency = 16, Seconds = 0.45 }, -- signature hits, domains
	Most = 1.1, -- studs, whatever comes together: more, and one loses sight of whom one aims at
	Roll = 0.4, -- degrees per 0.1 of amplitude; never pitch or yaw, they would turn your aim
	BystanderScale = 0.3,
	BystanderRadius = 60,
}

-- Whoever is hit by you, or hits you, is white for a moment: the eye finds the blow before it reads the number.
Feel.HitFlash = {
	Seconds = 0.09,
	Transparency = 0.3, -- white enough to be seen, and one still sees who it is
	DimTransparency = 0.65, -- with bright flashes off
	Grow = 1.16, -- larger than the limbs: over a jacket too
	PunchPitch = 0.07, -- each punch of a string sounds this much higher than the one before
}

-- The moment you knock somebody out: Screens/KnockoutStamp.
Feel.KnockoutMoment = {
	Shake = "Heavy",
	Fov = -10, -- a hard push in, and slowly back
	FovSeconds = 0.45,
	Flash = 0.4,
	FlashSeconds = 0.14,
}

-- A whole combo has landed: a smaller push than for a K.O.
Feel.ComboMoment = { Fov = -5, FovSeconds = 0.35, Flash = 0.22, FlashSeconds = 0.1 }

-- Who your attack turns to when the lock is off, and how much help touch and gamepad get.
Feel.Aim = {
	M1Range = 10,
	StickConeDegrees = 60, -- first choice: an enemy this close to the direction you hold
	CameraConeDegrees = 60, -- second choice: an enemy this close to the middle of the screen
	TouchConeDegrees = 80,
	SkillPullDegrees = { Mouse = 0, Gamepad = 10, Touch = 16 },
	WindupTurnFrames = 3, -- the body reaches the attack direction this fast
	ActiveTurnDegreesPerSecond = 180,
	HoldAfterAttackSeconds = 0.25, -- with the lock off the body stays on target this long
	LockOnRange = 85, -- gamepad lock-on
	LockOnStrength = 6,
	LockOnBreakStuds = 100,
}

return Feel

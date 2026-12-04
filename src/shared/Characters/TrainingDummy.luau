--!strict
--[[
	Training dummy: built as a character so it runs through exactly the same combat core as players.
	Its brain (src/server/Dummy) presses its "buttons" depending on the behaviour mode.
	Pure module (Config is passed in).
]]

local TrainingDummy = {}

function TrainingDummy.build(Config: any, MoveDefs: any): any
	local D = Config.Dummy
	local moves: { [string]: any } = MoveDefs.basics(Config)

	-- Long dash used by "Dash spam" mode (no i-frames, passes through the player).
	moves.Dash_Spam = {
		Id = "Dash_Spam",
		Kind = "Dash",
		Category = "Evasive",
		Startup = 0,
		Active = D.DashSpam.TotalFrames - 4,
		Recovery = 4,
		IFrames = nil,
		AllowStartupIFrames = false,
		IsDodge = false,
		IsDash = true,
		CooldownKey = nil,
		CooldownSeconds = 0,
		Trackable = false,
		Animation = "DashFront",
		Hit = nil,
		Params = { DashType = "Front", Distance = D.DashSpam.Distance, TotalFrames = D.DashSpam.TotalFrames },
	}

	moves.Strike = {
		Id = "Strike",
		Kind = "Melee",
		Category = "Attack",
		Startup = D.Strike.Startup,
		Active = D.Strike.Active,
		Recovery = D.Strike.Recovery,
		IFrames = nil,
		AllowStartupIFrames = false,
		IsDodge = false,
		IsDash = false,
		CooldownKey = "Strike",
		CooldownSeconds = D.Strike.CooldownSeconds,
		Trackable = true,
		Animation = "DummyStrike",
		Hit = MoveDefs.hit(D.Strike, { Shake = "Light" }),
		Params = { LungeSpeed = 8 },
	}

	moves.Counter = {
		Id = "Counter",
		Kind = "Melee",
		Category = "Attack",
		Startup = D.Counter.StartupFrames,
		Active = D.Counter.ActiveFrames,
		Recovery = D.Counter.RecoveryFrames,
		IFrames = nil,
		AllowStartupIFrames = false,
		IsDodge = false,
		IsDash = false,
		CooldownKey = nil,
		CooldownSeconds = 0,
		Trackable = true,
		Animation = "DummyCounter",
		Hit = MoveDefs.hit({
			Damage = D.Counter.Damage,
			Hitstun = D.Counter.Hitstun,
			HitstopFrames = D.Strike.HitstopFrames,
			GuardDamage = D.Strike.GuardDamage,
			EloDrop = D.Strike.EloDrop,
			KnockbackSpeed = D.Strike.KnockbackSpeed,
			KnockbackFrames = D.Strike.KnockbackFrames,
			Hitbox = D.Strike.Hitbox,
		}),
		Params = { LungeSpeed = 12, BreaksOutOfStun = true },
	}

	moves.Throw = {
		Id = "Throw",
		Kind = "Projectile",
		Category = "Attack",
		Startup = D.Throw.Startup,
		Active = D.Throw.Active,
		Recovery = D.Throw.Recovery,
		IFrames = nil,
		AllowStartupIFrames = false,
		IsDodge = false,
		IsDash = false,
		CooldownKey = "Throw",
		CooldownSeconds = D.Throw.CooldownSeconds,
		Trackable = true,
		Animation = "DummyThrow",
		Hit = MoveDefs.hit(D.Throw, { Parryable = false, Counterable = false, Shake = "Light" }),
		Params = {
			Speed = D.Throw.SpeedStudsPerSecond,
			Range = D.Throw.RangeStuds,
			Radius = D.Throw.RadiusStuds,
			Visual = "DummyBall",
		},
	}

	return {
		Id = "TrainingDummy",
		DisplayName = "Training Dummy",
		MaxHealth = D.MaxHealth,
		WalkSpeed = D.WalkSpeed,
		M1Count = #Config.M1.Hits,
		Moves = moves,
		Slots = {},
		Special = nil,
		Awakening = nil,
		Passive = nil,
	}
end

return TrainingDummy

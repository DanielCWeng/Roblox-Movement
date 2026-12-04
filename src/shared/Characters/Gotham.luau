--!strict
--[[
	GothamChess: beginner-friendly brawler (anime archetype: the vessel brawler).
	Design: characters/gotham.md. Frame data and numbers: Config (M1, Dash, Characters.Gotham).

	A character is data: its moves (built from Config) and which input slot fires which move.
	Behaviour for each move Kind lives in src/server/MoveKinds; visuals in src/client/Visuals.
	Pure module (Config is passed in).
]]

local Gotham = {}

function Gotham.build(Config: any, MoveDefs: any): any
	-- M1 string (hit 4 has air versions) and the dashes (the forward dash ends in a strike).
	local moves: { [string]: any } = MoveDefs.basics(Config)

	local G = Config.Characters.Gotham

	-- Move 1: THE ROOOOK! (big-hit slot)
	local R = G.Rook
	moves.Rook = {
		Id = "Rook",
		Kind = "Rook",
		Category = "Attack",
		Startup = R.StartupFrames,
		Active = R.ActiveFrames,
		Recovery = R.RecoveryFrames,
		IFrames = nil,
		AllowStartupIFrames = false,
		IsDodge = false,
		IsDash = false,
		CooldownKey = "Rook",
		CooldownSeconds = R.CooldownSeconds,
		Trackable = true,
		Animation = "RookThrow",
		Hit = MoveDefs.hit({
			Damage = R.Damage,
			HitstopFrames = R.HitstopFrames,
			Shake = R.Shake,
			KnockbackSpeed = R.KnockbackSpeed,
			KnockupSpeed = R.KnockupSpeed,
			KnockbackFrames = R.KnockbackFrames,
			Ragdoll = true,
			RagdollFrames = R.RagdollFrames,
			Unescapable = R.Unescapable,
			GuardDamage = R.GuardDamage,
			EloDrop = R.EloDrop,
			Parryable = false,
			Counterable = false, -- a projectile
		}),
		Params = {
			Title = "THE ROOOOK!",
			Speed = R.SpeedStudsPerSecond,
			Range = R.RangeStuds,
			Radius = R.RadiusStuds,
			Visual = "Rook",
		},
	}

	-- Move 2: En Passant (counter slot)
	local E = G.EnPassant
	moves.EnPassant = {
		Id = "EnPassant",
		Kind = "EnPassant",
		Category = "Evasive",
		Startup = 0,
		Active = E.TotalFrames - E.RecoveryFrames,
		Recovery = E.RecoveryFrames,
		IFrames = E.IFrames,
		AllowStartupIFrames = false,
		IsDodge = true,
		IsDash = false,
		CooldownKey = "EnPassant",
		CooldownSeconds = E.CooldownSeconds,
		Trackable = false,
		Animation = "EnPassant",
		Hit = MoveDefs.hit({
			Damage = E.CaptureDamage,
			Hitstun = E.CaptureStunFrames,
			HitstopFrames = E.CaptureHitstopFrames,
			Shake = E.Shake,
			KnockbackSpeed = E.CaptureKnockbackSpeed,
			KnockupSpeed = E.CaptureKnockupSpeed,
			KnockbackFrames = E.CaptureKnockbackFrames,
			GuardDamage = E.CaptureGuardDamage,
			EloDrop = E.CaptureEloDrop,
			Counterable = false, -- a scripted cutscene hit
		}),
		Params = { Title = "EN PASSANT", Distance = E.DistanceStuds, CaptureRadius = E.CaptureRadiusStuds },
	}

	-- Move 3: Knight Fork (mobility slot)
	local K = G.KnightFork
	moves.KnightFork = {
		Id = "KnightFork",
		Kind = "KnightFork",
		Category = "Attack",
		Startup = K.RiseFrames + K.CutFrames,
		Active = K.ActiveFrames,
		Recovery = K.RecoveryFrames,
		IFrames = nil, -- no armour, not an escape tool
		AllowStartupIFrames = false,
		IsDodge = false,
		IsDash = false,
		CooldownKey = "KnightFork",
		CooldownSeconds = K.CooldownSeconds,
		Trackable = true,
		Animation = "KnightFork",
		Hit = MoveDefs.hit({
			Damage = K.Damage,
			Hitstun = K.StunFrames,
			HitstopFrames = K.HitstopFrames,
			Shake = K.Shake,
			KnockbackSpeed = K.KnockbackSpeed,
			KnockbackFrames = K.KnockbackFrames,
			GuardDamage = K.GuardDamage,
			EloDrop = K.EloDrop,
			Zugzwang = K.Zugzwang,
		}),
		Params = {
			Title = "KNIGHT FORK",
			MaxTargets = K.MaxTargets,
			Radius = K.RadiusStuds,
			ForwardStuds = K.ForwardStuds,
			SideStuds = K.SideStuds,
			RiseStuds = K.RiseHeightStuds,
			RiseFrames = K.RiseFrames,
			CutFrames = K.CutFrames,
		},
	}

	-- Move 4: Counter-Gambit (counter slot). Startup = guard coming up, Active = the counter window,
	-- Recovery = the whiff recovery. Its Hit is the counter-strike that lands when a melee attack is countered.
	local C = G.Counter
	moves.Counter = {
		Id = "Counter",
		Kind = "Counter",
		Category = "Attack",
		Startup = C.StartupFrames,
		Active = C.WindowFrames,
		Recovery = C.WhiffRecoveryFrames,
		IFrames = nil, -- no i-frames: the window catches hits instead (the strike itself runs in a locked cutscene)
		AllowStartupIFrames = false,
		IsDodge = false,
		IsDash = false,
		CooldownKey = "Counter",
		CooldownSeconds = C.CooldownSeconds,
		Trackable = true,
		Animation = "CounterStance",
		Hit = MoveDefs.hit({
			Damage = C.Damage,
			HitstopFrames = C.HitstopFrames,
			Shake = C.Shake,
			KnockbackSpeed = C.KnockbackSpeed,
			KnockupSpeed = C.KnockupSpeed,
			KnockbackFrames = C.KnockbackFrames,
			Ragdoll = true,
			RagdollFrames = C.RagdollFrames,
			Unescapable = C.Unescapable,
			GuardDamage = C.GuardDamage,
			EloDrop = C.EloDrop,
			Counterable = false,
		}),
		Params = { Title = "COUNTER-GAMBIT" },
	}

	-- Domain: Guess the Elo, opened with G while awakened. A 1.25 s wind-up with NO i-frames: a hit cancels it.
	local D = G.Domain
	moves.GuessTheElo = {
		Id = "GuessTheElo",
		Kind = "Domain",
		Category = "Domain",
		Startup = D.WindUpFrames,
		Active = 1,
		Recovery = 0,
		IFrames = nil,
		AllowStartupIFrames = false,
		IsDodge = false,
		IsDash = false,
		CooldownKey = nil, -- gated by the awakening instead (one domain per awakening)
		CooldownSeconds = 0,
		Trackable = false,
		Animation = "DomainCast",
		Hit = nil,
		Params = { Title = "GUESS THE ELO", Radius = D.RadiusStuds },
		Predict = false, -- the wind-up starts a server cutscene; don't predict it locally
	}

	return {
		Id = "Gotham",
		DisplayName = Config.Characters.Gotham.DisplayName,
		MaxHealth = Config.Fighter.MaxHealth,
		WalkSpeed = Config.Fighter.WalkSpeed,
		M1Count = #Config.M1.Hits,
		Moves = moves,
		-- Input slot -> move id (keys 1-4).
		Slots = { Skill1 = "Rook", Skill2 = "EnPassant", Skill3 = "KnightFork", Skill4 = "Counter" },
		Special = "Takeback", -- key R (Config.Characters.Gotham.Takeback)
		Awakening = { Title = "AWAKEN", Domain = "GuessTheElo" }, -- key G; the domain lives inside it (design parked)
		Passive = "InternetsChessTeacher",
	}
end

return Gotham

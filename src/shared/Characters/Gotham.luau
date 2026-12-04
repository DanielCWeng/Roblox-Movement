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
	local moves: { [string]: any } = {}
	for i = 1, #Config.M1.Hits do
		local m = MoveDefs.m1(Config, i)
		moves[m.Id] = m
	end
	for _, dashType in { "Side", "Back", "Front" } do
		local m = MoveDefs.dash(dashType, Config.Dash[dashType])
		moves[m.Id] = m
	end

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
			GuardDamage = R.GuardDamage,
			EloDrop = R.EloDrop,
			Parryable = false,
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

	-- Domain: Guess the Elo. The cast is invulnerable from frame 1 (the one exception to "no i-frames on startup").
	local D = G.Domain
	moves.GuessTheElo = {
		Id = "GuessTheElo",
		Kind = "Domain",
		Category = "Domain",
		Startup = D.CastFrames,
		Active = 1,
		Recovery = 0,
		IFrames = { From = 1, To = D.CastFrames },
		AllowStartupIFrames = true,
		IsDodge = false,
		IsDash = false,
		CooldownKey = "Domain",
		CooldownSeconds = D.CooldownSeconds,
		Trackable = false,
		Animation = "DomainCast",
		Hit = nil,
		Params = { Title = "GUESS THE ELO", Radius = D.RadiusStuds },
		Predict = false, -- the cast starts a server cutscene; don't predict it locally
	}

	return {
		Id = "Gotham",
		DisplayName = Config.Characters.Gotham.DisplayName,
		MaxHealth = Config.Fighter.MaxHealth,
		WalkSpeed = Config.Fighter.WalkSpeed,
		M1Count = #Config.M1.Hits,
		Moves = moves,
		-- Input slot -> move id.
		Slots = { Skill1 = "Rook", Skill2 = "EnPassant", Skill3 = "KnightFork", Domain = "GuessTheElo" },
		Passive = "InternetsChessTeacher",
	}
end

return Gotham

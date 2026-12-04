--!strict
--[[
	Animation library: builds every code-generated animation from the poses in Poses.luau and the frame data in
	Config, so animation timing always matches gameplay timing (the strike pose lands on the first active frame).

	To replace any of these with a hand-made animation, paste its asset id into Config.AnimationOverrides.
	Pure module: Config, KeyframeSampler and Poses are passed in.
]]

local Library = {}

function Library.build(Config: any, Sampler: any, P: any): { [string]: any }
	local fps = Config.FPS
	local anims: { [string]: any } = {}

	local function f(frames: number): number
		return frames / fps
	end

	local function add(name: string, length: number, looped: boolean, keyframes: { any })
		anims[name] = { Name = name, Length = length, Looped = looped, Keyframes = keyframes }
	end

	-- Standard strike: stance -> windup -> strike pose exactly at the first active frame -> hold -> stance.
	local function strike(name: string, startup: number, active: number, recovery: number, wind: any, hit: any)
		local total = startup + active + recovery
		add(name, f(total), false, {
			{ T = 0, Pose = P.Stance },
			{ T = f(startup) * 0.55, Pose = wind, Ease = "Out" },
			{ T = f(startup), Pose = hit, Ease = "In" },
			{ T = f(startup + active), Pose = hit },
			{ T = f(total), Pose = P.Stance, Ease = "InOut" },
		})
	end

	-- Idle stance (breathing loop).
	add("Idle", 1.6, true, {
		{ T = 0, Pose = P.Stance, Ease = "InOut" },
		{ T = 0.8, Pose = P.StanceBreath, Ease = "InOut" },
	})

	-- M1 string.
	local hits = Config.M1.Hits
	local m1Poses = {
		{ P.JabWind, P.JabHit },
		{ P.CrossWind, P.CrossHit },
		{ P.HookWind, P.HookHit },
		{ P.LauncherWind, P.LauncherHit },
	}
	for i, h in hits do
		local poses = m1Poses[math.min(i, #m1Poses)]
		strike("M1_" .. i, h.Startup, h.Active, h.Recovery, poses[1], poses[2])
	end

	-- Dashes.
	local function dash(name: string, row: any, pose: any)
		local travel = row.TotalFrames - row.RecoveryFrames
		add(name, f(row.TotalFrames), false, {
			{ T = 0, Pose = P.Stance },
			{ T = f(2), Pose = pose, Ease = "Out" },
			{ T = f(travel), Pose = pose },
			{ T = f(row.TotalFrames), Pose = P.Stance, Ease = "InOut" },
		})
	end
	dash("DashSideLeft", Config.Dash.Side, P.DashSideLeft)
	anims.DashSideRight = Sampler.mirror(anims.DashSideLeft, "DashSideRight")
	dash("DashBack", Config.Dash.Back, P.DashBack)
	dash("DashFront", Config.Dash.Front, P.DashFront)

	-- Defence.
	add("Block", 1, true, { { T = 0, Pose = P.Block } })
	local parry = Config.Parry.WindowFrames
	add("Parry", f(parry * 2 + 6), false, {
		{ T = 0, Pose = P.Block },
		{ T = f(math.max(1, parry // 2)), Pose = P.Parry, Ease = "Out" },
		{ T = f(parry), Pose = P.Parry },
		{ T = f(parry * 2 + 6), Pose = P.Block, Ease = "InOut" },
	})
	local gb = Config.Block.GuardBreakStunFrames
	add("GuardBroken", f(gb), false, {
		{ T = 0, Pose = P.Block },
		{ T = f(6), Pose = P.GuardBroken, Ease = "Out" },
		{ T = f(gb - 12), Pose = P.GuardBroken },
		{ T = f(gb), Pose = P.Stance, Ease = "InOut" },
	})
	local hs = hits[1].Hitstun
	add("Hitstun", f(hs), false, {
		{ T = 0, Pose = P.Stance },
		{ T = f(3), Pose = P.Hitstun, Ease = "Out" },
		{ T = f(hs), Pose = P.Stance, Ease = "InOut" },
	})
	add("GetUp", f(Config.Ragdoll.GetUpFrames), false, {
		{ T = 0, Pose = P.GetUpLow },
		{ T = f(Config.Ragdoll.GetUpFrames), Pose = P.Stance, Ease = "InOut" },
	})

	-- Gotham's kit.
	local G = Config.Characters.Gotham
	local rook = G.Rook
	add("RookThrow", f(rook.StartupFrames + rook.ActiveFrames + rook.RecoveryFrames), false, {
		{ T = 0, Pose = P.Stance },
		{ T = f(rook.StartupFrames) * 0.7, Pose = P.RookWind, Ease = "Out" },
		{ T = f(rook.StartupFrames), Pose = P.RookRelease, Ease = "In" },
		{ T = f(rook.StartupFrames + rook.ActiveFrames + 4), Pose = P.RookRelease },
		{ T = f(rook.StartupFrames + rook.ActiveFrames + rook.RecoveryFrames), Pose = P.Stance, Ease = "InOut" },
	})
	add("RookFacepalm", f(rook.FacepalmFrames), false, {
		{ T = 0, Pose = P.Stance },
		{ T = f(8), Pose = P.Facepalm, Ease = "Out" },
		{ T = f(rook.FacepalmFrames - 8), Pose = P.Facepalm },
		{ T = f(rook.FacepalmFrames), Pose = P.Stance, Ease = "InOut" },
	})

	local ep = G.EnPassant
	add("EnPassantLeft", f(ep.TotalFrames), false, {
		{ T = 0, Pose = P.Stance },
		{ T = f(3), Pose = P.EnPassantLeft, Ease = "Out" },
		{ T = f(ep.TotalFrames - ep.RecoveryFrames), Pose = P.EnPassantLeft },
		{ T = f(ep.TotalFrames), Pose = P.Stance, Ease = "InOut" },
	})
	anims.EnPassantRight = Sampler.mirror(anims.EnPassantLeft, "EnPassantRight")

	local kf = G.KnightFork
	local land = kf.RiseFrames + kf.CutFrames
	add("KnightFork", f(land + kf.ActiveFrames + kf.RecoveryFrames), false, {
		{ T = 0, Pose = P.Stance },
		{ T = f(6), Pose = P.KnightTuck, Ease = "Out" },
		{ T = f(kf.RiseFrames), Pose = P.KnightTuck },
		{ T = f(land - 2), Pose = P.KnightCut, Ease = "Out" },
		{ T = f(land), Pose = P.KnightLand, Ease = "In" },
		{ T = f(land + kf.ActiveFrames + 4), Pose = P.KnightLand },
		{ T = f(land + kf.ActiveFrames + kf.RecoveryFrames), Pose = P.Stance, Ease = "InOut" },
	})

	local cast = G.Domain.CastFrames
	add("DomainCast", f(cast), false, {
		{ T = 0, Pose = P.Stance },
		{ T = f(cast) * 0.28, Pose = P.HeadsetOn, Ease = "Out" },
		{ T = f(cast) * 0.38, Pose = P.HeadsetOn },
		{ T = f(cast) * 0.66, Pose = P.Welcome, Ease = "Out" },
		{ T = f(cast), Pose = P.Welcome },
	})

	local screamLen = 1.4
	local scream = { { T = 0, Pose = P.Stance }, { T = 0.12, Pose = P.Scream, Ease = "Out" } }
	local t, toggle = 0.2, true
	while t < screamLen - 0.2 do
		table.insert(scream, { T = t, Pose = if toggle then P.ScreamShake else P.Scream })
		toggle = not toggle
		t += 0.07
	end
	table.insert(scream, { T = screamLen, Pose = P.Scream })
	add("FinisherReaction", screamLen, false, scream)

	-- Training dummy.
	local D = Config.Dummy
	strike("DummyStrike", D.Strike.Startup, D.Strike.Active, D.Strike.Recovery, P.DummyStrikeWind, P.DummyStrikeHit)
	strike(
		"DummyCounter",
		D.Counter.StartupFrames,
		D.Counter.ActiveFrames,
		D.Counter.RecoveryFrames,
		P.DummyStrikeWind,
		P.DummyStrikeHit
	)
	strike("DummyThrow", D.Throw.Startup, D.Throw.Active, D.Throw.Recovery, P.RookWind, P.RookRelease)

	return anims
end

return Library

--!strict
--[[
	MoveDefs: turns Config rows into the normalized move definitions the combat core runs.

	Every move in the game has this shape, so the core never needs to know which character it belongs to.
	A character module lists its moves; each move's `Kind` picks the server behaviour module
	(src/server/MoveKinds/...) and the client visuals module (src/client/Visuals/...).

	Frame fields are frames at Config.FPS. IFrames are 1-based frame numbers from the start of the move.
	Pure module (Config is passed in).
]]

local MoveDefs = {}

export type HitSpec = {
	Damage: number,
	Hitstun: number,
	HitstopFrames: number,
	Shake: string,
	KnockbackSpeed: number,
	KnockupSpeed: number,
	KnockbackFrames: number,
	Ragdoll: boolean,
	RagdollFrames: number,
	BreaksGuard: boolean,
	GuardDamage: number,
	EloDrop: number,
	Parryable: boolean,
	Blockable: boolean,
	Unescapable: boolean, -- its knockdown can't be ragdoll-escaped
	Zugzwang: boolean, -- puts the target in Zugzwang (can't block for Config.Zugzwang.Seconds)
	NonLethal: boolean, -- never takes the last HP (the domain finisher)
	Counterable: boolean, -- counters can catch it (false for projectiles and scripted hits)
	Hitbox: { Size: { number }, Offset: { number } }?,
}

export type Move = {
	Id: string,
	Kind: string,
	Category: string, -- "Attack" | "Evasive" | "Domain"
	Predict: boolean?, -- false: the client doesn't predict it (starts on the server's word)
	Startup: number,
	Active: number,
	Recovery: number,
	IFrames: { From: number, To: number }?,
	AllowStartupIFrames: boolean,
	IsDodge: boolean,
	IsDash: boolean,
	CooldownKey: string?,
	CooldownSeconds: number,
	Trackable: boolean, -- counts for Gotham's passive (an attack someone can "repeat")
	Animation: string,
	Hit: HitSpec?,
	Params: { [string]: any },
}

-- Fill a hit spec with defaults so every field is present.
function MoveDefs.hit(row: { [string]: any }, defaults: { [string]: any }?): HitSpec
	local d = defaults or {}
	local function pick(key: string, fallback: any): any
		local v = row[key]
		if v == nil then
			v = d[key]
		end
		if v == nil then
			v = fallback
		end
		return v
	end
	return {
		Damage = pick("Damage", 0),
		Hitstun = pick("Hitstun", 0),
		HitstopFrames = pick("HitstopFrames", 0),
		Shake = pick("Shake", "Light"),
		KnockbackSpeed = pick("KnockbackSpeed", 0),
		KnockupSpeed = pick("KnockupSpeed", 0),
		KnockbackFrames = pick("KnockbackFrames", 0),
		Ragdoll = pick("Ragdoll", false),
		RagdollFrames = pick("RagdollFrames", 0),
		BreaksGuard = pick("BreaksGuard", false),
		GuardDamage = pick("GuardDamage", 0),
		EloDrop = pick("EloDrop", 0),
		Parryable = pick("Parryable", true),
		Blockable = pick("Blockable", true),
		Unescapable = pick("Unescapable", false),
		Zugzwang = pick("Zugzwang", false),
		NonLethal = pick("NonLethal", false),
		Counterable = pick("Counterable", true),
		Hitbox = pick("Hitbox", nil),
	}
end

function MoveDefs.m1(Config: any, index: number): Move
	local row = Config.M1.Hits[index]
	return {
		Id = "M1_" .. index,
		Kind = "Melee",
		Category = "Attack",
		Startup = row.Startup,
		Active = row.Active,
		Recovery = row.Recovery,
		IFrames = nil,
		AllowStartupIFrames = false,
		IsDodge = false,
		IsDash = false,
		CooldownKey = nil,
		CooldownSeconds = 0,
		Trackable = true,
		Animation = "M1_" .. index,
		Hit = MoveDefs.hit(row),
		Params = { ComboIndex = index, LungeSpeed = row.LungeSpeed or 0, Name = row.Name },
	}
end

-- Dash moves: Startup 0, "Active" = the travelling part, Recovery = the vulnerable tail.
function MoveDefs.dash(dashType: string, row: any): Move
	local travel = row.TotalFrames - row.RecoveryFrames
	return {
		Id = "Dash_" .. dashType,
		Kind = "Dash",
		Category = "Evasive",
		Startup = 0,
		Active = travel,
		Recovery = row.RecoveryFrames,
		IFrames = row.IFrames,
		AllowStartupIFrames = false,
		IsDodge = row.IFrames ~= nil,
		IsDash = true,
		CooldownKey = nil, -- dashes use DashRules' own cooldowns
		CooldownSeconds = row.CooldownSeconds,
		Trackable = false,
		Animation = "Dash" .. dashType,
		Hit = nil,
		Params = { DashType = dashType, Distance = row.Distance, TotalFrames = row.TotalFrames },
	}
end

-- Hit 4's air versions (Config.M1.Air): "Uppercut" while jumping, "Downslam" while falling.
function MoveDefs.m1Air(Config: any, name: string): Move
	local row = Config.M1.Air[name]
	local count = #Config.M1.Hits
	return {
		Id = "M1_" .. name,
		Kind = "Melee",
		Category = "Attack",
		Startup = row.Startup,
		Active = row.Active,
		Recovery = row.Recovery,
		IFrames = nil,
		AllowStartupIFrames = false,
		IsDodge = false,
		IsDash = false,
		CooldownKey = nil,
		CooldownSeconds = 0,
		Trackable = true,
		Animation = "M1_" .. name,
		Hit = MoveDefs.hit(row),
		Params = {
			ComboIndex = count,
			LungeSpeed = row.LungeSpeed or 0,
			LiftSpeed = row.LiftSpeed or 0,
			Name = row.Name,
			AirVariant = name,
		},
	}
end

-- The forward dash: travels (Config.Dash.Front), then ends in a strike (Config.DashAttack).
-- Startup = the travel, Active = the strike, Recovery = after it. No i-frames. Still a dash (En Passant can
-- capture it, it uses the dash cooldown).
function MoveDefs.dashAttack(Config: any): Move
	local row = Config.Dash.Front
	local A = Config.DashAttack
	local travel = row.TotalFrames - row.RecoveryFrames
	return {
		Id = "Dash_Front",
		Kind = "DashAttack",
		Category = "Attack",
		Startup = travel,
		Active = A.ActiveFrames,
		Recovery = A.RecoveryFrames,
		IFrames = nil,
		AllowStartupIFrames = false,
		IsDodge = false,
		IsDash = true,
		CooldownKey = nil, -- dashes use DashRules' own cooldowns
		CooldownSeconds = row.CooldownSeconds,
		Trackable = false,
		Animation = "DashAttack",
		Hit = MoveDefs.hit(A),
		Params = { DashType = "Front", Distance = row.Distance, TotalFrames = travel, BlockedStunFrames = A.BlockedStunFrames },
	}
end

-- Moves every fighter has: the M1 string (with hit 4's air versions) and the three dashes.
function MoveDefs.basics(Config: any): { [string]: Move }
	local moves: { [string]: Move } = {}
	for i = 1, #Config.M1.Hits do
		local m = MoveDefs.m1(Config, i)
		moves[m.Id] = m
	end
	for _, name in { "Uppercut", "Downslam" } do
		local m = MoveDefs.m1Air(Config, name)
		moves[m.Id] = m
	end
	for _, dashType in { "Side", "Back" } do
		local m = MoveDefs.dash(dashType, Config.Dash[dashType])
		moves[m.Id] = m
	end
	local front = MoveDefs.dashAttack(Config)
	moves[front.Id] = front
	return moves
end

function MoveDefs.totalFrames(m: Move): number
	return m.Startup + m.Active + m.Recovery
end

return MoveDefs

--[[
	Domain: Guess the Elo (Gotham). Combat systems v2: it lives inside the awakening. When the Eval bar reads "M1",
	G awakens Gotham; while awakened, G opens the domain (once per awakening).
	  Wind-up (1.25 s, NOT invulnerable): headset, the glitch builds, only Gotham's camera moves. If Gotham is hit
	  during it, the domain is cancelled ("?" Mistake) and he can try again after Config.Awakening.DomainRetrySeconds.
	  Then the arena becomes his stream studio.
	  For 20s every enemy trapped inside has an Elo rating over their head, starting at 2000.
	    - each hit they take drops it by the move's EloDrop; each attack they whiff drops it by 75;
	    - at most 250 per second (EloRating's cap);
	    - Gotham's damage on them scales with the rating tier (x1.0 / x1.15 / x1.3 / x1.5).
	  At 300: the finisher cutscene (~3.7s, both locked): "IT'S THREE HUNDRED?!", the rook drops from the sky,
	  heavy damage that never kills (no lethal domains) and can't be ragdoll-escaped. The domain then ends.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local CombatClock = require(Shared.CombatClock)
local EloRating = require(Shared.Core.EloRating)
local EvalBar = require(Shared.Core.EvalBar)
local MoveDefs = require(Shared.Characters.MoveDefs)

local Combat = script.Parent.Parent.Parent.Combat
local Broadcast = require(Combat.Broadcast)
local Registry = require(Combat.Registry)
local Hooks = require(Combat.Hooks)
local HitService = require(Combat.HitService)
local CutsceneService = require(Combat.CutsceneService)
local Physics = require(Combat.Physics)

local GuessTheElo = { Kind = "Domain" }

local D = Config.Characters.Gotham.Domain
local WALL_SEGMENTS = D.WallSegments
local WALL_HEIGHT = D.WallHeightStuds

-- The finisher is scripted, not a player move, so it isn't in the move list.
local FINISHER_MOVE = {
	Id = "EloFinisher",
	Kind = "None",
	Category = "Domain",
	Params = {},
	Hit = MoveDefs.hit({
		Damage = D.FinisherDamage,
		HitstopFrames = D.FinisherHitstopFrames,
		Shake = "Heavy",
		KnockbackSpeed = D.FinisherKnockbackSpeed,
		KnockupSpeed = D.FinisherKnockupSpeed,
		KnockbackFrames = D.FinisherKnockbackFrames,
		Ragdoll = true,
		RagdollFrames = D.FinisherRagdollFrames,
		Unescapable = true,
		NonLethal = true, -- no lethal domains
		Counterable = false,
		EloDrop = 0,
	}),
}

-- Active domain per caster.
local domains: { [any]: any } = {}

local function ratingOf(target: any): (any?, any?)
	for caster, d in domains do
		local r = d.ratings[target]
		if r then
			return r, d, caster
		end
	end
	return nil, nil
end

local function buildWalls(center: Vector3): Folder
	local folder = Instance.new("Folder")
	folder.Name = "DomainWalls"
	local radius = D.RadiusStuds
	local segLen = 2 * math.pi * radius / WALL_SEGMENTS + 1
	for i = 1, WALL_SEGMENTS do
		local a = (i / WALL_SEGMENTS) * math.pi * 2
		local pos = center + Vector3.new(math.cos(a) * radius, WALL_HEIGHT / 2, math.sin(a) * radius)
		local wall = Instance.new("Part")
		wall.Anchored = true
		wall.Transparency = 1
		wall.CanCollide = true
		wall.CanQuery = false
		wall.Size = Vector3.new(segLen, WALL_HEIGHT, 2)
		wall.CFrame = CFrame.lookAt(pos, Vector3.new(center.X, pos.Y, center.Z))
		wall.Parent = folder
	end
	folder.Parent = workspace
	return folder
end

local function setElo(target: any, rating: number?)
	target.model:SetAttribute("Elo", rating)
end

local function endDomain(caster: any, reason: string)
	local d = domains[caster]
	if not d then
		return
	end
	domains[caster] = nil
	if d.walls then
		d.walls:Destroy()
	end
	for target in d.ratings do
		if target.model.Parent then
			setElo(target, nil)
		end
	end
	Broadcast.all({ Type = "DomainEnd", Caster = caster.model, Reason = reason })
end

local function dropRating(target: any, amount: number, reason: string, now: number)
	local r, d, caster = ratingOf(target)
	if not r or not d or d.finishing then
		return
	end
	local applied, finisher = EloRating.drop(r, amount, now, D)
	if applied > 0 then
		setElo(target, r.rating)
		Broadcast.all({
			Type = "EloDrop",
			Model = target.model,
			Caster = caster and caster.model,
			Rating = r.rating,
			Drop = applied,
			Requested = amount,
			Reason = reason,
			Multiplier = EloRating.multiplier(r.rating, D),
		})
	elseif amount > 0 then
		Broadcast.all({ Type = "EloCapped", Model = target.model, Rating = r.rating })
	end
	if finisher and not r.finished then
		r.finished = true
		d.pendingFinisher = d.pendingFinisher or {}
		table.insert(d.pendingFinisher, target)
	end
end

local function runFinisher(caster: any, target: any)
	local d = domains[caster]
	if not d then
		return
	end
	d.finishing = true
	local ok, _start, duration = CutsceneService.play("Finisher", { caster, target }, {
		data = { Caster = caster.model, Enemy = target.model },
	})
	if not ok then
		d.finishing = false
		return
	end
	local impactAt = CutsceneService.shotStart("Finisher", "Impact")
	CombatClock.delay(impactAt, function()
		if domains[caster] ~= d or not target:alive() then -- reset or ended meanwhile
			return
		end
		local damage = D.FinisherDamage
		CombatClock.slowMo("Finisher", D.FinisherSlowMoScale, D.FinisherSlowMoSeconds)
		HitService.apply(caster, target, FINISHER_MOVE, FINISHER_MOVE.Hit, {
			force = true,
			noCancel = true,
			damage = damage,
			knockbackDelay = math.max(0, duration - impactAt),
			extraEvent = { Finisher = true },
		})
		Broadcast.sound("GlassShatter")
		Broadcast.annotate(caster.model, "Brilliant")
	end)
	CombatClock.delay(duration, function()
		local cur = domains[caster]
		if cur then
			cur.finishing = false
			if D.EndAfterFinisher then
				endDomain(caster, "Finisher")
			end
		end
	end)
end

------------------------------------------------------------------------------------------------
-- Move kind
------------------------------------------------------------------------------------------------

function GuessTheElo.canStart(fighter: any, _move: any, _args: any, _now: number): (boolean, string?)
	if domains[fighter] then
		return false, "DomainActive"
	end
	return true, nil
end

function GuessTheElo.onStart(inst: any, now: number)
	local g = inst.fighter
	local center = g.root.Position
	inst.data.center = center
	local enemies = {}
	for _, f in Registry.all() do
		if f ~= g and f:alive() and (f.root.Position - center).Magnitude <= D.RadiusStuds then
			table.insert(enemies, f.model)
		end
	end
	-- The wind-up locks nobody: only Gotham's camera plays the shots, and anyone can hit him to cancel it.
	CutsceneService.play("DomainCast", { g }, {
		keep = g,
		data = { Caster = g.model, Enemies = enemies, Center = center, Radius = D.RadiusStuds },
	})
	Broadcast.sound("VO_DomainCast", g.model)
	_ = now
end

function GuessTheElo.startArgs(inst: any): any
	return { Center = inst.data.center }
end

-- The cast's last frame: trap and rate everyone inside.
function GuessTheElo.onActiveStart(inst: any, now: number)
	local g = inst.fighter
	local center = inst.data.center or g.root.Position
	local ratings = {}
	local models = {}
	for _, f in Registry.all() do
		if f ~= g and f:alive() and (f.root.Position - center).Magnitude <= D.RadiusStuds then
			ratings[f] = EloRating.new(D)
			setElo(f, D.StartRating)
			table.insert(models, f.model)
		end
	end
	EvalBar.domainOpened(g.eval)
	g:sync(now)
	domains[g] = {
		caster = g,
		center = center,
		ends = now + D.DurationSeconds,
		ratings = ratings,
		walls = if D.TrapEnemies then buildWalls(center) else nil,
		finishing = false,
		lastPush = {},
	}
	Broadcast.all({
		Type = "DomainStart",
		Caster = g.model,
		Center = center,
		Radius = D.RadiusStuds,
		Ends = now + D.DurationSeconds,
		Targets = models,
		StartRating = D.StartRating,
	})
end

-- Cancelled during the wind-up: hit (or guard-broken, parried...) -> the domain doesn't open. Reset: silent.
function GuessTheElo.onCancel(inst: any, now: number, reason: string)
	if inst.activeStarted then
		return -- the domain already opened on its last frame
	end
	local g = inst.fighter
	CutsceneService.stop("DomainCast")
	Broadcast.all({ Type = "DomainCancelled", Caster = g.model, Reason = reason })
	if reason == "Reset" then
		return
	end
	EvalBar.domainCancelled(g.eval, now, Config.Awakening)
	Broadcast.annotate(g.model, "Mistake")
	Broadcast.sound("DomainCancel", g.model)
	g:sync(now)
end

------------------------------------------------------------------------------------------------
-- Hooks
------------------------------------------------------------------------------------------------

function GuessTheElo.init(_Services: any)
	-- Gotham's damage scales with the target's tier.
	Hooks.on("ModifyDamage", function(attacker, target, _damage, move)
		local d = domains[attacker]
		if not d or move.Id == FINISHER_MOVE.Id then
			return nil
		end
		local r = d.ratings[target]
		if r then
			return EloRating.multiplier(r.rating, D)
		end
		return nil
	end)
	-- Each hit taken drops the rating.
	Hooks.on("HitApplied", function(_attacker, target, move, result, now)
		if result.outcome ~= "Hit" and result.outcome ~= "GuardBreak" then
			return
		end
		local drop = move.Hit and move.Hit.EloDrop or 0
		if drop > 0 then
			dropRating(target, drop, "Hit", now)
		end
	end)
	-- Each attack the enemy whiffs drops it by 75.
	Hooks.on("MoveEnded", function(fighter, _move, inst, now)
		if inst.hitCount == 0 then
			dropRating(fighter, D.WhiffDrop, "Whiff", now)
		end
	end)
	Hooks.on("ProjectileEnded", function(owner, _move, proj, now)
		if proj.hitCount == 0 then
			dropRating(owner, D.WhiffDrop, "Whiff", now)
		end
	end)
	Hooks.on("Tick", function(now, _dt)
		for caster, d in domains do
			if not caster:alive() then
				endDomain(caster, "CasterDown")
				continue
			end
			if not d.finishing and d.pendingFinisher and #d.pendingFinisher > 0 then
				local target = table.remove(d.pendingFinisher, 1)
				if target and target:alive() then
					runFinisher(caster, target)
				end
			elseif not d.finishing and now >= d.ends then
				endDomain(caster, "Timeout")
			end
			-- Keep trapped dummies inside (players are held by the walls).
			for target in d.ratings do
				if target.isDummy and target:alive() then
					local offset = target.root.Position - d.center
					local flat = Vector3.new(offset.X, 0, offset.Z)
					local last = d.lastPush[target] or -math.huge
					if flat.Magnitude > D.RadiusStuds and now - last >= D.PushBackSeconds then
						d.lastPush[target] = now
						Physics.knockback(target, -flat.Unit * D.PushBackSpeed, D.PushBackSeconds)
					end
				end
			end
		end
	end)
	Hooks.on("KO", function(target, _attacker)
		for caster, d in domains do
			if caster == target then
				endDomain(caster, "CasterDown")
			elseif d.ratings[target] then
				d.ratings[target] = nil
				setElo(target, nil)
			end
		end
	end)
	Hooks.on("Reset", function()
		for caster in domains do
			endDomain(caster, "Reset")
		end
	end)
end

return GuessTheElo

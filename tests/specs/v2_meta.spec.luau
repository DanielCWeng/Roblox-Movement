--[[ Combat systems v2: Eval bar + awakening + domain wind-up, the HP scale, checkmate/stalemate, kit layout,
     and the "en passant is forced" Easter egg. ]]
local Config = require("../../src/shared/Config")
local MoveDefs = require("../../src/shared/Characters/MoveDefs")
local Gotham = require("../../src/shared/Characters/Gotham")
local TrainingDummy = require("../../src/shared/Characters/TrainingDummy")
local EvalBar = require("../../src/shared/Core/EvalBar")
local KOVerdict = require("../../src/shared/Core/KOVerdict")
local EnPassantForced = require("../../src/shared/Core/EnPassantForced")
local FighterState = require("../../src/shared/Core/FighterState")
local MoveTimeline = require("../../src/shared/Core/MoveTimeline")

return function(T)
	local FPS = Config.FPS
	local E = Config.Eval
	local AW = Config.Awakening
	local g = Gotham.build(Config, MoveDefs)
	local dummy = TrainingDummy.build(Config, MoveDefs)

	T.describe("Eval bar (awakening meter)", function()
		T.it("fills from damage dealt", function()
			local e = EvalBar.new()
			EvalBar.onDamageDealt(e, 10, E, 0)
			T.near(e.value, 10 * E.PerDamageDealt)
			T.eq(EvalBar.display(e, E), string.format("+%.1f", math.floor(10 * E.PerDamageDealt / E.Max * E.DisplayMaxPawns * 10 + 1e-6) / 10))
		end)
		T.it("dips a little when you take damage, never below 0", function()
			local e = EvalBar.new()
			EvalBar.onDamageDealt(e, 20, E, 0)
			local before = e.value
			EvalBar.onDamageTaken(e, 10, E)
			T.near(e.value, before - 10 * E.PerDamageTaken)
			EvalBar.onDamageTaken(e, 10000, E)
			T.eq(e.value, 0)
		end)
		T.it("full bar = M1 (mate in one): G awakens", function()
			local e = EvalBar.new()
			T.eq(EvalBar.pressG(e, 0, E, AW, true), "NotReady")
			local dmg = 0
			while not EvalBar.isMate(e, E) and dmg < 1000 do
				EvalBar.onDamageDealt(e, 1, E, 0)
				dmg += 1
			end
			T.eq(dmg, math.ceil(E.Max / E.PerDamageDealt - 1e-9), "damage needed to fill the bar")
			T.eq(EvalBar.display(e, E), "M1")
			T.eq(EvalBar.pressG(e, 0, E, AW, true), "Awaken")
		end)
		T.it("just short of full is not M1", function()
			local e = EvalBar.new()
			e.value = E.Max - 0.01
			T.falsy(EvalBar.isMate(e, E))
			T.truthy(EvalBar.display(e, E) ~= "M1")
		end)
		T.it("awakening spends the bar, lasts DurationSeconds and doesn't refill meanwhile", function()
			local e = EvalBar.new()
			e.value = E.Max
			EvalBar.awaken(e, 10, AW)
			T.eq(e.value, 0)
			T.truthy(EvalBar.isAwakened(e, 10 + AW.DurationSeconds - 0.01))
			T.falsy(EvalBar.isAwakened(e, 10 + AW.DurationSeconds))
			EvalBar.onDamageDealt(e, 50, E, 11)
			T.eq(e.value, 0)
		end)
		T.it("while awakened, G opens the domain, once per awakening", function()
			local e = EvalBar.new()
			e.value = E.Max
			EvalBar.awaken(e, 0, AW)
			T.eq(EvalBar.pressG(e, 1, E, AW, true), "Domain")
			T.eq(EvalBar.pressG(e, 1, E, AW, false), "NoDomain")
			EvalBar.domainOpened(e)
			T.eq(EvalBar.pressG(e, 2, E, AW, true), "DomainUsed")
		end)
		T.it("Takeback's cost comes off the bar", function()
			local e = EvalBar.new()
			e.value = 3
			T.near(EvalBar.spend(e, Config.Characters.Gotham.Takeback.EvalCost), 3)
			T.eq(e.value, 0)
		end)
		T.it("awakened skills get shorter cooldowns", function()
			local e = EvalBar.new()
			T.eq(EvalBar.cooldownScale(e, 0, AW), 1)
			EvalBar.awaken(e, 0, AW)
			T.near(EvalBar.cooldownScale(e, 1, AW), AW.CooldownMultiplier)
		end)
		T.it("short timers for 1v1 testing: no 60 s awakenings or 120 s domains", function()
			T.truthy(AW.DurationSeconds <= 30)
			T.truthy(AW.DomainRetrySeconds <= 5)
			for _, def in { g, dummy } do
				for id, m in def.Moves do
					T.truthy((m.CooldownSeconds or 0) <= 15, id .. " has a long cooldown")
				end
			end
		end)
	end)

	T.describe("Domain wind-up", function()
		local D = Config.Characters.Gotham.Domain
		local m = g.Moves.GuessTheElo
		T.it("is 1.25 s and not invulnerable", function()
			T.near(D.WindUpFrames / FPS, 1.25, 1e-9)
			T.eq(m.Startup, D.WindUpFrames)
			T.eq(m.IFrames, nil)
			T.falsy(m.AllowStartupIFrames)
		end)
		T.it("the domain lives inside the awakening: no key of its own", function()
			T.eq(g.Awakening.Domain, "GuessTheElo")
			for _, id in g.Slots do
				T.truthy(id ~= "GuessTheElo", "the domain is on a skill key")
			end
			T.eq(Config.Keybinds.Domain, nil)
			T.eq(Config.Keybinds.Awakening, "G")
		end)
		T.it("a hit during the wind-up lands (nothing protects the caster), and the hit cancels the move", function()
			local s = FighterState.new(100)
			local tl = MoveTimeline.new(0, m.Startup, m.Active, m.Recovery, FPS)
			local t = 0.6
			T.eq(MoveTimeline.phase(tl, t), "Startup")
			T.falsy(FighterState.isInvulnerable(s, t))
			-- The server cancels the target's move on every clean hit; a cancelled wind-up never opens the domain
			-- and the awakening lets you retry shortly.
			local e = EvalBar.new()
			EvalBar.awaken(e, 0, Config.Awakening)
			EvalBar.domainCancelled(e, t, Config.Awakening)
			T.eq(EvalBar.pressG(e, t + 0.1, E, AW, true), "DomainRetry")
			T.eq(EvalBar.pressG(e, t + AW.DomainRetrySeconds, E, AW, true), "Domain")
		end)
		T.it("the wind-up cutscene matches 1.25 s, locks nobody and has no letterbox", function()
			local total = 0
			for _, shot in Config.Cutscenes.DomainCast.Shots do
				total += shot.Seconds
			end
			T.near(total, D.WindUpFrames / FPS, 1e-6)
			T.falsy(Config.Cutscenes.DomainCast.LockParticipants)
			T.falsy(Config.Cutscenes.DomainCast.Letterbox)
		end)
		T.it("no lethal domains: the finisher is non-lethal heavy damage", function()
			T.eq(D.FinisherInstantKill, nil)
			local s = FighterState.new(100)
			s.hp = 10
			local dealt = FighterState.takeNonLethalDamage(s, D.FinisherDamage)
			T.eq(dealt, 9)
			T.eq(s.hp, 1)
			T.falsy(s.dead)
		end)
	end)

	T.describe("One HP scale", function()
		T.it("characters and both dummies have 100 HP", function()
			T.eq(Config.Fighter.MaxHealth, 100)
			T.eq(g.MaxHealth, 100)
			T.eq(dummy.MaxHealth, 100)
			T.eq(Config.Dummy.MaxHealth, 100)
		end)
		T.it("every skill deals 8-20 damage", function()
			local skills = {
				Rook = g.Moves.Rook.Hit.Damage,
				EnPassantCapture = g.Moves.EnPassant.Hit.Damage,
				KnightFork = g.Moves.KnightFork.Hit.Damage,
				CounterGambit = g.Moves.Counter.Hit.Damage,
				DummyStrike = dummy.Moves.Strike.Hit.Damage,
				DummyCounter = dummy.Moves.Counter.Hit.Damage,
				DummyThrow = dummy.Moves.Throw.Hit.Damage,
			}
			for name, d in skills do
				T.truthy(d >= 8 and d <= 20, name .. " deals " .. d)
			end
		end)
		T.it("M1s and the dash strike are lighter than a skill", function()
			for id, m in g.Moves do
				if m.Params.ComboIndex or m.Kind == "DashAttack" then
					T.truthy(m.Hit.Damage < 8, id .. " deals " .. m.Hit.Damage)
				end
			end
		end)
		T.it("the domain finisher is heavy but under half a health bar", function()
			local d = Config.Characters.Gotham.Domain.FinisherDamage
			T.truthy(d > 20 and d < 50)
		end)
	end)

	T.describe("Checkmate finishers", function()
		local W = Config.Checkmate.StalemateWindowSeconds
		T.it("a K.O. is a checkmate", function()
			local t = KOVerdict.new()
			KOVerdict.record(t, "dummy", "gotham", 1)
			T.eq((KOVerdict.verdict(t, "dummy", W)), "Checkmate")
		end)
		T.it("two fighters K.O.ing each other at the same time is a stalemate, announced once", function()
			local t = KOVerdict.new()
			KOVerdict.record(t, "a", "b", 1)
			KOVerdict.record(t, "b", "a", 1 + W * 0.5)
			local v, other = KOVerdict.verdict(t, "a", W)
			T.eq(v, "Stalemate")
			T.eq(other, "b")
			T.eq((KOVerdict.verdict(t, "b", W)), nil, "the second K.O. was already announced")
		end)
		T.it("too far apart is two checkmates", function()
			local t = KOVerdict.new()
			KOVerdict.record(t, "a", "b", 1)
			KOVerdict.record(t, "b", "a", 1 + W + 0.1)
			T.eq((KOVerdict.verdict(t, "a", W)), "Checkmate")
			T.eq((KOVerdict.verdict(t, "b", W)), "Checkmate")
		end)
		T.it("K.O.s by someone else aren't a stalemate", function()
			local t = KOVerdict.new()
			KOVerdict.record(t, "a", "c", 1)
			KOVerdict.record(t, "b", "a", 1)
			T.eq((KOVerdict.verdict(t, "a", W)), "Checkmate")
			T.eq((KOVerdict.verdict(t, "b", W)), "Checkmate")
		end)
		T.it("the topple is short (well under the 4 s cutscene rule)", function()
			T.truthy(Config.Checkmate.ToppleSeconds + Config.Checkmate.ShowSeconds < Config.Cutscene.MaxSeconds)
		end)
	end)

	T.describe("En passant is forced", function()
		local CD = Config.Characters.Gotham.EnPassant.Forced.CooldownSeconds
		local function m(inRange: boolean, ready: boolean, free: boolean, using: boolean): any
			return { inRange = inRange, enPassantReady = ready, free = free, usingEnPassant = using }
		end
		T.it("an enemy dash passes within capture range while En Passant was ready and unused: '?'", function()
			local t = EnPassantForced.new()
			EnPassantForced.observe(t, "dash1", m(false, true, true, false))
			EnPassantForced.observe(t, "dash1", m(true, true, true, false))
			T.truthy(EnPassantForced.close(t, "dash1", 1, CD))
		end)
		T.it("no '?' if En Passant was used", function()
			local t = EnPassantForced.new()
			EnPassantForced.observe(t, "d", m(true, true, true, false))
			EnPassantForced.observe(t, "d", m(true, false, false, true))
			T.falsy(EnPassantForced.close(t, "d", 1, CD))
		end)
		T.it("no '?' if it never came close, En Passant was on cooldown, or Gotham couldn't act", function()
			local t = EnPassantForced.new()
			EnPassantForced.observe(t, "far", m(false, true, true, false))
			EnPassantForced.observe(t, "cd", m(true, false, true, false))
			EnPassantForced.observe(t, "busy", m(true, true, false, false))
			T.falsy(EnPassantForced.close(t, "far", 1, CD))
			T.falsy(EnPassantForced.close(t, "cd", 1, CD))
			T.falsy(EnPassantForced.close(t, "busy", 1, CD))
		end)
		T.it("at most one '?' per cooldown", function()
			local t = EnPassantForced.new()
			for i = 1, 3 do
				EnPassantForced.observe(t, i, m(true, true, true, false))
			end
			T.truthy(EnPassantForced.close(t, 1, 1, CD))
			T.falsy(EnPassantForced.close(t, 2, 1 + CD * 0.5, CD))
			T.truthy(EnPassantForced.close(t, 3, 1 + CD, CD))
		end)
		T.it("closing an unknown opportunity does nothing", function()
			T.falsy(EnPassantForced.close(EnPassantForced.new(), "x", 1, CD))
		end)
	end)

	T.describe("Kit layout", function()
		T.it("skills on 1-4, R special, G awakening", function()
			local K = Config.Keybinds
			T.eq(K.Skill1, "One")
			T.eq(K.Skill2, "Two")
			T.eq(K.Skill3, "Three")
			T.eq(K.Skill4, "Four")
			T.eq(K.Special, "R")
			T.eq(K.Awakening, "G")
			for _, slot in { "Skill1", "Skill2", "Skill3", "Skill4" } do
				local id = g.Slots[slot]
				T.truthy(id ~= nil and g.Moves[id] ~= nil, slot)
			end
		end)
		T.it("no two actions share a key", function()
			local seen = {}
			for name, key in Config.Keybinds do
				T.truthy(seen[key] == nil, name .. " and " .. tostring(seen[key]) .. " both use " .. key)
				seen[key] = name
			end
		end)
	end)
end

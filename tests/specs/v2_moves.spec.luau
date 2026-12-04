--[[ Combat systems v2: air M1s, the forward-dash attack, counters, Takeback, touch-move, Zugzwang. ]]
local Config = require("../../src/shared/Config")
local MoveDefs = require("../../src/shared/Characters/MoveDefs")
local Gotham = require("../../src/shared/Characters/Gotham")
local TrainingDummy = require("../../src/shared/Characters/TrainingDummy")
local M1Variant = require("../../src/shared/Core/M1Variant")
local DashAttack = require("../../src/shared/Core/DashAttack")
local CounterRules = require("../../src/shared/Core/CounterRules")
local Takeback = require("../../src/shared/Core/Takeback")
local HitResolver = require("../../src/shared/Core/HitResolver")
local FighterState = require("../../src/shared/Core/FighterState")
local Guard = require("../../src/shared/Core/Guard")
local DashRules = require("../../src/shared/Core/DashRules")
local Cooldowns = require("../../src/shared/Core/Cooldowns")
local ComboChain = require("../../src/shared/Core/ComboChain")
local MoveTimeline = require("../../src/shared/Core/MoveTimeline")

return function(T)
	local FPS = Config.FPS
	local g = Gotham.build(Config, MoveDefs)
	local GC = Config.Characters.Gotham
	local DEPS = { FighterState = FighterState, Guard = Guard, DashRules = DashRules }

	local function ctx(now: number, armed: boolean?): any
		return { now = now, angleFromFacing = 0, fps = FPS, perfectDodgeFrames = Config.PerfectDodge.WindowFrames, counterArmed = armed }
	end
	local function attackFrom(hit: any): any
		return { Damage = hit.Damage, GuardDamage = hit.GuardDamage, Parryable = hit.Parryable, Blockable = hit.Blockable, BreaksGuard = hit.BreaksGuard, Counterable = hit.Counterable }
	end

	T.describe("M1 air versions", function()
		local A = Config.M1.Air
		local n = #Config.M1.Hits
		T.it("air state: on the floor, going up, coming down", function()
			T.eq(M1Variant.airState(0, 0, A), "Ground")
			T.eq(M1Variant.airState(A.GroundProbeStuds, 30, A), "Ground", "a fresh jump still on the floor is ground")
			T.eq(M1Variant.airState(3, 25, A), "Rising")
			T.eq(M1Variant.airState(3, -10, A), "Falling")
			T.eq(M1Variant.airState(math.huge, 0, A), "Falling", "the top of a jump counts as falling")
		end)
		T.it("hit 4 is a ground knockdown, an uppercut while jumping, a downslam while falling", function()
			T.eq(M1Variant.moveId(n, n, "Ground"), "M1_4")
			T.eq(M1Variant.moveId(n, n, "Rising"), "M1_Uppercut")
			T.eq(M1Variant.moveId(n, n, "Falling"), "M1_Downslam")
		end)
		T.it("hits 1-3 are the same in the air", function()
			for i = 1, n - 1 do
				T.eq(M1Variant.moveId(i, n, "Rising"), "M1_" .. i)
				T.eq(M1Variant.moveId(i, n, "Falling"), "M1_" .. i)
			end
		end)
		T.it("every variant exists for both characters, keeps the launcher's frame data and ends the string", function()
			for _, def in { g, TrainingDummy.build(Config, MoveDefs) } do
				for _, id in { "M1_Uppercut", "M1_Downslam" } do
					local m = def.Moves[id]
					T.truthy(m ~= nil, id)
					T.eq(MoveDefs.totalFrames(m), MoveDefs.totalFrames(def.Moves.M1_4))
					T.eq(m.Params.ComboIndex, n)
					T.truthy(m.Hit.Ragdoll and m.Hit.BreaksGuard)
				end
			end
			T.truthy(g.Moves.M1_Uppercut.Hit.KnockupSpeed > g.Moves.M1_4.Hit.KnockupSpeed, "uppercut launches higher")
			T.truthy(g.Moves.M1_Downslam.Hit.KnockupSpeed < 0, "downslam drives them down")
		end)
	end)

	T.describe("Forward dash attack", function()
		local A = Config.DashAttack
		T.it("the forward dash ends in a strike right after its travel, with no i-frames", function()
			local m = g.Moves.Dash_Front
			T.eq(m.Kind, "DashAttack")
			T.truthy(m.IsDash)
			T.eq(m.IFrames, nil)
			T.eq(m.Startup, Config.Dash.Front.TotalFrames - Config.Dash.Front.RecoveryFrames)
			T.eq(m.Active, A.ActiveFrames)
			T.truthy(m.Hit ~= nil and m.Hit.Damage > 0)
		end)
		T.it("blocked, the dasher is punishable: the blocker recovers first by a positive window", function()
			local window = DashAttack.punishWindowFrames(A)
			T.near(window, A.BlockedStunFrames - A.Hitstun * 0.5)
			T.truthy(window > 0)
		end)
		T.it("the punish window is wide enough for the fastest M1 (a jab)", function()
			local fastest = math.huge
			for _, h in Config.M1.Hits do
				fastest = math.min(fastest, h.Startup)
			end
			T.truthy(DashAttack.isPunishableBy(A, fastest), "a jab can't punish a blocked dash attack")
			T.falsy(DashAttack.isPunishableBy(A, DashAttack.punishWindowFrames(A) + 1), "an attack slower than the window can't")
		end)
		T.it("the sparring/training dummies' forward dash attacks too", function()
			T.eq(TrainingDummy.build(Config, MoveDefs).Moves.Dash_Front.Kind, "DashAttack")
		end)
	end)

	T.describe("Counters hit back", function()
		local C = GC.Counter
		T.it("the window is about 0.6 s and opens right away", function()
			T.near(CounterRules.windowSeconds(C, FPS), 0.6, 0.05)
			local from, to = CounterRules.window(C, FPS)
			T.truthy(from <= 3 / FPS)
			T.near(to - from, C.WindowFrames / FPS)
			T.eq(g.Moves.Counter.Active, C.WindowFrames, "the window is the counter move's active frames")
		end)
		T.it("armed only during the window (the move's active frames)", function()
			local m = g.Moves.Counter
			local tl = MoveTimeline.new(0, m.Startup, m.Active, m.Recovery, FPS)
			T.falsy(CounterRules.isArmed(MoveTimeline.phase(tl, 0)))
			T.truthy(CounterRules.isArmed(MoveTimeline.phase(tl, (m.Startup + 1) / FPS)))
			T.truthy(CounterRules.isArmed(MoveTimeline.phase(tl, (m.Startup + m.Active - 1) / FPS)))
			T.falsy(CounterRules.isArmed(MoveTimeline.phase(tl, (m.Startup + m.Active + 1) / FPS)), "whiff recovery is open")
		end)
		T.it("a melee hit inside the window is countered: no damage", function()
			local s = FighterState.new(100)
			local r = HitResolver.resolve(DEPS, s, Guard.new(), attackFrom(g.Moves.M1_1.Hit), ctx(1, true), Config.Block, Config.Parry)
			T.eq(r.outcome, "Countered")
			T.eq(r.damage, 0)
		end)
		T.it("projectiles aren't countered", function()
			local s = FighterState.new(100)
			local r = HitResolver.resolve(DEPS, s, Guard.new(), attackFrom(g.Moves.Rook.Hit), ctx(1, true), Config.Block, Config.Parry)
			T.eq(r.outcome, "Hit")
			T.falsy(CounterRules.qualifies(attackFrom(g.Moves.Rook.Hit)))
			T.truthy(CounterRules.qualifies(attackFrom(g.Moves.M1_1.Hit)))
		end)
		T.it("outside the window the hit lands", function()
			local s = FighterState.new(100)
			local r = HitResolver.resolve(DEPS, s, Guard.new(), attackFrom(g.Moves.M1_1.Hit), ctx(1, false), Config.Block, Config.Parry)
			T.eq(r.outcome, "Hit")
		end)
		T.it("the cooldown resets when the counter lands", function()
			local cd = Cooldowns.new()
			Cooldowns.start(cd, "Counter", 0, C.CooldownSeconds)
			T.falsy(Cooldowns.isReady(cd, "Counter", 1))
			CounterRules.onLanded(Cooldowns, cd, "Counter")
			T.truthy(Cooldowns.isReady(cd, "Counter", 1))
		end)
		T.it("Counter-Gambit is on key 4", function()
			T.eq(g.Slots.Skill4, "Counter")
		end)
	end)

	T.describe("Takeback and touch-move", function()
		local TB = GC.Takeback
		local function info(m: any): any
			return { Category = m.Category, Startup = m.Startup, IsDash = m.IsDash, CooldownKey = m.CooldownKey, ComboIndex = m.Params.ComboIndex }
		end
		T.it("cancels the wind-up of a skill or an M1", function()
			for _, id in { "Rook", "KnightFork", "Counter", "M1_1", "M1_4" } do
				local ok = Takeback.check({ move = info(g.Moves[id]), phase = "Startup", takebackReady = true })
				T.truthy(ok, id)
			end
		end)
		T.it("not after the wind-up, not dashes, not the domain, not moves without a wind-up", function()
			local ok, why = Takeback.check({ move = info(g.Moves.Rook), phase = "Active", takebackReady = true })
			T.falsy(ok)
			T.eq(why, "PastWindUp")
			T.falsy((Takeback.check({ move = info(g.Moves.Dash_Front), phase = "Startup", takebackReady = true })))
			T.falsy((Takeback.check({ move = info(g.Moves.GuessTheElo), phase = "Startup", takebackReady = true })))
			T.falsy((Takeback.check({ move = info(g.Moves.EnPassant), phase = "Active", takebackReady = true })))
			local none, why2 = Takeback.check({ move = nil, phase = nil, takebackReady = true })
			T.falsy(none)
			T.eq(why2, "Nothing")
		end)
		T.it("has its own short cooldown", function()
			local ok, why = Takeback.check({ move = info(g.Moves.Rook), phase = "Startup", takebackReady = false })
			T.falsy(ok)
			T.eq(why, "Cooldown")
			T.truthy(TB.CooldownSeconds > 0 and TB.CooldownSeconds <= 6, "short cooldown")
		end)
		T.it("keeps the skill off cooldown and costs a sliver of Eval", function()
			local p = Takeback.plan(info(g.Moves.Rook), TB)
			T.eq(p.clearCooldown, "Rook")
			T.eq(p.takebackCooldown, TB.CooldownSeconds)
			T.eq(p.evalCost, TB.EvalCost)
			T.truthy(TB.EvalCost > 0 and TB.EvalCost <= Config.Eval.Max * 0.1, "a sliver")
			local cd = Cooldowns.new()
			Cooldowns.start(cd, "Rook", 0, GC.Rook.CooldownSeconds)
			Cooldowns.clear(cd, p.clearCooldown :: string)
			T.truthy(Cooldowns.isReady(cd, "Rook", 0.1))
		end)
		T.it("an M1 taken back steps the string back so the next press is that hit again", function()
			local c = ComboChain.new()
			ComboChain.onSwingStart(c, 1, 0, 0.3, Config.M1, FPS)
			ComboChain.onActiveEnd(c, 0.2, Config.M1, FPS)
			ComboChain.onSwingStart(c, 2, 0.25, 0.3, Config.M1, FPS)
			ComboChain.takeBack(c, 2, 0.27, Config.M1, FPS)
			T.eq(ComboChain.nextIndex(c, 0.28, Config.M1), 2)
		end)
		T.it("a taken-back hit 4 doesn't lock the string", function()
			local c = ComboChain.new()
			ComboChain.onSwingStart(c, 4, 0, 0.5, Config.M1, FPS)
			T.truthy(ComboChain.isLocked(c, 0.1))
			ComboChain.takeBack(c, 4, 0.05, Config.M1, FPS)
			T.falsy(ComboChain.isLocked(c, 0.1))
		end)
		T.it("touch-move: during a wind-up every other input is refused; only the special gets through", function()
			for _, id in { "Rook", "KnightFork", "Counter", "M1_1" } do
				local m = info(g.Moves[id])
				for _, action in { "Skill", "Dash", "M1", "Block" } do
					T.eq(Takeback.touchMove(m, "Startup", action), "TouchMove", id .. " " .. action)
				end
				T.eq(Takeback.touchMove(m, "Startup", "Special"), "Takeback", id)
				T.eq(Takeback.touchMove(m, "Recovery", "Skill"), "Busy", id)
			end
		end)
		T.it("Takeback is Gotham's R special", function()
			T.eq(g.Special, "Takeback")
			T.eq(Config.Keybinds.Special, "R")
		end)
	end)

	T.describe("Zugzwang", function()
		T.it("the one status effect: no blocking for 2 seconds", function()
			T.near(Config.Zugzwang.Seconds, 2)
			local s = FighterState.new(100)
			T.truthy(FighterState.canBlock(s, 0))
			FighterState.applyZugzwang(s, 1, Config.Zugzwang.Seconds)
			T.falsy(FighterState.canBlock(s, 1))
			T.falsy(FighterState.canBlock(s, 2.99))
			T.truthy(FighterState.canBlock(s, 3.0))
		end)
		T.it("a second Zugzwang never shortens the first", function()
			local s = FighterState.new(100)
			FighterState.applyZugzwang(s, 0, 2)
			FighterState.applyZugzwang(s, 0.5, 0.5)
			T.falsy(FighterState.canBlock(s, 1.9))
		end)
		T.it("Knight Fork applies it; nothing else does", function()
			for _, def in { g, TrainingDummy.build(Config, MoveDefs) } do
				for id, m in def.Moves do
					if m.Hit then
						T.eq(m.Hit.Zugzwang, id == "KnightFork" and def == g, id)
					end
				end
			end
		end)
		T.it("it's not a stun: a Zugzwanged fighter can still act", function()
			local s = FighterState.new(100)
			FighterState.applyZugzwang(s, 0, 2)
			T.truthy((FighterState.canAct(s, 0.5)))
		end)
	end)
end

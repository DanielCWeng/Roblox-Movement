local Config = require("../../src/shared/Config")
local PassiveTracker = require("../../src/shared/Core/PassiveTracker")
local RookRules = require("../../src/shared/Core/RookRules")
local FighterState = require("../../src/shared/Core/FighterState")
local MoveDefs = require("../../src/shared/Characters/MoveDefs")
local Gotham = require("../../src/shared/Characters/Gotham")

return function(T)
	local G = Config.Characters.Gotham
	local P = G.Passive
	local FPS = Config.FPS

	T.describe("Passive: Internet's Chess Teacher", function()
		T.it("first and second use are not telegraphed, the third is", function()
			local t = PassiveTracker.new()
			local enemy = {}
			T.falsy((PassiveTracker.record(t, enemy, "Strike", 0, P)))
			T.falsy((PassiveTracker.record(t, enemy, "Strike", 1, P)))
			local tell, streak = PassiveTracker.record(t, enemy, "Strike", 2, P)
			T.truthy(tell)
			T.eq(streak, 3)
		end)
		T.it("a different move in between resets the streak", function()
			local t = PassiveTracker.new()
			local enemy = {}
			PassiveTracker.record(t, enemy, "Strike", 0, P)
			PassiveTracker.record(t, enemy, "Strike", 1, P)
			PassiveTracker.record(t, enemy, "Throw", 2, P)
			T.falsy((PassiveTracker.record(t, enemy, "Strike", 3, P)))
		end)
		T.it("the M1 string's hits are different moves, so normal combos don't trigger it", function()
			local t = PassiveTracker.new()
			local enemy = {}
			for _ = 1, 3 do
				for i = 1, 4 do
					T.falsy((PassiveTracker.record(t, enemy, "M1_" .. i, 0, P)))
				end
			end
		end)
		T.it("uses too far apart don't count as in a row", function()
			local t = PassiveTracker.new()
			local enemy = {}
			PassiveTracker.record(t, enemy, "Strike", 0, P)
			PassiveTracker.record(t, enemy, "Strike", 1, P)
			T.falsy((PassiveTracker.record(t, enemy, "Strike", 1 + P.ForgetAfterSeconds + 0.1, P)))
		end)
		T.it("keeps telegraphing while the enemy keeps repeating", function()
			local t = PassiveTracker.new()
			local enemy = {}
			for i = 1, 3 do
				PassiveTracker.record(t, enemy, "Strike", i, P)
			end
			T.truthy((PassiveTracker.record(t, enemy, "Strike", 4, P)))
			local once = table.clone(P)
			once.KeepTellingWhileRepeating = false
			local t2 = PassiveTracker.new()
			for i = 1, 3 do
				PassiveTracker.record(t2, enemy, "Strike", i, once)
			end
			T.falsy((PassiveTracker.record(t2, enemy, "Strike", 4, once)))
		end)
		T.it("tracks each enemy separately", function()
			local t = PassiveTracker.new()
			local a, b = {}, {}
			PassiveTracker.record(t, a, "Strike", 0, P)
			PassiveTracker.record(t, b, "Strike", 0.5, P)
			PassiveTracker.record(t, a, "Strike", 1, P)
			T.falsy((PassiveTracker.record(t, b, "Throw", 1.5, P)))
			T.truthy((PassiveTracker.record(t, a, "Strike", 2, P)))
		end)
		T.it("the tell shows 0.4s before the move fires: fast moves get extra startup", function()
			T.eq(P.TellLeadSeconds, 0.4)
			T.near(PassiveTracker.extraStartup(5 / FPS, P), 0.4 - 5 / FPS)
			T.eq(PassiveTracker.extraStartup(0.5, P), 0)
		end)
	end)

	T.describe("THE ROOOOK! HP cost and refund", function()
		local R = G.Rook
		T.it("costs 10% of current HP", function()
			T.eq(R.HpCostFraction, 0.10)
			T.near(RookRules.cost(100, R), 10)
			T.near(RookRules.cost(40, R), 4)
		end)
		T.it("never kills Gotham", function()
			T.near(RookRules.cost(1, R), 0)
			T.near(RookRules.cost(1.05, R), 0.05, 1e-9)
		end)
		T.it("on hit the HP paid is refunded, capped at max", function()
			local f = FighterState.new(100)
			local paid = FighterState.payHealth(f, RookRules.cost(f.hp, R), R.MinHealthAfterCost)
			T.near(f.hp, 90)
			f.hp = RookRules.refund(f.hp, paid, f.maxHp)
			T.near(f.hp, 100)
			T.eq(RookRules.refund(95, 10, 100), 100)
		end)
		T.it("on a miss nothing comes back", function()
			local f = FighterState.new(100)
			FighterState.payHealth(f, RookRules.cost(f.hp, R), R.MinHealthAfterCost)
			T.near(f.hp, 90)
		end)
		T.it("startup is the spec's 18f and it isn't parryable", function()
			local g = Gotham.build(Config, MoveDefs)
			T.eq(g.Moves.Rook.Startup, 18)
			T.falsy(g.Moves.Rook.Hit.Parryable)
			T.eq(g.Moves.Rook.Hit.HitstopFrames, 12)
			T.truthy(g.Moves.Rook.Hit.Ragdoll, "knockdown on hit")
		end)
	end)

	T.describe("En Passant and Knight Fork data", function()
		local g = Gotham.build(Config, MoveDefs)
		T.it("En Passant has i-frames on frames 2-14 and counts as a dodge", function()
			local m = g.Moves.EnPassant
			T.eq(m.IFrames.From, 2)
			T.eq(m.IFrames.To, 14)
			T.truthy(m.IsDodge)
			T.eq(m.Category, "Evasive")
		end)
		T.it("Knight Fork has no armour or i-frames, hits up to 2, stuns 45f", function()
			local m = g.Moves.KnightFork
			T.eq(m.IFrames, nil)
			T.eq(m.Params.MaxTargets, 2)
			T.eq(m.Hit.Hitstun, 45)
		end)
		T.it("every slot points at a real move", function()
			for slot, id in g.Slots do
				T.truthy(g.Moves[id] ~= nil, slot .. " -> " .. id)
			end
		end)
	end)
end

local Config = require("../../src/shared/Config")
local FighterState = require("../../src/shared/Core/FighterState")
local LagComp = require("../../src/shared/Core/LagComp")
local CutsceneRules = require("../../src/shared/Core/CutsceneRules")
local Cooldowns = require("../../src/shared/Core/Cooldowns")

return function(T)
	local FPS = Config.FPS
	local R = Config.Ragdoll

	T.describe("FighterState", function()
		T.it("damage and death", function()
			local f = FighterState.new(100)
			local dealt, died = FighterState.takeDamage(f, 30)
			T.eq(dealt, 30)
			T.falsy(died)
			dealt, died = FighterState.takeDamage(f, 500)
			T.eq(dealt, 70)
			T.truthy(died)
			T.eq((FighterState.canAct(f, 0)), false)
		end)
		T.it("hitstun blocks actions until it ends", function()
			local f = FighterState.new(100)
			FighterState.applyStun(f, 0, 14 / FPS, "Hitstun")
			local ok, why = FighterState.canAct(f, 13 / FPS)
			T.falsy(ok)
			T.eq(why, "Hitstun")
			T.truthy((FighterState.canAct(f, 14 / FPS)))
		end)
		T.it("a shorter stun never shortens a longer one", function()
			local f = FighterState.new(100)
			FighterState.applyStun(f, 0, 1, "GuardBreak")
			FighterState.applyStun(f, 0.1, 0.2, "Hitstun")
			T.eq(f.stunKind, "GuardBreak")
			T.near(f.stunUntil, 1)
		end)
		T.it("ragdoll -> get-up -> 30f wake-up i-frames", function()
			T.eq(R.WakeUpIFrames, 30)
			local f = FighterState.new(100)
			local rag, getUp, wake = 40 / FPS, R.GetUpFrames / FPS, R.WakeUpIFrames / FPS
			T.truthy(FighterState.startRagdoll(f, 0, rag, getUp, wake, false))
			T.falsy(FighterState.isInvulnerable(f, rag / 2), "ragdolled fighters can still be hit")
			T.truthy(FighterState.isInvulnerable(f, rag + getUp / 2), "invulnerable while getting up")
			T.truthy(FighterState.isInvulnerable(f, rag + getUp + wake - 0.001), "wake-up i-frames")
			T.falsy(FighterState.isInvulnerable(f, rag + getUp + wake + 0.001))
			T.falsy((FighterState.canAct(f, rag + getUp - 0.001)))
			T.truthy((FighterState.canAct(f, rag + getUp)), "can act during wake-up i-frames")
		end)
		T.it("hits during a ragdoll do not extend it (anti-juggle)", function()
			local f = FighterState.new(100)
			FighterState.startRagdoll(f, 0, 0.5, 0.3, 0.5, false)
			T.falsy(FighterState.startRagdoll(f, 0.4, 0.5, 0.3, 0.5, false))
			T.near(f.ragdollUntil, 0.5)
		end)
		T.it("attacking cancels wake-up i-frames", function()
			local f = FighterState.new(100)
			FighterState.startRagdoll(f, 0, 0.5, 0.3, 0.5, false)
			FighterState.clearIFrames(f, "WakeUp")
			T.falsy(FighterState.isInvulnerable(f, 0.9))
		end)
		T.it("cutscene lock makes you invulnerable and unable to act", function()
			local f = FighterState.new(100)
			FighterState.lock(f, 0, 1.5)
			T.truthy(FighterState.isInvulnerable(f, 1))
			T.eq(select(2, FighterState.canAct(f, 1)), "Locked")
			T.falsy(FighterState.isInvulnerable(f, 1.6))
		end)
		T.it("self HP cost never kills", function()
			local f = FighterState.new(100)
			f.hp = 5
			T.eq(FighterState.payHealth(f, 10, 1), 4)
			T.eq(f.hp, 1)
		end)
	end)

	T.describe("Cooldowns", function()
		T.it("start, refund, reset", function()
			local cd = Cooldowns.new()
			Cooldowns.start(cd, "Rook", 0, 10)
			T.falsy(Cooldowns.isReady(cd, "Rook", 9))
			Cooldowns.refund(cd, "Rook", 2)
			T.truthy(Cooldowns.isReady(cd, "Rook", 8))
			Cooldowns.start(cd, "Rook", 8, 10)
			Cooldowns.reset(cd)
			T.truthy(Cooldowns.isReady(cd, "Rook", 8))
		end)
	end)

	T.describe("LagComp", function()
		local function lerp(a: number, b: number, t: number): number
			return a + (b - a) * t
		end
		T.it("rewind is capped at ~100ms", function()
			T.eq(Config.LagComp.MaxRewindSeconds, 0.1)
			T.near(LagComp.rewindFor(0.05, 0.1), 0.05)
			T.near(LagComp.rewindFor(0.4, 0.1), 0.1)
			T.near(LagComp.rewindFor(-1, 0.1), 0)
		end)
		T.it("samples interpolated past positions", function()
			local h = LagComp.newHistory(0.5)
			for i = 0, 30 do
				LagComp.push(h, i / 60, i * 10)
			end
			T.near(LagComp.sample(h, 30 / 60, lerp), 300)
			T.near(LagComp.sample(h, 24.5 / 60, lerp), 245)
			T.near(LagComp.sample(h, 99, lerp), 300)
		end)
		T.it("drops samples older than the history length", function()
			local h = LagComp.newHistory(0.5)
			for i = 0, 120 do
				LagComp.push(h, i / 60, i)
			end
			T.truthy(#h.samples <= 33)
		end)
	end)

	T.describe("CutsceneRules", function()
		T.it("rejects cutscenes of 4s or longer", function()
			local ok = CutsceneRules.validate({
				Id = "Long",
				Shots = { { Name = "a", Seconds = 2 }, { Name = "b", Seconds = 2 } },
				Letterbox = true,
				LockParticipants = true,
			}, Config.Cutscene.MaxSeconds)
			T.falsy(ok)
		end)
		T.it("accepts short cutscenes and locks for their whole length", function()
			local def = {
				Id = "Short",
				Shots = { { Name = "a", Seconds = 1 }, { Name = "b", Seconds = 0.5 } },
				Letterbox = false,
				LockParticipants = true,
			}
			T.truthy((CutsceneRules.validate(def, 4)))
			local a, b = CutsceneRules.lockWindow(def, 10)
			T.eq(a, 10)
			T.near(b, 11.5)
			T.near(CutsceneRules.shotStarts(def).b, 1)
		end)
	end)
end

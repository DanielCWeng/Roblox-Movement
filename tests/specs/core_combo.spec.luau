local Config = require("../../src/shared/Config")
local ComboChain = require("../../src/shared/Core/ComboChain")
local ComboMeter = require("../../src/shared/Core/ComboMeter")
local M1Variant = require("../../src/shared/Core/M1Variant")

return function(T)
	local FPS = Config.Feel.FPS
	local M1 = Config.Feel.M1

	T.describe("ComboChain", function()
		T.it("chains 1 -> 2 -> 3 -> 4 inside the window", function()
			local c = ComboChain.new()
			local t = 0
			for expected = 1, 4 do
				local idx = ComboChain.nextIndex(c, t, M1)
				T.eq(idx, expected)
				local h = M1.Hits[idx]
				ComboChain.onSwingStart(c, idx, t, (h.Startup + h.Active + h.Recovery) / FPS, M1, FPS)
				local activeEnd = t + (h.Startup + h.Active) / FPS
				ComboChain.onActiveEnd(c, activeEnd, M1, FPS)
				t = activeEnd + (M1.ChainWindowFrames - 1) / FPS
			end
		end)
		T.it("starts over when pressed after the window", function()
			local c = ComboChain.new()
			ComboChain.onSwingStart(c, 1, 0, 16 / FPS, M1, FPS)
			ComboChain.onActiveEnd(c, 8 / FPS, M1, FPS)
			T.eq(ComboChain.nextIndex(c, (8 + M1.ChainWindowFrames) / FPS, M1), 2, "exactly on the edge still chains")
			T.eq(ComboChain.nextIndex(c, (9 + M1.ChainWindowFrames) / FPS, M1), 1)
		end)
		T.it("a press buffered during the swing always continues the chain", function()
			local c = ComboChain.new()
			ComboChain.onSwingStart(c, 1, 0, 16 / FPS, M1, FPS)
			T.eq(ComboChain.nextIndex(c, 4 / FPS, M1), 2)
		end)
		T.it("hit 4 ends the string and locks it briefly", function()
			local c = ComboChain.new()
			local total4 = (8 + 4 + 18) / FPS
			ComboChain.onSwingStart(c, 4, 1, total4, M1, FPS)
			ComboChain.onActiveEnd(c, 1 + 12 / FPS, M1, FPS)
			T.eq(ComboChain.nextIndex(c, 1 + 13 / FPS, M1), 1)
			T.truthy(ComboChain.isLocked(c, 1 + total4 + (M1.StringEndLockFrames - 1) / FPS))
			T.falsy(ComboChain.isLocked(c, 1 + total4 + (M1.StringEndLockFrames + 1) / FPS))
		end)
		T.it("a clean 4-hit string on one target is detected", function()
			local c = ComboChain.new()
			local target = {}
			T.falsy(ComboChain.onHitLanded(c, 1, target, M1))
			T.falsy(ComboChain.onHitLanded(c, 2, target, M1))
			T.falsy(ComboChain.onHitLanded(c, 3, target, M1))
			T.truthy(ComboChain.onHitLanded(c, 4, target, M1))
		end)
		T.it("a string that missed a hit is not clean", function()
			local c = ComboChain.new()
			local target = {}
			ComboChain.onHitLanded(c, 1, target, M1)
			ComboChain.onHitLanded(c, 3, target, M1)
			T.falsy(ComboChain.onHitLanded(c, 4, target, M1))
		end)
	end)

	T.describe("ComboMeter", function()
		T.it("counts consecutive hits and resets after a gap", function()
			local m = ComboMeter.new()
			T.eq(ComboMeter.record(m, 0, 4, 1.2), 1)
			T.eq(ComboMeter.record(m, 0.3, 4, 1.2), 2)
			T.eq(ComboMeter.currentCount(m, 1.4, 1.2), 2)
			T.eq(ComboMeter.currentCount(m, 1.6, 1.2), 0)
			T.eq(ComboMeter.record(m, 2, 4, 1.2), 1)
		end)
		T.it("averages damage per second over the window", function()
			local m = ComboMeter.new()
			ComboMeter.record(m, 0, 6, 1.2)
			ComboMeter.record(m, 1, 6, 1.2)
			T.near(ComboMeter.dps(m, 2, 3), 4)
			T.near(ComboMeter.dps(m, 3.5, 3), 2)
		end)
	end)

	T.describe("which fourth punch", function()
		local M1 = Config.Feel.M1 :: any
		local function fourth(airborne: boolean, speed: number, jumpHeld: boolean): string
			return M1Variant.moveId(4, 4, M1Variant.now(airborne, speed, jumpHeld, M1))
		end
		T.it("is decided by the feet and the jump button", function()
			T.eq(fourth(false, 0, false), "M1_4")
			T.eq(fourth(false, 0, true), "M1_Uppercut")
			T.eq(fourth(true, 20, false), "M1_Uppercut")
			T.eq(fourth(true, -20, false), "M1_Downslam")
			T.eq(fourth(true, -20, true), "M1_Downslam")
		end)
		T.it("the others are the same everywhere", function()
			T.eq(M1Variant.moveId(2, 4, M1Variant.now(true, -20, false, M1)), "M1_2")
		end)
	end)
end

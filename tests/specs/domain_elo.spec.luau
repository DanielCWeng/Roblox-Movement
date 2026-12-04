local Config = require("../../src/shared/Config")
local EloRating = require("../../src/shared/Core/EloRating")

return function(T)
	local D = Config.Characters.Gotham.Domain

	T.describe("Guess the Elo: rating", function()
		T.it("starts at 2000", function()
			T.eq(D.StartRating, 2000)
			T.eq(EloRating.new(D).rating, 2000)
		end)
		T.it("each hit drops it by the move's amount (50-150)", function()
			local r = EloRating.new(D)
			T.eq((EloRating.drop(r, 50, 0, D)), 50)
			T.eq(r.rating, 1950)
			T.eq((EloRating.drop(r, 150, 2, D)), 150)
			T.eq(r.rating, 1800)
		end)
		T.it("every move's Elo drop is inside the spec's 50-150 range", function()
			for i, h in Config.M1.Hits do
				T.truthy(h.EloDrop >= 50 and h.EloDrop <= 150, "M1_" .. i)
			end
			local G = Config.Characters.Gotham
			for _, v in { G.Rook.EloDrop, G.EnPassant.CaptureEloDrop, G.KnightFork.EloDrop, Config.Dummy.Strike.EloDrop } do
				T.truthy(v >= 50 and v <= 150)
			end
		end)
		T.it("each whiffed attack drops it by 75", function()
			T.eq(D.WhiffDrop, 75)
			local r = EloRating.new(D)
			EloRating.drop(r, D.WhiffDrop, 0, D)
			T.eq(r.rating, 1925)
		end)
	end)

	T.describe("Guess the Elo: per-second cap", function()
		T.it("caps drops at 250 per second", function()
			T.eq(D.MaxDropPerSecond, 250)
			local r = EloRating.new(D)
			T.eq((EloRating.drop(r, 150, 0, D)), 150)
			T.eq((EloRating.drop(r, 150, 0.2, D)), 100, "only 100 left in this second")
			T.eq((EloRating.drop(r, 50, 0.5, D)), 0, "cap reached")
			T.eq(r.rating, 1750)
		end)
		T.it("the cap frees up as the window slides", function()
			local r = EloRating.new(D)
			EloRating.drop(r, 150, 0, D)
			EloRating.drop(r, 100, 0.5, D)
			T.eq((EloRating.drop(r, 150, 1.0, D)), 150, "the drop at t=0 has left the window")
			T.eq((EloRating.drop(r, 150, 1.2, D)), 0, "100 (t=0.5) + 150 (t=1.0) = 250")
			T.eq((EloRating.drop(r, 150, 1.6, D)), 100)
		end)
		T.it("a full M1 combo can't collapse the rating", function()
			local r = EloRating.new(D)
			local t = 0
			for i, h in Config.M1.Hits do
				EloRating.drop(r, h.EloDrop, t, D)
				t += 0.25
				_ = i
			end
			T.truthy(r.rating >= 2000 - 250, "rating " .. r.rating)
		end)
		T.it("the fastest possible collapse from 2000 to 300 takes at least 6 seconds", function()
			local r = EloRating.new(D)
			local t = 0
			while not EloRating.atFinisher(r, D) and t < 60 do
				EloRating.drop(r, 150, t, D)
				t += 1 / 60
			end
			T.truthy(t >= 6, "took " .. t)
		end)
	end)

	T.describe("Guess the Elo: finisher and tiers", function()
		T.it("stops at 300 and reports the finisher", function()
			local r = EloRating.new(D)
			r.rating = 350
			local applied, finisher = EloRating.drop(r, 150, 0, D)
			T.eq(applied, 50)
			T.truthy(finisher)
			T.eq(r.rating, 300)
			T.eq((EloRating.drop(r, 100, 5, D)), 0)
		end)
		T.it("damage tiers match the spec", function()
			T.eq(EloRating.multiplier(2000, D), 1.0)
			T.eq(EloRating.multiplier(1500, D), 1.0)
			T.eq(EloRating.multiplier(1499, D), 1.15)
			T.eq(EloRating.multiplier(1000, D), 1.15)
			T.eq(EloRating.multiplier(999, D), 1.3)
			T.eq(EloRating.multiplier(500, D), 1.3)
			T.eq(EloRating.multiplier(499, D), 1.5)
			T.eq(EloRating.multiplier(300, D), 1.5)
		end)
		T.it("the finisher is heavy damage, not an instant kill, by default", function()
			T.falsy(D.FinisherInstantKill)
			T.truthy(D.FinisherDamage > 0 and D.FinisherDamage < Config.Fighter.MaxHealth)
		end)
		T.it("the domain lasts 20 seconds", function()
			T.eq(D.DurationSeconds, 20)
		end)
	end)

	T.describe("Cutscenes from Config", function()
		local CutsceneRules = require("../../src/shared/Core/CutsceneRules")
		for id, raw in Config.Cutscenes do
			T.it(id .. " is under the 4s cutscene rule", function()
				local ok, why = CutsceneRules.validate({ Id = id, Shots = raw.Shots, Letterbox = raw.Letterbox, LockParticipants = raw.LockParticipants }, Config.Cutscene.MaxSeconds)
				T.truthy(ok, why)
			end)
		end
		T.it("the domain wind-up cutscene matches the 75f (1.25s) wind-up", function()
			local total = CutsceneRules.duration({ Id = "c", Shots = Config.Cutscenes.DomainCast.Shots, Letterbox = false, LockParticipants = false })
			T.near(total, Config.Characters.Gotham.Domain.WindUpFrames / Config.FPS, 1e-9)
		end)
		T.it("letterbox only on the finisher cutscene (the v2 domain wind-up keeps the view open)", function()
			for id, raw in Config.Cutscenes do
				T.eq(raw.Letterbox, id == "Finisher", id)
			end
		end)
		T.it("the finisher stays under 4s even with its impact slow-mo in real time", function()
			local D2 = Config.Characters.Gotham.Domain
			local total = CutsceneRules.duration({ Id = "f", Shots = Config.Cutscenes.Finisher.Shots, Letterbox = true, LockParticipants = true })
			local slowReal = D2.FinisherSlowMoSeconds
			local extraReal = slowReal - slowReal * D2.FinisherSlowMoScale
			T.truthy(total + extraReal < Config.Cutscene.MaxSeconds, string.format("%.2fs", total + extraReal))
		end)
	end)
end

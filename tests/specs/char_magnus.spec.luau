-- The pure rules of Magnus: his count of threats, what he trades off, and how his shockwave runs.
local Magnus: any = require("../../src/shared/Characters/Magnus")
local Threats = require("../../src/shared/Core/Threats")
local TradeOff = require("../../src/shared/Core/TradeOff")
local Wave = require("../../src/shared/Core/Wave")

local COUNT = Magnus.Passive.Params
local ENDGAME = Magnus.Domain.Params

return function(T)
	T.describe("Ten Threats", function()
		T.it("the tenth hit fills it, and it starts again from nothing", function()
			local count: any = nil
			for i = 1, COUNT.HitsToFill - 1 do
				local full
				count, full = Threats.add(count, 1, i, COUNT)
				T.eq(full, false, `hit {i}`)
				T.eq(count.Value, i)
			end
			local after, full = Threats.add(count, 1, 10, COUNT)
			T.eq(full, true)
			T.eq(after.Value, 0)
		end)
		T.it("too many at once are not kept for the next time", function()
			local count, full = Threats.add({ Value = 9, At = 0 }, 4, 0, COUNT)
			T.eq(full, true)
			T.eq(count.Value, 0)
		end)
		T.it("stays for eight seconds, then runs out", function()
			local count = { Value = 6, At = 100 }
			T.eq(Threats.now(count, 100 + COUNT.DecayAfterSeconds, COUNT), 6)
			T.eq(Threats.now(count, 101 + COUNT.DecayAfterSeconds, COUNT), 6 - COUNT.DecayPerSecond)
			T.eq(Threats.now(count, 200, COUNT), 0)
			T.eq(Threats.now(nil, 0, COUNT), 0)
		end)
		T.it("Squeeze, three punches and a table are exactly ten", function()
			local squeeze = Magnus.Moves.Squeeze
			local hits = math.floor(squeeze.Active / squeeze.Every)
			T.eq(hits + squeeze.Params.LastHitThreats + 3 + 1, COUNT.HitsToFill)
		end)
	end)

	T.describe("What is traded off", function()
		local skills = {
			{ Cooldown = 8, ReadyIn = 0 },
			{ Cooldown = 15, ReadyIn = 0 },
			{ Cooldown = 20, ReadyIn = 4 },
			{ Cooldown = 12, ReadyIn = 2 },
		}
		T.it("what they are using, else the best that is ready, else what comes back first", function()
			T.eq(TradeOff.choose(skills, {}, 4), 4)
			T.eq(TradeOff.choose(skills, {}), 2)
			T.eq(TradeOff.choose(skills, { 2 }), 1)
			T.eq(TradeOff.choose(skills, { 2, 1 }), 4)
			T.eq(TradeOff.choose(skills, { 2, 1, 4 }), 3)
			T.eq(TradeOff.choose(skills, { 1, 2, 3, 4 }), nil)
			T.eq(TradeOff.choose(skills, { 4 }, 4), 2, "already gone")
		end)
		T.it("the endgame trades at 4, 8, 12 and 16 seconds, and the board ends at its smallest", function()
			local seconds = Magnus.Domain.Seconds
			local trades = TradeOff.trades(ENDGAME, seconds)
			T.eq(trades, 4)
			T.eq(TradeOff.at(ENDGAME, 1), 4)
			T.eq(TradeOff.at(ENDGAME, trades), 16)
			T.eq(TradeOff.floor(ENDGAME, seconds, 0), ENDGAME.FloorFrom)
			T.eq(TradeOff.floor(ENDGAME, seconds, trades), ENDGAME.FloorTo)
			T.eq(TradeOff.floor(ENDGAME, seconds, trades + 3), ENDGAME.FloorTo)
		end)
	end)

	T.describe("The shockwave", function()
		for _, id in { "TableSlam", "TableQuake" } do
			local move = Magnus.Moves[id]
			local radius, params = move.Hit.Shape.Radius, move.Params
			T.it(`{id}: passes everybody in reach exactly while it is active`, function()
				T.truthy(Wave.frames(radius, params) <= move.Active, "it has run out before the recovery")
				for distance = 0, radius, 0.5 do
					local first, last = nil, nil
					for frame = 0, Wave.frames(radius, params) do
						if Wave.passes(distance, frame, radius, params, 0) then
							first, last = first or frame, frame
						end
					end
					T.truthy(first, `nobody at {distance} studs is hit`)
					T.truthy(last - first <= 1, `the front stays at {distance} studs`)
				end
				T.eq(Wave.passes(radius + 3, 40, radius, params, 2), false)
			end)
			T.it(`{id}: whoever runs in behind the front is safe`, function()
				T.eq(Wave.passes(3, 8, radius, params, 2), false)
			end)
		end
	end)
end

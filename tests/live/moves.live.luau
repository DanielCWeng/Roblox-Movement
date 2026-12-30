-- The move runner, the shared behaviours and hits, on the real server code.
local Arena = require("./Arena")

return function(T)
	local arena = Arena.new()

	local function pair(distance: number): (any, any)
		for _, fighter in table.clone(arena.fighters.all()) do
			arena:run(function()
				arena.fighters.remove(fighter)
			end)
		end
		local a = arena:fighter("Gotham", 0, 0)
		local b = arena:fighter("Magnus", 0, -distance, a.Root.Position)
		arena:frames(5)
		return a, b
	end

	T.describe("live moves", function()
		T.it("a strike hits on its frame, takes health, stuns, and ends by itself", function()
			local a, b = pair(4)
			local full = b.State.hp
			T.eq(arena:cast(a, "KnightFork", b), true)
			arena:frames(12)
			T.eq(b.State.hp, full, "before the first hit")
			arena:frames(3)
			T.near(b.State.hp, full - 2, 0.6, "after the first hit")
			local frames = arena:finish(a, 120)
			T.near(b.State.hp, full - 9, 1.5, "after all three")
			assert(frames >= 20, "it ended too early")
		end)

		T.it("somebody out of reach is not hit", function()
			local a, b = pair(40)
			local full = b.State.hp
			arena:cast(a, "KnightFork", b)
			arena:finish(a)
			T.eq(b.State.hp, full)
		end)

		T.it("the cooldown refuses a second use and other moves are busy", function()
			local a, b = pair(4)
			arena:cast(a, "KnightFork", b)
			arena:frames(2)
			local ok, why = arena:cast(a, "CounterGambit", b)
			T.eq(ok, false)
			T.eq(why, "Busy")
			arena:finish(a)
			ok, why = arena:cast(a, "KnightFork", b)
			T.eq(ok, false)
			T.eq(why, "Cooldown")
		end)

		T.it("a hit stops the move of whoever is hit", function()
			local a, b = pair(4)
			arena:cast(b, "Squeeze", a)
			arena:cast(a, "KnightFork", b)
			arena:frames(16)
			T.eq(b.Cast, nil)
		end)

		T.it("a counter answers the attacker", function()
			local a, b = pair(5)
			arena:cast(a, "CounterGambit", b)
			arena:frames(6)
			local full = b.State.hp
			arena:run(function()
				arena:get("Fight.Hits").deal(b, a, { Damage = 5, Stun = 20 }, { MoveId = "M1_1" })
			end)
			arena:frames(14)
			assert(b.State.hp < full, "no answer")
			T.eq(a.State.hp, a.State.maxHp, "the hit he caught")
		end)

		T.it("a move that its own blow has ended doesn't go on", function()
			local a, b = pair(5)
			local ended = 0
			local listener = arena:run(function()
				return arena:get("Server.Events").HitLanded:Connect(function(blow)
					if blow.Attacker == a and a.Cast then
						ended += 1
						a.Cast:Stop("Test")
					end
				end)
			end)
			arena:cast(a, "TheRook", b)
			arena:frames(120)
			arena:run(function()
				listener:Disconnect()
			end)
			T.eq(ended, 1)
			T.eq(a.Cast, nil)
		end)

		T.it("a blow can still be dealt again when its move is over", function()
			local a, b = pair(5)
			local blow: any
			local listener = arena:run(function()
				return arena:get("Server.Events").HitLanded:Connect(function(landed)
					blow = blow or landed
				end)
			end)
			arena:cast(a, "TheRook", b)
			arena:frames(200)
			T.eq(a.Cast, nil)
			local outcome = arena:run(function()
				listener:Disconnect()
				return arena:get("Server.Fight.Hits").deal(a, b, blow.Hit, { Cast = blow.Cast, MoveId = blow.MoveId })
			end)
			T.truthy(outcome)
		end)

		T.it("a barrage hits again and again", function()
			local a, b = pair(8)
			local full = b.State.hp
			arena:cast(a, "ChatStorm", b)
			arena:finish(a)
			assert(full - b.State.hp > 8, `only {full - b.State.hp} damage`)
		end)

		T.it("nothing went wrong on the way", function()
			T.eq(table.concat(arena:errors(), "\n"), "")
		end)
	end)
end

-- Gotham's own behaviours, passive and domain rules, on the real server code.
local Arena = require("./Arena")

return function(T)
	local arena = Arena.new()
	local hits = arena:get("Fight.Hits")

	local function clear()
		for _, fighter in table.clone(arena.fighters.all()) do
			arena:run(function()
				arena.fighters.remove(fighter)
			end)
		end
	end

	local function pair(distance: number): (any, any)
		clear()
		local a = arena:fighter("Gotham", 0, 0)
		local b = arena:fighter("Magnus", 0, -distance, a.Root.Position)
		arena:frames(5)
		return a, b
	end

	local function awake(fighter: any)
		arena:run(function()
			arena:get("Fight.Awakenings").give(fighter)
		end)
	end

	local function deal(from: any, to: any, hit: any, moveId: string, cast: any?): string
		return arena:run(function()
			return hits.deal(from, to, hit, { MoveId = moveId, Cast = cast })
		end)
	end

	T.describe("live Gotham", function()
		T.it("nobody is stamped through the floor", function()
			for _, distance in { 0.5, 3, 5 } do
				local a, b = pair(distance)
				arena:cast(a, "ForkStomp", b)
				for _ = 1, 60 do
					arena:frames(1)
					assert(b.Root.Position.Y > -1, `from {distance} studs they fell to {b.Root.Position.Y}`)
				end
			end
		end)

		T.it("the knight runs up to them and hits seven times, and punches go on", function()
			for _, distance in { 5, 10, 14, 18 } do
				local a, b = pair(distance)
				local full = b.State.hp
				arena:cast(a, "KnightFork", b)
				arena:frames(66) -- his own frame 45, and hitstop for seven blows
				T.near(b.State.hp, full - 10, 0.6, `from {distance} studs`)
				T.eq((arena:cast(a, "M1_1", b)), true, "the punch after it")
				arena:finish(a, 60)
				assert(b.State.hp < full - 12, `the punch lands from {distance} studs`)
			end
		end)

		T.it("a knight that meets nobody stops soon", function()
			local a = pair(60)
			arena:cast(a, "KnightFork")
			local frames = arena:finish(a, 120)
			assert(frames >= 28 and frames <= 36, `{frames} frames`)
		end)

		T.it("the rook slams whoever is close, and costs nothing", function()
			local a, b = pair(3.5)
			local full = b.State.hp
			arena:cast(a, "TheRook", b)
			T.eq(a.State.hp, a.State.maxHp)
			arena:finish(a, 120)
			T.near(b.State.hp, full - 14, 0.6)
		end)

		T.it("nobody there: he throws it, and it lands far away", function()
			local a, b = pair(30)
			local full = b.State.hp
			arena:cast(a, "TheRook", b)
			arena:frames(34)
			T.eq(a.Cast and a.Cast.MoveId, "RookThrow")
			arena:frames(50)
			T.near(b.State.hp, full - 12, 0.6)
		end)

		T.it("En Passant without a second press lands twice", function()
			for _, distance in { 5, 10, 15 } do
				local a, b = pair(distance)
				local full = b.State.hp
				arena:cast(a, "EnPassant", b)
				arena:frames(32)
				T.near(b.State.hp, full - 5, 0.6, `the fist, from {distance} studs`)
				arena:finish(a, 120)
				T.near(b.State.hp, full - 11, 0.6, "and the pawn")
			end
		end)

		-- Presses again on each of the first `presses` flashes. Returns what they lost and how often he struck from behind.
		local function onTheFlash(distance: number, presses: number): (number, number)
			local a, b = pair(distance)
			local full = b.State.hp
			arena:cast(a, "EnPassant", b)
			local pressed, last = 0, nil
			for _ = 1, 260 do
				local cast = a.Cast
				if not cast then
					break
				end
				if
					pressed < presses
					and cast.Move.Again
					and cast:Frame() == cast.Move.Again.From + 3
					and last ~= cast.Move
				then
					pressed += 1
					arena:run(function()
						arena.moves.press(a, "Skill3")
					end)
				end
				arena:frames(1)
			end
			return full - b.State.hp, pressed
		end

		T.it("on the flash he is behind them, up to three times", function()
			T.near(onTheFlash(8, 1), 13, 0.6, "one: 8 and the push")
			T.near(onTheFlash(18, 1), 13, 0.6, "from further away as well")
			T.near(onTheFlash(8, 2), 21, 0.8, "two")
			T.near(onTheFlash(8, 3), 25, 0.8, "three")
		end)

		T.it("a press too early is spent", function()
			local a, b = pair(8)
			arena:cast(a, "EnPassant", b)
			arena:frames(6)
			arena:run(function()
				arena.moves.press(a, "Skill3")
			end)
			local stunner = false
			for _ = 1, 90 do
				stunner = stunner or (a.Cast ~= nil and a.Cast.MoveId == "Stunner")
				arena:frames(1)
			end
			T.eq(stunner, false)
		end)

		T.it("a miss ends sooner", function()
			local a = pair(60)
			arena:cast(a, "EnPassant")
			local frames = arena:finish(a, 120)
			assert(frames >= 38 and frames <= 44, `{frames} frames`)
		end)

		T.it("the pin runs until it meets somebody and holds them for the punches", function()
			for _, distance in { 6, 20, 38 } do
				local a, b = pair(distance)
				awake(a)
				local full = b.State.hp
				arena:cast(a, "ThePin", b)
				arena:frames(18 + 19)
				T.near(b.State.hp, full - 8, 0.6, `from {distance} studs`)
				T.eq((arena:cast(a, "M1_1", b)), true, "the punch after it")
			end
		end)

		T.it("Takeback undoes a wind-up: no cooldown", function()
			local a, b = pair(6)
			T.eq(arena:cast(a, "Takeback", b), false, "nothing to take back")
			arena:cast(a, "TheRook", b)
			arena:frames(8)
			T.eq((arena:cast(a, "Takeback", b)), true)
			arena:finish(a)
			T.eq((arena:cast(a, "TheRook", b)), true, "again at once")
			arena:frames(25)
			T.eq((arena:cast(a, "Takeback", b)), false, "too late")
		end)

		T.it("THE ROOOOKS: one flies, one falls on the same spot", function()
			local a, b = pair(20)
			awake(a)
			local full, rooks = b.State.hp, a.Character.Moves.DoubleRook.Hits
			arena:cast(a, "DoubleRook", b)
			arena:frames(36)
			T.near(b.State.hp, full - rooks[1].Damage, 0.6, "the first")
			arena:frames(40)
			T.near(b.State.hp, full - rooks[1].Damage - rooks[2].Damage, 0.6, "and the second")
		end)

		-- The rook that is already in the sky (Fight/Delayed), after something has become of him.
		-- Returns the damage, and that of the two rooks.
		local function rookInTheSky(whatHappens: (a: any, c: any) -> ()): (number, number, number)
			local a, b = pair(20)
			local c = arena:fighter("Witty", 0, 4, a.Root.Position)
			awake(a)
			local full, rooks = b.State.hp, a.Character.Moves.DoubleRook.Hits
			arena:cast(a, "DoubleRook", b)
			arena:frames(36)
			T.near(b.State.hp, full - rooks[1].Damage, 0.6, "the first")
			whatHappens(a, c)
			arena:frames(40)
			return full - b.State.hp, rooks[1].Damage, rooks[2].Damage
		end

		T.it("the falling rook lands although he was knocked down meanwhile", function()
			local lost, first, second = rookInTheSky(function(a, c)
				T.eq(deal(c, a, { Damage = 5, Down = 60, Launch = { Distance = 6, Height = 6 } }, "M1_4"), "Hit")
				T.eq(a.Cast, nil, "his move is over")
			end)
			T.near(lost, first + second, 0.6)
		end)

		T.it("the falling rook is gone when he is", function()
			local lost, first = rookInTheSky(function(a)
				arena:run(function()
					arena.fighters.remove(a)
				end)
			end)
			T.near(lost, first, 0.6)
		end)

		T.it("Discovered Attack goes through everybody on the line where he stood", function()
			local a, b = pair(12)
			local c = arena:fighter("Witty", 0, -40)
			local d = arena:fighter("Witty", 12, -20)
			awake(a)
			local fullB, fullC, fullD = b.State.hp, c.State.hp, d.State.hp
			arena:cast(a, "DiscoveredAttack", b)
			arena:finish(a, 120)
			T.near(b.State.hp, fullB - a.Character.Moves.DiscoveredAttack.Hit.Damage, 0.6)
			T.near(c.State.hp, fullC - a.Character.Moves.DiscoveredAttack.Hit.Damage, 0.6)
			T.eq(d.State.hp, fullD)
			assert(math.abs(a.Root.Position.X) > 5, "he stepped aside")
		end)

		T.it("awakened punches reach further", function()
			local a, b = pair(11)
			local full = b.State.hp
			arena:cast(a, "M1_1", b)
			arena:finish(a)
			local before = b.State.hp
			T.eq(before, full, "out of reach")
			a, b = pair(11)
			awake(a)
			arena:cast(a, "M1_1", b)
			arena:finish(a)
			assert(b.State.hp < full, "still out of reach")
		end)

		T.it("Seen It Before: the fourth time it does 40 % less", function()
			local a, b = pair(5)
			local damages = {}
			for i = 1, 4 do
				local before = a.State.hp
				deal(b, a, { Damage = 10, Stun = 5 }, "Squeeze", nil)
				damages[i] = before - a.State.hp
				arena:frames(20)
			end
			T.near(damages[3], 10, 0.01)
			T.near(damages[4], 6, 0.01)
			arena:frames(60 * 13)
			local before = a.State.hp
			deal(b, a, { Damage = 10, Stun = 5 }, "Squeeze", nil)
			T.near(before - a.State.hp, 10, 0.01, "forgotten")
		end)

		T.it("Guess the Rating: the first drop is free, mistakes cost, parries pay, low numbers hurt", function()
			local a, b = pair(10)
			awake(a)
			arena:cast(a, "Domain", b)
			local function rating()
				return b.Model:GetAttribute("GuessRating")
			end
			for _ = 1, 100 do
				if arena:get("Fight.Domains").of(b) and rating() == 1850 and b.Arena == "Domain1" then
					break
				end
				arena:frames(6)
			end
			T.eq(rating(), 1850, "the guaranteed effect")
			arena:frames(100)
			deal(a, b, { Damage = 5, Stun = 5 }, "KnightFork")
			T.eq(rating(), 1710)
			arena:frames(70)
			deal(b, a, { Damage = 1, Stun = 5 }, "M1_1")
			T.eq(rating(), 1750)
			arena:frames(70)
			for _ = 1, 4 do
				deal(a, b, { Damage = 0, Stun = 5 }, "KnightFork")
				arena:frames(70)
			end
			T.eq(rating(), 1190)
			local before = b.State.hp
			deal(a, b, { Damage = 10, Stun = 5 }, "ThePin")
			T.near(before - b.State.hp, 11.5, 0.05)
			for _ = 1, 100 do
				if not b.Model:GetAttribute("GuessRating") then
					break
				end
				arena:frames(30)
			end
			T.eq(rating(), nil, "gone with the domain")
		end)

		T.it("nothing went wrong on the way", function()
			T.eq(table.concat(arena:errors(), "\n"), "")
		end)
	end)
end

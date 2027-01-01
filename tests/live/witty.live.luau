-- Knight Visitor's own behaviours, helpers, giant and domain rules, on the real server code.
local roblox = require("@lune/roblox")
local Arena = require("./Arena")

local Vector3, CFrame = roblox.Vector3, roblox.CFrame

return function(T)
	local arena = Arena.new()
	local hits, minions = arena:get("Fight.Hits"), arena:get("Fight.Minions")
	local awakenings, domains = arena:get("Fight.Awakenings"), arena:get("Fight.Domains")

	local moves = arena:get("Shared.Characters").get("Witty").Moves
	local GAMBIT, KICK, BUTT =
		moves.AlienGambit.Hit.Damage, moves.LoyalKnight.Hits[1].Damage, moves.LoyalKnight.Hits[2].Damage

	local function clear()
		for _, fighter in table.clone(arena.fighters.all()) do
			arena:run(function()
				arena.fighters.remove(fighter)
			end)
		end
		arena:frames(5)
	end

	local function pair(distance: number, other: string?): (any, any)
		clear()
		local a = arena:fighter("Witty", 0, 0)
		local b = arena:fighter(other or "Magnus", 0, -distance, a.Root.Position)
		arena:frames(5)
		return a, b
	end

	local function deal(from: any, to: any, hit: any, moveId: string): string
		return arena:run(function()
			return hits.deal(from, to, hit, { MoveId = moveId })
		end)
	end

	local function press(fighter: any, button: string)
		arena:run(function()
			arena.moves.press(fighter, button)
		end)
	end

	local function helpers(owner: any, look: string): { any }
		local found = {}
		for _, minion in minions.of(owner) do
			if minion.Look == look then
				table.insert(found, minion)
			end
		end
		return found
	end

	local function flat(a: any, b: any): number
		return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
	end

	-- Awake, with the giant on the board.
	local function giant(distance: number): (any, any, any)
		local a, b = pair(distance)
		arena:run(function()
			awakenings.give(a)
		end)
		arena:frames(3)
		return a, b, helpers(a, "BigKing")[1]
	end

	-- Where a dummy looks, also after the next frame.
	local function turn(fighter: any, look: any)
		fighter.Aim = { Look = look, Point = fighter.Root.Position + look * 50, Move = Vector3.zero, Locked = false }
		arena:run(function()
			fighter.Root.CFrame = CFrame.lookAt(fighter.Root.Position, fighter.Root.Position + look)
		end)
	end

	T.describe("live Knight Visitor", function()
		T.it("Pawn Storm: six bites, a slow walk, no interruption", function()
			local a, b = pair(20)
			local full = b.State.hp
			arena:cast(a, "PawnStorm", b)
			arena:frames(20)
			T.eq(#helpers(a, "StormPawn"), 6)
			arena:frames(40)
			assert(arena:get("Fight.Statuses").has(b, "Slowed"), "slowed")
			arena:frames(150)
			T.near(b.State.hp, full - 12, 0.1)
			arena:frames(200)
			T.eq(#helpers(a, "StormPawn"), 0, "the survivors have gone home")
		end)

		T.it("they wait until the victim has finished what it is doing", function()
			local a, b = pair(20, "Gotham")
			arena:cast(a, "PawnStorm", b)
			arena:frames(28)
			local full = b.State.hp
			arena:cast(b, "ThePin", a)
			local cast = b.Cast
			assert(cast, "the victim can act")
			for _ = 1, 40 do
				if b.Cast ~= cast then
					break
				end
				arena:frames(1)
				T.eq(b.State.hp, full, "a bite would have stopped it")
			end
		end)

		T.it("one punch pops the pawns that hang on", function()
			local a, b = pair(12)
			arena:cast(a, "PawnStorm", b)
			arena:frames(34)
			local before = #helpers(a, "StormPawn")
			arena:cast(b, "M1_1", a)
			arena:frames(20)
			assert(#helpers(a, "StormPawn") < before, "nothing popped")
		end)

		T.it("the pawns go on when he is hit", function()
			local a, b = pair(20)
			local full = b.State.hp
			arena:cast(a, "PawnStorm", b)
			arena:frames(20)
			deal(b, a, { Damage = 3, Down = 60 }, "M1_4")
			arena:frames(200)
			assert(full - b.State.hp > 10, "they stopped")
		end)

		T.it("Alien Gambit goes off where he aimed", function()
			for _, distance in { 8, 25, 50 } do
				local a, b = pair(distance)
				local full = b.State.hp
				arena:cast(a, "AlienGambit", b)
				arena:frames(20 + 28 + 13)
				T.eq(b.State.hp, full, "not before the fuse is out")
				arena:frames(4)
				T.near(b.State.hp, full - GAMBIT, 0.1, `{distance} studs`)
			end
		end)

		T.it("walking on for a second is enough to get out of it", function()
			local a, b = pair(30)
			local full = b.State.hp
			arena:cast(a, "AlienGambit", b)
			arena:frames(22)
			arena:run(function()
				arena.fighters.place(b, CFrame.new(12, 0, -30))
			end)
			arena:frames(60)
			T.eq(b.State.hp, full)
		end)

		T.it("from behind it does five more", function()
			local a, b = pair(20)
			local full = b.State.hp
			arena:cast(a, "AlienGambit", b)
			arena:frames(20)
			-- They run towards him: now it lands behind them.
			arena:run(function()
				arena.fighters.place(b, CFrame.lookAt(Vector3.new(0, 0, -15), Vector3.zero))
			end)
			arena:frames(50)
			T.near(b.State.hp, full - GAMBIT - 5, 0.1)
		end)

		T.it("it goes off although he was knocked down meanwhile", function()
			local a, b = pair(20)
			local full = b.State.hp
			arena:cast(a, "AlienGambit", b)
			arena:frames(24)
			deal(b, a, { Damage = 5, Down = 60 }, "M1_4")
			arena:frames(50)
			T.near(b.State.hp, full - GAMBIT * 1.02, 0.3)
		end)

		T.it("Ride the Knight: he is there before it goes off, and hops clear", function()
			for _, by in { { 10, "Skill2" }, { 23, "Skill2" }, { 33, "Skill2" }, { 4, "Special" }, { 15, "Special" } } do
				local frame, button = by[1], by[2]
				local a, b = pair(30)
				local full = b.State.hp
				arena:cast(a, "AlienGambit", b)
				arena:frames(frame)
				press(a, button)
				arena:frames(if frame < 20 then 28 + 20 - frame else 30)
				assert(flat(a.Root.Position, b.Root.Position) < 8, "he has arrived")
				T.eq(b.State.hp, full, "not yet")
				arena:frames(40)
				T.near(b.State.hp, full - GAMBIT, 0.1)
				T.eq(a.State.hp, a.State.maxHp, "his own knight doesn't hurt him")
			end
		end)

		T.it("Tractor Beam brings them within reach of his string", function()
			for _, distance in { 12, 30, 55 } do
				local a, b = pair(distance)
				local full = b.State.hp
				T.eq((arena:cast(a, "TractorBeam", b)), true)
				arena:finish(a, 120)
				T.near(b.State.hp, full - 3, 0.1)
				T.near(flat(a.Root.Position, b.Root.Position), 6, 1.2, `from {distance}`)
				arena:cast(a, "M1_1", b)
				arena:finish(a, 60)
				assert(b.State.hp < full - 5, "the string starts")
			end
		end)

		T.it("Tractor Beam needs somebody, and misses whoever dashes off the mark", function()
			clear()
			local alone = arena:fighter("Witty", 0, 0)
			local ok, why = arena:cast(alone, "TractorBeam")
			T.eq(ok, false)
			T.eq(why, "NoTarget")
			local a, b = pair(30)
			local full = b.State.hp
			arena:cast(a, "TractorBeam", b)
			arena:frames(13)
			arena:run(function()
				arena.fighters.place(b, CFrame.new(9, 0, -30))
			end)
			arena:frames(60)
			T.eq(b.State.hp, full)
		end)

		T.it("Martian Gambit: 2 during the beam, they meet in the middle, both cooldowns", function()
			local a, b = pair(30)
			local full = b.State.hp
			arena:cast(a, "TractorBeam", b)
			arena:frames(8)
			press(a, "Skill2")
			T.eq(a.Cast and a.Cast.MoveId, "MartianGambit")
			arena:frames(14 + 17)
			assert(flat(a.Root.Position, b.Root.Position) < 20, "pulled to the middle")
			arena:frames(20)
			T.near(b.State.hp, full - 14, 0.1)
			arena:finish(a, 120)
			for _, moveId in { "AlienGambit", "TractorBeam" } do
				local ok, why = arena:cast(a, moveId, b)
				T.eq(ok, false, moveId)
				T.eq(why, "Cooldown", moveId)
			end
		end)

		T.it("they dodged the first idea: the second still comes", function()
			local a, b = pair(20)
			local full = b.State.hp
			arena:cast(a, "TractorBeam", b)
			arena:frames(14)
			arena:run(function()
				arena.fighters.place(b, arena.fighters.feet(b) * CFrame.new(9, 0, 0))
			end)
			arena:frames(10)
			T.eq(b.State.hp, full, "out of the light")
			T.eq(a.Cast and a.Cast.MoveId, "TractorBeam")
			a.Held.Skill2 = true
			arena:frames(2)
			a.Held.Skill2 = nil
			T.eq(a.Cast and a.Cast.MoveId, "MartianGambit")
			arena:finish(a, 160)
			T.near(b.State.hp, full - 14, 0.1)
		end)

		T.it("without a knight to give the beam simply goes on", function()
			local a, b = pair(20)
			arena:cast(a, "AlienGambit", b)
			arena:frames(200)
			local before = b.State.hp
			arena:run(function()
				arena.fighters.place(b, CFrame.lookAt(Vector3.new(0, 0, -20), Vector3.zero))
			end)
			arena:cast(a, "TractorBeam", b)
			arena:frames(8)
			press(a, "Skill2")
			arena:finish(a, 160)
			T.near(b.State.hp, before - 3, 0.1)
		end)

		T.it("Loyal Knight: a kick, a butt, and the third time it stays there", function()
			local a, b = pair(20)
			local full = b.State.hp
			arena:cast(a, "LoyalKnight", b)
			arena:frames(40)
			T.eq(#helpers(a, "LoyalKnight"), 1)
			for order, expected in { KICK, KICK + BUTT } do
				T.eq((arena:cast(a, "LoyalKnight", b)), true, `order {order}`)
				arena:frames(50)
				T.near(b.State.hp, full - expected, 0.1, `order {order}`)
			end
			arena:cast(a, "LoyalKnight", b)
			arena:frames(110)
			T.near(b.State.hp, full - KICK - BUTT - moves.LoyalKnight.Hits[3].Damage, 0.1, "the third")
			T.eq(#helpers(a, "LoyalKnight"), 0)
			T.eq(a.Model:GetAttribute("Legacy"), 1, "a wreath")
			local ok, why = arena:cast(a, "LoyalKnight", b)
			T.eq(ok, false)
			T.eq(why, "Cooldown")
		end)

		T.it("the knight can be beaten, and leaves by itself after its time", function()
			local a, b = pair(20)
			arena:cast(a, "LoyalKnight", b)
			arena:frames(40)
			local knight = helpers(a, "LoyalKnight")[1]
			arena:run(function()
				arena.fighters.place(b, CFrame.new(knight.At.Position + Vector3.new(5, 0, 0)))
			end)
			turn(b, -Vector3.xAxis)
			for _ = 1, 7 do
				b.Chain.lastIndex = 0
				arena:run(function()
					arena.moves.start(b, "M1_1", b.Aim)
				end)
				arena:finish(b, 100)
				arena:frames(5)
			end
			T.eq(#helpers(a, "LoyalKnight"), 0, "beaten")
			a, b = pair(20)
			arena:cast(a, "LoyalKnight", b)
			arena:frames(60 * 13)
			T.eq(#helpers(a, "LoyalKnight"), 0, "gone home")
		end)

		T.it("a parried helper pops, and he doesn't stagger", function()
			local a, b = pair(20)
			arena:cast(a, "LoyalKnight", b)
			arena:frames(40)
			arena:cast(a, "LoyalKnight", b)
			local parried = false
			for _ = 1, 60 do
				local knight = helpers(a, "LoyalKnight")[1]
				if knight and not parried and flat(knight.At.Position, b.Root.Position) < 7 then
					parried = true
					arena:run(function()
						arena:get("Body.InputIntake").press(b, "Block", true)
					end)
				end
				arena:frames(1)
			end
			T.eq(#helpers(a, "LoyalKnight"), 0, "gone")
			T.eq(b.State.hp, b.State.maxHp)
			T.eq((arena.moves.canAct(a)), true, "he can go on")
			arena:run(function()
				arena:get("Body.InputIntake").press(b, "Block", false)
			end)
		end)

		T.it("Bonjour comes up behind whoever is near", function()
			local a, b = pair(8)
			arena:cast(a, "Bonjour")
			arena:finish(a, 120)
			assert(a.Root.Position.Z < b.Root.Position.Z - 2, "he is on their other side")
		end)

		T.it("holding it keeps him down there; no grab finds him, a punch does", function()
			local a, b = pair(30)
			a.Held.Special = true
			arena:cast(a, "Bonjour")
			arena:frames(50)
			assert(a.Cast and a.Cast.MoveId == "Bonjour", "still under")
			local function blow(family: string): string
				return arena:run(function()
					return hits.deal(b, a, { Damage = 5, Stun = 10 }, { MoveId = "Test", Family = family })
				end)
			end
			T.eq(blow("Grab"), "Dodged")
			T.eq(blow("Melee"), "Hit")
			T.eq(a.Cast, nil, "and that ends it")
			a.Held.Special = false
		end)

		T.it("the pawns lift him out, if they are there", function()
			local a, b = pair(24)
			local full = b.State.hp
			a.Held.Special = true
			arena:cast(a, "Bonjour")
			arena:frames(30)
			a.Held.Skill1 = true
			arena:frames(40)
			a.Held.Skill1, a.Held.Special = false, false
			local ok, why = arena:cast(a, "PawnStorm", b)
			T.eq(ok, false, "the storm was used for it")
			T.eq(why, "Cooldown")
			T.near(b.State.hp, full, 12.1)
			-- Straight away, in the wind-up, and without a storm: he sinks as if nothing had been pressed.
			arena:frames(60 * 11)
			arena:cast(a, "Bonjour")
			arena:frames(3)
			press(a, "Skill1")
			arena:frames(2)
			T.eq(a.Cast and a.Cast.MoveId, "Bonjour")
		end)

		T.it("the lower his health, the harder everything of his hits", function()
			local a, b = pair(5)
			T.eq(deal(a, b, { Damage = 10, Stun = 5 }, "Test"), "Hit")
			T.near(b.State.maxHp - b.State.hp, 10, 0.01)
			arena:run(function()
				hits.hurt(a, 76, "Test")
			end)
			local before = b.State.hp
			arena:frames(30)
			deal(a, b, { Damage = 10, Stun = 5 }, "Test")
			T.near(before - b.State.hp, 12.5, 0.01)
		end)

		T.it("the Big King comes with the awakening and leaves with it", function()
			local screams = 0
			local link = arena:get("Events").Deed:Connect(function(_, name)
				screams += if name == "OneScream" then 1 else 0
			end)
			local a, _, king = giant(30)
			link:Disconnect()
			assert(king, "no giant")
			T.eq(screams, 1, "for the title")
			arena:run(function()
				awakenings.stop(a)
			end)
			arena:frames(30) -- it waits a moment for an order that is still on its way
			T.eq(#helpers(a, "BigKing"), 0)
		end)

		T.it("he walks to them at his own pace", function()
			local _, b, king = giant(45)
			local start = flat(king.At.Position, b.Root.Position)
			arena:frames(60)
			local after = flat(king.At.Position, b.Root.Position)
			T.near(start - after, 13, 2.5)
			arena:frames(240)
			T.near(flat(king.At.Position, b.Root.Position), 10, 2)
		end)

		T.it("Stomp! comes down where he points, near and far", function()
			for _, distance in { 14, 50 } do
				local a, b, king = giant(distance)
				local full = b.State.hp
				arena:cast(a, "BigStomp", b)
				arena:frames(20)
				T.eq(b.State.hp, full, "the shadow warns")
				arena:frames(40)
				T.near(b.State.hp, full - a.Character.Moves.BigStomp.Hit.Damage, 0.1, `{distance} studs`)
				T.near(flat(king.At.Position, Vector3.new(0, 0, -distance)), 0, 1)
			end
		end)

		T.it("it doesn't like him at its feet", function()
			local a, b = giant(4)
			arena:cast(a, "BigStomp", b)
			arena:frames(60)
			T.near(a.State.hp, a.State.maxHp - a.Character.Awakening.Params.SummonerDamage, 0.1)
		end)

		T.it("Sweep! hits whoever stands, not whoever jumps", function()
			local a, b = giant(16)
			local full = b.State.hp
			arena:cast(a, "BigSweep", b)
			arena:frames(60)
			T.near(b.State.hp, full - a.Character.Moves.BigSweep.Hit.Damage, 0.1)
			a, b = giant(16)
			arena:cast(a, "BigSweep", b)
			arena:frames(a.Character.Moves.BigSweep.Startup - 2)
			for _ = 1, 14 do
				arena:run(function()
					b.Root.CFrame = CFrame.new(0, b.Humanoid.HipHeight + 1 + 6, -16)
				end)
				arena:frames(1)
			end
			T.eq(b.State.hp, full)
		end)

		T.it("Throw Me! gets there and hits, coming down on them", function()
			for _, distance in { 8, 24, 60 } do
				local a, b = giant(distance)
				local full = b.State.hp
				T.eq((arena:cast(a, "Catch", b)), true)
				for _ = 1, 60 do
					arena:frames(1)
					if b.State.hp < full then
						break
					end
				end
				T.near(b.State.hp, full - a.Character.Moves.Catch.Hit.Damage, 0.1, `{distance} studs`)
				local apart = a.Root.Position - b.Root.Position
				assert(apart.Magnitude < 7, `{distance} studs: {apart} away when it hits`)
			end
		end)

		T.it("Throw Me! with nobody there ends on the floor", function()
			local a, b = giant(20)
			arena:run(function()
				b.Root.CFrame += Vector3.new(80, 0, 0)
			end)
			local floor = a.Root.Position.Y
			arena:cast(a, "Catch")
			arena:frames(50)
			assert(a.Root.Position.Y - floor < 1.5, `{a.Root.Position.Y - floor} studs up`)
		end)

		T.it("Castling swaps them", function()
			local a, _, king = giant(40)
			arena:frames(120)
			local his = king.At.Position
			local mine = a.Root.Position
			arena:cast(a, "Castling")
			arena:frames(9)
			T.near(flat(a.Root.Position, his), 0, 2)
			T.near(flat(king.At.Position, mine), 0, 2)
		end)

		T.it("whoever beats the giant ends the awakening", function()
			local a, b, king = giant(20)
			local deeds = 0
			local events = arena:get("Events")
			local link = events.Deed:Connect(function(fighter, name)
				if fighter == b and name == "GiantSlayer" then
					deeds += 1
				end
			end)
			arena:run(function()
				king.Health = 4
				arena.fighters.place(b, CFrame.lookAt(king.At.Position + Vector3.new(0, 0, -7), king.At.Position))
			end)
			for _ = 1, 3 do
				arena:run(function()
					arena.moves.start(b, "M1_1", {
						Look = Vector3.zAxis,
						Point = king.At.Position,
						Move = Vector3.zero,
						Locked = false,
					})
				end)
				arena:finish(b, 100)
				arena:frames(30)
			end
			link:Disconnect()
			T.eq(#helpers(a, "BigKing"), 0)
			T.eq(awakenings.isAwake(a), false)
			T.eq(deeds, 1)
		end)

		T.it("without the giant his skills say so", function()
			local a, b = pair(20)
			for _, moveId in { "Catch", "Castling" } do
				local ok, why = arena:cast(a, moveId, b)
				T.eq(ok, false, moveId)
				T.eq(why, "KingTooFar", moveId)
			end
		end)

		T.it("The Mothership: a snap, a beam that burns and lifts, knights, and the giant comes along", function()
			local a, b = giant(12)
			local full = b.State.hp
			arena:cast(a, "Domain", b)
			for _ = 1, 100 do
				local domain = domains.of(b)
				if domain and domain.Memory.Legs then
					break
				end
				arena:frames(6)
			end
			T.near(b.State.hp, full - 5, 0.1, "the snap")
			T.eq(#helpers(a, "BigKing"), 1)
			assert(flat(helpers(a, "BigKing")[1].At.Position, a.Root.Position) < 25, "beside him")
			local rose, lost = 0, b.State.hp
			for _ = 1, 60 * 12 do
				arena:frames(1)
				rose = math.max(rose, b.Root.Position.Y - domains.of(a).Center.Position.Y)
			end
			assert(b.State.hp < lost - 6, `only {lost - b.State.hp} lost`)
			assert(rose > 5, `never lifted: {rose}`)
			for _ = 1, 60 do
				if not domains.of(a) then
					break
				end
				arena:frames(10)
			end
			arena:frames(60)
			T.eq(domains.of(a), nil)
			T.eq(a.Arena, "Town")
			assert(flat(helpers(a, "BigKing")[1].At.Position, a.Root.Position) < 30, "back with him")
		end)

		T.it("five knights given up: the big one, never deadly", function()
			local a, b = giant(12)
			arena:cast(a, "Domain", b)
			for _ = 1, 100 do
				local domain = domains.of(b)
				if domain and domain.Memory.Legs then
					break
				end
				arena:frames(6)
			end
			local memory = domains.of(b).Memory
			local worst = 0
			for _ = 1, 60 * 14 do
				if not domains.of(b) then
					break
				end
				memory.Given = math.max(memory.Given, 4)
				local before = b.State.hp
				arena:frames(1)
				worst = math.max(worst, before - b.State.hp)
			end
			assert(worst >= 22, `the most at once was {worst}`)
			assert(b.State.hp >= 1, "alive")
		end)

		T.it("three of him in one place get in nobody's way", function()
			clear()
			local list = {}
			for i = 1, 3 do
				list[i] = arena:fighter("Witty", i * 14, 0)
			end
			local victim = arena:fighter("Magnus", 28, -24, list[2].Root.Position)
			arena:frames(5)
			for _, moveId in { "PawnStorm", "LoyalKnight" } do
				for _, one in list do
					arena:cast(one, moveId, victim)
				end
				arena:frames(50)
			end
			for _, one in list do
				T.eq(#helpers(one, "LoyalKnight"), 1)
			end
			arena:frames(300)
		end)

		T.it("nothing went wrong on the way", function()
			T.eq(table.concat(arena:errors(), "\n"), "")
		end)
	end)
end

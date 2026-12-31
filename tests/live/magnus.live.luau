-- Magnus's own behaviours, passive, armour and domain rules, on the real server code.
local roblox = require("@lune/roblox")

local Arena = require("./Arena")

local Vector3, CFrame = roblox.Vector3, roblox.CFrame

return function(T)
	local arena = Arena.new()
	local hits = arena:get("Fight.Hits")
	local statuses = arena:get("Fight.Statuses")
	local domains = arena:get("Fight.Domains")

	local function clear()
		for _, fighter in table.clone(arena.fighters.all()) do
			arena:run(function()
				arena.fighters.remove(fighter)
			end)
		end
	end

	local function pair(distance: number, other: string?): (any, any)
		clear()
		local a = arena:fighter("Magnus", 0, 0)
		local b = arena:fighter(other or "Gotham", 0, -distance, a.Root.Position)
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

	local function has(fighter: any, id: string): boolean
		return arena:run(function()
			return statuses.has(fighter, id)
		end)
	end

	local function locked(fighter: any): string
		local list = {}
		arena:run(function()
			for i, id in fighter.Slots do
				if statuses.lockedSlot(fighter, id) then
					table.insert(list, tostring(i))
				end
			end
		end)
		return table.concat(list, ",")
	end

	T.describe("live Magnus", function()
		T.it("Table Slam runs along the ground: near first, far later, not behind him", function()
			local a, near = pair(6)
			local far = arena:fighter("Witty", 4, -23, a.Root.Position)
			local behind = arena:fighter("Witty", 0, 8, a.Root.Position)
			local nearFull, farFull, behindFull = near.State.hp, far.State.hp, behind.State.hp
			arena:cast(a, "TableSlam", near)
			arena:frames(26)
			T.near(near.State.hp, nearFull - 14, 0.6, "the near one")
			T.eq(far.State.hp, farFull, "not yet there")
			arena:finish(a, 120)
			T.near(far.State.hp, farFull - 14, 0.6, "the far one")
			T.eq(behind.State.hp, behindFull)
		end)

		T.it("JUMP IT: feet off the floor are safe", function()
			local a, b = pair(12)
			local full = b.State.hp
			arena:cast(a, "TableSlam", b)
			arena:frames(18)
			arena:run(function()
				b.Root.AssemblyLinearVelocity = Vector3.new(0, 50, 0)
			end)
			arena:finish(a, 120)
			T.eq(b.State.hp, full)
		end)

		T.it("Every Table goes in all directions", function()
			local a, b = pair(12)
			local c = arena:fighter("Witty", 3, 15, a.Root.Position)
			awake(a)
			local fullB, fullC = b.State.hp, c.State.hp
			arena:cast(a, "TableQuake", b)
			arena:finish(a, 120)
			T.near(b.State.hp, fullB - a.Character.Moves.TableQuake.Hit.Damage, 0.6)
			T.near(c.State.hp, fullC - a.Character.Moves.TableQuake.Hit.Damage, 0.6)
		end)

		T.it("Trade takes the best ready skill for five seconds", function()
			local a, b = pair(4)
			local full = b.State.hp
			arena:cast(a, "Trade", b)
			arena:finish(a, 160)
			T.near(b.State.hp, full - 10, 0.6)
			local slot = locked(b)
			assert(#slot == 1, `locked: {slot}`)
			local best, id = 0, nil
			for _, name in b.Slots do
				if b.Character.Moves[name].Cooldown > best then
					best, id = b.Character.Moves[name].Cooldown, name
				end
			end
			T.eq(b.Slots[tonumber(slot) :: number], id)
			local ok, why = arena:cast(b, id, a)
			T.eq(ok, false)
			assert(why == "Traded" or why == "Stunned", why)
			arena:frames(60 * 5)
			T.eq(locked(b), "")
		end)

		T.it("Trade takes the skill they were just using", function()
			local a, b = pair(4)
			arena:cast(a, "Trade", b)
			arena:frames(12)
			local using = b.Slots[2]
			T.eq((arena:cast(b, using, nil)), true)
			arena:finish(a, 160)
			local slot = tonumber(locked(b)) :: number
			T.eq(b.Slots[slot], using)
		end)

		T.it("King Walk: four hits don't stop him, the fifth does", function()
			local a, b = pair(30)
			local full = a.State.hp
			arena:cast(a, "KingWalk", b)
			arena:frames(20)
			for i = 1, 4 do
				T.eq(deal(b, a, { Damage = 4, Stun = 20 }, "M1_1"), "Armoured", `hit {i}`)
				arena:frames(2)
			end
			assert(a.Cast, "he still walks")
			T.near(a.State.hp, full - 8, 0.1, "half the damage")
			T.eq(deal(b, a, { Damage = 4, Stun = 20 }, "M1_1"), "Hit")
			T.eq(a.Cast, nil)
		end)

		T.it("King Walk bumps whoever is in the way, and on a second press", function()
			local a, b = pair(14)
			local full = b.State.hp
			arena:cast(a, "KingWalk", b)
			arena:finish(a, 200)
			T.near(b.State.hp, full - 12, 0.6, "walked into")
			a, b = pair(40)
			arena:cast(a, "KingWalk", b)
			arena:frames(40)
			arena:run(function()
				arena.moves.press(a, "Skill3")
			end)
			arena:frames(2)
			T.eq(a.Cast and a.Cast.MoveId, "KingBump")
		end)

		T.it("Squeeze holds them for four hits and keeps the punches coming", function()
			local a, b = pair(6)
			local full = b.State.hp
			arena:cast(a, "Squeeze", b)
			arena:finish(a, 120)
			T.near(b.State.hp, full - 8, 0.6)
			T.eq((arena:cast(a, "M1_1", b)), true)
		end)

		T.it("Squeeze, three punches, Table Slam: ten threats, and their next skill slips", function()
			local a, b = pair(5)
			arena:cast(a, "Squeeze", b)
			arena:finish(a, 120)
			for i = 1, 3 do
				arena:cast(a, `M1_{i}`, b)
				arena:finish(a, 120)
			end
			T.eq(has(b, "Misfire"), false)
			arena:cast(a, "TableSlam", b)
			arena:finish(a, 120)
			T.eq(has(b, "Misfire"), true)
			arena:frames(100)
			local ok, why = arena:cast(b, b.Slots[1], a)
			T.eq(ok, false)
			T.eq(why, "Misfire")
		end)

		T.it("a parry answers all threats", function()
			local a, b = pair(5)
			for _ = 1, 9 do
				deal(a, b, { Damage = 0.5, Stun = 5 }, "M1_1")
				arena:frames(6)
			end
			arena:run(function()
				a.Kit.AfterHit(a, {
					Attacker = a,
					Victim = b,
					MoveId = "M1_1",
					Damage = 0,
					Outcome = "Parried",
					Perfect = false,
					Killed = false,
					Hit = {},
				})
			end)
			deal(a, b, { Damage = 0.5, Stun = 5 }, "M1_1")
			T.eq(has(b, "Misfire"), false)
		end)

		T.it("Matter of Principle: held for three beats, the next table is bigger and harder, once", function()
			local a, b = pair(33)
			a.Held.Special = true
			arena:cast(a, "MatterOfPrinciple", b)
			arena:frames(20)
			T.eq(deal(b, a, { Damage = 4, Stun = 20 }, "M1_1"), "Armoured")
			arena:finish(a, 200)
			a.Held.Special = nil
			T.eq(a.Model:GetAttribute("Principle"), 3)
			local full = b.State.hp
			arena:cast(a, "TableSlam", b)
			arena:finish(a, 160)
			T.near(b.State.hp, full - 20, 0.6, "14 and three times 2, from 33 studs")
			T.eq(a.Model:GetAttribute("Principle"), nil)
		end)

		T.it("Matter of Principle ends when the button is let go, and the beats don't last", function()
			local a, b = pair(20)
			a.Held.Special = true
			arena:cast(a, "MatterOfPrinciple", b)
			arena:frames(50)
			a.Held.Special = nil
			local more = arena:finish(a, 60)
			assert(more <= 8, `{more} frames`)
			T.eq(a.Model:GetAttribute("Principle"), 1)
			arena:frames(60 * 5)
			T.eq(a.Model:GetAttribute("Principle"), nil)
		end)

		T.it("awakened skills shrug off one hit, punches none", function()
			local a, b = pair(20)
			awake(a)
			arena:cast(a, "Zugzwang", b)
			arena:frames(5)
			T.eq(deal(b, a, { Damage = 4, Stun = 20 }, "M1_1"), "Armoured")
			T.eq(deal(b, a, { Damage = 4, Stun = 20 }, "M1_1"), "Hit")
			arena:frames(60)
			arena:cast(a, "M1_1", b)
			arena:frames(3)
			T.eq(deal(b, a, { Damage = 4, Stun = 20 }, "M1_1"), "Hit")
		end)

		T.it("Simplify: everybody on the line once, and each loses a skill", function()
			local a, b = pair(8)
			local c = arena:fighter("Witty", 1, -34, a.Root.Position)
			awake(a)
			local fullB, fullC = b.State.hp, c.State.hp
			arena:cast(a, "Simplify", b)
			arena:finish(a, 120)
			T.near(b.State.hp, fullB - a.Character.Moves.Simplify.Hit.Damage, 0.6)
			T.near(c.State.hp, fullC - a.Character.Moves.Simplify.Hit.Damage, 0.6)
			T.eq(#locked(b), 1)
			T.eq(#locked(c), 1)
		end)

		T.it("Queen Trade crosses the board, holds and sets down", function()
			local a, b = pair(30)
			awake(a)
			local full = b.State.hp
			arena:cast(a, "QueenTrade", b)
			arena:finish(a, 200)
			T.near(b.State.hp, full - a.Character.Moves.QueenTrade.Hit.Damage, 0.6)
		end)

		T.it("Zugzwang: whoever acts is hurt, whoever waits is not", function()
			local a, b = pair(12)
			local c = arena:fighter("Witty", 8, 8, a.Root.Position)
			awake(a)
			arena:cast(a, "Zugzwang", b)
			arena:finish(a, 120)
			T.eq(has(b, "Zugzwang"), true)
			T.eq(has(c, "Zugzwang"), true)
			local before = b.State.hp
			local _, why = arena:cast(b, "M1_1", a)
			T.eq(why, "Zugzwang")
			T.near(b.State.hp, before - 10, 0.1)
			arena:frames(60 * 4)
			T.eq(has(c, "Zugzwang"), false)
		end)

		-- Opens it and waits until everybody can move.
		local function endgame(other: string?): (any, any, any)
			local a, b = pair(10, other)
			awake(a)
			arena:cast(a, "Domain", b)
			for _ = 1, 200 do
				local domain = domains.of(b)
				if domain and #locked(b) > 0 and string.sub(b.Arena, 1, 6) == "Domain" and not b.Safe then
					return a, b, domain
				end
				arena:frames(6)
			end
			error("it never opened")
		end

		T.it("The Endgame trades one skill at once and one more every four seconds, down to none", function()
			local a, b, domain = endgame()
			T.eq(#domain.Memory.Guests[b].Taken, 1)
			local lost = b.State.maxHp - b.State.hp
			T.near(lost, a.Character.Domain.Params.TradeDamage, 0.1, "the price of the first")
			for trades = 2, 4 do
				arena:frames(60 * 4 + 2)
				T.eq(#domain.Memory.Guests[b].Taken, trades)
			end
			T.eq(locked(b), "1,2,3,4")
			local before = b.State.hp
			deal(a, b, { Damage = 5, Stun = 5 }, "M1_1")
			T.near(before - b.State.hp, 6, 0.05, "empty hands")
			arena:frames(60 * 10)
			T.eq(domains.of(b), nil)
			T.eq(locked(b), "", "given back outside")
		end)

		T.it("a skill, a finisher or a parry against him wins the last one back, a punch doesn't", function()
			local a, b, domain = endgame()
			local guest = domain.Memory.Guests[b]
			deal(b, a, { Damage = 2, Stun = 5 }, "M1_1")
			T.eq(#guest.Taken, 1)
			deal(b, a, { Damage = 2, Stun = 5 }, "KnightFork")
			T.eq(#guest.Taken, 0)
			T.eq(locked(b), "")
			arena:frames(60 * 4 + 5)
			T.eq(#guest.Taken, 1)
			deal(b, a, { Damage = 2, Stun = 5 }, "M1_4")
			T.eq(#guest.Taken, 0)
		end)

		T.it("the same buttons stay empty when they awaken", function()
			local _, b, domain = endgame()
			local slot = locked(b)
			awake(b)
			arena:frames(3)
			T.eq(locked(b), slot)
			T.eq(#domain.Memory.Guests[b].Taken, 1)
		end)

		T.it("Trade inside takes a piece for good", function()
			local a, b, domain = endgame()
			arena:run(function()
				arena.fighters.place(b, arena.fighters.feet(a) * CFrame.new(0, 0, -4))
			end)
			arena:frames(3)
			arena:cast(a, "Simplify", b)
			arena:finish(a, 120)
			assert(#domain.Memory.Guests[b].Taken >= 2, "nothing was taken")
			T.eq(#string.split(locked(b), ","), #domain.Memory.Guests[b].Taken)
		end)

		T.it("a finisher in the middle of the wave: the scene plays, and the slam is over without a mistake", function()
			local a, near = pair(6)
			local far = arena:fighter("Witty", 4, -23, a.Root.Position)
			near.State.hp = 5
			arena:cast(a, "TableSlam", near)
			arena:frames(60 * 6)
			T.eq(near.State.dead or arena.fighters.get(near.Id) ~= near, true)
			assert(not far.State.dead, "the one further away has nothing to do with it")
			T.eq(a.Cast, nil)
			T.eq((arena:cast(a, "Squeeze", nil)), true, "and he can go on")
		end)

		T.it("his skills work on every other fighter", function()
			for _, other in { "Gotham", "Hikaru", "Witty", "Niemann", "Fischer", "Polgar", "Pigeon", "Magnus" } do
				for _, id in
					{ "TableSlam", "Trade", "KingWalk", "Squeeze", "TableQuake", "Simplify", "QueenTrade", "Zugzwang" }
				do
					local a, b = pair(5, other)
					local full = b.State.hp
					arena:cast(a, id, b)
					arena:finish(a, 240)
					assert(b.State.hp < full, `{id} does nothing to {other}`)
				end
			end
		end)

		T.it("two of him on one person: each counts his own threats", function()
			local a, b = pair(5)
			local c = arena:fighter("Magnus", 0, -10, b.Root.Position)
			for i = 1, 3 do
				arena:cast(a, `M1_{i}`, b)
				arena:finish(a, 120)
				arena:cast(c, `M1_{i}`, b)
				arena:finish(c, 120)
			end
			arena:cast(a, "Squeeze", b)
			arena:finish(a, 120)
			T.eq(has(b, "Misfire"), false, "nine and three are not ten")
		end)

		T.it("two of him walking at each other laugh, and nobody is hurt", function()
			local a, b = pair(26, "Magnus")
			a.State.hp, b.State.hp = 60, 60
			arena:cast(a, "KingWalk", b)
			arena:cast(b, "KingWalk", a)
			arena:frames(60 * 8)
			assert(a.State.hp > 60 and b.State.hp > 60, `{a.State.hp} and {b.State.hp}`)
			T.eq(a.Cast, nil)
		end)

		T.it("nothing went wrong on the way", function()
			T.eq(table.concat(arena:errors(), "\n"), "")
		end)
	end)
end

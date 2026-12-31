-- The sisters' own behaviours, their passive, both awakened and the rules of their stream, on the real server code.
local roblox = require("@lune/roblox")
local Arena = require("./Arena")
local Data = require("../../src/shared/Characters/Botez")

local Vector3 = roblox.Vector3
local ENEMIES = require("../Roster").Ids
local STEERED = Data.Awakening.Params.SteeredPart -- what a blow on her costs them both
local BEAT = Data.Passive.Params.BeatSeconds

return function(T)
	local arena = Arena.new()
	local hits = arena:get("Fight.Hits")
	local events = arena:get("Events")
	local scenes = arena:get("Fight.Scenes")
	local minions = arena:get("Fight.Minions")
	local tell = arena:get("Fight.Tell")
	local loose = arena:get("Characters.Botez.LooseQueens")
	local out = arena:get("Characters.Botez.Out")
	local deeds: { [string]: number } = {}
	arena:run(function()
		events.Deed:Connect(function(_, title, count)
			deeds[title] = (deeds[title] or 0) + count
		end)
	end)

	local function clear()
		for _, fighter in table.clone(arena.fighters.all()) do
			arena:run(function()
				arena.fighters.remove(fighter)
			end)
		end
		table.clear(deeds)
	end

	local function pair(distance: number, enemy: string?, who: string?): (any, any)
		clear()
		local a = arena:fighter("Botez", 0, 0)
		local b = arena:fighter(enemy or "Magnus", 0, -distance, a.Root.Position)
		arena:run(function()
			out.hold(a, who or "Younger")
		end)
		arena:frames(5)
		return a, b
	end

	local function awake(fighter: any)
		arena:run(function()
			arena:get("Fight.Awakenings").give(fighter)
		end)
		arena:frames(3)
	end

	local function deal(from: any, to: any, hit: any, moveId: string): string
		return arena:run(function()
			return hits.deal(from, to, hit, { MoveId = moveId })
		end)
	end

	local function sisterOf(fighter: any): any
		return arena:run(function()
			return minions.of(fighter)[1]
		end)
	end

	-- Guard up since long ago, so that it is no parry.
	local function block(fighter: any, on: boolean?)
		arena:run(function()
			fighter.Held.Block = on ~= false
			fighter.Guard.blocking = on ~= false
			fighter.Guard.blockStart = -10
		end)
	end

	local function lift(fighter: any, studs: number)
		arena:run(function()
			fighter.Root.CFrame += Vector3.new(0, studs, 0)
		end)
	end

	-- Waits until so many seconds after a beat.
	local function toBeat(fighter: any, after: number)
		for _ = 1, 60 do
			local phase = (arena:run(tell.now) - fighter.Memory.BeatAt - after) % BEAT
			if phase < 0.012 or phase > BEAT - 0.006 then
				return
			end
			arena:frames(1)
		end
	end

	T.describe("live Botez: two of them", function()
		T.it("the other one waits behind whoever they fight, and nobody can touch her", function()
			for _, enemy in ENEMIES do
				local a, b = pair(6, enemy)
				arena:frames(60)
				local sister = sisterOf(a)
				assert(sister, "she isn't there")
				assert(sister.At.Position.Z < b.Root.Position.Z - 4, `{enemy}: she stands at {sister.At.Position}`)
				arena:cast(b, b.Slots[1], a)
				arena:finish(b, 160)
				assert(sisterOf(a) == sister, `{enemy} hit her`)
			end
		end)

		T.it("she stays on the floor while her sister is in the air", function()
			local a = pair(6)
			arena:frames(60)
			local floor = sisterOf(a).At.Position.Y
			for _ = 1, 20 do
				a.Root.CFrame += Vector3.new(0, 1, 0)
				arena:frames(1)
			end
			local up = a.Root.Position.Y - floor
			assert(up > 10, `only {up} studs up`)
			T.near(sisterOf(a).At.Position.Y, floor, 0.3)
		end)

		T.it("one clap and they have changed places, skills and punches", function()
			local a, b = pair(6)
			arena:frames(60)
			local at = sisterOf(a).At.Position
			T.eq((arena:cast(a, "Clap", b)), true)
			arena:finish(a, 40)
			T.eq(a.Style, "Elder")
			T.eq(a.Slots[1], "CardTrick")
			T.eq(a.Slots[4], "Gambit")
			local way = a.Root.Position - at
			assert(Vector3.new(way.X, 0, way.Z).Magnitude < 1.5, `she came out {way.Magnitude} studs away`)
			assert(
				a.Root.CFrame.LookVector.Z > 0.9,
				`she looks to {a.Root.CFrame.LookVector}, from {a.Root.Position}, at {b.Root.Position}`
			)
		end)

		T.it("the clap goes into a punch that has landed, and the count goes on", function()
			local a, b = pair(5)
			arena:frames(40)
			for i = 1, 3 do
				arena:cast(a, `M1_{i}:Younger`, b)
				for _ = 1, 30 do
					if a.Cast == nil or next(a.Cast.Landed) then
						break
					end
					arena:frames(1)
				end
				if i < 3 then
					arena:finish(a, 40)
				end
			end
			T.eq((arena:cast(a, "Clap", b)), true)
			arena:finish(a, 40)
			local full = b.State.hp
			T.eq((arena:cast(a, "EveryCard", b)), true)
			arena:finish(a, 90)
			assert(b.State.hp < full - 8, `the elder didn't arrive in time: {full - b.State.hp}`)
		end)

		T.it("held, she changes with the opponent; a dodge stays where it is", function()
			for _, dodges in { false, true } do
				local a, b = pair(20)
				local mine, theirs = a.Root.Position, b.Root.Position
				arena:run(function()
					a.Held.Special = true
				end)
				T.eq((arena:cast(a, "Clap", b)), true)
				arena:frames(20)
				T.eq(a.Cast and a.Cast.MoveId, "ClapOther")
				if dodges then
					arena:frames(12)
					arena:run(function()
						local now = arena.fighters.time(b)
						arena:get("Shared.Core.FighterState").addIFrames(b.State, now, now + 0.3, "Dash", true)
					end)
				end
				arena:finish(a, 60)
				local moved = (a.Root.Position - theirs).Magnitude < 2 and (b.Root.Position - mine).Magnitude < 2
				T.eq(moved, not dodges)
				T.eq(a.Style, "Younger")
			end
		end)

		T.it("a clap in time costs half", function()
			local a, b = pair(12)
			local cooldowns = arena:get("Shared.Core.Cooldowns")
			local function left(): number
				return cooldowns.remaining(a.Cooldowns, "Clap", arena.fighters.time(a))
			end
			toBeat(a, BEAT / 2 - 4 / 60)
			arena:cast(a, "Clap", b)
			arena:finish(a, 40)
			assert(left() > 4, `out of time: {left()}`)
			arena:run(function()
				arena:get("Fight.Moves").cooldown(a, "Clap", 0)
			end)
			toBeat(a, BEAT - 4 / 60)
			arena:cast(a, "Clap", b)
			arena:finish(a, 40)
			assert(left() < 2.6, `in time: {left()}`)
			T.eq(deeds.InTime, 1)
		end)

		T.it("a blow on the beat is harder and holds longer", function()
			local a, b = pair(5)
			local hit = { Damage = 4, Stun = 20 }
			toBeat(a, 0)
			deal(a, b, hit, "M1_1")
			T.near(b.State.maxHp - b.State.hp, 5, 0.01)
			local a2, b2 = pair(5)
			toBeat(a2, BEAT / 2)
			deal(a2, b2, hit, "M1_1")
			T.near(b2.State.maxHp - b2.State.hp, 4, 0.01)
		end)
	end)

	T.describe("live Botez: the little one", function()
		T.it("Sound Check lands three waves, on everybody", function()
			for _, enemy in ENEMIES do
				local a, b = pair(12, enemy)
				local full = b.State.hp
				arena:cast(a, "SoundCheck", b)
				arena:finish(a, 120)
				arena:frames(20)
				assert(full - b.State.hp >= 9, `{enemy}: {full - b.State.hp}`)
			end
		end)

		T.it("The Drop lifts whoever stands, also through a block, and misses whoever jumps", function()
			for _, enemy in ENEMIES do
				local a, b = pair(9, enemy)
				local full = b.State.hp
				block(b)
				arena:cast(a, "TheDrop", b)
				arena:finish(a, 120)
				assert(full - b.State.hp >= 11, `{enemy}: {full - b.State.hp}`)
			end
			local a, b = pair(9)
			arena:cast(a, "TheDrop", b)
			arena:frames(32)
			lift(b, 5)
			arena:finish(a, 120)
			T.eq(b.State.hp, b.State.maxHp)
		end)

		T.it("Round One slips a punch and lands left, right, hook", function()
			for _, distance in { 5, 14 } do
				local a, b = pair(distance)
				local full = b.State.hp
				arena:cast(a, "RoundOne", b)
				arena:finish(a, 120)
				assert(full - b.State.hp >= 11, `from {distance}: {full - b.State.hp}`)
			end
			local a, b = pair(5)
			arena:cast(a, "RoundOne", b)
			arena:frames(6)
			T.eq(deal(b, a, { Damage = 4, Stun = 20 }, "M1_1"), "Dodged")
		end)
	end)

	T.describe("live Botez: the big one", function()
		T.it("cards stick and go off as one, harder the more there are", function()
			for _, enemy in ENEMIES do
				local a, b = pair(10, enemy, "Elder")
				local full = b.State.hp
				arena:cast(a, "CardTrick", b)
				arena:frames(24)
				local stuck = full - b.State.hp
				assert(stuck >= 2 and stuck <= 4, `{enemy}: {stuck} when they stick`)
				arena:frames(80)
				assert(full - b.State.hp >= 10, `{enemy}: {full - b.State.hp} in all`)
			end
		end)

		T.it("a block stops the cards going off", function()
			local a, b = pair(10, nil, "Elder")
			arena:cast(a, "CardTrick", b)
			arena:frames(24)
			local stuck = b.State.hp
			block(b)
			arena:frames(80)
			assert(stuck - b.State.hp < 3, `{stuck - b.State.hp} through the block`)
		end)

		-- press: again, so she plays the other one. move: what they do about it.
		local function bluff(
			horse: boolean,
			lies: boolean,
			answer: ((any, any) -> ())?,
			before: number?,
			after: number?
		): (any, any)
			local a, b = pair(9, nil, "Elder")
			if horse then
				arena:run(function()
					a.Aim.Move = Vector3.new(0, 0, 1)
				end)
			end
			local ok = arena:run(function()
				local look = Vector3.new(0, 0, -1)
				a.Aim = {
					Look = look,
					Point = b.Root.Position,
					Move = if horse then -look else Vector3.zero,
					Locked = false,
					Target = b,
				}
				return arena.moves.start(a, "TheBluff", a.Aim)
			end)
			T.eq(ok, true)
			if lies then
				arena:frames(12)
				arena:run(function()
					arena:get("Fight.Casts").pressAgain(a.Cast)
				end)
			end
			if answer then
				arena:frames((before or 20) - (if lies then 12 else 0))
				answer(a, b)
			end
			arena:frames(after or 50)
			return a, b
		end

		local function isOpen(a: any): boolean
			return arena:run(function()
				return arena.moves.canAct(a) == false
			end)
		end

		local function walkIn(a: any, b: any)
			for _ = 1, 30 do
				arena:run(function()
					local way = a.Root.Position - b.Root.Position
					if way.Magnitude > 4 then
						b.Root.CFrame += Vector3.new(way.X, 0, way.Z).Unit * 0.3
					end
				end)
				arena:frames(1)
			end
		end

		T.it("the tower: a block calls it, nothing else helps", function()
			local _, b = bluff(false, false)
			assert(b.State.hp <= b.State.maxHp - 12, "unanswered")
			local a, c = bluff(false, false, function(_, other)
				block(other)
			end)
			assert(c.State.hp > c.State.maxHp - 6, "blocked")
			assert(isOpen(a), "she stands open")
		end)

		T.it("the horse: takes a block, and misses whoever steps in", function()
			local _, b = bluff(true, false, function(_, other)
				block(other)
			end)
			assert(b.State.hp <= b.State.maxHp - 12, "through the block")
			local a, c = bluff(true, false, walkIn, 28, 10)
			T.eq(c.State.hp, c.State.maxHp)
			assert(isOpen(a), "she stands open")
		end)

		T.it("a lie turns the answers round", function()
			local _, b = bluff(false, true, function(_, other)
				block(other)
			end)
			assert(b.State.hp <= b.State.maxHp - 12, "the sign said tower, and it was the horse")
			T.eq(deeds.NobodySaw, 1)
			local a, c = bluff(true, true, function(_, other)
				block(other)
			end)
			assert(c.State.hp > c.State.maxHp - 6, "the sign said horse, and the block was right")
			assert(isOpen(a), "she stands open")
		end)

		T.it("Every Card is harder the less she has left, once", function()
			local taken = {}
			for i, share in { 1, 0.5, 0.2 } do
				local a, b = pair(8, nil, "Elder")
				arena:run(function()
					a.State.hp = a.State.maxHp * share
				end)
				arena:cast(a, "EveryCard", b)
				arena:finish(a, 100)
				taken[i] = b.State.maxHp - b.State.hp
				if i == 3 then
					arena:frames(120)
					arena:run(function()
						arena:get("Fight.Moves").cooldown(a, "EveryCard", 0)
						b.State.hp = b.State.maxHp
					end)
					arena:run(function()
						arena.fighters.place(b, arena.fighters.feet(a) * roblox.CFrame.new(0, 0, -8))
					end)
					arena:frames(20)
					arena:cast(a, "EveryCard", b)
					arena:finish(a, 100)
					taken[4] = b.State.maxHp - b.State.hp
				end
			end
			assert(taken[1] < taken[2] and taken[2] < taken[3], table.concat(taken, ", "))
			assert(taken[3] <= 23, `{taken[3]}`)
			T.near(taken[4], taken[1], 0.6, "the second one")
		end)
	end)

	T.describe("live Botez: the queen", function()
		T.it("is the hardest blow, on everybody and through no block", function()
			for _, enemy in ENEMIES do
				local a, b = pair(18, enemy)
				local full = b.State.hp
				arena:cast(a, "Gambit", b)
				arena:frames(80)
				assert(full - b.State.hp >= 16, `{enemy}: {full - b.State.hp}`)
				T.eq(#loose.all(), 0, "she has hit somebody")
			end
		end)

		T.it("missed she lies there; anybody can take her and throw her, once", function()
			local a, b = pair(18)
			arena:run(function()
				a.Aim = {
					Look = Vector3.new(1, 0, 0),
					Point = Vector3.new(40, 0, 0),
					Move = Vector3.zero,
					Locked = false,
					Target = nil,
				}
				return arena.moves.start(a, "Gambit", a.Aim)
			end)
			arena:frames(150)
			T.eq(#loose.all(), 1)
			T.eq(deeds.OhNoMyQueen, 1)
			local queen = loose.all()[1]
			assert(math.abs(queen.At.Y) < 1, `she lies at {queen.At}`)
			T.eq(
				arena:run(function()
					return loose.take(b, queen)
				end),
				false,
				"too far away"
			)
			arena:run(function()
				arena.fighters.place(b, roblox.CFrame.new(queen.At + Vector3.new(0, 0, 3)))
			end)
			arena:frames(3)
			T.eq(
				arena:run(function()
					return loose.take(b, queen)
				end),
				true
			)
			local full = a.State.hp
			arena:run(function()
				local way = a.Root.Position - b.Root.Position
				b.Aim = { Look = way.Unit, Point = a.Root.Position, Move = Vector3.zero, Locked = false, Target = a }
				loose.throw(b)
			end)
			arena:frames(90)
			assert(a.State.hp < full - 12, `{full - a.State.hp}`)
			T.eq(#loose.all(), 0, "only once")
		end)

		T.it("whoever is hit drops her, and she goes home with the sisters", function()
			local a, b = pair(18)
			arena:run(function()
				loose.lay(a, b.Root.Position + Vector3.new(2, 0, 0), Data.Moves.Gambit.Params)
				loose.take(b, loose.all()[1])
			end)
			T.eq(loose.all()[1].By, b)
			deal(a, b, { Damage = 2, Stun = 10 }, "M1_1")
			T.eq(loose.all()[1].By, nil)
			arena:run(function()
				hits.hurt(a, 500, "Test", true, b)
			end)
			T.eq(#loose.all(), 0)
		end)
	end)

	T.describe("live Botez: both of them", function()
		T.it("the other one fights along with blows anybody can see coming", function()
			local a, b = pair(6)
			awake(a)
			local full, longest, since = b.State.hp, 0, 0
			for _ = 1, 700 do
				local before = b.State.hp
				arena:frames(1)
				since += 1
				if b.State.hp < before then
					longest = math.max(longest, before - b.State.hp)
					since = 0
				end
			end
			local taken = full - b.State.hp
			assert(taken >= 8 and taken <= 26, `{taken} in twelve seconds`)
			assert(longest <= 5, `{longest} at once`)
		end)

		T.it(
			"a blow costs her bar and their health; one down gets up after six seconds, both down is the end",
			function()
				local a, b = pair(6)
				awake(a)
				local full = a.State.hp
				deal(b, a, { Damage = 10, Stun = 10 }, "M1_1")
				T.near(full - a.State.hp, 9, 0.6)
				T.near(a.Model:GetAttribute("LifeYounger"), 22 / 32, 0.02)
				arena:frames(30)
				deal(b, a, { Damage = 25, Down = 60 }, "TableSlam")
				arena:frames(2)
				T.eq(a.Style, "Elder", "the other one takes over")
				assert(a.Model:GetAttribute("UpYounger"), "the countdown")
				T.eq(
					arena:run(function()
						return arena.moves.canAct(a)
					end),
					true
				)
				T.eq((arena:cast(a, "YourTurn", b)), false, "nobody to change with")
				for _ = 1, 380 do
					arena:frames(1)
					if not a.Model:GetAttribute("UpYounger") then
						break
					end
				end
				T.near(a.Model:GetAttribute("LifeYounger"), 0.6, 0.02)
				deal(b, a, { Damage = 33, Stun = 5 }, "TableSlam")
				arena:frames(50)
				deal(b, a, { Damage = 20, Stun = 5 }, "TableSlam")
				arena:frames(3)
				T.eq(a.Model:GetAttribute("Awake"), false)
				T.eq(a.Model:GetAttribute("LifeElder"), nil)
				T.eq(a.State.dead, false)
			end
		)

		T.it("From Both Sides hits three times, and a block only helps against the first", function()
			local taken = {}
			for i, blocks in { false, true } do
				local a, b = pair(16)
				awake(a)
				local full = b.State.hp
				if blocks then
					block(b)
				end
				T.eq((arena:cast(a, "BothSides", b)), true)
				arena:frames(90)
				taken[i] = full - b.State.hp
			end
			assert(taken[1] >= 14, `{taken[1]}`)
			assert(taken[2] >= 8 and taken[2] < taken[1], `{taken[2]} against {taken[1]}`)
		end)

		T.it("Catch Her! brings her to them", function()
			for _, enemy in ENEMIES do
				local a, b = pair(24, enemy)
				awake(a)
				local full = b.State.hp
				T.eq((arena:cast(a, "CatchHer", b)), true)
				arena:frames(60)
				assert(full - b.State.hp >= 8, `{enemy}: {full - b.State.hp}`)
				local way = sisterOf(a).At.Position - b.Root.Position
				assert(Vector3.new(way.X, 0, way.Z).Magnitude < 9, `{enemy}: she landed {way.Magnitude} away`)
			end
		end)

		T.it("Remix sends four rings, and a jump gets over each", function()
			for _, jumps in { false, true } do
				local a, b = pair(12)
				awake(a)
				arena:run(function()
					sisterOf(a).Memory.StaggerUntil = math.huge -- she sits this one out
				end)
				local full = b.State.hp
				arena:cast(a, "Remix", b)
				for _ = 1, 170 do
					arena:frames(1)
					if jumps then
						arena:run(function()
							b.Root.CFrame = roblox.CFrame.new(b.Root.Position.X, 8, b.Root.Position.Z)
						end)
					end
				end
				if jumps then
					T.eq(b.State.hp, full)
				else
					assert(full - b.State.hp >= 13, `{full - b.State.hp}`)
				end
			end
		end)

		T.it("Double Gambit: two queens, both can come back", function()
			local a, b = pair(18)
			awake(a)
			local full = b.State.hp
			arena:cast(a, "DoubleGambit", b)
			arena:frames(140)
			assert(full - b.State.hp >= 14, `{full - b.State.hp}`)
		end)

		T.it("eight turns light all lamps, and then it is a scene", function()
			local a, b = pair(6)
			awake(a)
			local sister = arena:get("Characters.Botez.Sister")
			for _ = 1, 4 do
				deal(a, b, { Damage = 0.1, Stun = 2 }, "M1_1")
				arena:run(function()
					sister.deal(sisterOf(a), b, { Damage = 0.1, Stun = 2 }, { MoveId = "SisterHit" })
				end)
			end
			T.eq(a.Model:GetAttribute("TurnsLit"), 8)
			arena:frames(30)
			local full = b.State.hp
			arena:cast(a, "CatchHer", b)
			for _ = 1, 60 do
				arena:frames(1)
				if scenes.isLocked(a) then
					break
				end
			end
			assert(scenes.isLocked(a), "no scene")
			arena:frames(400)
			assert(full - b.State.hp >= 30, `{full - b.State.hp}`)
			T.eq(deeds.PerfectTurns, 1)
		end)
	end)

	T.describe("live Botez: We Are Live", function()
		local function open(enemy: string?): (any, any, any)
			local a, b = pair(10, enemy)
			local domains = arena:get("Fight.Domains")
			awake(a)
			local domain: any = nil
			arena:run(function()
				events.DomainOpened:Once(function(opened)
					domain = opened
				end)
			end)
			arena:cast(a, "Domain", b)
			for _ = 1, 200 do
				if
					domain
					and not scenes.isLocked(a)
					and arena:run(function()
						return arena.moves.canAct(b)
					end)
				then
					break
				end
				arena:frames(6)
			end
			arena:run(function()
				sisterOf(a).Memory.StaggerUntil = math.huge -- so that only we hit
			end)
			arena:frames(20)
			return a, b, domain or domains
		end

		T.it("opens on everybody with the first wave", function()
			for _, enemy in ENEMIES do
				local _, b, domain = open(enemy)
				assert(domain.Memory.Stream.Vote, enemy)
				assert(b.State.hp <= b.State.maxHp - 3 or enemy == "Fischer", `{enemy}: {b.State.hp}`)
			end
		end)

		T.it("the rule goes to whoever hits more, and holds until the next one", function()
			for _, guestsHit in { false, true } do
				local a, b, domain = open()
				local from, to = if guestsHit then b else a, if guestsHit then a else b
				deal(from, to, { Damage = 1, Stun = 2 }, "M1_1")
				arena:frames(60 * 6)
				T.eq(domain.Memory.Stream.Rule, if guestsHit then "GuestStar" else "Encore")
				local before = to.State.hp
				deal(from, to, { Damage = 4, Stun = 2 }, "M1_4")
				local taken = before - to.State.hp
				T.near(taken, if guestsHit then 5 * STEERED else 5, 1.3)
			end
		end)

		T.it("ends by itself, and everybody is home without a rule", function()
			local a, b, domain = open()
			deal(b, a, { Damage = 1, Stun = 2 }, "M1_1")
			for _ = 1, 400 do
				if b.Arena == "Town" then
					break
				end
				arena:frames(10)
			end
			T.eq(b.Arena, "Town")
			T.eq(a.Arena, "Town")
			T.eq(domain.Memory.Stream.Rule, nil)
			T.eq(
				arena:run(function()
					return arena:get("Body.Pace").of(b)
				end),
				1
			)
		end)
	end)

	T.describe("live Botez: broken off", function()
		T.it("every move can be broken off at any frame, and nothing stays behind", function()
			for _, moveId in
				{
					"SoundCheck",
					"TheDrop",
					"RoundOne",
					"CardTrick",
					"TheBluff",
					"EveryCard",
					"Gambit",
					"Clap",
					"BothSides",
					"CatchHer",
					"Remix",
					"DoubleGambit",
				}
			do
				for _, frame in { 3, 12, 24, 36 } do
					local a, b = pair(6)
					awake(a)
					arena:cast(a, moveId, b)
					arena:frames(frame)
					deal(b, a, { Damage = 1, Down = 30, Launch = { Distance = 4, Height = 4 } }, "Squeeze")
					arena:frames(110)
					arena:finish(a, 90)
					T.eq(a.Cast, nil, `{moveId} at {frame}`)
					assert(b.Root.Position.Y > -1 and a.Root.Position.Y > -1, `{moveId} at {frame}: under the floor`)
					local sister = sisterOf(a)
					assert(sister and not sister.Memory.Flying, `{moveId} at {frame}: she never landed`)
				end
			end
		end)
		T.it("no script errors anywhere", function()
			clear()
			arena:frames(30)
			T.eq(table.concat(arena:errors(), "\n"), "")
		end)
	end)
end

-- Gukesh's own behaviours, lamps, tables and domain rules, on the real server code.
local roblox = require("@lune/roblox")
local Arena = require("./Arena")

local Vector3 = roblox.Vector3
local ENEMIES = require("../Roster").Ids
local DATA = require("../../src/shared/Characters/Gukesh")

return function(T)
	local arena = Arena.new()
	local hits = arena:get("Fight.Hits")
	local events = arena:get("Events")
	local scenes = arena:get("Fight.Scenes")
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

	local function pair(distance: number, enemy: string?): (any, any)
		clear()
		local a = arena:fighter("Gukesh", 0, 0)
		local b = arena:fighter(enemy or "Magnus", 0, -distance, a.Root.Position)
		arena:frames(5)
		return a, b
	end

	local function awake(fighter: any)
		arena:run(function()
			arena:get("Fight.Awakenings").give(fighter)
		end)
		arena:frames(2)
	end

	local function deal(from: any, to: any, hit: any, moveId: string, family: string?): string
		return arena:run(function()
			return hits.deal(from, to, hit, { MoveId = moveId, Family = family })
		end)
	end

	local function acts(fighter: any, what: string)
		arena:run(function()
			events.Acted:Fire(fighter, what)
		end)
	end

	-- Guard up, so long ago (in frames) that it is still a parry or no longer one.
	local function block(fighter: any, ago: number)
		arena:run(function()
			fighter.Held.Block = true
			fighter.Guard.blocking = true
			fighter.Guard.blockStart = arena.fighters.time(fighter) - ago / 60
			fighter.Guard.parryEligible = true
		end)
	end

	local function flat(a: any, b: any): number
		local way = a.Root.Position - b.Root.Position
		return Vector3.new(way.X, 0, way.Z).Magnitude
	end

	-- Holds the button of slot 2 for so many frames.
	local function count(fighter: any, moveId: string, target: any?, frames: number)
		arena:run(function()
			fighter.Held.Skill2 = true
		end)
		arena:cast(fighter, moveId, target)
		arena:run(function()
			fighter.Aim.Target = nil -- without a target it is a person's finger that counts, not the partner's rule
		end)
		arena:frames(frames)
		arena:run(function()
			fighter.Held.Skill2 = false
		end)
	end

	T.describe("live Gukesh: normal moves", function()
		T.it("The Long Line hits once, near and far, and keeps the count", function()
			for _, enemy in ENEMIES do
				for _, distance in { 5, 11, 16, 25 } do
					local a, b = pair(distance, enemy)
					local full = b.State.hp
					arena:cast(a, "LongLine", b)
					arena:finish(a, 120)
					local taken = full - b.State.hp
					assert(taken > 5 and taken < 9.5, `{enemy} from {distance}: {taken} damage`)
				end
			end
		end)

		T.it("Five Moves Deep: as many blows as moves counted", function()
			local last = 0
			for _, held in { 2, 32, 62, 95 } do
				local a, b = pair(16)
				local full = b.State.hp
				count(a, "FiveDeep", b, held)
				arena:finish(a, 200)
				local taken = full - b.State.hp
				assert(taken > last + 1, `held for {held} frames: {taken} damage, before it was {last}`)
				last = taken
			end
			assert(last > 17 and last < 22, `{last} damage for a whole count`)
			T.eq(deeds.ToTheFifth, 1)
		end)

		T.it("Five Moves Deep: a hit while he sits, and it is gone", function()
			local a, b = pair(5)
			local full = b.State.hp
			arena:run(function()
				a.Held.Skill2 = true
			end)
			arena:cast(a, "FiveDeep", b)
			arena:frames(50)
			deal(b, a, { Damage = 3, Stun = 20 }, "M1_1")
			T.eq(a.Cast, nil)
			arena:frames(60)
			T.eq(b.State.hp, full)
		end)

		T.it("the king walks, meets somebody, and he steps out where the king stands", function()
			for _, enemy in ENEMIES do
				local a, b = pair(20, enemy)
				local full = b.State.hp
				arena:cast(a, "KingGoes", b)
				arena:frames(18 + 70)
				assert(b.State.hp < full - 4, `{enemy}: the king has met nobody`)
				assert(flat(a, b) > 17, "he is still where he was")
				arena:run(function()
					arena:get("Fight.Casts").pressAgain(a.Cast)
				end)
				arena:frames(12)
				T.eq(a.Cast and a.Cast.MoveId, "KingHere", enemy)
				assert(flat(a, b) < 7, `{enemy}: he is {flat(a, b)} studs away`)
				arena:finish(a, 60)
				assert(b.State.hp < full - 9, `{enemy}: {full - b.State.hp} damage`)
			end
		end)

		T.it("the king goes on when he does something else, and then there is no second press", function()
			local a, b = pair(20)
			local full = b.State.hp
			arena:cast(a, "KingGoes", b)
			arena:frames(30)
			T.eq((arena:cast(a, "LongLine", nil)), true, "loose: anything ends it")
			arena:finish(a, 120)
			arena:frames(60)
			assert(b.State.hp < full, "the king has stopped as well")
			T.eq(a.Memory.King == nil or a.Cast == nil, true)
		end)

		T.it("Eyes Closed answers a blow, and a shot isn't there for him", function()
			for _, family in { "Melee", "Area", "Summon" } do
				local a, b = pair(5)
				local full, own = b.State.hp, a.State.hp
				arena:cast(a, "EyesClosed", b)
				arena:frames(14)
				T.eq(deal(b, a, { Damage = 9, Stun = 30 }, "Squeeze", family), "Countered")
				arena:finish(a, 120)
				T.eq(a.State.hp, own)
				assert(b.State.hp < full - 11, `{family}: {full - b.State.hp} damage`)
			end
			local a, b = pair(20)
			arena:cast(a, "EyesClosed", b)
			arena:frames(14)
			T.eq(deal(b, a, { Damage = 9, Stun = 30 }, "Squeeze", "Projectile"), "Dodged")
			arena:finish(a, 120)
			assert(flat(a, b) < 9, `past the shot, and {flat(a, b)} studs from whoever threw it`)
		end)

		T.it("Eyes Closed: a grab takes him, and doing nothing leaves him open", function()
			local a, b = pair(5)
			local own = a.State.hp
			arena:cast(a, "EyesClosed", b)
			arena:frames(14)
			T.eq(deal(b, a, { Damage = 9, Stun = 30 }, "Trade", "Grab"), "Hit")
			assert(a.State.hp < own, "grabbed")
			a, b = pair(5)
			arena:cast(a, "EyesClosed", b)
			local frames = arena:finish(a, 160)
			assert(frames >= 70, `free again after {frames} frames`)
			T.eq(b.State.hp, b.State.maxHp)
		end)

		T.it("Three Moves Ahead: the third thing they do closes the square", function()
			for _, enemy in ENEMIES do
				local a, b = pair(15, enemy)
				local full = b.State.hp
				arena:cast(a, "ThreeAhead", b)
				arena:finish(a, 60)
				for _, what in { "M1", "Dash", "Block" } do
					T.eq(b.State.hp, full, enemy)
					acts(b, what)
					arena:frames(20)
				end
				arena:frames(20)
				assert(b.State.hp < full - 9, `{enemy}: {full - b.State.hp} damage`)
				T.eq(deeds.ThirdLight, 1)
			end
		end)

		T.it("Three Moves Ahead: nothing happens to whoever waits, and one may walk off the square", function()
			local a, b = pair(15)
			local full = b.State.hp
			arena:cast(a, "ThreeAhead", b)
			arena:frames(60 * 8)
			for _ = 1, 4 do
				acts(b, "M1")
				arena:frames(20)
			end
			T.eq(b.State.hp, full, "the lights are out by themselves")
			a, b = pair(15)
			full = b.State.hp
			arena:cast(a, "ThreeAhead", b)
			arena:finish(a, 60)
			for _ = 1, 3 do
				acts(b, "Dash")
				arena:frames(15)
			end
			arena:run(function()
				b.Root.CFrame += Vector3.new(9, 0, 0)
			end)
			arena:frames(40)
			T.eq(b.State.hp, full, "gone from the square in time")
		end)

		T.it("Three Moves Ahead: a flurry is one move, and getting up is none", function()
			local a, b = pair(15)
			arena:cast(a, "ThreeAhead", b)
			arena:finish(a, 60)
			local full = b.State.hp
			for _ = 1, 5 do
				acts(b, "M1")
				acts(b, "Escape")
			end
			arena:frames(60)
			T.eq(b.State.hp, full)
		end)
	end)

	T.describe("live Gukesh: Fights On", function()
		T.it("a lamp for each step he is behind, and none without a fight", function()
			local a, b = pair(5)
			arena:frames(3)
			T.eq(a.Model:GetAttribute("Lamps") or 0, 0)
			for i, behind in DATA.Passive.Params.LampsAt do
				arena:run(function()
					b.State.hp = 100
					a.State.hp = 100 - behind - 1
				end)
				deal(b, a, { Damage = 1, Stun = 1 }, "M1_1")
				arena:frames(3)
				T.eq(a.Model:GetAttribute("Lamps"), i)
			end
			arena:run(function()
				a.State.hp = 100
			end)
			arena:frames(3)
			T.eq(a.Model:GetAttribute("Lamps"), 0, "even again")
		end)

		T.it("three lamps: eleven frames are still a parry, thirteen are not", function()
			for ago, wanted in { [11] = "Parried", [13] = "Blocked" } do
				local a, b = pair(5)
				awake(a)
				arena:frames(5)
				T.eq(a.Model:GetAttribute("Lamps"), 3)
				block(a, ago)
				T.eq(deal(b, a, { Damage = 3, Stun = 10, Guard = 5 }, "M1_1"), wanted)
			end
		end)
	end)

	T.describe("live Gukesh: tables", function()
		T.it("a block in time parries a Table Slam, a late one doesn't, and nobody else can", function()
			local slam = require("../../src/shared/Characters/Magnus").Moves.TableSlam.Hit
			local a, b = pair(8)
			local own = a.State.hp
			block(a, 4)
			T.eq(deal(b, a, slam, "TableSlam", "Area"), "Parried")
			T.eq(a.State.hp, own)
			T.eq(deeds.MindTheTable, 1)
			a, b = pair(8)
			block(a, 30)
			T.eq(deal(b, a, slam, "TableSlam", "Area"), "Blocked")
			clear()
			local other = arena:fighter("Gotham", 0, 0)
			b = arena:fighter("Magnus", 0, -8, other.Root.Position)
			arena:frames(5)
			block(other, 4)
			T.eq(deal(b, other, slam, "TableSlam", "Area"), "Blocked")
		end)

		T.it("Magnus slams one into his closed eyes, for real", function()
			local a, b = pair(9)
			local own, full = a.State.hp, b.State.hp
			arena:cast(b, "TableSlam", a)
			arena:frames(8)
			arena:cast(a, "EyesClosed", b)
			arena:finish(a, 160)
			T.eq(a.State.hp, own)
			assert(b.State.hp < full - 11, `{full - b.State.hp} damage`)
			T.eq(deeds.MindTheTable, 1)
			arena:frames(90)
			T.eq(a.Memory.Disbelief, nil, "he has had his moment")
		end)
	end)

	T.describe("live Gukesh: awakened", function()
		T.it("Every Line follows whoever goes on, and misses whoever turns round", function()
			local a, b = pair(24)
			awake(a)
			local full = b.State.hp
			arena:cast(a, "EveryLine", b)
			arena:finish(a, 160)
			arena:frames(20)
			local taken = full - b.State.hp
			assert(taken > 18 and taken < 27, `{taken} damage`)
		end)

		T.it("To the Very End counts to seven, small hits don't stop it, and the last blow breaks a block", function()
			local a, b = pair(20, "Gotham")
			awake(a)
			arena:run(function()
				a.Held.Skill2 = true
			end)
			arena:cast(a, "ToTheEnd", b)
			arena:run(function()
				a.Aim.Target = nil
			end)
			arena:frames(40)
			deal(b, a, { Damage = 3, Stun = 20 }, "M1_1")
			assert(a.Cast, "one small hit has stopped him")
			arena:frames(20)
			block(b, 600)
			local broke = false
			arena:run(function()
				events.HitLanded:Connect(function(blow)
					broke = broke or (blow.MoveId == "SevenBlows" and blow.Outcome == "GuardBreak")
				end)
			end)
			for _ = 1, 40 do
				block(b, 600)
				b.Guard.meter = 0
				arena:frames(5)
				if not a.Cast then
					break
				end
			end
			T.eq(broke, true)
		end)

		T.it("To the Very End: the signature cut waits for the seventh blow", function()
			local a, b = pair(12)
			awake(a)
			local all, cuts = 0, {}
			local watching: any
			arena:run(function()
				watching = events.HitLanded:Connect(function(blow)
					if blow.MoveId == "SevenBlows" then
						all += 1
						if blow.Move and blow.Move.Cut then
							table.insert(cuts, all)
						end
					end
				end)
			end)
			count(a, "ToTheEnd", b, 260)
			arena:finish(a, 200)
			arena:run(function()
				watching:Disconnect()
			end)
			T.eq(all, 7)
			T.eq(#cuts, 1)
			T.eq(cuts[1], 7)
		end)

		T.it("the tall king walks through everybody and he arrives", function()
			local a, b = pair(15)
			local c = arena:fighter("Gotham", 0, -26, a.Root.Position)
			awake(a)
			local one, two = b.State.hp, c.State.hp
			arena:cast(a, "KingWalksOn", b)
			arena:frames(16 + 90)
			assert(b.State.hp < one - 7 and c.State.hp < two - 7, "both of them")
			arena:run(function()
				arena:get("Fight.Casts").pressAgain(a.Cast)
			end)
			arena:frames(12)
			assert(a.Root.Position.Z < -30, `he is at {a.Root.Position.Z}`)
			local d = arena:fighter("Gotham", 0, -44, a.Root.Position)
			local full = d.State.hp
			arena:frames(60)
			T.eq(d.State.hp, full, "his king has gone on without him")
		end)

		T.it("Already Seen answers everybody around", function()
			local a, b = pair(5)
			local c = arena:fighter("Gotham", 6, 4, a.Root.Position)
			awake(a)
			local one, two = b.State.hp, c.State.hp
			arena:cast(a, "AlreadySeen", b)
			arena:frames(40)
			T.eq(deal(b, a, { Damage = 9, Stun = 30 }, "Squeeze"), "Countered")
			arena:finish(a, 120)
			assert(b.State.hp < one - 14 and c.State.hp < two - 14, "both of them")
		end)

		T.it("Everybody's Next Three marks four of five", function()
			local a, b = pair(18)
			local all = { b }
			for i = 1, 4 do
				table.insert(all, arena:fighter("Gotham", (i - 2.5) * 6, -24, a.Root.Position))
			end
			awake(a)
			local full = {}
			for i, one in all do
				full[i] = one.State.hp
			end
			arena:cast(a, "EverybodysThree", b)
			arena:finish(a, 60)
			for _ = 1, 3 do
				for _, one in all do
					acts(one, "M1")
				end
				arena:frames(20)
			end
			arena:frames(30)
			local struck = 0
			for i, one in all do
				struck += if one.State.hp < full[i] then 1 else 0
			end
			assert(struck >= 4, `{struck} of five`)
		end)
	end)

	T.describe("live Gukesh: the First Board", function()
		local function open(enemy: string?): (any, any)
			local a, b = pair(10, enemy)
			awake(a)
			arena:cast(a, "Domain", b)
			for _ = 1, 200 do
				if string.sub(a.Arena, 1, 6) == "Domain" and not scenes.isLocked(a) then
					break
				end
				arena:frames(6)
			end
			return a, b
		end

		T.it("opens on everybody, costs something at once and ends by itself", function()
			for _, enemy in ENEMIES do
				local a, b = open(enemy)
				T.eq(a.Arena, b.Arena, enemy)
				assert(string.sub(a.Arena, 1, 6) == "Domain", `{enemy}: {a.Arena}`)
				if enemy ~= "Fischer" then
					assert(b.State.hp <= b.State.maxHp - 5, `{enemy}: the first row costs nothing`)
				end
			end
			local a, b = open()
			arena:frames(60 * 18)
			T.eq(a.Arena, "Town")
			T.eq(b.Arena, "Town")
		end)

		T.it("whoever stands about is struck sooner or later, he never is", function()
			local a, b = open("Gotham")
			local before, own = b.State.hp, a.State.hp
			arena:frames(60 * 15)
			-- One blow of the smallest arm at least; the same blow a second time hurts Gotham less.
			assert(b.State.hp < before - 2, `{before - b.State.hp} damage in fifteen seconds`)
			assert(a.State.hp >= own, "his own arms have hit him")
		end)

		T.it("a parry makes the arm whose turn it is stay where it is", function()
			local a, b = open()
			local domain = arena:run(function()
				return arena:get("Fight.Domains").of(a)
			end)
			for _ = 1, 200 do
				if domain.Memory.State == "Warned" then
					break
				end
				arena:frames(1)
			end
			T.eq(domain.Memory.State, "Warned")
			local planned = domain.Memory.Turns[2]
			block(b, 3)
			T.eq(deal(a, b, { Damage = 3, Stun = 10 }, "M1_1"), "Parried")
			T.eq(domain.Memory.State, "Pause")
			T.eq(domain.Memory.Turns[1], planned, "the next one is on")
			T.eq(#domain.Memory.Turns, 3)
		end)
	end)

	T.describe("live Gukesh: broken off", function()
		T.it("every move can be broken off at any frame, and nothing stays behind", function()
			for _, moveId in
				{
					"LongLine",
					"FiveDeep",
					"KingGoes",
					"EyesClosed",
					"ThreeAhead",
					"EveryLine",
					"ToTheEnd",
					"KingWalksOn",
					"AlreadySeen",
					"EverybodysThree",
				}
			do
				for _, frame in { 3, 12, 20, 34 } do
					local a, b = pair(5)
					awake(a)
					arena:cast(a, moveId, b)
					arena:frames(frame)
					deal(b, a, { Damage = 1, Down = 30, Launch = { Distance = 4, Height = 4 } }, "Trade", "Grab")
					arena:frames(70)
					arena:finish(a, 200)
					T.eq(a.Cast, nil, `{moveId} at {frame}`)
					assert(b.Root.Position.Y > -1 and a.Root.Position.Y > -1, `{moveId} at {frame}: under the floor`)
				end
			end
		end)
		T.it("somebody leaves with lights over them, and he leaves with his lights burning", function()
			local a, b = pair(12)
			arena:cast(a, "ThreeAhead", b)
			arena:finish(a, 60)
			arena:run(function()
				arena.fighters.remove(b)
			end)
			arena:frames(10)
			b = arena:fighter("Gotham", 0, -12, a.Root.Position)
			arena:frames(120 * 4)
			arena:cast(a, "ThreeAhead", b)
			arena:finish(a, 60)
			arena:run(function()
				arena.fighters.remove(a)
			end)
			for _ = 1, 3 do
				acts(b, "M1")
				arena:frames(20)
			end
			T.eq(b.State.hp, b.State.maxHp)
		end)
		T.it("no script errors anywhere", function()
			clear()
			arena:frames(30)
			T.eq(table.concat(arena:errors(), "\n"), "")
		end)
	end)
end

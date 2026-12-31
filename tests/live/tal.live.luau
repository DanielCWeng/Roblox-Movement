-- Tal's own behaviours, his row of pieces and the rules of his forest, on the real server code.
local roblox = require("@lune/roblox")
local Arena = require("./Arena")

local Vector3, CFrame = roblox.Vector3, roblox.CFrame
local ENEMIES = { "Gotham", "Magnus", "Witty", "Fischer", "Niemann", "Hikaru", "Polgar", "Tal" }
local DATA = require("../../src/shared/Characters/Tal")
local ROW = DATA.Passive.Params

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
		local a = arena:fighter("Tal", 0, 0)
		local b = arena:fighter(enemy or "Gotham", 0, -distance, a.Root.Position)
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

	-- Every button of his is there again.
	local function ready(fighter: any)
		for _, id in { "SmallPresent", "Stare", "ComeBack" } do
			arena:get("Shared.Core.Cooldowns").clear(fighter.Cooldowns, id)
		end
	end

	local function put(fighter: any, x: number, z: number, lookX: number, lookZ: number)
		arena:run(function()
			arena.fighters.place(fighter, CFrame.lookAt(Vector3.new(x, 0, z), Vector3.new(x + lookX, 0, z + lookZ)))
			arena:get("Body.Puppets").face(fighter, Vector3.new(lookX, 0, lookZ))
			fighter.Aim = table.clone(fighter.Aim)
			fighter.Aim.Look = Vector3.new(lookX, 0, lookZ).Unit
		end)
		arena:frames(2)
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

	local function row(fighter: any): string
		return fighter.Model:GetAttribute("Row")
	end

	local function lying(fighter: any): { any }
		return arena:run(function()
			return arena:get("Characters.Tal.Gifts").lying(fighter)
		end)
	end

	local function throwOne(a: any, b: any?)
		arena:run(function()
			ready(a)
		end)
		arena:cast(a, "SmallPresent", b)
		arena:finish(a, 60)
		arena:frames(45)
	end

	T.describe("live Tal: what he gives away", function()
		T.it("a present hits everybody and lands behind them", function()
			for _, enemy in ENEMIES do
				local a, b = pair(16, enemy)
				local full = b.State.hp
				T.eq(row(a), "0000")
				arena:cast(a, "SmallPresent", b)
				arena:finish(a, 60)
				assert(b.State.hp <= full - 5, `{enemy}: {full - b.State.hp} damage`)
				T.eq(row(a), "1000", enemy)
				local piece = lying(a)[1]
				assert(piece and piece.Z < -20 and piece.Z > -26, `{enemy}: it lies at {piece and piece.Z}`)
			end
		end)

		T.it("each one that is away makes him hit harder", function()
			local a, b = pair(16)
			local last = 0
			for i = 1, 3 do
				local before = b.State.hp
				throwOne(a, b)
				arena:frames(60)
				local taken = before - b.State.hp
				assert(taken > last, `present {i}: {taken} damage, before it was {last}`)
				last = taken
				put(b, 0, -16, 0, 1)
			end
		end)

		T.it("an empty row costs health, but never the last of it", function()
			local a = pair(60)
			for _ = 1, 4 do
				throwOne(a)
			end
			T.eq(row(a), "1111")
			local full = a.State.hp
			throwOne(a)
			T.eq(full - a.State.hp, ROW.Price)
			a.State.hp = 2
			throwOne(a)
			assert(a.State.hp >= 1 and not a.State.dead, "he has given himself away")
		end)

		T.it("whoever walks over one has it, and is a little better", function()
			local a, b = pair(16)
			throwOne(a, b)
			arena:frames(30)
			local piece = lying(a)[1]
			local hurt = b.State.hp
			put(b, piece.X, piece.Z, 0, 1)
			arena:frames(10)
			T.eq(b.State.hp, hurt + ROW.TakerHeals)
			T.eq(row(a), "2000")
			T.eq(#lying(a), 0)
			arena:frames(60 * ROW.TakenSeconds + 20)
			T.eq(row(a), "0000")
		end)

		T.it("what nobody takes is at home again after a while", function()
			local a = pair(60)
			throwOne(a)
			T.eq(row(a), "1000")
			arena:frames(60 * ROW.LiesSeconds + 20)
			T.eq(row(a), "0000")
			T.eq(#arena:run(function()
				return arena:get("Fight.Minions").of(a)
			end), 0)
		end)
	end)

	T.describe("live Tal: normal moves", function()
		T.it("They All Come Back: through whoever stands in between, three of them knock down", function()
			local a, b = pair(16)
			for _ = 1, 3 do
				throwOne(a, b)
				put(b, 0, -16, 0, 1)
			end
			T.eq(#lying(a), 3)
			local before, own = b.State.hp, a.State.hp - 20
			a.State.hp = own
			local fell = false
			arena:cast(a, "ComeBack", b)
			for _ = 1, 60 do
				arena:frames(1)
				fell = fell
					or b.Model:GetAttribute("Ragdolled") == true
					or b.State.ragdollUntil > arena.fighters.time(b)
			end
			local taken = before - b.State.hp
			assert(taken > 13 and taken < 19, `{taken} damage for three`)
			assert(fell, "still on their feet")
			T.eq(row(a), "0000")
			T.eq(a.State.hp, own + 3 * DATA.Moves.ComeBack.Params.HealPerPiece)
		end)

		T.it("with nothing on the floor one is thrown and turns round", function()
			local a, b = pair(10)
			local before = b.State.hp
			arena:cast(a, "ComeBack", b)
			arena:frames(60)
			assert(b.State.hp < before - 3, "nothing has come back")
			T.eq(row(a), "0000")
		end)

		T.it("whoever isn't in between has nothing to fear, and a block towards them holds", function()
			local a, b = pair(16)
			throwOne(a, b)
			put(b, 12, -10, -1, 1)
			local before = b.State.hp
			arena:cast(a, "ComeBack")
			arena:finish(a, 90)
			T.eq(b.State.hp, before)
			throwOne(a, nil)
			local piece = lying(a)[1]
			put(b, 0, -20, 0, -1)
			block(b, 600)
			before = b.State.hp
			assert(piece.Z < -30, `it lies at {piece.Z}`)
			arena:cast(a, "ComeBack")
			arena:finish(a, 90)
			assert(before - b.State.hp < 2, `{before - b.State.hp} through a block`)
		end)

		T.it("the hippo lifts them and brings them to him, a block doesn't help and a parry does", function()
			for _, enemy in ENEMIES do
				local a, b = pair(20, enemy)
				local full = b.State.hp
				arena:cast(a, "Hippo", b)
				arena:finish(a, 90)
				arena:frames(30)
				local taken = full - b.State.hp
				assert(taken > 10 and taken < 16, `{enemy}: {taken} damage`)
				assert(flat(a, b) < 12, `{enemy} is {flat(a, b)} studs away`)
			end
			T.eq(deeds.HippoRescue, 1)
			local a, b = pair(16)
			block(b, 600)
			arena:cast(a, "Hippo", b)
			arena:finish(a, 90)
			assert(b.State.hp < b.State.maxHp - 10, "blocked")
			a, b = pair(16)
			arena:cast(a, "Hippo", b)
			arena:frames(29)
			block(b, 1)
			arena:finish(a, 90)
			T.eq(b.State.hp, b.State.maxHp, "a parry")
		end)

		T.it("the mud stays where it is: whoever walks off it is all right", function()
			local a, b = pair(16)
			arena:cast(a, "Hippo", b)
			arena:frames(14)
			put(b, 12, -16, -1, 0)
			arena:finish(a, 90)
			T.eq(b.State.hp, b.State.maxHp)
		end)

		T.it("he changes places with a piece, and is behind them", function()
			local a, b = pair(16)
			throwOne(a, b)
			local piece = lying(a)[1]
			local spot = piece.Z
			local before = b.State.hp
			arena:cast(a, "Vanish", b)
			arena:frames(20)
			assert(math.abs(a.Root.Position.Z - spot) < 1.5, `he is at {a.Root.Position.Z}, the piece was at {spot}`)
			T.eq(row(a), "1000", "it is the same piece")
			assert(math.abs(lying(a)[1].Z) < 1.5, `the piece is at {lying(a)[1].Z}`)
			arena:frames(20)
			assert(b.State.hp < before or flat(a, b) > 6.5, "right behind them, and no blow")
		end)

		T.it("without a piece he goes a few steps and leaves one", function()
			local a = pair(60)
			arena:cast(a, "Vanish")
			arena:finish(a, 60)
			assert(math.abs(a.Root.Position.Z + DATA.Moves.Vanish.Params.Step) < 1, `he is at {a.Root.Position.Z}`)
			T.eq(row(a), "1000")
			assert(math.abs(lying(a)[1].Z) < 1, "it isn't where he was")
		end)

		T.it("the stare holds whoever looks, and nobody who doesn't", function()
			for _, enemy in ENEMIES do
				local a, b = pair(20, enemy)
				local full = b.State.hp
				arena:cast(a, "Stare", b)
				arena:finish(a, 90)
				assert(b.State.hp < full, `{enemy} wasn't held`)
				a, b = pair(20, enemy)
				put(b, 0, -20, 0, -1)
				arena:cast(a, "Stare", b)
				arena:finish(a, 90)
				T.eq(b.State.hp, b.State.maxHp, `{enemy} has looked away`)
			end
			local a, b = pair(20)
			block(b, 600)
			arena:cast(a, "Stare", b)
			arena:finish(a, 90)
			assert(b.State.hp < b.State.maxHp, "a block has helped")
			local behind = arena:fighter("Gotham", 0, 14, a.Root.Position)
			arena:run(function()
				ready(a)
			end)
			arena:frames(80)
			arena:cast(a, "Stare", b)
			arena:finish(a, 90)
			T.eq(behind.State.hp, behind.State.maxHp, "behind his back")
		end)
	end)

	T.describe("live Tal: one bright year", function()
		T.it("lasts as long as the data says", function()
			local a = pair(60)
			awake(a)
			arena:frames(60 * (DATA.Awakening.Seconds - 1))
			T.eq(a.Model:GetAttribute("Awake"), true)
			arena:frames(60 * 2)
			assert(a.Model:GetAttribute("Awake") ~= true, "still awake")
		end)

		T.it("the queen goes through everybody and comes home through them", function()
			local a, b = pair(16)
			local c = arena:fighter("Gotham", 0, -26, a.Root.Position)
			awake(a)
			local one, two = b.State.hp, c.State.hp
			arena:cast(a, "QueenGoes", b)
			arena:frames(70)
			assert(b.State.hp < one - 11 and c.State.hp < two - 11, "both of them")
			put(b, 0, -16, 0, 1)
			arena:run(function()
				local state = b.State
				state.ragdollUntil, state.getUpUntil = 0, 0
				table.clear(state.iframes or {})
			end)
			one = b.State.hp
			arena:frames(150)
			T.eq(row(a), "0000", "she is at home")
			assert(b.State.hp < one, "she has come home some other way")
		end)

		T.it("the whole family: near, there and beyond", function()
			local a, b = pair(20)
			local c = arena:fighter("Gotham", 0, -8, a.Root.Position)
			awake(a)
			local one, two = b.State.hp, c.State.hp
			arena:cast(a, "HippoFamily", b)
			arena:finish(a, 120)
			assert(b.State.hp < one - 14 and c.State.hp < two - 14, "both of them")
		end)

		T.it("his cape stays, and doesn't stay whole", function()
			local a, b = pair(6)
			awake(a)
			local before = b.State.hp
			arena:cast(a, "NobodyThere", b)
			arena:frames(60)
			assert(before - b.State.hp > 9, `{before - b.State.hp} damage`)
			assert(a.Root.Position.Z < -15, `he is at {a.Root.Position.Z}`)
		end)

		T.it("Everybody, Look: all the way round, and it counts for the title", function()
			local a, b = pair(20)
			local c = arena:fighter("Gotham", 0, 20, a.Root.Position)
			awake(a)
			arena:cast(a, "EverybodyLook", b)
			arena:finish(a, 90)
			assert(b.State.hp < b.State.maxHp and c.State.hp < c.State.maxHp, "both of them")
			T.eq(deeds.EyeContact, 1)
		end)

		T.it("the whole board comes home at once, and nothing happens outside the ring", function()
			local a, b = pair(6)
			local far = arena:fighter("Gotham", 0, -32, a.Root.Position)
			awake(a)
			local before = b.State.hp
			arena:cast(a, "WholeBoard", b)
			arena:finish(a, 120)
			local taken = before - b.State.hp
			assert(taken > 4 and taken < 24, `{taken} damage`)
			T.eq(far.State.hp, far.State.maxHp)
		end)
	end)

	T.describe("live Tal: the forest", function()
		local function open(enemy: string?): (any, any, any)
			local a, b = pair(10, enemy)
			awake(a)
			arena:cast(a, "Domain", b)
			for _ = 1, 200 do
				if string.sub(a.Arena, 1, 6) == "Domain" and not scenes.isLocked(a) then
					break
				end
				arena:frames(6)
			end
			return a, b, arena:run(function()
				return arena:get("Fight.Domains").of(a)
			end)
		end
		local function untilLit(domain: any): any
			for _ = 1, 600 do
				if domain.Memory.State == "Open" then
					break
				end
				arena:frames(1)
			end
			T.eq(domain.Memory.State, "Open")
			return domain.Center
				* CFrame.Angles(0, domain.Memory.Angle, 0)
				* CFrame.new(0, 0, -DATA.Domain.Params.Path.Studs)
		end
		local function stand(fighter: any, at: any)
			arena:run(function()
				arena.fighters.place(fighter, at)
			end)
		end

		T.it("opens on everybody, costs something at once and ends by itself", function()
			for _, enemy in ENEMIES do
				local a, b = open(enemy)
				T.eq(a.Arena, b.Arena, enemy)
				assert(string.sub(a.Arena, 1, 6) == "Domain", `{enemy}: {a.Arena}`)
				if enemy ~= "Fischer" then
					assert(b.State.hp <= b.State.maxHp - 4, `{enemy}: it costs nothing`)
				end
			end
			local a, b = open()
			arena:frames(60 * 21)
			T.eq(a.Arena, "Town")
			T.eq(b.Arena, "Town")
		end)

		T.it("two and two are five, for both of them, and presents cost nothing", function()
			local a, b = open()
			arena:frames(60)
			local before = b.State.hp
			deal(a, b, { Damage = 4, Stun = 5 }, "M1_1")
			T.near(before - b.State.hp, 5, 0.01)
			before = a.State.hp
			deal(b, a, { Damage = 4, Stun = 5 }, "M1_1")
			T.near(before - a.State.hp, 5, 0.01)
			arena:frames(30)
			before = a.State.hp
			for _ = 1, 5 do
				throwOne(a)
			end
			assert(a.State.hp >= before, "it has cost him something")
		end)

		T.it("whoever stands in the light alone is out, and a little better", function()
			local a, b, domain = open()
			local spot = untilLit(domain)
			b.State.hp = 50
			stand(b, spot)
			arena:frames(80)
			T.eq(b.Arena, "Town")
			T.eq(b.State.hp, 50 + DATA.Domain.Params.Path.HealsOut)
			assert(not b.State.dead, "dead")
			arena:frames(120)
			T.eq(a.Arena, "Town", "nobody is left, and he is still in there")
			assert(flat(a, b) > 15, "they came out inside the cover")
		end)

		T.it("two in the light: nobody gets out", function()
			local a, b, domain = open()
			local spot = untilLit(domain)
			stand(a, spot * CFrame.new(1.5, 0, 0))
			stand(b, spot * CFrame.new(-1.5, 0, 0))
			arena:frames(100)
			T.eq(a.Arena, b.Arena)
			assert(string.sub(a.Arena, 1, 6) == "Domain", a.Arena)
		end)

		T.it("one of two gets out: the other stays, and so does the cover", function()
			local a, b = pair(10)
			local c = arena:fighter("Magnus", 8, -10, a.Root.Position)
			awake(a)
			arena:cast(a, "Domain", b)
			for _ = 1, 200 do
				if string.sub(a.Arena, 1, 6) == "Domain" and not scenes.isLocked(a) then
					break
				end
				arena:frames(6)
			end
			local domain = arena:run(function()
				return arena:get("Fight.Domains").of(a)
			end)
			T.eq(#domain.Inside, 2)
			stand(b, untilLit(domain))
			arena:frames(80)
			T.eq(b.Arena, "Town")
			T.eq(c.Arena, a.Arena)
			arena:frames(200)
			T.eq(domain.Memory.State, "Used", "there is no second path")
			assert(string.sub(a.Arena, 1, 6) == "Domain", a.Arena)
		end)

		T.it("he walks out himself, and whoever he leaves behind is lost", function()
			local a, b, domain = open()
			stand(a, untilLit(domain))
			local before = b.State.hp
			arena:frames(75)
			T.eq(before - b.State.hp, DATA.Domain.Params.Path.LeftBehind)
			arena:frames(60)
			T.eq(a.Arena, "Town")
			T.eq(b.Arena, "Town")
			T.eq(deeds.WideEnoughForOne, 1)
		end)
	end)

	T.describe("live Tal: broken off", function()
		T.it("every move can be broken off at any frame, and nothing stays behind", function()
			local ids = { "SmallPresent", "Hippo", "Vanish", "Stare", "ComeBack" }
			for _, id in { "QueenGoes", "HippoFamily", "NobodyThere", "EverybodyLook", "WholeBoard" } do
				table.insert(ids, id)
			end
			for _, moveId in ids do
				for _, frame in { 3, 11, 20, 34 } do
					local a, b = pair(5)
					awake(a)
					arena:cast(a, moveId, b)
					arena:frames(frame)
					deal(b, a, { Damage = 1, Down = 30, Launch = { Distance = 4, Height = 4 } }, "Trade", "Grab")
					arena:frames(70)
					arena:finish(a, 200)
					T.eq(a.Cast, nil, `{moveId} at {frame}`)
					assert(b.Root.Position.Y > -1 and a.Root.Position.Y > -1, `{moveId} at {frame}: under the floor`)
					arena:frames(120)
					T.eq(#lying(a), 0, `{moveId} at {frame}`)
				end
			end
		end)
		T.it("he leaves while his pieces fly, and they are gone with him", function()
			local a, b = pair(16)
			throwOne(a, b)
			arena:cast(a, "ComeBack", b)
			arena:frames(16)
			local before = b.State.hp
			arena:run(function()
				arena.fighters.remove(a)
			end)
			arena:frames(60)
			T.eq(b.State.hp, before)
		end)
		T.it("no script errors anywhere", function()
			clear()
			arena:frames(30)
			T.eq(table.concat(arena:errors(), "\n"), "")
		end)
	end)
end

-- The cow, the saddle, the milk, the hand and the meadow, on the real server code.
local roblox = require("@lune/roblox")
local Arena = require("./Arena")
local Data = require("../../src/shared/Characters/Anna")

local Vector3 = roblox.Vector3
local ENEMIES = require("../Roster").Ids
local MOVES = Data.Moves
local GAME = Data.Passive.Params
local SADDLE = MOVES.HopOn.Params

return function(T)
	local arena = Arena.new()
	local hits = arena:get("Fight.Hits")
	local events = arena:get("Events")
	local minions = arena:get("Fight.Minions")
	local cooldowns = arena.stage:module("server", "Fight.Moves")
	local saddle = arena:get("Characters.Anna.Saddle")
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

	local function pair(distance: number, enemy: string?, up: boolean?): (any, any)
		clear()
		local a = arena:fighter("Anna", 0, 0)
		local b = arena:fighter(enemy or "Gotham", 0, -distance, a.Root.Position)
		if up then
			arena:run(function()
				saddle.mount(a)
			end)
		end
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

	-- held: seconds the guard has been up. Longer ago than the parry window in any case.
	local function block(fighter: any, held: number)
		arena:run(function()
			fighter.Held.Block = true
			fighter.Guard.blocking = true
			fighter.Guard.blockStart = arena.fighters.time(fighter) - held
		end)
	end

	local function place(fighter: any, x: number, y: number, z: number)
		arena:run(function()
			local root = fighter.Root
			root.CFrame += Vector3.new(x, root.Position.Y + y, z) - root.Position
		end)
	end

	T.describe("live Anna: the cow", function()
		T.it("takes everybody along in a straight line and throws them at the end", function()
			for _, enemy in ENEMIES do
				local a, b = pair(16, enemy)
				local health = b.State.hp
				T.eq((arena:cast(a, "TheCow", b)), true)
				arena:frames(150)
				local far = a.Root.Position.Z - b.Root.Position.Z
				assert(far > 45, `{enemy} was only taken {far} studs`)
				local taken = health - b.State.hp
				assert(taken > 8 and taken < 15.5, `{enemy} lost {taken}`)
				assert(math.abs(b.Root.Position.X) < 3, "off the line")
			end
		end)
		T.it("a step aside is enough", function()
			local a, b = pair(16)
			local health = b.State.hp
			arena:cast(a, "TheCow", b)
			arena:frames(20)
			place(b, 6, 0, -16)
			arena:frames(120)
			T.eq(b.State.hp, health)
		end)
		T.it("a block stops it, and it stays where it was stopped", function()
			local a, b = pair(16)
			block(b, 0.5)
			local health = b.State.hp
			arena:cast(a, "TheCow", b)
			arena:frames(120)
			assert(health - b.State.hp < 3, `{health - b.State.hp} through a block`)
			assert(b.Root.Position.Z > -20, "and carried away")
		end)
		T.it("comes from behind her: whoever stands at her back is met too", function()
			local a, b = pair(16)
			place(b, 0, 0, 6)
			local health = b.State.hp
			arena:cast(a, "TheCow")
			arena:frames(120)
			assert(b.State.hp < health, "it passed through them")
		end)
	end)

	T.describe("live Anna: the saddle", function()
		T.it("up: other punches, another first skill, faster, wider, and no block", function()
			local a = pair(20)
			T.eq((arena:cast(a, "HopOn")), true)
			arena:finish(a, 60)
			T.eq(a.Style, "Riding")
			T.eq(a.Slots[1], "Headbutt")
			T.eq(a.Special, "HopOff")
			T.eq(
				arena:run(function()
					return arena:get("Body.Pace").of(a)
				end),
				SADDLE.Pace
			)
			arena:run(function()
				a.Held.Block = true
			end)
			arena:frames(10)
			T.eq(a.Guard.blocking, false)
		end)
		T.it("down: the cow goes on into whoever is in front, and they are open", function()
			local a, b = pair(10, nil, true)
			local health = b.State.hp
			T.eq((arena:cast(a, "HopOff", b)), true)
			arena:frames(45)
			T.eq(a.Style, nil)
			T.eq(a.Special, "HopOn")
			assert(b.State.hp < health, "it missed")
			assert(b.State.stunUntil > arena.fighters.time(b), "they aren't open")
		end)
		T.it("small blows don't trip her; a big one, or too many, throw her off", function()
			local a, b = pair(6, nil, true)
			local whole = a.State.hp
			deal(b, a, { Damage = 4, Down = 50, Launch = { Distance = 12, Height = 5 } }, "M1_4")
			T.near(whole - a.State.hp, 4 * SADDLE.Weight, 0.01, "what the cow takes of it")
			arena:frames(2)
			T.eq(a.Style, "Riding")
			T.eq(a.State.ragdollUntil <= arena.fighters.time(a), true, "she fell")
			arena:frames(40)
			deal(b, a, { Damage = 12, Stun = 20 }, "Fork")
			arena:frames(2)
			T.eq(a.Style, nil)
			T.eq(a.State.ragdollUntil > arena.fighters.time(a), true, "she kept standing")
			local ok, why = arena:cast(a, "HopOn")
			T.eq(ok, false, "straight up again")
			assert(why)
			a, b = pair(6, nil, true)
			for _ = 1, 8 do
				if a.Style then
					deal(b, a, { Damage = 5, Stun = 10 }, "M1_1")
					arena:frames(20)
				end
			end
			T.eq(a.Style, nil, "she can take any number of small ones")
		end)
		T.it("the headbutt goes far, through one small blow", function()
			local a, b = pair(18, nil, true)
			local health = b.State.hp
			arena:cast(a, "Headbutt", b)
			arena:frames(12)
			deal(b, a, { Damage = 3, Stun = 30 }, "M1_1")
			arena:frames(60)
			assert(b.State.hp < health - 8, "it missed")
		end)
		T.it("whoever takes hold of her takes her out of it", function()
			local a, b = pair(5, "Magnus", true)
			arena:run(function()
				local grabs = arena:get("Fight.Grabs")
				arena:get("Fight.Moves").start(b, "Moo" and b.Slots[1], b.Aim)
				if b.Cast then
					grabs.hold(b.Cast, a, roblox.CFrame.new(0, 0, -4))
				end
			end)
			arena:frames(3)
			T.eq(a.Style, nil)
		end)
	end)

	T.describe("live Anna: moo, knights, milk", function()
		T.it("a moo pushes back; a fresh block holds, a tired one breaks", function()
			local a, b = pair(6)
			arena:cast(a, "Moo", b)
			arena:frames(50)
			assert(b.Root.Position.Z < -13, "not pushed")
			a, b = pair(6)
			block(b, 0.35)
			arena:cast(a, "Moo", b)
			arena:frames(20)
			T.eq(b.Guard.blocking, true, "a fresh block broke")
			a, b = pair(6)
			block(b, 1.2)
			arena:cast(a, "Moo", b)
			arena:frames(20)
			T.eq(b.Guard.blocking, false, "a tired block held")
		end)
		T.it("the knights bring in whoever is beside her, not who is in front or in the air", function()
			for _, side in { -13, 13 } do
				local a, b = pair(14)
				place(b, side, 0, 0)
				local health = b.State.hp
				arena:cast(a, "TwoKnights")
				arena:finish(a, 100)
				assert(b.State.hp < health, `missed at {side}`)
				assert((b.Root.Position - a.Root.Position).Magnitude < 7, `left at {b.Root.Position}`)
				assert(b.State.stunUntil > arena.fighters.time(b) + 0.2, "and not open")
			end
			local a, b = pair(9)
			local health = b.State.hp
			arena:cast(a, "TwoKnights", b)
			arena:finish(a, 100)
			T.eq(b.State.hp, health, "in front of her")
			a, b = pair(9)
			place(b, 10, 0, 0)
			arena:cast(a, "TwoKnights")
			for _ = 1, 60 do
				arena:frames(1)
				place(b, 10, 4, 0)
			end
			T.eq(b.State.hp, health, "in the air")
		end)
		T.it("the bucket heals until somebody knocks it over, and then it is slippery", function()
			local a, b = pair(12)
			arena:run(function()
				hits.hurt(a, 40, "Test")
			end)
			local low = a.State.hp
			arena:cast(a, "MilkBreak")
			arena:frames(150)
			assert(a.State.hp > low + 3, `healed only {a.State.hp - low}`)
			T.eq(#arena:run(function()
				return minions.of(a)
			end), 1)
			place(b, 0, 0, -8)
			arena:cast(b, "M1_1", a)
			arena:frames(30)
			T.eq(#arena:run(function()
				return minions.of(a)
			end), 0, "it still stands")
			local health = b.State.hp
			arena:frames(20)
			T.eq(b.State.hp, health, "slipped while standing")
			place(b, 0, 0, -26)
			arena:run(function()
				local steer = arena:get("Body.Puppets").steer
				steer(b, Vector3.new(0, 0, 1))
			end)
			arena:frames(60)
			assert(b.State.hp < health, "ran over it")
			T.eq(deeds.SpiltMilk, 1)
		end)
	end)

	T.describe("live Anna: the hand", function()
		T.it("both heal if both stand still, for every enemy", function()
			for _, enemy in ENEMIES do
				local a, b = pair(5, enemy)
				arena:run(function()
					hits.hurt(a, 30, "Test")
					hits.hurt(b, 30, "Test")
				end)
				deal(a, b, { Damage = 2, Down = 30, Launch = { Distance = 3, Height = 2 } }, "M1_4")
				local ha, hb = a.State.hp, b.State.hp
				arena:frames(220)
				T.eq(a.State.hp, ha + GAME.Heal, `{enemy}: hers`)
				T.eq(b.State.hp, hb + GAME.Heal, `{enemy}: theirs`)
				T.eq(deeds.GoodGame, 1)
			end
		end)
		T.it("not if somebody hits instead", function()
			local a, b = pair(5)
			arena:run(function()
				hits.hurt(a, 30, "Test")
			end)
			deal(a, b, { Damage = 2, Down = 30, Launch = { Distance = 3, Height = 2 } }, "M1_4")
			arena:frames(60)
			deal(b, a, { Damage = 2, Stun = 20 }, "M1_1")
			local health = a.State.hp
			arena:frames(200)
			T.eq(a.State.hp, health)
		end)
	end)

	T.describe("live Anna: the herd", function()
		T.it("awake she stays in the saddle whatever hits her, and has the herd's skills", function()
			local a, b = pair(8)
			awake(a)
			T.eq(a.Style, "Riding")
			T.eq(a.Slots[1], "Stampede")
			T.eq(a.Special, "OverTheMoon")
			deal(b, a, { Damage = 14, Down = 40, Launch = { Distance = 8, Height = 5 } }, "Fork")
			arena:frames(100)
			T.eq(a.Style, "Riding")
			arena:run(function()
				arena:get("Fight.Awakenings").stop(a)
			end)
			T.eq(a.Style, "Riding")
			T.eq(a.Slots[1], "Headbutt")
		end)
		for _, move in { "Stampede", "HerdMoo", "MilkRound", "OverTheMoon" } do
			T.it(`{move} hits everybody`, function()
				for _, enemy in ENEMIES do
					local a, b = pair(12, enemy)
					awake(a)
					local health = b.State.hp
					T.eq((arena:cast(a, move, b)), true)
					arena:frames(170)
					assert(b.State.hp < health - 5, `{enemy}: {health - b.State.hp}`)
				end
			end)
		end
		T.it("four knights: the sides are caught, the diagonals are free", function()
			local a, b = pair(16)
			awake(a)
			local health = b.State.hp
			arena:cast(a, "FourKnights", b)
			arena:frames(120)
			assert(b.State.hp < health - 8, "missed straight ahead")
			a, b = pair(16)
			awake(a)
			place(b, 11, 0, -11)
			health = b.State.hp
			arena:cast(a, "FourKnights")
			arena:frames(120)
			T.eq(b.State.hp, health)
		end)
	end)

	T.describe("live Anna: the meadow", function()
		T.it("cows run where people stand, she is carried, and whoever leaves the lane is safe", function()
			local a, b = pair(12)
			awake(a)
			T.eq((arena:run(function()
				return arena:get("Fight.Awakenings").press(a)
			end)), true)
			arena:frames(75 + 9 * 60)
			local domains = arena:get("Fight.Domains")
			local domain = arena:run(function()
				return domains.of(a)
			end)
			assert(domain, "no domain")
			local health = b.State.hp
			arena:frames(60 * 4)
			assert(b.State.hp < health, "no cow hit them")
			arena:frames(60 * 20)
			T.eq(
				arena:run(function()
					return domains.of(a)
				end),
				nil
			)
		end)
		T.it("nothing went wrong on the way", function()
			T.eq(table.concat(arena:errors(), "\n"), "")
		end)
	end)
end

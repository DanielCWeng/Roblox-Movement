-- Polgar's own behaviours, passive, score sheet and domain rules, on the real server code.
local roblox = require("@lune/roblox")
local Arena = require("./Arena")

local Vector3, CFrame = roblox.Vector3, roblox.CFrame
local ENEMIES = { "Gotham", "Magnus", "Witty", "Fischer", "Niemann", "Hikaru", "Polgar", "Gukesh" }
local CORD = require("../../src/shared/Characters/Polgar").Moves.Hook.Params.Rope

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
		local a = arena:fighter("Polgar", 0, 0)
		local b = arena:fighter(enemy or "Magnus", 0, -distance, a.Root.Position)
		arena:frames(5)
		return a, b
	end

	local function awake(fighter: any)
		arena:run(function()
			arena:get("Fight.Awakenings").give(fighter)
		end)
	end

	local function deal(from: any, to: any, hit: any, moveId: string): string
		return arena:run(function()
			return hits.deal(from, to, hit, { MoveId = moveId })
		end)
	end

	local function flat(a: any, b: any): number
		local way = a.Root.Position - b.Root.Position
		return Vector3.new(way.X, 0, way.Z).Magnitude
	end

	-- Guard up since long ago, so that it is no parry.
	local function block(fighter: any)
		arena:run(function()
			fighter.Held.Block = true
			fighter.Guard.blocking = true
			fighter.Guard.blockStart = -10
		end)
	end

	-- A plain wall in the arena, gone with the returned function.
	local function wall(at: any, size: any): () -> ()
		local part = arena:run(function()
			local new = arena.server.globals.Instance.new("Part")
			new.Anchored, new.CanCollide, new.Size, new.CFrame = true, true, size, CFrame.new(at)
			new.Parent = arena.stage:module("server", "Fight.Fighters") and arena.server:service("Workspace")
			return new
		end)
		return function()
			arena:run(function()
				part:Destroy()
			end)
		end
	end

	-- Throws the cord of this move at a place. hold: the button stays down.
	local function throw(fighter: any, moveId: string, point: any, hold: boolean, target: any?): (boolean, string?)
		return arena:run(function()
			fighter.Held.Skill3 = hold
			local look = Vector3.new(point.X, fighter.Root.Position.Y, point.Z) - fighter.Root.Position
			fighter.Aim = { Look = look.Unit, Point = point, Move = look.Unit, Locked = false, Target = target }
			return arena.moves.start(fighter, moveId, fighter.Aim)
		end)
	end

	local function letGo(fighter: any)
		arena:run(function()
			fighter.Held.Skill3 = false
		end)
	end

	T.describe("live Polgar: normal moves", function()
		T.it("No Quiet Moves reaches them from 28 studs with both cuts", function()
			for _, distance in { 5, 15, 28 } do
				local a, b = pair(distance)
				local full = b.State.hp
				T.eq((arena:cast(a, "NoQuietMoves", b)), true)
				arena:finish(a, 120)
				assert(b.State.hp < full - 9, `from {distance}: {full - b.State.hp} damage`)
			end
		end)

		T.it("Wall Breaker goes through a block and throws", function()
			for _, enemy in ENEMIES do
				local a, b = pair(20, enemy)
				local full = b.State.hp
				block(b)
				arena:cast(a, "WallBreaker", b)
				arena:finish(a, 160)
				assert(b.State.hp < full - 7, `{enemy}: {full - b.State.hp} damage`)
			end
		end)

		T.it("Hook, tapped at somebody, ends at them with a blow", function()
			for _, distance in { 8, 25, 42 } do
				local a, b = pair(distance)
				local full = b.State.hp
				arena:cast(a, "Hook", b)
				arena:frames(12)
				T.eq(a.Cast and a.Cast.MoveId, "HookZip", `from {distance}`)
				arena:finish(a, 120)
				T.near(b.State.hp, full - 8, 1.2, `from {distance}`)
				assert(flat(a, b) < 7.5, `from {distance} she is {flat(a, b)} away`)
			end
		end)

		T.it("Mind Game: who blocks has her behind them, and the block doesn't help", function()
			for _, enemy in ENEMIES do
				local a, b = pair(18, enemy)
				local full = b.State.hp
				arena:cast(a, "MindGame", b)
				arena:frames(8)
				block(b)
				arena:frames(8)
				assert(a.Root.Position.Z < b.Root.Position.Z, `{enemy}: she is at {a.Root.Position.Z}`)
				arena:finish(a, 120)
				assert(b.State.hp < full - 10, `{enemy}: {full - b.State.hp} damage`)
			end
		end)

		T.it("Mind Game: who stands still is safe, and she is open", function()
			local a, b = pair(12)
			local full = b.State.hp
			arena:cast(a, "MindGame", b)
			local frames = arena:finish(a, 120)
			T.eq(b.State.hp, full)
			assert(frames >= 50, `free again after {frames} frames`)
		end)

		T.it("Off with the Crown takes seven more from behind, once", function()
			local a, b = pair(4)
			local full = b.State.hp
			arena:cast(a, "CrownOff", b)
			arena:finish(a, 120)
			local front = full - b.State.hp
			clear()
			a = arena:fighter("Polgar", 0, 0)
			b = arena:fighter("Magnus", 0, -4, Vector3.new(0, 0, -40))
			arena:frames(5)
			full = b.State.hp
			arena:cast(a, "CrownOff", b)
			arena:finish(a, 120)
			T.near(full - b.State.hp, front + 7, 0.6)
		end)

		T.it("out of the air she comes down where she looks", function()
			local a, b = pair(14)
			local full = b.State.hp
			arena:run(function()
				a.Root.CFrame += Vector3.new(0, 14, 0)
			end)
			arena:cast(a, "CrownFall", b)
			arena:finish(a, 120)
			assert(b.State.hp < full - 8, `{full - b.State.hp} damage, {flat(a, b)} studs away`)
			assert(a.Root.Position.Y < 4, "she is on the ground")
		end)
	end)

	T.describe("live Polgar: on the cord", function()
		T.it("held at a wall she swings, let go she flies on, and the button is ready again", function()
			local a = pair(80)
			local gone = wall(Vector3.new(0, 34, -34), Vector3.new(20, 4, 4))
			throw(a, "Hook", Vector3.new(0, 33, -32), true)
			arena:frames(14)
			T.eq(a.Cast and a.Cast.MoveId, "HookSwing")
			arena:frames(38)
			letGo(a)
			arena:frames(2)
			T.eq(a.Cast, nil)
			local speed = a.Root.AssemblyLinearVelocity
			assert(-speed.Z > 30, `she leaves with {-speed.Z} studs per second`)
			T.eq((throw(a, "Hook", Vector3.new(0, 33, -32), false)), true, "ready in the air")
			gone()
		end)

		T.it("a miss costs less than a hit", function()
			local a = pair(150)
			throw(a, "Hook", Vector3.new(0, 90, -200), true)
			arena:finish(a, 120)
			T.eq(select(2, throw(a, "Hook", Vector3.new(0, 90, -200), true)), "Cooldown")
			arena:frames(60 * 5)
			T.eq((throw(a, "Hook", Vector3.new(0, 90, -200), true)), true)
		end)

		T.it("a hit breaks it, and so does time", function()
			local a, b = pair(80)
			local gone = wall(Vector3.new(0, 34, -34), Vector3.new(20, 4, 4))
			throw(a, "Hook", Vector3.new(0, 33, -32), true)
			arena:frames(30)
			deal(b, a, { Damage = 5, Stun = 20 }, "M1_1")
			T.eq(a.Cast, nil)
			a = pair(80)
			throw(a, "Hook", Vector3.new(0, 33, -32), true)
			arena:frames(10 + 150 + 3)
			T.eq(a.Cast, nil, "two and a half seconds are enough")
			gone()
		end)

		T.it("not through walls, not on people, not on what nobody sees, not too far", function()
			local grips = arena:get("Shared.Grips")
			local a, b = pair(20)
			local from = a.Root.Position
			local function holds(at: any): boolean
				return arena:run(function()
					return grips.check(from, at, CORD, a.Arena, 0)
				end)
			end
			local gone = wall(Vector3.new(0, 34, -34), Vector3.new(20, 4, 4))
			T.eq(holds(Vector3.new(0, 32.1, -32.1)), true)
			T.eq(holds(Vector3.new(0, 36.2, -36.2)), false, "the far side")
			T.eq(holds(Vector3.new(0, 20, -20)), false, "thin air")
			T.eq(holds(b.Root.Position), false, "somebody")
			gone()
			gone = wall(Vector3.new(0, 60, -60), Vector3.new(20, 4, 4))
			T.eq(holds(Vector3.new(0, 58, -58)), false, "too far")
			gone()
		end)

		T.it("she stops at a wall in her way", function()
			local a = pair(80)
			local gone = wall(Vector3.new(0, 40, -20), Vector3.new(20, 4, 4))
			local stop = wall(Vector3.new(0, 15, -26), Vector3.new(40, 30, 2))
			throw(a, "Hook", Vector3.new(0, 38, -18.1), true)
			for _ = 1, 150 do
				arena:frames(1)
				assert(a.Root.Position.Z > -25.2, `she is in the wall: {a.Root.Position.Z}`)
			end
			gone()
			stop()
		end)
	end)

	T.describe("live Polgar: Giant Slayer", function()
		T.it("hits harder whoever has more left, and never less", function()
			local a, b = pair(5)
			local hit = { Damage = 10, Stun = 10 }
			local full = b.State.hp
			arena:run(function()
				a.State.hp = full
			end)
			deal(a, b, hit, "CrownOff")
			T.near(full - b.State.hp, 10, 0.01)
			local before = b.State.hp
			arena:run(function()
				a.State.hp = before - 25
			end)
			arena:frames(60)
			deal(a, b, hit, "CrownOff")
			T.near(before - b.State.hp, 11, 0.05)
		end)
	end)

	T.describe("live Polgar: awakened", function()
		T.it("every hit is written down, and the sheet is gone with the awakening", function()
			local a, b = pair(5)
			awake(a)
			T.eq(a.Model:GetAttribute("Rounds"), 0)
			deal(a, b, { Damage = 3, Stun = 10 }, "M1_1")
			T.eq(a.Model:GetAttribute("Rounds"), 0.5)
			deal(a, b, { Damage = 12, Stun = 10 }, "CrownsOff")
			T.eq(a.Model:GetAttribute("Rounds"), 1.5)
			arena:run(function()
				a.Kit.Calmed(a)
			end)
			T.eq(a.Model:GetAttribute("Rounds"), nil)
		end)

		T.it("at twelve and a half the next big one is a scene, whether it kills or not", function()
			for _, kills in { false, true } do
				local a, b = pair(5)
				awake(a)
				arena:run(function()
					-- Full health, so that nothing grows back while the scene runs.
					b.State.hp = if kills then 20 else b.State.maxHp
					a.Memory.Rounds = 12.5
				end)
				local before = b.State.hp
				arena:cast(a, "CrownsOff", b)
				arena:frames(20)
				T.eq(scenes.isLocked(b), true, `kills: {kills}`)
				for _ = 1, 100 do
					if not scenes.isLocked(b) then
						break
					end
					arena:frames(6)
				end
				arena:frames(5)
				if not kills then
					local taken = before - b.State.hp
					assert(taken >= 37 and taken < 48, `{taken} damage`)
				else
					T.eq(b.State.dead, true)
				end
				T.eq(a.Memory.Rounds or 0, 0, "a new sheet")
				T.eq(deeds.GoldByHalf, 1)
			end
		end)

		T.it("Thirteen Rounds hits six times", function()
			local a, b = pair(24)
			local full = b.State.hp
			awake(a)
			arena:cast(a, "ThirteenRounds", b)
			arena:finish(a, 160)
			local taken = full - b.State.hp
			assert(taken > 17 and taken < 23, `{taken} damage`)
			T.eq(a.Model:GetAttribute("Rounds"), 3.5)
		end)

		T.it("The Whole Street, tapped, fetches four", function()
			local a, b = pair(20)
			local others = { b }
			for i = 1, 4 do
				table.insert(others, arena:fighter("Gotham", (i - 2.5) * 7, -26, a.Root.Position))
			end
			awake(a)
			local full = {}
			for i, one in others do
				full[i] = one.State.hp
			end
			arena:cast(a, "WholeStreet", b)
			arena:finish(a, 200)
			local came = 0
			for i, one in others do
				if one.State.hp < full[i] then
					came += 1
				end
			end
			T.eq(came, 4)
		end)

		T.it("Everything Is a Threat only takes who moves", function()
			local a, b = pair(10)
			local c = arena:fighter("Gotham", 8, -8, a.Root.Position)
			awake(a)
			local still, moving = b.State.hp, c.State.hp
			arena:cast(a, "WebOfThreats", b)
			arena:frames(20)
			arena:run(function()
				c.Aim.Move = Vector3.new(0, 0, 1)
			end)
			arena:finish(a, 200)
			T.eq(b.State.hp, still)
			assert(c.State.hp < moving - 15, `{moving - c.State.hp} damage`)
		end)

		T.it("No Wall Holds ends in a blow all around", function()
			local a, b = pair(66)
			local full = b.State.hp
			awake(a)
			arena:cast(a, "EveryWall", nil)
			arena:finish(a, 200)
			assert(b.State.hp < full, "nobody near the end of it is safe")
		end)
	end)

	T.describe("live Polgar: the Hall of Kings", function()
		-- Opens the domain on the other one and waits until everybody can move.
		local function open(enemy: string?): (any, any)
			local a, b = pair(10, enemy)
			awake(a)
			arena:cast(a, "Domain", b)
			for _ = 1, 200 do
				if a.Model:GetAttribute("KingsFallen") and not scenes.isLocked(a) then
					break
				end
				arena:frames(6)
			end
			for _ = 1, 100 do
				if arena:run(function()
					return arena.moves.canAct(b)
				end) then
					break
				end
				arena:frames(1)
			end
			arena:frames(20) -- nobody can be hurt in the first moment after a scene
			return a, b
		end

		T.it("opens with the first king down, against everybody", function()
			for _, enemy in ENEMIES do
				local a = open(enemy)
				T.eq(a.Model:GetAttribute("KingsFallen"), 1, enemy)
				T.eq(a.Model:GetAttribute("FreeSwings"), true, enemy)
			end
		end)

		T.it("each hit fells one, not faster than the rule, and the last one ends it", function()
			local a, b = open()
			local hit = { Damage = 1, Stun = 4 }
			deal(a, b, hit, "M1_1")
			T.eq(a.Model:GetAttribute("KingsFallen"), 2)
			deal(a, b, hit, "M1_1")
			T.eq(a.Model:GetAttribute("KingsFallen"), 2, "two at once")
			for _ = 1, 5 do
				arena:frames(55)
				deal(a, b, hit, "M1_1")
			end
			T.eq(a.Model:GetAttribute("KingsFallen"), 7)
			local before = b.State.hp
			arena:frames(80)
			assert(b.State.hp <= before - 8, "the last one falls on them")
			for _ = 1, 60 do
				if b.Arena == "Town" then
					break
				end
				arena:frames(10)
			end
			T.eq(b.Arena, "Town")
			T.eq(a.Model:GetAttribute("KingsFallen"), nil)
			T.eq(a.Model:GetAttribute("FreeSwings"), nil)
		end)

		T.it("a parry puts one back", function()
			local a, b = open()
			deal(a, b, { Damage = 1, Stun = 4 }, "M1_1")
			T.eq(a.Model:GetAttribute("KingsFallen"), 2)
			arena:frames(60)
			arena:run(function()
				b.Held.Block = true
				b.Guard.blocking = true
				b.Guard.blockStart = arena.fighters.time(b)
				b.Guard.parryEligible = true
			end)
			local outcome = deal(a, b, { Damage = 5, Stun = 4 }, "CrownOff")
			if outcome == "Parried" then
				T.eq(a.Model:GetAttribute("KingsFallen"), 1)
			else
				error(`the block was {outcome}`)
			end
		end)

		T.it("a cord catches on every crown that stands", function()
			local a = open()
			local grips = arena:get("Shared.Grips")
			local crowns = arena:run(function()
				return grips.tagged(a.Arena)
			end)
			T.eq(#crowns, 6)
			throw(a, "WholeStreet", crowns[#crowns].Position, true) -- the hook of her awakening
			arena:frames(16)
			T.eq(a.Cast and a.Cast.MoveId, "HookSwing")
			letGo(a)
		end)
	end)

	T.describe("live Polgar: broken off", function()
		T.it("every move can be broken off at any frame, and nothing stays behind", function()
			for _, moveId in
				{
					"NoQuietMoves",
					"WallBreaker",
					"Hook",
					"MindGame",
					"CrownOff",
					"ThirteenRounds",
					"WholeStreet",
					"WebOfThreats",
				}
			do
				for _, frame in { 3, 12, 20, 30 } do
					local a, b = pair(5)
					awake(a)
					arena:cast(a, moveId, b)
					arena:frames(frame)
					deal(b, a, { Damage = 1, Down = 30, Launch = { Distance = 4, Height = 4 } }, "Squeeze")
					arena:frames(70)
					arena:finish(a, 90) -- Thirteen Rounds can't be broken off from 16 on: it runs to its end
					T.eq(a.Cast, nil, `{moveId} at {frame}`)
					assert(b.Root.Position.Y > -1 and a.Root.Position.Y > -1, `{moveId} at {frame}: under the floor`)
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

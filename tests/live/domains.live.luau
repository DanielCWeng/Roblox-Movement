-- Domains, the clash, the Double King Walk and Fischer's way in, on the real server code.
local roblox = require("@lune/roblox")

local Arena = require("./Arena")
local Cast = require("../../tools/viewer/lib/Cast")

return function(T)
	local arena = Arena.new()
	local domains = arena:get("Fight.Domains")
	local interiors = arena:get("Fight.Interiors")
	local scenes = arena:get("Fight.Scenes")

	local function clear()
		for _, fighter in table.clone(arena.fighters.all()) do
			arena:run(function()
				arena.fighters.remove(fighter)
			end)
		end
		arena:frames(90)
	end

	local function awake(fighter: any)
		arena:run(function()
			arena:get("Fight.Awakenings").give(fighter)
		end)
	end

	-- Seconds until the condition holds; an error if it never does.
	local function untilTrue(what: string, most: number, holds: () -> boolean): number
		for i = 0, most * 10 do
			if holds() then
				return i / 10
			end
			arena.stage:advance(0.1)
		end
		error(what .. " never happened", 2)
	end

	T.describe("live domains", function()
		T.it("takes everybody in the ring along, runs its time and brings them back", function()
			clear()
			local owner = arena:fighter("Gotham", 0, 0)
			local near = arena:fighter("Magnus", 0, -10)
			local second = arena:fighter("Witty", 12, -12)
			local far = arena:fighter("Hikaru", 0, -70)
			awake(owner)
			T.eq(arena:cast(owner, "Domain", near), true)
			arena:frames(60)
			T.eq(owner.Arena, "Town", "still winding up")
			arena:frames(20)
			T.eq(scenes.isLocked(near), true, "victim locked")
			T.eq(scenes.isLocked(far), false, "somebody far away")
			untilTrue("the way in", 6, function()
				return owner.Arena == "Domain1"
			end)
			T.eq(near.Arena, "Domain1")
			T.eq(second.Arena, "Domain1")
			T.eq(far.Arena, "Town")
			T.near((owner.Root.Position - near.Root.Position).Magnitude, 16, 0.5, "16 studs apart")
			T.near((owner.Root.Position - second.Root.Position).Magnitude, 16, 0.5, "the other one too")
			untilTrue("moving again", 8, function()
				return not scenes.isLocked(near) and not scenes.isLocked(owner)
			end)
			local domain = domains.of(near)
			assert(domain, "no domain")
			local took = untilTrue("the end", 30, function()
				return owner.Arena == "Town"
			end)
			assert(took > 17 and took < 22, `it ran {took} s`)
			T.eq(near.Arena, "Town")
			T.near(near.Root.Position.Z, -10, 1, "back where he was")
			T.eq(domains.of(near), nil)
		end)

		T.it("a hit during the gesture breaks it off and frees the room", function()
			clear()
			local owner = arena:fighter("Gotham", 0, 0)
			local other = arena:fighter("Magnus", 0, -5, owner.Root.Position)
			awake(owner)
			arena:cast(owner, "Domain", other)
			arena:frames(30)
			arena:run(function()
				arena:get("Fight.Hits").deal(other, owner, { Damage = 3, Stun = 20 }, { MoveId = "M1_1" })
			end)
			arena:frames(120)
			T.eq(owner.Arena, "Town")
			T.eq(owner.Cast, nil)
			T.eq(owner.Eval.domainsOpened, 0)
			local room = arena:run(function()
				local got = interiors.open()
				interiors.close(got)
				return got.Slot
			end)
			T.eq(room, 1, "the first room is free again")
		end)

		T.it("the owner leaves in the middle of the scene: everybody is free again", function()
			clear()
			local owner = arena:fighter("Gotham", 0, 0)
			local victim = arena:fighter("Magnus", 0, -10)
			awake(owner)
			arena:cast(owner, "Domain", victim)
			untilTrue("the way in", 6, function()
				return victim.Arena == "Domain1"
			end)
			arena:run(function()
				arena.fighters.remove(owner)
			end)
			arena:frames(60)
			T.eq(victim.Arena, "Town")
			T.eq(scenes.isLocked(victim), false)
			T.eq(victim.State.hp, victim.State.maxHp)
		end)

		T.it("people outside can break the shell", function()
			clear()
			local owner = arena:fighter("Gotham", 0, 0)
			local victim = arena:fighter("Magnus", 0, -10)
			local friend = arena:fighter("Witty", 0, 60)
			awake(owner)
			arena:cast(owner, "Domain", victim)
			untilTrue("a live domain", 12, function()
				local domain = domains.of(victim)
				return domain ~= nil and not scenes.isLocked(victim)
			end)
			arena:run(function()
				for thing in arena:get("Fight.Things").all() do
					thing.Struck(friend, 120, friend.Root.Position)
				end
			end)
			arena:frames(60)
			T.eq(victim.Arena, "Town")
		end)

		T.it("two gestures at once are a clash, and the winner's domain follows", function()
			clear()
			local a = arena:fighter("Gotham", 0, 0)
			local b = arena:fighter("Magnus", 0, -12, a.Root.Position)
			awake(a)
			awake(b)
			arena:cast(a, "Domain", b)
			arena:frames(20)
			arena:cast(b, "Domain", a)
			untilTrue("the clash", 10, function()
				return a.Arena == "Domain1" and b.Arena == "Domain1" and not scenes.isLocked(a)
			end)
			arena:frames(30)
			local ok, why = arena:cast(a, "KnightFork", b)
			T.eq(ok, false)
			T.eq(why, "FistsOnly")
			for _ = 1, 16 do
				arena:run(function()
					arena:get("Fight.Hits").deal(a, b, { Damage = 4, Stun = 10 }, { MoveId = "M1_1" })
				end)
				arena:frames(12)
			end
			untilTrue("the winner's domain", 6, function()
				local domain = domains.of(b)
				return domain ~= nil and domain.Owner == a and not scenes.isLocked(b)
			end)
			untilTrue("the end", 30, function()
				return a.Arena == "Town" and b.Arena == "Town"
			end)
			assert(not b.State.dead, "nobody dies of a clash")
		end)

		T.it("a domain opened inside another breaks it: a clash, then everybody is back on the map", function()
			clear()
			local a = arena:fighter("Gotham", 0, 0)
			local b = arena:fighter("Gotham", 0, -12, a.Root.Position)
			local third = arena:fighter("Witty", 12, -12)
			awake(a)
			awake(b)
			arena:cast(a, "Domain", b)
			untilTrue("the first domain", 12, function()
				local domain = domains.of(b)
				return domain ~= nil and domain.Owner == a and not scenes.isLocked(b) and not scenes.isLocked(a)
			end)
			local ok, why = arena:cast(b, "Domain", a)
			T.eq(ok, true, tostring(why))
			untilTrue("the clash", 12, function()
				return arena:get("Fight.Clash").of(a)
					and a.Arena == b.Arena
					and a.Arena ~= "Town"
					and not scenes.isLocked(b)
			end)
			T.eq(third.Arena, "Town", "the third one is out of it")
			T.eq(domains.of(b), nil, "still a guest of the first")
			arena:frames(30) -- until it runs
			local from = b.Root.Position
			for _ = 1, 16 do
				arena:run(function()
					arena:get("Fight.Hits").deal(b, a, { Damage = 1, Stun = 10 }, { MoveId = "M1_1" })
				end)
				arena:frames(12)
			end
			T.near((b.Root.Position - from).Magnitude, 0, 20, "torn between two rooms")
			untilTrue("the winner's domain", 6, function()
				local domain = domains.of(a)
				return domain ~= nil and domain.Owner == b and not scenes.isLocked(a)
			end)
			untilTrue("the end", 30, function()
				return a.Arena == "Town" and b.Arena == "Town"
			end)
			arena:frames(30)
			T.near(b.Root.Position.Z, -12, 6, "back where he was")
			T.near(b.Root.Position.Y, 3, 1.5, "on the map")
			for slot = 1, 4 do
				local room = arena:run(function()
					return interiors.open()
				end)
				assert(room, `room {slot} is still taken`)
				arena.keep = arena.keep or {}
				table.insert(arena.keep, room)
			end
			arena:run(function()
				for _, room in arena.keep do
					interiors.close(room)
				end
			end)
		end)

		T.it("a clash without a winner is adjourned", function()
			clear()
			local a = arena:fighter("Gotham", 0, 0)
			local b = arena:fighter("Magnus", 0, -12, a.Root.Position)
			awake(a)
			awake(b)
			arena:cast(a, "Domain", b)
			arena:cast(b, "Domain", a)
			untilTrue("the clash", 10, function()
				return a.Arena == "Domain1"
			end)
			untilTrue("the end", 25, function()
				return a.Arena == "Town" and b.Arena == "Town"
			end)
			T.eq(scenes.isLocked(a), false)
		end)

		T.it("Fischer walks in through the shell, and nothing of it works on him", function()
			clear()
			local owner = arena:fighter("Gotham", 0, 0)
			local victim = arena:fighter("Magnus", 0, -10)
			local fischer = arena:fighter("Fischer", 0, 60)
			awake(owner)
			arena:cast(owner, "Domain", victim)
			untilTrue("a live domain", 12, function()
				return domains.of(victim) ~= nil and not scenes.isLocked(victim)
			end)
			arena:run(function()
				arena.fighters.place(
					fischer,
					fischer.Root.CFrame - fischer.Root.Position + fischer.Root.Position * 0.32
				)
				fischer.Aim.Move = (owner.Root.Position * 0 - fischer.Root.Position).Unit
			end)
			arena:frames(20)
			T.eq(fischer.Arena, "Domain1")
			T.eq(domains.of(fischer):Affects(fischer), 0)
		end)

		T.it("the other one gets away: whoever opened it is back in the light of the street at once", function()
			clear()
			local watcher = arena.stage:player()
			local lighting = watcher.client:service("Lighting")
			local screen, rooms = arena.stage:module(watcher, "ScenePlayer"), arena.stage:module(watcher, "Interior")
			for _, id in { "Gotham", "Magnus", "Hikaru" } do -- by day and by night
				local owner = Cast.find(arena.stage):become(watcher, id, roblox.CFrame.new(0, 0, 0))
				local other = arena:fighter("Witty", 0, -8, owner.Root.Position)
				arena:frames(60)
				local before = lighting.ClockTime
				awake(owner)
				arena:frames(10)
				T.eq(arena:cast(owner, "Domain", other), true, id)
				untilTrue(`{id}'s gesture`, 2, screen.isPlaying)
				arena:run(function()
					arena.fighters.remove(other)
				end)
				untilTrue(`the end of {id}'s gesture`, 4, function()
					return not screen.isPlaying()
				end)
				arena:frames(6)
				T.eq(lighting.ClockTime, before, `{id}: the time of day`)
				T.eq(#rooms.standing(), 0, `{id}: rooms on the screen`)
			end
			clear()
		end)

		T.it("nothing went wrong on the way", function()
			T.eq(table.concat(arena:errors(), "\n"), "")
		end)
	end)
end

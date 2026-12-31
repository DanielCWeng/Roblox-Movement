-- Wild Card's own behaviours, cards, show and awakening, on the real server code.
local roblox = require("@lune/roblox")
local Arena = require("./Arena")

local Vector3, CFrame = roblox.Vector3, roblox.CFrame

local FULL_SCENE = 400 -- frames: longer than any scene of his

return function(T)
	local arena = Arena.new()
	local hits = arena:get("Fight.Hits")
	local fighters = arena.fighters
	local globals = arena.server.globals
	local events = arena:get("Events")
	local PAYS = arena:get("Shared.Characters").get("Niemann").Awakening.Params

	local deeds: { any } = {}
	events.Deed:Connect(function(fighter, id, count, key)
		table.insert(deeds, { Fighter = fighter, Id = id, Count = count, Key = key })
	end)
	local function deed(id: string): any
		for _, one in deeds do
			if one.Id == id then
				return one
			end
		end
		return nil
	end

	local function clear()
		for _, fighter in table.clone(arena.fighters.all()) do
			arena:run(function()
				arena.fighters.remove(fighter)
			end)
		end
		table.clear(deeds)
	end

	-- With a card that changes no number that is measured here.
	local function card(fighter: any, id: string)
		arena:run(function()
			arena:get("Niemann.Cards").give(fighter, id)
		end)
	end

	local function pair(distance: number, other: string?): (any, any)
		clear()
		local a = arena:fighter("Niemann", 0, 0)
		local b = arena:fighter(other or "Magnus", 0, -distance, a.Root.Position)
		card(a, "Entrance")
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

	local function wall(at: any, size: any): any
		return arena:run(function()
			local part = globals.Instance.new("Part")
			part.Anchored, part.Size, part.CFrame = true, size, CFrame.new(at)
			part.Parent = globals.workspace
			return part
		end)
	end

	local function isDown(fighter: any): boolean
		return fighter.State.ragdollUntil > fighters.time(fighter)
	end

	-- Runs until something is true. Fails if that takes longer than it may.
	local function untilTrue(what: string, most: number, test: () -> any): number
		for frame = 1, most do
			if test() then
				return frame
			end
			arena:frames(1)
		end
		error(`{what}: not within {most} frames`, 2)
	end

	T.describe("live Wild Card: skills", function()
		T.it("the pawn stuns from far and knocks down up close", function()
			local a, b = pair(25)
			local full = b.State.hp
			arena:cast(a, "FlickedPawn", b)
			arena:frames(32)
			T.near(b.State.hp, full - 9, 0.1)
			T.eq(isDown(b), false)
			a, b = pair(6)
			arena:cast(a, "FlickedPawn", b)
			arena:frames(24)
			T.near(b.State.hp, full - 9, 0.1)
			T.eq(isDown(b), true)
		end)

		T.it("off a wall it does more, and a far way round is no close hit", function()
			local a, b = pair(8)
			local full = b.State.hp
			-- He looks to the right at a wall that stands at an angle; behind it nothing, beside it Magnus.
			local block = wall(Vector3.new(15, 5, 0), Vector3.new(1, 20, 60))
			arena:run(function()
				arena.fighters.place(b, CFrame.new(0, 0, -20))
			end)
			arena:frames(5)
			-- Aimed at where the mirror image of the target would be.
			arena:run(function()
				local from = a.Root.Position
				local image = Vector3.new(29, b.Root.Position.Y, -20)
				a.Aim = {
					Look = (image - from).Unit,
					Point = image,
					Move = Vector3.zero,
					Locked = true,
					Target = nil,
				}
				arena.moves.start(a, "FlickedPawn", a.Aim)
			end)
			arena:frames(45)
			block:Destroy()
			T.near(b.State.hp, full - 10.5, 0.2, "one bounce")
		end)

		T.it("Folding Boards shut on somebody and the next punch is the third", function()
			local a, b = pair(20)
			local full = b.State.hp
			arena:cast(a, "FoldingBoards", b)
			arena:frames(30)
			T.near(b.State.hp, full - 9, 0.1)
			T.eq(a.Memory.Boards, nil, "nothing stays behind")
			arena:finish(a, 60)
			T.eq(
				arena:run(function()
					return arena.moves.onButton(a, "M1")
				end),
				"M1_3"
			)
		end)

		T.it("missed they stand for seven seconds, are solid, and can be broken", function()
			local a, b = pair(60)
			arena:cast(a, "FoldingBoards")
			arena:frames(40)
			T.truthy(a.Memory.Boards, "they stand")
			local parts = a.Memory.Boards.Parts
			T.eq(#parts, 2)
			T.truthy(parts[1].CanCollide)
			arena:frames(60 * 7)
			T.eq(a.Memory.Boards, nil, "gone")
			T.eq(parts[1].Parent, nil)
			a, b = pair(12)
			arena:run(function()
				a.Aim.Look = Vector3.new(0, 0, 1)
				fighters.place(a, CFrame.lookAt(Vector3.zero, Vector3.new(0, 0, 1)))
			end)
			arena:cast(a, "FoldingBoards")
			arena:frames(40)
			local standing = a.Memory.Boards
			T.truthy(standing)
			for _ = 1, 9 do
				for thing in arena:get("Fight.Things").all() do
					arena:run(function()
						thing.Struck(b, 3, thing.At.Position)
					end)
				end
			end
			T.eq(a.Memory.Boards, nil, "25 health are 9 punches")
		end)

		T.it("his pawn bounces off his boards", function()
			local a, b = pair(12)
			arena:run(function()
				fighters.place(b, CFrame.new(40, 0, 40))
			end)
			arena:cast(a, "FoldingBoards")
			arena:finish(a, 90)
			local standing = a.Memory.Boards
			T.truthy(standing)
			-- Somebody beside him, whom only a pawn that comes back can reach.
			local full = b.State.hp
			arena:run(function()
				local half = standing.Parts[2].CFrame
				local at = half.Position
				local look = (Vector3.new(at.X, a.Root.Position.Y, at.Z) - a.Root.Position).Unit
				local normal = half.LookVector
				local back = look - normal * 2 * look:Dot(normal)
				local spot = at + back * 12
				fighters.place(b, CFrame.new(spot.X, 0, spot.Z))
				a.Aim = { Look = look, Point = at, Move = Vector3.zero, Locked = true, Target = nil }
				arena.moves.start(a, "FlickedPawn", a.Aim)
			end)
			arena:frames(60)
			T.near(b.State.hp, full - 10.5, 0.1, "one bounce")
			T.eq(standing.Minion.Health, 25, "his own pawn doesn't hurt them")
		end)

		T.it("he jumps at his boards and flies back", function()
			local a = pair(60)
			arena:cast(a, "FoldingBoards")
			arena:finish(a, 90)
			local at = a.Memory.Boards.At
			arena:run(function()
				fighters.place(a, at * CFrame.new(0, 3, 2) * CFrame.Angles(0, 0, 0))
				a.Aim.Move = Vector3.zero
			end)
			arena:frames(40)
			local seen = at:PointToObjectSpace(a.Root.Position)
			T.truthy(seen.Z > 10, `{seen.Z} studs away from them`)
		end)

		T.it("the tap does nothing, the blow comes later and wherever they are", function()
			local a, b = pair(5)
			local full = b.State.hp
			arena:cast(a, "SpeaksForItself", b)
			arena:frames(26)
			T.eq(b.State.hp, full, "nothing happens")
			T.eq(b.Cast, nil)
			arena:run(function()
				fighters.place(b, CFrame.new(20, 0, -20))
			end)
			arena:frames(20)
			T.eq(b.State.hp, full, "still nothing")
			arena:frames(30)
			T.near(b.State.hp, full - 14, 0.1, "11, and 3 for not attacking")
			T.eq(isDown(b), true)
			T.eq(deed("Speaks").Count, 1)
		end)

		T.it("attacking meanwhile costs the bonus", function()
			local a, b = pair(5)
			local full = b.State.hp
			arena:cast(a, "SpeaksForItself", b)
			arena:finish(a, 90)
			arena:run(function()
				fighters.place(b, CFrame.new(20, 0, -20))
			end)
			arena:cast(a, "M1_1")
			arena:frames(40)
			T.near(b.State.hp, full - 11, 0.1)
			T.eq(deed("Speaks"), nil)
		end)

		T.it("the blow is lost with him, and with them", function()
			local a, b = pair(5)
			local full = b.State.hp
			arena:cast(a, "SpeaksForItself", b)
			arena:frames(30)
			arena:run(function()
				hits.hurt(a, 1000, "Test", true, b)
			end)
			arena:frames(60)
			T.eq(b.State.hp, full)
			a, b = pair(5)
			arena:cast(a, "SpeaksForItself", b)
			arena:frames(30)
			arena:run(function()
				fighters.remove(b)
			end)
			arena:frames(60)
			T.eq(a.State.dead, false)
		end)

		T.it("Mic Drop hits when he lands, and harder from high up", function()
			for height, damage in { [8] = 9, [30] = 14 } do
				local a, b = pair(4)
				local full = b.State.hp
				arena:run(function()
					fighters.place(a, CFrame.new(0, height, 0))
				end)
				arena:cast(a, "MicDrop", b)
				arena:finish(a, 120)
				T.near(b.State.hp, full - damage, 0.1, `from {height} studs`)
			end
		end)

		T.it("Grand Entrance is better through his own boards", function()
			local a, b = pair(24)
			local full = b.State.hp
			arena:cast(a, "GrandEntrance", b)
			arena:finish(a, 90)
			T.near(b.State.hp, full - 11, 0.1)
			a, b = pair(40)
			arena:cast(a, "FoldingBoards")
			arena:finish(a, 90)
			local at = a.Memory.Boards.At.Position
			arena:run(function()
				fighters.place(a, CFrame.lookAt(Vector3.new(0, 0, at.Z + 14), Vector3.new(0, 0, at.Z)))
				fighters.place(b, CFrame.lookAt(Vector3.new(0, 0, at.Z - 8), Vector3.new(0, 0, at.Z)))
				b.Guard.blocking = true
			end)
			arena:frames(3)
			arena:cast(a, "GrandEntrance", b)
			arena:frames(15)
			for _, part in a.Memory.Boards and a.Memory.Boards.Parts or {} do
				T.eq(part.CanCollide, false, "he isn't stopped")
			end
			arena:finish(a, 90)
			T.eq(a.Memory.Boards, nil, "they burst")
			T.near(b.State.hp, full - 18, 0.1, "through a block as well")
		end)

		T.it("No Comment answers a punch and sends a pawn home", function()
			local a, b = pair(5)
			local full = b.State.hp
			arena:cast(a, "NoComment", b)
			arena:frames(8)
			T.eq(deal(b, a, { Damage = 3, Stun = 20 }, "M1_1"), "Countered")
			arena:frames(30)
			T.near(b.State.hp, full - 7, 0.1)
			T.eq(a.State.hp, a.State.maxHp)
			-- Two of him: the pawn goes back and forth until somebody has no board up.
			a, b = pair(25, "Niemann")
			arena:cast(b, "NoComment", a)
			arena:cast(a, "FlickedPawn", b)
			arena:frames(60)
			T.truthy(a.State.hp < a.State.maxHp, "his own pawn")
			T.eq(b.State.hp, b.State.maxHp)
		end)
	end)

	T.describe("live Wild Card: cards", function()
		T.it("everybody gets one, and each does what it says", function()
			local a, b = pair(10)
			card(a, "ThickSkin")
			T.eq(a.State.maxHp, 112)
			T.eq(a.Model:GetAttribute("MaxHealth"), 112)
			T.eq(a.Model:GetAttribute("Card"), "ThickSkin")
			card(a, "Volume")
			T.eq(a.State.maxHp, 100)
			T.eq(a.State.hp, 100)
			local before = b.State.hp
			deal(a, b, { Damage = 10, Stun = 5 }, "M1_1")
			T.near(before - b.State.hp, 11, 0.01)
			card(a, "Comeback")
			arena:run(function()
				hits.hurt(a, 50, "Test")
			end)
			deal(a, b, { Damage = 1, Stun = 5 }, "M1_1")
			T.near(a.State.hp, 51, 0.01)
			card(a, "Entrance")
			T.near(a.Character.Sprint, 29.7, 0.01)
			card(a, "Encore")
			arena:cast(a, "FlickedPawn", b)
			local ready = a.Cooldowns.readyAt.FlickedPawn - fighters.time(a)
			T.near(ready, a.Character.Moves.FlickedPawn.Cooldown / 1.15, 0.05)
		end)
		T.it("a K.O. counts for the card he had and brings the next one", function()
			local a, b = pair(5)
			local old = a.Memory.Card
			arena:run(function()
				b.State.hp = 1
			end)
			deal(a, b, { Damage = 5, Stun = 5 }, "M1_1")
			arena:frames(2)
			T.eq(deed("WildCard").Key, old)
			T.truthy(a.Memory.Card)
			T.eq(a.Model:GetAttribute("Card"), a.Memory.Card)
		end)
	end)

	T.describe("live Wild Card: awakened", function()
		T.it("he heals until 120 has got through, and the bulbs say how much", function()
			local a, b = pair(10)
			arena:run(function()
				hits.hurt(a, 60, "Test")
			end)
			awake(a)
			T.eq(a.Model:GetAttribute("Bulbs"), 12)
			local before = a.State.hp
			deal(b, a, { Damage = 10, Stun = 5 }, "Squeeze") -- no ordinary healing beside his own
			arena:frames(60)
			T.near(a.State.hp - before, PAYS.HealPerSecond - 10, 0.4)
			for i = 2, 11 do
				arena:run(function()
					a.State.hp = a.State.maxHp
				end)
				deal(b, a, { Damage = 10, Stun = 5 }, "Squeeze")
				arena:frames(60)
				T.eq(a.Model:GetAttribute("Awake"), true, `after {i * 10}`)
			end
			T.eq(a.Model:GetAttribute("Bulbs"), 1)
			deal(b, a, { Damage = 10, Stun = 5 }, "Squeeze")
			T.eq(a.Model:GetAttribute("Awake"), false)
			T.eq(a.Model:GetAttribute("Bulbs"), nil)
			T.eq(a.Slots[1], "FlickedPawn")
		end)
		T.it("Rapid Fire sends five, Curtain Call shuts and bows", function()
			local a, b = pair(12)
			awake(a)
			local full = b.State.hp
			arena:cast(a, "RapidPawns", b)
			arena:finish(a, 90)
			assert(b.State.hp < full - 3, "at least the first one")
			a, b = pair(28)
			awake(a)
			arena:cast(a, "CurtainCall", b)
			arena:frames(24)
			T.near(b.State.hp, full - 5, 0.1)
			arena:frames(40)
			T.near(b.State.hp, full - 16, 0.1)
			T.eq(isDown(b), true)
		end)
		T.it("Louder reaches everybody around them", function()
			local a, b = pair(5)
			local c = arena:fighter("Witty", 9, -8, a.Root.Position)
			local d = arena:fighter("Witty", 40, -8, a.Root.Position)
			awake(a)
			local fullB, fullC, fullD = b.State.hp, c.State.hp, d.State.hp
			arena:cast(a, "Louder", b)
			arena:frames(90)
			T.near(b.State.hp, fullB - a.Character.Moves.Louder.Hit.Damage - 3, 0.1)
			T.near(c.State.hp, fullC - 8, 0.1)
			T.eq(d.State.hp, fullD)
		end)
		T.it("the Rollercoaster climbs, dives and runs a long way", function()
			local a, b = pair(34)
			awake(a)
			local full, highest = b.State.hp, 0
			local start = a.Root.Position
			arena:cast(a, "Rollercoaster", b)
			for _ = 1, 120 do
				arena:frames(1)
				highest = math.max(highest, a.Root.Position.Y - start.Y)
			end
			assert(highest > 12 and highest < 17, `{highest} studs high`)
			local way = start.Z - a.Root.Position.Z
			assert(way > 45 and way < 75, `{way} studs far`)
			T.near(b.State.hp, full - a.Character.Moves.Rollercoaster.Hit.Damage, 0.1)
		end)
		T.it("nobody is safe under the hill", function()
			for _, studs in { 5, 8, 11, 14, 17, 20, 28, 44 } do
				local a, b = pair(studs)
				awake(a)
				local full = b.State.hp
				arena:cast(a, "Rollercoaster", b)
				arena:frames(120)
				T.near(b.State.hp, full - a.Character.Moves.Rollercoaster.Hit.Damage, 0.1, `{studs} studs away`)
			end
		end)
		T.it("Swagger makes the next two quicker, not the third", function()
			local a = pair(40)
			awake(a)
			arena:cast(a, "Swagger")
			arena:finish(a, 90)
			local startups = {}
			for _, id in { "RapidPawns", "CurtainCall", "Louder" } do
				arena:cast(a, id)
				table.insert(startups, a.Cast.Move.Startup)
				arena:finish(a, 120)
			end
			T.eq(table.concat(startups, " "), "9 15 20")
		end)
		T.it("two of him at once don't share anything", function()
			local a, b = pair(20, "Niemann")
			card(b, "Volume")
			awake(a)
			T.eq(b.Model:GetAttribute("Bulbs"), nil)
			arena:cast(b, "FoldingBoards", nil)
			arena:frames(40)
			T.eq(a.Memory.Boards, nil)
		end)
	end)

	T.describe("live Wild Card: the show", function()
		local domains = arena:get("Fight.Domains")

		local function lamps(fighter: any): string?
			return fighter.Model:GetAttribute("ShowLamps")
		end
		-- Awake for so many seconds, then the second G.
		local function opened(distance: number, hurt: number?): (any, any)
			local a, b = pair(distance)
			awake(a)
			if hurt then
				deal(b, a, { Damage = hurt, Stun = 0 }, "Squeeze")
				arena:frames(5)
			end
			local ok, why = arena:run(function()
				return arena:get("Fight.Awakenings").press(a)
			end)
			assert(ok, why)
			return a, b
		end
		local function left(a: any): number
			return a.Eval.awakenedUntil - fighters.time(a)
		end
		local function home(a: any)
			untilTrue("the way home", FULL_SCENE * 2, function()
				return a.Arena == "Town" and domains.of(a) == nil
			end)
		end
		local function round(a: any, number: number)
			untilTrue(`round {number}`, FULL_SCENE * 2, function()
				local seen = lamps(a)
				return seen and string.sub(seen, number, number) == "R" and not a.Safe
			end)
		end
		local function land(a: any, b: any, moveId: string)
			arena:cast(a, moveId, b)
			local outcome = deal(a, b, { Damage = 1, Stun = 5 }, moveId, a.Cast)
			T.eq(outcome, "Hit")
			arena:finish(a, 120)
		end

		T.it("G awakens him at once, like everybody else, with all five moves", function()
			local a, b = pair(15)
			arena:run(function()
				a.Eval.value = arena:get("Shared.Config").Fight.Eval.Max
				assert(arena:get("Fight.Awakenings").press(a))
			end)
			T.eq(a.Model:GetAttribute("Awake"), true)
			T.eq(table.concat(a.Slots, " ") .. " " .. a.Special, "RapidPawns CurtainCall Louder Rollercoaster Swagger")
			T.eq(a.Eval.value, 0, "the bar is spent")
			T.eq(domains.of(b), nil, "no show yet")
			untilTrue("the end of the scene", FULL_SCENE, function()
				return not arena:get("Fight.Scenes").isLocked(a)
			end)
			T.near(left(a), a.Character.Awakening.Seconds, 1, "the clock begins after the scene")
		end)

		T.it("two different skills in one round win the show: more time, better healing, all lamps again", function()
			local a, b = opened(15, 25)
			local before = left(a)
			T.eq(a.Model:GetAttribute("Bulbs"), 10)
			round(a, 1)
			T.truthy(domains.of(b))
			land(a, b, "RapidPawns")
			arena:frames(80)
			T.eq(lamps(a), "R---", "one is not enough")
			land(a, b, "CurtainCall")
			home(a)
			T.eq(b.Arena, "Town")
			T.eq(a.Model:GetAttribute("Awake"), true)
			T.near(left(a) - before, PAYS.Won.Seconds, 0.2, "the clock stood still, and then some more")
			T.eq(a.Memory.Leading.Heals, PAYS.Won.HealPerSecond)
			T.eq(a.Model:GetAttribute("Bulbs"), 12)
			arena:frames(5)
			T.eq(lamps(a), nil)
			T.eq(select(2, arena:get("Fight.Awakenings").press(a)), "DomainUsed")
		end)

		T.it("on his stage no lamp goes out and nothing heals", function()
			local a, b = opened(15)
			round(a, 1)
			local hp = a.State.hp
			deal(b, a, { Damage = 30, Stun = 5 }, "Squeeze")
			arena:frames(60)
			T.near(a.State.hp, hp - 30, 0.01)
			T.eq(a.Model:GetAttribute("Bulbs"), 12)
		end)

		T.it("two stops win a round; four lost ones pay him less", function()
			local a, b = opened(15)
			local before = left(a)
			for number = 1, 4 do
				round(a, number)
				arena:run(function()
					b.State.hp = b.State.maxHp
				end)
				for _, id in { "RapidPawns", "Louder" } do
					arena:cast(a, id, b)
					T.eq(deal(b, a, { Damage = 1, Stun = 5 }, "M1_1"), "Hit", "in the wind-up")
					arena:frames(25)
				end
			end
			home(a)
			T.eq(a.Model:GetAttribute("Awake"), true)
			T.eq(a.Memory.Leading.Heals, PAYS.Lost.HealPerSecond)
			T.near(left(a) - before, PAYS.Lost.Seconds, 0.2)
		end)

		T.it("a blocked show move is a stop, and the clock ends a round", function()
			local a, b = opened(15)
			round(a, 1)
			arena:cast(a, "CurtainCall", b)
			arena:run(function()
				b.Guard.blocking = true
				b.Guard.blockStart = -100
			end)
			local outcome = deal(a, b, { Damage = 1, Stun = 5, Guard = 1 }, "CurtainCall", a.Cast)
			T.eq(outcome, "Blocked")
			arena:run(function()
				b.Guard.blocking = false
			end)
			T.eq(domains.of(a).Memory.Night.Show.Stops, 1)
			local took = untilTrue("the end of the round", 60 * 11, function()
				return string.sub(lamps(a), 1, 1) == "L"
			end)
			assert(took > 60 * 8, `after {took} frames`)
			round(a, 2)
		end)

		T.it("a tap is no hit yet; the blow after it is", function()
			local a, b = opened(15)
			round(a, 1)
			arena:run(function()
				fighters.place(b, fighters.feet(a) * CFrame.new(0, 0, -5))
			end)
			arena:cast(a, "Louder", b)
			arena:frames(36)
			T.eq(#domains.of(a).Memory.Night.Show.Landed, 0)
			arena:frames(50)
			T.eq(domains.of(a).Memory.Night.Show.Landed[1], "Louder")
		end)

		T.it("nobody near: no show, and nothing is spent", function()
			local a = pair(100)
			awake(a)
			local ok, why = arena:run(function()
				return arena:get("Fight.Awakenings").press(a)
			end)
			T.eq(ok, false)
			T.eq(why, "NobodyNear")
			arena:frames(60)
			T.eq(a.Eval.domainsOpened, 0)
			T.eq(a.Cast, nil)
		end)

		T.it("knocking out everybody inside wins it", function()
			local a, b = opened(15)
			local before = left(a)
			round(a, 1)
			arena:run(function()
				b.State.hp = 1
			end)
			deal(a, b, { Damage = 5, Stun = 5 }, "M1_1")
			local took = untilTrue("the way home", 95, function()
				return a.Arena == "Town"
			end)
			T.truthy(took <= 91, `{took} frames`)
			T.near(left(a) - before, PAYS.Won.Seconds, 0.2)
			T.eq(a.Memory.Leading.Heals, PAYS.Won.HealPerSecond)
		end)

		T.it("they leave in the middle: no audience, no prize, home within a second and a half", function()
			local a, b = opened(15)
			local before = left(a)
			round(a, 1)
			arena:run(function()
				fighters.remove(b)
			end)
			untilTrue("the way home", 91, function()
				return a.Arena == "Town"
			end)
			T.eq(a.Model:GetAttribute("Awake"), true)
			T.near(left(a), before, 0.2, "his own time is still there")
			T.eq(a.Memory.Leading.Heals, PAYS.HealPerSecond)
		end)

		T.it("he is knocked out in his own show: everybody goes home and nothing is paid", function()
			local a, b = opened(15)
			round(a, 1)
			arena:run(function()
				hits.hurt(a, 1000, "Test", true, b)
			end)
			arena:frames(120)
			T.eq(b.Arena, "Town")
			T.eq(b.Safe, false)
			T.eq(a.Model:GetAttribute("Awake"), false)
		end)

		T.it("nothing went wrong on the way", function()
			T.eq(table.concat(arena:errors(), "\n"), "")
		end)
	end)
end

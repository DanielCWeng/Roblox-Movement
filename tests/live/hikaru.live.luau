-- Hikaru's own behaviours, passive and domain rules, on the real server code.
local roblox = require("@lune/roblox")
local Arena = require("./Arena")

local Vector3, CFrame = roblox.Vector3, roblox.CFrame
local ENEMIES = require("../Roster").Ids

return function(T)
	local arena = Arena.new()
	local hits = arena:get("Fight.Hits")
	local events = arena:get("Events")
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
		local a = arena:fighter("Hikaru", 0, 0)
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

	local function lift(fighter: any, studs: number)
		arena:run(function()
			fighter.Root.CFrame += Vector3.new(0, studs, 0)
		end)
	end

	T.describe("live Hikaru: normal moves", function()
		T.it("Takes drags them to his feet from 40 studs and kicks them up", function()
			for _, distance in { 6, 20, 39 } do
				local a, b = pair(distance)
				local full = b.State.hp
				T.eq((arena:cast(a, "Takes", b)), true, `from {distance}`)
				arena:frames(17 + 6 + 14)
				assert(flat(a, b) < 7.5, `from {distance} they came to {flat(a, b)} studs`)
				arena:finish(a, 120)
				T.near(b.State.hp, full - 11, 0.6, `from {distance} studs`)
			end
		end)

		T.it("Takes needs somebody, and a block holds them where they are", function()
			local a, b = pair(60)
			local ok, why = arena:cast(a, "Takes", b)
			T.eq(ok, false)
			T.eq(why, "NoTarget")
			a, b = pair(20)
			arena:cast(a, "Takes", b)
			block(b)
			arena:finish(a, 120)
			assert(flat(a, b) > 18, `they moved to {flat(a, b)}`)
		end)

		T.it("with R he is behind them, and his Premove is spent", function()
			local a, b = pair(20)
			local full = b.State.hp
			arena:cast(a, "Takes", b)
			arena:frames(6)
			arena:run(function()
				arena.moves.press(a, "Special")
			end)
			T.eq(a.Cast and a.Cast.MoveId, "TakesBehind")
			arena:frames(8)
			assert(a.Root.Position.Z < b.Root.Position.Z, "he is behind them")
			arena:finish(a, 120)
			T.near(b.State.hp, full - 9, 0.6)
			T.eq(select(2, arena:cast(a, "Premove", b)), "Cooldown")
		end)

		T.it("King Toss throws them, and into others", function()
			local a, b = pair(4)
			local c = arena:fighter("Witty", 0, -14)
			local full, other = b.State.hp, c.State.hp
			arena:cast(a, "KingToss", b)
			arena:finish(a, 160)
			arena:frames(60)
			T.near(b.State.hp, full - 13, 0.6)
			T.near(c.State.hp, other - 6, 0.6, "whoever they fly into")
			assert(flat(a, b) > 20, `thrown {flat(a, b)} studs`)
		end)

		T.it("King Toss can't be blocked, by nobody at all", function()
			for _, enemy in ENEMIES do
				local a, b = pair(4, enemy)
				local full = b.State.hp
				block(b)
				arena:cast(a, "KingToss", b)
				arena:finish(a, 160)
				T.near(b.State.hp, full - 13, 0.6, enemy)
			end
		end)

		T.it("nobody caught: the spare king flies", function()
			local a, b = pair(25)
			local full = b.State.hp
			arena:cast(a, "KingToss", b)
			arena:frames(24)
			T.eq(a.Cast and a.Cast.MoveId, "SpareKing")
			arena:finish(a, 120)
			arena:frames(20)
			T.near(b.State.hp, full - 8, 0.6)
		end)

		T.it("Bullet Brawl lands fifty-two and a kick, and counts for the title", function()
			local a, b = pair(4)
			local full = b.State.hp
			arena:cast(a, "BulletBrawl", b)
			arena:finish(a, 200)
			T.near(b.State.hp, full - 16, 0.6)
			T.eq(deeds.FiftyTwo, 1)
		end)

		T.it("Increment: both kicks give two seconds, one doesn't", function()
			local a, b = pair(6)
			arena:run(function()
				a.Clock.time = 2
			end)
			local full = b.State.hp
			arena:cast(a, "Increment", b)
			arena:frames(16)
			local between = a.Clock.time
			arena:finish(a, 120)
			T.near(b.State.hp, full - 10, 0.6)
			assert(a.Clock.time > between + 1.9, `{between} -> {a.Clock.time}`)
			a, b = pair(40)
			arena:run(function()
				a.Clock.time = 2
			end)
			arena:cast(a, "Increment", b)
			arena:finish(a, 120)
			assert(a.Clock.time < 3.5, "nothing for a miss")
		end)

		T.it("Increment out of a jump stops over them instead of flying past", function()
			for _, distance in { 3, 5, 7 } do
				local a, b = pair(distance)
				local full = b.State.hp
				lift(a, 6)
				arena:cast(a, "Increment", b)
				arena:finish(a, 120)
				T.near(b.State.hp, full - 10, 0.6, `from {distance}`)
			end
		end)

		T.it("Premove comes out on the side the camera swings to, and behind with S", function()
			local function go(turn: number, back: boolean): (number, number)
				local a, b = pair(20)
				arena:cast(a, "Premove", b)
				arena:frames(2)
				arena:run(function()
					local look = CFrame.Angles(0, -math.rad(turn), 0) * Vector3.new(0, 0, -1)
					a.Aim = table.clone(a.Aim)
					a.Aim.Look = look
					a.Aim.Move = if back then -look else Vector3.zero
				end)
				arena:frames(9)
				local at = a.Root.Position - b.Root.Position
				return at.X, at.Z
			end
			local x, z = go(10, false)
			T.near(x, 4, 0.7, "right")
			T.near(z, 0, 0.7)
			x = go(-10, false)
			T.near(x, -4, 0.7, "left")
			x, z = go(0, true)
			T.near(x, 0, 0.7)
			T.near(z, -4, 0.7, "behind")
		end)

		T.it("Premove on somebody in the air is a kick from above, also when they have been launched", function()
			for _, launched in { false, true } do
				local a, b = pair(20)
				local full = b.State.hp
				if launched then
					deal(a, b, { Damage = 1, Down = 70, Launch = { Distance = 4, Height = 14 } }, "M1_Uppercut")
					arena:frames(20)
					full = b.State.hp
				else
					lift(b, 14)
				end
				arena:run(function()
					local way = b.Root.Position - a.Root.Position
					local aim =
						{ Look = way.Unit, Point = b.Root.Position, Move = Vector3.zero, Locked = false, Target = b }
					a.Aim = aim
					arena.moves.start(a, "Premove", aim)
				end)
				arena:frames(9)
				T.eq(a.Cast and a.Cast.MoveId, "PremoveKick")
				arena:finish(a, 120)
				T.near(b.State.hp, full - 7, 0.6, `launched: {launched}`)
			end
		end)

		T.it("Premove finds whoever his own kick has sent up, with the camera level", function()
			local a, b = pair(5)
			lift(b, 14)
			arena:run(function()
				local look = Vector3.new(0, 0, -1)
				a.Aim = { Look = look, Point = look * 60, Move = Vector3.zero, Locked = false }
				arena.moves.start(a, "Premove", a.Aim)
			end)
			arena:frames(9)
			T.eq(a.Cast and a.Cast.MoveId, "PremoveKick")
			arena:finish(a, 120)
		end)

		T.it("Premove with nobody in sight is a King Walk of three blinks", function()
			clear()
			local a = arena:fighter("Hikaru", 0, 0)
			arena:frames(5)
			T.eq((arena:cast(a, "Premove")), true)
			T.eq(a.Cast.MoveId, "KingWalk")
			arena:finish(a, 120)
			T.near(a.Root.Position.Z, -18, 0.6)
		end)

		T.it("two King Walks at each other are a scene and a truce", function()
			clear()
			local a = arena:fighter("Hikaru", 0, 0)
			local b = arena:fighter("Hikaru", 0, -30, a.Root.Position)
			arena:frames(5)
			arena:run(function()
				a.State.hp, b.State.hp = 40, 40
			end)
			arena:cast(a, "KingWalk")
			arena:cast(b, "KingWalk")
			arena:frames(60 * 6)
			assert(a.State.hp >= 55 and b.State.hp >= 55, `{a.State.hp} and {b.State.hp}`)
		end)
	end)

	T.describe("live Hikaru: Time Edge", function()
		local PUNCH = { Damage = 3, Stun = 30 }

		T.it("the first punch of a string misses him, the second doesn't", function()
			local a, b = pair(5)
			local full = a.State.hp
			T.eq(a.Model:GetAttribute("TimeEdge"), true)
			T.eq(deal(b, a, PUNCH, "M1_1"), "Dodged")
			T.eq(a.State.hp, full)
			T.eq(a.Model:GetAttribute("TimeEdge"), false)
			T.eq(deeds.Premover, 1)
			T.eq(deal(b, a, PUNCH, "M1_2"), "Hit")
			arena:frames(60)
			T.eq(deal(b, a, PUNCH, "M1_1"), "Hit", "not twice")
			arena:frames(60 * a.Character.Passive.Params.RechargeSeconds)
			T.eq(a.Model:GetAttribute("TimeEdge"), true)
			T.eq(deal(b, a, PUNCH, "M1_1"), "Dodged", "rested")
		end)

		T.it("he really is half a step aside", function()
			local a, b = pair(5)
			local x = a.Root.Position.X
			deal(b, a, PUNCH, "M1_1")
			arena:frames(12)
			T.near(math.abs(a.Root.Position.X - x), 3, 0.7)
		end)

		T.it("no help against skills, nor when he is already stunned", function()
			local a, b = pair(5)
			T.eq(deal(b, a, { Damage = 5, Stun = 40 }, "Squeeze"), "Hit")
			T.eq(deal(b, a, PUNCH, "M1_1"), "Hit")
			T.eq(a.Model:GetAttribute("TimeEdge"), true, "still there for later")
		end)

		T.it("works against the first punch of every opponent", function()
			for _, enemy in ENEMIES do
				local a, b = pair(4, enemy)
				local full = a.State.hp
				arena:cast(b, "M1_1", a)
				arena:finish(b, 90)
				T.eq(a.State.hp, full, enemy)
			end
		end)
	end)

	T.describe("live Hikaru: awakened", function()
		T.it("Fifteen Arrows hit everybody in the fan once, and three make a title", function()
			local a, b = pair(20)
			local c = arena:fighter("Witty", 10, -28)
			local d = arena:fighter("Gotham", -10, -28)
			local e = arena:fighter("Gotham", 20, 0)
			awake(a)
			local before = { b.State.hp, c.State.hp, d.State.hp, e.State.hp }
			arena:cast(a, "ArrowStorm", b)
			arena:frames(18 + 20)
			T.eq(b.State.hp, before[1], "there is time to leave")
			arena:finish(a, 120)
			for i, one in { b, c, d } do
				T.near(one.State.hp, before[i] - a.Character.Moves.ArrowStorm.Hit.Damage, 0.6, one.Character.Id)
			end
			T.eq(e.State.hp, before[4], "beside the fan")
			T.eq(deeds.ArrowArtist, 1)
		end)

		T.it("blocked arrows cost the guard once", function()
			local a, b = pair(20)
			awake(a)
			local outcomes = 0
			block(b)
			arena:run(function()
				events.HitLanded:Connect(function(blow)
					if blow.Victim == b then
						outcomes += 1
					end
				end)
			end)
			arena:cast(a, "ArrowStorm", b)
			arena:finish(a, 120)
			T.eq(outcomes, 1)
		end)

		T.it("the launched king bursts where it lands and hurts whoever is near", function()
			local a, b = pair(40)
			local c = arena:fighter("Witty", 8, -44)
			awake(a)
			local full, other = b.State.hp, c.State.hp
			arena:cast(a, "KingLaunch", b)
			arena:frames(80)
			T.near(b.State.hp, full - a.Character.Moves.KingLaunch.Hit.Damage, 0.6)
			T.near(c.State.hp, other - a.Character.Moves.KingLaunch.Hit.Damage, 0.6)
		end)

		T.it("Hyperbullet: eighteen blows and a kick, and he stands where he stood", function()
			local a, b = pair(8)
			awake(a)
			local at, full, bullet = a.Root.Position, b.State.hp, a.Character.Moves.Hyperbullet
			arena:cast(a, "Hyperbullet", b)
			arena:frames(40)
			T.eq(deal(b, a, { Damage = 5, Stun = 30 }, "Squeeze"), "Dodged", "he isn't there")
			arena:finish(a, 160)
			T.near(b.State.hp, full - 18 * bullet.Hit.Damage - bullet.Params.Last.Damage, 1.2)
			assert((a.Root.Position - at).Magnitude < 1, "he moved")
		end)

		T.it("Mouse Slip: twenty studs, and the ghost goes off behind him", function()
			local a, b = pair(5)
			awake(a)
			local full = b.State.hp
			arena:run(function()
				a.Aim = table.clone(a.Aim)
			end)
			arena:cast(a, "MouseSlip", b)
			arena:frames(8)
			assert(flat(a, b) > 12, `only {flat(a, b)} studs away`)
			T.eq(b.State.hp, full)
			arena:finish(a, 60)
			arena:frames(6)
			T.near(b.State.hp, full - a.Character.Moves.MouseSlip.Hit.Damage, 0.6)
		end)

		T.it("Premove comes back sooner", function()
			local a, b = pair(20)
			awake(a)
			arena:cast(a, "Premove", b)
			arena:finish(a, 60)
			arena:frames(60 * 4)
			T.eq((arena:cast(a, "Premove", b)), true)
		end)
	end)

	T.describe("live Hikaru: One Plus Zero", function()
		-- Opens the domain on the other one and waits until everybody can move.
		local function open(enemy: string?): (any, any)
			local a, b = pair(10, enemy)
			awake(a)
			arena:cast(a, "Domain", b)
			for _ = 1, 200 do
				if a.Model:GetAttribute("BulletClock") and not a.State.locked then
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
			return a, b
		end

		local function act(fighter: any)
			arena:run(function()
				events.Acted:Fire(fighter, "M1")
			end)
		end

		T.it("the guest's clock runs, acting stops it and starts his", function()
			local a, b = open()
			T.eq(b.Model:GetAttribute("BulletRuns"), true)
			T.eq(a.Model:GetAttribute("BulletRuns"), false)
			arena:frames(60)
			local left = b.Model:GetAttribute("BulletClock")
			assert(left < 58 and left > 45, `{left} seconds`)
			act(b)
			arena:frames(2)
			T.eq(b.Model:GetAttribute("BulletRuns"), false)
			T.eq(a.Model:GetAttribute("BulletRuns"), true)
			act(a)
			arena:frames(2)
			T.eq(b.Model:GetAttribute("BulletRuns"), true)
		end)

		T.it("dawdling freezes, the flag costs twelve, once, and it all ends with the domain", function()
			local a, b = open()
			local full = b.State.hp
			local frozen = false
			for _ = 1, 110 do
				frozen = frozen or not arena:run(function()
					return (arena.moves.canAct(b))
				end)
				arena:frames(1)
			end
			T.eq(frozen, true, "one and a half seconds without doing anything")
			for _ = 1, 700 do
				if b.State.hp < full then
					break
				end
				arena:frames(1)
			end
			T.near(b.State.hp, full - 12, 0.6)
			T.eq(b.Model:GetAttribute("BulletClock"), 0)
			for _ = 1, 100 do
				if b.Model:GetAttribute("BulletClock") == nil then
					break
				end
				arena:frames(30)
			end
			T.eq(b.Model:GetAttribute("BulletClock"), nil)
			T.eq(a.Model:GetAttribute("BulletClock"), nil)
		end)

		T.it("his own wind-ups are shorter inside", function()
			local a, b = open()
			arena:cast(a, "Increment", b)
			T.eq(a.Cast.Move.Startup, math.round(13 * 0.6))
			arena:finish(a, 120)
		end)

		T.it("ends cleanly when either of them leaves or falls", function()
			for _, who in { "owner", "guest" } do
				local a, b = open()
				arena:frames(30)
				local gone, stays = if who == "owner" then a else b, if who == "owner" then b else a
				arena:run(function()
					arena.fighters.remove(gone)
				end)
				for _ = 1, 60 do
					if stays.Model:GetAttribute("BulletClock") == nil then
						break
					end
					arena:frames(30)
				end
				T.eq(stays.Model:GetAttribute("BulletClock"), nil, who)
				arena:frames(120)
				T.eq(stays.Arena, "Town", who)
			end
		end)
	end)

	T.describe("live Hikaru: broken off", function()
		T.it("every move can be broken off at any frame, and nothing stays behind", function()
			for _, moveId in
				{ "Takes", "KingToss", "BulletBrawl", "Increment", "Premove", "ArrowStorm", "KingLaunch", "MouseSlip" }
			do
				for _, frame in { 3, 12, 20, 30 } do
					local a, b = pair(5)
					awake(a)
					arena:cast(a, moveId, b)
					arena:frames(frame)
					deal(b, a, { Damage = 1, Down = 30, Launch = { Distance = 4, Height = 4 } }, "Squeeze")
					arena:frames(70)
					T.eq(a.Cast, nil, `{moveId} at {frame}`)
					T.eq(arena:get("Fight.Grabs").isHeld(b), false, `{moveId} at {frame}`)
					assert(b.Root.Position.Y > -1 and a.Root.Position.Y > -1, `{moveId} at {frame}: under the floor`)
				end
			end
		end)

		T.it("two of him fight each other with everything", function()
			for _, moveId in { "Takes", "KingToss", "Premove", "ArrowStorm", "Hyperbullet", "MouseSlip" } do
				local a, b = pair(5, "Hikaru")
				awake(a)
				awake(b)
				arena:cast(a, moveId, b)
				arena:cast(b, moveId, a)
				arena:frames(200)
				T.eq(a.Cast, nil, moveId)
				T.eq(b.Cast, nil, moveId)
			end
		end)

		T.it("nothing went wrong on the way", function()
			T.eq(table.concat(arena:errors(), "\n"), "")
		end)
	end)
end

-- The Pigeon's own behaviours, passive and domain rules, on the real server code.
local roblox = require("@lune/roblox")
local Arena = require("./Arena")

local Vector3, CFrame = roblox.Vector3, roblox.CFrame
local ENEMIES = { "Gotham", "Magnus", "Witty", "Fischer", "Niemann", "Hikaru", "Polgar", "Pigeon" }
local Pigeon = require("../../src/shared/Characters/Pigeon")

return function(T)
	local arena = Arena.new()
	local hits = arena:get("Fight.Hits")
	local events = arena:get("Events")
	local scenes = arena:get("Fight.Scenes")
	local domains = arena:get("Fight.Domains")
	local driver = arena:get("Sparring.Driver")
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
		local a = arena:fighter("Pigeon", 0, 0)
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

	local function block(fighter: any)
		arena:run(function()
			fighter.Held.Block = true
			fighter.Guard.blocking = true
			fighter.Guard.blockStart = -10
		end)
	end

	local function dash(fighter: any, way: any)
		arena:run(function()
			fighter.Aim = { Look = way, Point = fighter.Root.Position + way * 40, Move = way, Locked = false }
			driver.dash(fighter, way)
		end)
	end

	T.describe("live Pigeon: normal moves", function()
		T.it("five pecks land on everybody, and a block takes them", function()
			for _, enemy in ENEMIES do
				local a, b = pair(9, enemy)
				local full = b.State.hp
				arena:cast(a, "Peck", b)
				arena:finish(a, 120)
				T.near(full - b.State.hp, 10, 0.7, enemy)
			end
			local a, b = pair(6)
			block(b)
			local full = b.State.hp
			arena:cast(a, "Peck", b)
			arena:finish(a, 120)
			assert(full - b.State.hp < 4, `{full - b.State.hp} through a block`)
		end)

		T.it("the wing throws who is near, and a piece finds who isn't, once", function()
			local a, b = pair(6)
			local full = b.State.hp
			arena:cast(a, "KnockThemOver", b)
			arena:finish(a, 120)
			T.near(full - b.State.hp, Pigeon.Moves.KnockThemOver.Hit.Damage, 0.01, "the wing alone")
			a, b = pair(20)
			full = b.State.hp
			arena:cast(a, "KnockThemOver", b)
			arena:finish(a, 120)
			arena:frames(30)
			T.near(full - b.State.hp, Pigeon.Moves.KnockThemOver.Params.Piece.Damage, 0.7, "one piece")
		end)

		T.it("a board beside it gives five pieces", function()
			local a = pair(60)
			local shots = 0
			local projectiles = arena:get("Fight.Projectiles")
			local shoot = projectiles.shoot
			projectiles.shoot = function(...)
				shots += 1
				return shoot(...)
			end
			arena:cast(a, "KnockThemOver", nil)
			arena:finish(a, 120)
			T.eq(shots, 3)
			local board = arena:run(function()
				local part = arena.server.globals.Instance.new("Part")
				part.Anchored, part.CanCollide, part.CFrame = true, false, CFrame.new(8, 1, 8)
				part.Parent = arena.server:service("Workspace")
				part:AddTag("InPlay")
				return part
			end)
			a, shots = pair(60), 0
			arena:cast(a, "KnockThemOver", nil)
			arena:finish(a, 120)
			T.eq(shots, 5)
			projectiles.shoot = shoot
			arena:run(function()
				board:Destroy()
			end)
		end)

		T.it("a dash over the crumbs ends sitting down, once, and it counts as a point", function()
			local a, b = pair(22)
			arena:cast(a, "Mess", nil)
			arena:finish(a, 120)
			arena:frames(40)
			local full = b.State.hp
			dash(b, Vector3.zAxis)
			arena:frames(40)
			T.near(full - b.State.hp, 1, 0.01)
			T.eq(deeds.OnlyBread, 1)
			T.eq(a.Model:GetAttribute("PigeonScore"), 1)
			arena:frames(120)
			dash(b, -Vector3.zAxis)
			arena:frames(40)
			T.eq(deeds.OnlyBread, 1, "the same crumbs twice")
		end)

		T.it("walking over them is safe, and so is the Pigeon", function()
			local a, b = pair(20)
			arena:cast(a, "Mess", nil)
			arena:finish(a, 120)
			arena:frames(40)
			arena:run(function()
				driver.walk(b, Vector3.zAxis)
			end)
			arena:frames(20)
			T.eq(deeds.OnlyBread, nil)
			dash(a, -Vector3.zAxis)
			arena:frames(30)
			T.eq(a.State.hp, a.State.maxHp)
		end)

		T.it("Take Off comes down by itself and by a second press, and hits who is there", function()
			for _, press in { false, true } do
				local a, b = pair(18)
				local full, highest = b.State.hp, 0
				arena:cast(a, "TakeOff", b)
				local took = 0
				while a.Cast and took < 200 do
					arena:frames(1)
					took += 1
					highest = math.max(highest, a.Root.Position.Y)
					if press and took == 26 then
						arena:run(function()
							arena.moves.press(a, "Skill4")
						end)
					end
				end
				assert(took < (if press then 90 else 125), `{took} frames`)
				assert(highest > (if press then 8 else 14), `only {highest} high`)
				assert(b.State.hp < full, `missed, pressed: {press}, {(a.Root.Position - b.Root.Position).Magnitude}`)
			end
		end)

		T.it("a strut to the end wins the argument, a hit on it does not", function()
			local a, b = pair(12)
			arena:cast(a, "Strut", nil)
			arena:finish(a, 120)
			T.eq(deeds.WonTheArgument, 1)
			T.eq(a.Model:GetAttribute("Celebrates"), true)
			assert(a.Eval.value > 5, "the bar")
			a, b = pair(9)
			arena:cast(a, "Strut", nil)
			arena:frames(30)
			T.eq(deal(b, a, { Damage = 3, Stun = 20 }, "M1_1"), "Hit")
			arena:frames(60)
			T.eq(deeds.WonTheArgument, nil)
			a = pair(200)
			arena:cast(a, "Strut", nil)
			arena:finish(a, 120)
			T.eq(deeds.WonTheArgument, nil, "nobody was there to see it")
		end)
	end)

	T.describe("live Pigeon: It Has Won", function()
		T.it("a knockdown is a point and fifteen percent, until somebody hits it", function()
			local a, b = pair(5)
			deal(a, b, { Damage = 1, Down = 20 }, "KnockThemOver")
			T.eq(a.Model:GetAttribute("PigeonScore"), 1)
			arena:frames(90)
			local full = b.State.hp
			deal(a, b, { Damage = 10, Stun = 5 }, "Peck")
			T.near(full - b.State.hp, 11.5, 0.05)
			deal(b, a, { Damage = 1, Stun = 5 }, "M1_1")
			T.eq(a.Model:GetAttribute("Celebrates"), nil)
			T.eq(a.Model:GetAttribute("PigeonScore"), 1, "the score stays")
			arena:frames(30)
			full = b.State.hp
			deal(a, b, { Damage = 10, Stun = 5 }, "Peck")
			T.near(full - b.State.hp, 10, 0.05)
		end)
		T.it("it is over by itself after its seconds", function()
			local a, b = pair(5)
			deal(a, b, { Damage = 1, Down = 20 }, "KnockThemOver")
			arena:frames(60 * Pigeon.Passive.Params.Seconds + 30)
			T.eq(a.Model:GetAttribute("Celebrates"), nil)
		end)
	end)

	T.describe("live Pigeon: awakened", function()
		T.it("every skill does something to somebody who stands there", function()
			for name, least in { EverybodyEats = 15, EveryLastPiece = 15, TheSky = 16, VictoryLap = 6 } do
				local a, b = pair(9)
				awake(a)
				arena:frames(5)
				local full = b.State.hp
				arena:cast(a, name, b)
				for _ = 1, 400 do
					arena:frames(1)
					if not a.Cast and not scenes.isLocked(a) then
						break
					end
				end
				arena:frames(10)
				assert(full - b.State.hp >= least, `{name}: {full - b.State.hp}`)
			end
		end)

		T.it("Bread: the flock eats off them until they dash", function()
			local a, b = pair(24)
			awake(a)
			local full = b.State.hp
			arena:cast(a, "Bread", b)
			arena:finish(a, 120)
			arena:frames(10)
			T.eq(b.Model:GetAttribute("Crumbs"), a.Id)
			arena:frames(110)
			local taken = full - b.State.hp
			assert(taken >= 8 and taken <= 13, `{taken} damage`)
			dash(b, Vector3.xAxis)
			arena:frames(3)
			T.eq(b.Model:GetAttribute("Crumbs"), nil)
		end)

		T.it("Bread on a block leaves no crumbs", function()
			local a, b = pair(24)
			awake(a)
			block(b)
			arena:cast(a, "Bread", b)
			arena:finish(a, 120)
			arena:frames(20)
			T.eq(b.Model:GetAttribute("Crumbs"), nil)
		end)
	end)

	T.describe("live Pigeon: The Park", function()
		local function open(enemy: string?, more: number?): (any, any, any)
			local a, b = pair(10, enemy)
			for i = 1, more or 0 do
				arena:fighter("Gotham", i * 5 - 10, -14, a.Root.Position)
			end
			awake(a)
			arena:cast(a, "Domain", b)
			local domain
			for _ = 1, 200 do
				domain = arena:run(function()
					return domains.of(a)
				end)
				if domain and domain.Memory.OpenedAt and not scenes.isLocked(b) then
					break
				end
				arena:frames(6)
			end
			arena:frames(20)
			return a, b, domain
		end

		T.it("opens against everybody, and they have the bread", function()
			for _, enemy in ENEMIES do
				local _, b, domain = open(enemy)
				T.eq(#domain.Memory.Breads, 1, enemy)
				T.eq(domain.Memory.Breads[1].Holder, b, enemy)
			end
		end)
		T.it("one bread for every two of them", function()
			local _, _, domain = open(nil, 3)
			T.eq(#domain.Memory.Breads, 2)
		end)
		T.it("the flock pecks whoever stands, and a hit hands the bread on", function()
			local a, b, domain = open()
			local bread = domain.Memory.Breads[1]
			local full = b.State.hp
			arena:frames(180)
			assert(b.State.hp < full - 5, `{full - b.State.hp} damage in three seconds`)
			T.eq(deal(b, a, { Damage = 1, Stun = 4 }, "M1_1"), "Hit")
			T.eq(bread.Holder, a)
			local own = a.State.hp
			arena:frames(180)
			assert(a.State.hp < own - 2, "its friends don't care who has it")
			T.eq(deal(a, b, { Damage = 1, Stun = 4 }, "M1_1"), "Hit")
			T.eq(bread.Holder, b)
		end)
		T.it("the floor closes in, and it ends", function()
			local _, _, domain = open()
			arena:frames(60 * 9)
			assert(domain.Memory.Floor < Pigeon.Domain.Params.FloorFrom - 3, "the floor")
			arena:frames(60 * 11)
			T.eq(
				arena:run(function()
					return domains.of(domain.Owner)
				end),
				nil
			)
		end)
	end)

	T.it("nothing complained", function()
		local list = {}
		for _, text in arena:errors() do
			if string.find(text, "Pigeon") then
				table.insert(list, text)
			end
		end
		T.eq(table.concat(list, "\n"), "")
	end)
end

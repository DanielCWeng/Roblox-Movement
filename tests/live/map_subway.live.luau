--[[
	The Bishop Line: people ride it whatever else is going on, nobody is left in its doors, under it or behind, and it hits
	whoever stands on its track. docs/v3/MAP.md, section 10.
]]

local roblox = require("@lune/roblox")

local Arena = require("./Arena")
local Cast = require("../../tools/viewer/lib/Cast")
local Instances = require("../../tools/viewer/lib/Instances")
local Place = require("../../src/shared/Config/Place")

local Vector3, CFrame = roblox.Vector3, roblox.CFrame

local PLAN = Place.Subway
local TRAIN, LINE, TIME, FLOOR = PLAN.Train, PLAN.Line, PLAN.Timetable, PLAN.Floor
local FIRST, SECOND = PLAN.Stations[1], PLAN.Stations[2]
local ROOT = 3 -- of the root over the feet
local EAST = Vector3.new(1, 0, 0)
local LEG = TIME.StandSeconds + TIME.RideSeconds

return function(T: any)
	local arena = Arena.new({
		map = true,
		players = { { name = "Ann", ping = 0.06 }, { name = "Ben", ping = 0.2 } },
		clientFps = 30,
		serverFps = 30, -- the whole town and long rides: this keeps it bearable
		set = { "Place.Breakables.ReturnSeconds=6" },
	})
	arena:frames(40)
	local stage, server = arena.stage, arena.server
	local cast = Cast.find(stage)
	local ann, ben = stage:player("Ann"), stage:player("Ben")
	local fighters = arena.fighters
	local clockwork, scenes = arena:get("Core.Clockwork"), arena:get("Fight.Scenes")
	local breaks = arena:get("World.Breaks")
	local space = server:service("Workspace")

	local function train(): any
		return clockwork.subway(space:GetServerTimeNow())
	end
	local function until_(what: string, holds: (any) -> boolean)
		for _ = 1, LEG * 2.5 * 60 do
			if holds(train()) then
				return
			end
			arena:frames(1)
		end
		error(`{what}: never happened`, 2)
	end
	-- Puts the clock forward to when the train at this station still has so many seconds before it leaves.
	local function untilDocked(station: number, seconds: number)
		local now = space:GetServerTimeNow()
		local wanted = (station - 1) * LEG + TIME.StandSeconds - seconds
		stage.world.epoch += (wanted - now) % (LEG * 2)
		arena:frames(3)
	end
	local function untilRiding(share: number)
		until_("the ride", function(now)
			return not now.Stands and now.Until <= TIME.RideSeconds * (1 - share)
		end)
	end
	local function stand(player: any, x: number, y: number, z: number, look: any?): any
		local at = Vector3.new(x, y, z)
		local fighter = cast:become(player, "Gotham", CFrame.lookAt(at, at + (look or EAST)))
		player:aim(at + (look or EAST) * 60 + Vector3.new(0, 3, 0))
		arena:run(function()
			fighters.endProtection(fighter)
		end)
		return fighter
	end
	local function where(fighter: any): any
		return fighter.Root.Position
	end
	local function inTrain(fighter: any, x: number, z: number): boolean
		local at = where(fighter)
		return math.abs(at.X - x) < TRAIN.Length / 2
			and math.abs(at.Z - z) < TRAIN.Width / 2
			and math.abs(at.Y - FLOOR - ROOT) < 1.2
	end
	local function inCarriage(fighter: any): boolean
		return inTrain(fighter, PLAN.Carriage[1], PLAN.Carriage[2])
	end
	local function lost(fighter: any, frames: number): number
		local sum, before = 0, fighter.State.hp
		for _ = 1, frames do
			arena:frames(1)
			sum += math.max(0, before - fighter.State.hp)
			before = fighter.State.hp
		end
		return sum
	end

	T.describe("riding", function()
		T.it("two people ride a whole round, one of them with a ping of 200 ms", function()
			untilDocked(1, 8)
			local a = stand(ann, FIRST.X - 6, FLOOR, LINE.Z + 2)
			local b = stand(ben, FIRST.X + 15, FLOOR, LINE.Z - 3)
			local health = { a.State.hp, b.State.hp }
			for _, there in { SECOND, FIRST } do
				local offset = where(a).X - (if there == SECOND then FIRST.X else SECOND.X)
				untilRiding(0.3)
				T.truthy(inCarriage(a) and inCarriage(b), `on the way: {where(a)}, {where(b)}`)
				T.near(where(a).X - PLAN.Carriage[1], offset, 0.5, "Ann keeps her place on the train")
				until_("the arrival", function(now)
					return now.Stands and now.Doors > 0
				end)
				arena:frames(12)
				T.truthy(inTrain(a, there.X, LINE.Z), `Ann at {there.Name}: {where(a)}`)
				T.truthy(inTrain(b, there.X, LINE.Z), `Ben at {there.Name}: {where(b)}`)
			end
			T.eq(a.State.hp, health[1])
			T.eq(b.State.hp, health[2])
		end)

		T.it("one gets off and is on the platform", function()
			untilDocked(1, 8)
			local a = stand(ann, FIRST.X, FLOOR, LINE.Z, Vector3.new(0, 0, -1))
			ann:hold("W")
			arena:frames(60)
			ann:release("W")
			T.truthy(where(a).Z < LINE.Z - LINE.HalfWidth, `still aboard: {where(a)}`)
			T.near(where(a).Y, FLOOR + ROOT, 0.6)
		end)

		T.it("whoever stands in the door is in or out, never in between", function()
			for _, z in { 6.2, 7.0, 7.6, 8.4 } do
				untilDocked(1, 4)
				local a = stand(ann, FIRST.X + TRAIN.Doors[1], FLOOR, LINE.Z - z)
				local b = stand(ben, FIRST.X + TRAIN.Doors[3], FLOOR, LINE.Z + z)
				local health = a.State.hp
				untilRiding(0.2)
				for _, one in { a, b } do
					local at = where(one)
					local out = math.abs(at.Z - LINE.Z) >= LINE.HalfWidth - 0.6 and math.abs(at.Y - FLOOR - ROOT) < 1
					T.truthy(inCarriage(one) or out, `{z} from the middle: {at}`)
				end
				T.eq(a.State.hp, health, `{z} from the middle: squeezed`)
			end
		end)

		T.it("fights go on inside: a launch and a body on the floor stay on board", function()
			untilDocked(1, 5)
			local a = stand(ann, FIRST.X - 4, FLOOR, LINE.Z)
			local b = stand(ben, FIRST.X + 1, FLOOR, LINE.Z)
			untilRiding(0.02)
			local push = arena:get("Body.Push")
			local ragdoll = arena:get("Body.Ragdoll")
			arena:run(function()
				ragdoll.start(b, 120, true)
				push.launch(b, Vector3.new(0.4, 0, 1), { Distance = 30, Height = 12 }, 60)
			end)
			untilRiding(0.8)
			T.truthy(inCarriage(a), `Ann is at {where(a)}`)
			local at = where(b) - Vector3.new(PLAN.Carriage[1], FLOOR, PLAN.Carriage[2])
			T.truthy(math.abs(at.X) < 28 and math.abs(at.Z) < 7.5 and at.Y > 0 and at.Y < 11, `Ben is at {at}`)
			until_("the arrival", function(now)
				return now.Stands and now.Doors > 0
			end)
			T.truthy(where(b).X > SECOND.X - 30 and where(b).Z > 80, `Ben stayed behind: {where(b)}`)
		end)

		T.it("whoever comes down on the platform or onto the roof isn't carried off the map", function()
			untilDocked(1, 3)
			local a = stand(ann, FIRST.X, FLOOR + TRAIN.Height, LINE.Z)
			arena:frames(60 * 4)
			untilDocked(1, 9)
			arena:frames(60)
			local at = where(a)
			T.truthy(at.Y > LINE.Bed and at.Y < 0, `at {at}`)
			T.truthy(arena:get("Core.Underground").at(at - Vector3.new(0, 2, 0), 1), `in no room: {at}`)
		end)

		T.it("a K.O. on the way brings nobody down, and they come back in the town", function()
			untilDocked(2, 4)
			local a = stand(ann, SECOND.X, FLOOR, LINE.Z)
			untilRiding(0.3)
			T.truthy(inCarriage(a), `{where(a)}`)
			arena:run(function()
				arena:get("Fight.Hits").hurt(a, 1000, "Subway", true)
			end)
			arena:frames(30)
			T.truthy(a.State.dead)
			arena:frames(60 * 4)
			untilDocked(1, 9)
			arena:frames(60)
			local now = cast:of(ann)
			T.truthy(now and now ~= a and not now.State.dead, "Ann isn't back")
			T.near(where(now).Y, ROOT, 1.5)
		end)
	end)

	T.describe("with a scene or a domain", function()
		T.it("a cutscene: its cast stays at the platform and follows when it is over", function()
			untilDocked(1, 2.4)
			local a = stand(ann, FIRST.X - 8, FLOOR, LINE.Z)
			local b = stand(ben, FIRST.X - 2, FLOOR, LINE.Z)
			local scene = arena:run(function()
				return scenes.play("Gotham", "Awakening", { a, b }, fighters.feet(a))
			end)
			T.truthy(scene, "the scene didn't start")
			untilRiding(0.02)
			T.truthy(scenes.isLocked(a), "the scene is too short for this test")
			T.near(where(a).X, FIRST.X - 8, 1, "torn out of the scene")
			while scenes.isLocked(a) or scenes.isLocked(b) do
				arena:frames(6)
			end
			arena:frames(40)
			for _, one in { a, b } do
				local at = where(one)
				T.truthy(inCarriage(one) or inTrain(one, train().X, LINE.Z), `left behind at {at}`)
			end
		end)

		T.it("a domain cast on the way brings everybody back on board or into a station", function()
			untilDocked(1, 3)
			local a = stand(ann, FIRST.X - 8, FLOOR, LINE.Z)
			local b = stand(ben, FIRST.X + 4, FLOOR, LINE.Z)
			untilRiding(0.05)
			arena:run(function()
				arena:get("Fight.Awakenings").give(a)
			end)
			T.eq(arena:cast(a, "Domain", b), true)
			until_("the way in", function()
				return a.Arena ~= "Town"
			end)
			for _ = 1, 60 * 60 do
				if a.Arena == "Town" and b.Arena == "Town" then
					break
				end
				arena:frames(1)
			end
			T.eq(a.Arena .. b.Arena, "TownTown", "the domain never ended")
			arena:frames(60 * 4)
			untilDocked(1, 9)
			arena:frames(60)
			for _, player in { ann, ben } do
				local one = cast:of(player)
				local at = where(one)
				local room = arena:get("Core.Underground").at(at - Vector3.new(0, 1, 0), 1)
				T.truthy(room or math.abs(at.Y - ROOT) < 1.5, `{player.name} at {at}`)
			end
		end)
	end)

	T.describe("the track", function()
		T.it("hits whoever stands on it in the station: once, hard, and up to the platform", function()
			untilDocked(2, 3)
			local a = stand(ann, FIRST.X + 20, LINE.Bed, LINE.Z)
			until_("the train", function(now)
				return now.Warning and math.abs(now.X - FIRST.X) < 60
			end)
			T.near(lost(a, 60 * 5), PLAN.Damage, 0.5)
			T.truthy(where(a).Y > FLOOR + 1 or not inTrain(a, FIRST.X, LINE.Z), `under the train: {where(a)}`)
			T.truthy(math.abs(where(a).Z - LINE.Z) > LINE.HalfWidth - 0.5, `still on the track: {where(a)}`)
		end)
		T.it("also in the tunnel, and nobody ends up in a wall", function()
			untilDocked(1, 3)
			local a = stand(ann, 60, LINE.Bed, LINE.Z)
			T.near(lost(a, 60 * TIME.RideSeconds + 120), PLAN.Damage, 0.5)
			local room = arena:get("Core.Underground").at(where(a) - Vector3.new(0, 1, 0), 0.5)
			T.truthy(room, `at {where(a)}`)
		end)
		T.it("spares whoever steps into a niche", function()
			untilDocked(1, 3)
			local spots = {}
			for i, player in { ann, ben } do
				local niche = PLAN.Niches[i * 2]
				spots[i] = stand(player, niche.X, LINE.Bed, LINE.Z + niche.Side * (LINE.HalfWidth + 3.2))
			end
			local before = spots[1].State.hp
			T.eq(lost(spots[2], 60 * TIME.RideSeconds + 180), 0)
			T.eq(spots[1].State.hp, before)
		end)
	end)

	T.describe("under the table", function()
		T.it("whoever gets through a wall or the floor comes back into the subway", function()
			for _, at in { Vector3.new(-120, -55, 80), Vector3.new(30, -36, 92), Vector3.new(-120, -18, 132) } do
				local fighter = stand(ann, FIRST.X, FLOOR, 72)
				arena:run(function()
					fighters.place(fighter, CFrame.new(at))
				end)
				arena:frames(100)
				local now = where(fighter)
				T.truthy(now.Y < FLOOR + 5 and now.Y > LINE.Bed, `from {at} to {now}`)
				T.truthy(arena:get("Core.Underground").at(now - Vector3.new(0, 1, 0)), `from {at} to {now}`)
				T.falsy(fighter.State.dead)
			end
		end)
		T.it("a hard throw takes the tiles off the wall, and nobody gets through", function()
			local walls, push = arena:get("World.Walls"), arena:get("Body.Push")
			local north = FIRST.Box[2]
			local fighter = stand(ann, -84, FLOOR, north + 9, -Vector3.zAxis)
			local wall
			arena:run(function()
				wall = walls.inBox(CFrame.new(-84, FLOOR + 5, north), Vector3.one * 0.4)[1].Wall
				push.launch(fighter, -Vector3.zAxis, { Distance = 26, Height = 4 }, 40)
			end)
			local farthest = math.huge
			for _ = 1, 60 do
				arena:frames(1)
				farthest = math.min(farthest, where(fighter).Z)
			end
			T.truthy(next(wall.Gone), "all tiles still hang")
			T.truthy(farthest > north - 0.5, `it got to {farthest}`)
			T.truthy(farthest < north + 5, `it never reached the wall: {farthest}`)
		end)
		T.it("a pawn stands ready on the platform, and one can throw it down there", function()
			local spot = Place.Throwables.At[15]
			local a = stand(ann, spot[1] + 3, spot[3], spot[2] + 1)
			local b = stand(ben, spot[1] + 15, spot[3], spot[2])
			arena:frames(20)
			local throwables = arena:get("World.Throwables")
			local one = arena:run(function()
				return throwables.near(a)
			end)
			T.truthy(one, "nothing to take")
			arena:run(function()
				throwables.take(a, one)
			end)
			arena:frames(20)
			T.truthy(throwables.carriedBy(a), "the hands are empty")
			ann:aim(where(b) + Vector3.new(0, 2, 0))
			arena:frames(20)
			local health = b.State.hp
			ann:script("0.05 M1")
			arena:frames(60)
			T.near(b.State.hp, health - Place.Throwables.Damage, 0.6)
		end)
		T.it("the loose boards give way, and the other sock is behind them", function()
			local niche = PLAN.Niches[PLAN.LostProperty.Niche]
			local boards = assert(breaks.named("LooseBoards"), "there are no loose boards")
			local z = LINE.Z + niche.Side * (LINE.HalfWidth + 3)
			untilDocked(1, 11)
			stand(ann, niche.X, LINE.Bed, z, Vector3.new(0, 0, niche.Side))
			arena:frames(20)
			ann:script("0 M1")
			arena:frames(40)
			T.falsy(breaks.isWhole(boards), "a punch isn't enough")
			local found = 0
			for _, item in space:GetDescendants() do
				if item.ClassName == "ProximityPrompt" and item.Name == "Sock" then
					found += 1
					Instances.fire(item, "Triggered", ann.client.serverPlayer)
				end
			end
			T.eq(found, 1)
			arena:frames(10)
			T.truthy(space:FindFirstChild("SecondSock", true), "the drawer still has only one")
			T.falsy(space:FindFirstChild("OtherSock", true), "it is still on the shelf")
			T.falsy(table.find(Place.Secrets, "Sock"), "the saved list has changed")
		end)
	end)

	-- The last one: afterwards Ben is gone.
	T.it("leaving the game on board leaves nothing behind", function()
		untilDocked(1, 4)
		stand(ben, FIRST.X, FLOOR, LINE.Z)
		untilRiding(0.4)
		local fighter = cast:of(ben)
		T.truthy(inCarriage(fighter), `{where(fighter)}`)
		stage.world:leave(ben.client)
		table.remove(stage.players, table.find(stage.players, ben))
		arena:frames(60 * 4)
		untilDocked(1, 9)
		arena:frames(60)
		for _, one in fighters.all() do
			T.truthy(one ~= fighter, "still among the fighters")
		end
		T.falsy(space:FindFirstChild("Ben", true), "the body is still there")
	end)

	T.eq(table.concat(arena:errors(), "\n"), "")
end

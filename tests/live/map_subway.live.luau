--[[
	The Bishop Line: the train hits whoever is on its track, wherever they stand and however bad their line is, and nobody
	else; one can drop onto its roof and ride; the hall under the table counts as on the map, and its tiles come off.
	docs/v3/MAP.md, section 10.
]]

local roblox = require("@lune/roblox")

local Arena = require("./Arena")
local Cast = require("../../tools/viewer/lib/Cast")
local Instances = require("../../tools/viewer/lib/Instances")
local Place = require("../../src/shared/Config/Place")

local Vector3, CFrame = roblox.Vector3, roblox.CFrame

local PLAN = Place.Subway
local TRAIN, LINE, HALL, FLOOR = PLAN.Train, PLAN.Line, PLAN.Hall, PLAN.Floor
local ROOT = 3 -- of the root over the feet
local EAST = Vector3.new(1, 0, 0)
local EVERY = PLAN.EverySeconds
local LASTS = (HALL[3] - HALL[1] + PLAN.Tunnel.Deep * 2 + TRAIN.Length) / PLAN.Speed

return function(T: any)
	local arena = Arena.new({
		map = true,
		players = { { name = "Ann", ping = 0.06 }, { name = "Ben", ping = 0.2 } },
		clientFps = 30,
		serverFps = 30, -- the whole town: this keeps it bearable
		set = { "Place.Breakables.ReturnSeconds=6" },
	})
	arena:frames(40)
	local stage, server = arena.stage, arena.server
	local cast = Cast.find(stage)
	local ann, ben = stage:player("Ann"), stage:player("Ben")
	local fighters = arena.fighters
	local clockwork, underground = arena:get("Core.Clockwork"), arena:get("Core.Underground")
	local breaks = arena:get("World.Breaks")
	local space = server:service("Workspace")

	-- Puts the clock forward to so many seconds before the next train starts. direction: 1 or -1, or nil for either.
	local function before(seconds: number, direction: number?)
		local now = space:GetServerTimeNow()
		local skip = (-seconds - now) % EVERY
		if direction and clockwork.subway(now + skip + seconds + 0.01).Direction ~= direction then
			skip += EVERY
		end
		stage.world.epoch += skip
		arena:frames(3)
	end
	-- Seconds after its start in which the nose of the train is at an x.
	local function reaches(x: number, direction: number): number
		return (x * direction + LASTS * PLAN.Speed / 2 - TRAIN.Length / 2) / PLAN.Speed
	end
	-- Until the train has gone through.
	local function through()
		arena:frames(math.ceil((clockwork.subway(space:GetServerTimeNow()).Until + LASTS + 0.4) * 60))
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
	local function inRoom(fighter: any): any
		return underground.at(where(fighter) - Vector3.new(0, 1, 0), 0.5)
	end

	T.describe("the train", function()
		-- Both ways, along the whole track and across it, in the mouths of the tunnels, with 60 and 200 ms.
		T.it("hits whoever is on the track, once, and throws them onto a platform", function()
			local spots = {
				{ HALL[1] - 2, 0 },
				{ HALL[1] + 10, 7 },
				{ -140, 0 },
				{ -60, 5 },
				{ -20, -7.3 },
				{ 0, 0 },
				{ 33, 7.3 },
				{ 60, -3 },
				{ 110, 2 },
				{ 168, 0 },
				{ HALL[3] - 10, -7 },
				{ HALL[3] + 2, 3 },
			}
			for i = 1, #spots, 2 do
				for _, direction in { 1, -1 } do
					local first = if direction > 0 then spots[i][1] else spots[i + 1][1]
					local gap = math.abs(spots[i + 1][1] - spots[i][1]) / PLAN.Speed
					before(1.2 - reaches(first, direction), direction)
					local pair = {
						stand(ann, spots[i][1], LINE.Bed, LINE.Z + spots[i][2]),
						stand(ben, spots[i + 1][1], LINE.Bed, LINE.Z + spots[i + 1][2]),
					}
					local lost, last = { 0, 0 }, { pair[1].State.hp, pair[2].State.hp }
					for _ = 1, math.ceil((1.2 + gap + 2.5) * 60) do
						arena:frames(1)
						for k, one in pair do
							lost[k] += math.max(0, last[k] - one.State.hp)
							last[k] = one.State.hp
						end
					end
					for k, one in pair do
						local spot, at = spots[i + k - 1], where(one)
						local name = `from {spot[1]}, {spot[2]}, way {direction}`
						-- Whoever is thrown against something hard loses a little more: the game's own rule.
						local wall = Place.WallHit.Damage
						T.truthy(
							math.abs(lost[k] - PLAN.Damage) < 0.6 or math.abs(lost[k] - PLAN.Damage - wall) < 0.6,
							`{name}: lost {lost[k]}`
						)
						T.truthy(math.abs(at.Z - LINE.Z) > LINE.HalfWidth - 1, `{name}: still on the track, {at}`)
						T.near(at.Y, FLOOR + ROOT, 3, `{name}: height, {at}`)
						T.truthy(inRoom(one), `{name}: in no room, {at}`)
					end
				end
			end
		end)
		T.it("spares whoever stands on a platform, on a bridge or on the stairs", function()
			for i, pair in
				{
					{ { -40, FLOOR, 11 }, { 90, FLOOR, -11 } },
					{ { 60, FLOOR + PLAN.Bridges.Height, 0 }, { -140, FLOOR + PLAN.Bridges.Height, 4 } },
				}
			do
				before(1.2)
				local a = stand(ann, pair[1][1], pair[1][2], pair[1][3])
				local b = stand(ben, pair[2][1], pair[2][2], pair[2][3])
				local health = { a.State.hp, b.State.hp }
				through()
				T.eq(a.State.hp, health[1], `Ann, {i}`)
				T.eq(b.State.hp, health[2], `Ben, {i}`)
				T.near(where(a).X, pair[1][1], 1.5)
				T.near(where(b).X, pair[2][1], 1.5)
			end
		end)
		T.it("spares whoever has jumped off the track in time, also with 200 ms", function()
			before(1)
			local b = stand(ben, 0, FLOOR, 9.6, Vector3.new(0, 0, 1))
			ben:hold("W")
			local health = b.State.hp
			through()
			ben:release("W")
			T.eq(b.State.hp, health)
		end)
		T.it("can be ridden on its roof from bridge to bridge, and leaves its riders in the hall", function()
			for _, one in { { ann, 1 }, { ben, -1 } } do
				local from = -48 * one[2] -- just past a bridge
				before(0.5 - reaches(from, one[2]), one[2])
				local fighter = stand(one[1], from, FLOOR + 40, LINE.Z)
				local health = fighter.State.hp
				-- Held over the track until the train is under them.
				local root = one[1].client:service("Workspace"):FindFirstChild(one[1].name, true)
				T.truthy(root, "no body")
				local far = -math.huge
				for _ = 1, math.ceil(4.5 * 60) do
					local train = clockwork.subway(space:GetServerTimeNow())
					if train.Running and (train.X - from) * one[2] > 0 and far == -math.huge then
						far = 0
						arena:run(function()
							fighters.place(
								fighter,
								CFrame.new(train.X + 14 * one[2], FLOOR + TRAIN.Height + 0.5, LINE.Z)
							)
						end)
					end
					arena:frames(1)
					if far >= 0 then
						far = math.max(far, (where(fighter).X - from) * one[2])
					end
				end
				T.truthy(far > 75, `carried {far} studs`)
				T.truthy(inRoom(fighter), `left at {where(fighter)}`)
				T.truthy(health - fighter.State.hp <= Place.WallHit.Damage + 0.1, "the ride hurts")
			end
		end)
		T.it("is announced before it comes, and is away most of the time", function()
			before(PLAN.WarnSeconds - 0.5)
			stand(ann, 20, FLOOR, 30)
			arena:frames(60)
			local client = ann.client:service("CollectionService")
			local red, blinking = 0, 0
			for _, rail in client:GetTagged("SubwayRail") do
				red += if rail.Material == roblox.Enum.Material.Neon then 1 else 0
			end
			T.truthy(red > 0, "no rail is red")
			for _, board in client:GetTagged("SubwayClock") do
				for _, label in board:GetDescendants() do
					blinking += if label.Name == "Where" and string.find(label.Text, "stand back") then 1 else 0
				end
			end
			T.eq(blinking, 2, "clocks that say so")
			through()
			arena:frames(30)
			T.falsy(ann.client:service("Workspace"):FindFirstChild("BishopLine"), "the train is still drawn")
		end)
	end)

	T.describe("under the table", function()
		T.it("whoever gets through a wall or the floor comes back into the hall", function()
			before(40)
			for _, at in
				{ Vector3.new(-120, FLOOR - 20, 60), Vector3.new(30, FLOOR - 9, 0), Vector3.new(-20, FLOOR + 9, 96) }
			do
				local fighter = stand(ann, 0, FLOOR, 40)
				arena:run(function()
					fighters.place(fighter, CFrame.new(at))
				end)
				arena:frames(110)
				local now = where(fighter)
				T.near(now.Y, FLOOR + ROOT, 2, `from {at} to {now}`)
				T.truthy(inRoom(fighter), `from {at} to {now}`)
				T.falsy(fighter.State.dead)
			end
		end)
		T.it("a K.O. down there brings one back into the town", function()
			local a = stand(ann, 20, FLOOR, 40)
			arena:run(function()
				arena:get("Fight.Hits").hurt(a, 1000, "Subway", true)
			end)
			arena:frames(60 * 7)
			local now = cast:of(ann)
			T.truthy(now and now ~= a and not now.State.dead, "Ann isn't back")
			T.near(where(now).Y, ROOT, 1.5)
		end)
		T.it("whoever casts a domain in the hall comes back into the hall", function()
			before(30)
			local a, b = stand(ann, -20, FLOOR, 30), stand(ben, -10, FLOOR, 30)
			arena:run(function()
				arena:get("Fight.Awakenings").give(a)
			end)
			T.eq(arena:cast(a, "Domain", b), true)
			local been = false
			for _ = 1, 60 * 70 do
				arena:frames(1)
				been = been or a.Arena ~= "Town"
				if been and a.Arena == "Town" and b.Arena == "Town" then
					break
				end
			end
			T.truthy(been and a.Arena == "Town" and b.Arena == "Town", "the domain never began or never ended")
			arena:frames(60 * 2)
			for _, player in { ann, ben } do
				local one = cast:of(player)
				local at = where(one)
				T.truthy(inRoom(one) or math.abs(at.Y - ROOT) < 1.5, `{player.name} at {at}`)
			end
		end)
		T.it("a hard throw takes the tiles off a wall and a column, and nobody gets through", function()
			before(40)
			local walls, push = arena:get("World.Walls"), arena:get("Body.Push")
			-- x and z of the face, and which way it is thrown.
			for _, one in { { -20, HALL[2], -1 }, { 40, PLAN.Columns.Z - PLAN.Columns.Width / 2, 1 } } do
				local x, face, way = one[1], one[2], one[3]
				local fighter = stand(ann, x, FLOOR, face - way * 9, Vector3.zAxis * way)
				local wall
				arena:run(function()
					wall = walls.inBox(CFrame.new(x, FLOOR + 5, face), Vector3.one * 0.4)[1].Wall
					push.launch(fighter, Vector3.zAxis * way, { Distance = 26, Height = 4 }, 40)
				end)
				local farthest = -math.huge
				for _ = 1, 60 do
					arena:frames(1)
					farthest = math.max(farthest, (where(fighter).Z - face) * way)
				end
				T.truthy(next(wall.Gone), `{face}: all tiles still hang`)
				T.truthy(farthest < 0.5, `{face}: it got {farthest} into it`)
				T.truthy(farthest > -5, `{face}: it never reached it: {farthest}`)
			end
		end)
		T.it("a pawn stands ready on the platform, and one can throw it down there", function()
			local at = Place.Throwables.At
			local spot = at[#at - 1] -- the last three stand down here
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
		T.it("no staircase is burnt out: its lamps hang low and shine less than those of the hall", function()
			local folder = stage:player("Ann").client:service("Workspace")
			local waysDown = arena:get("Core.WaysDown")
			local ways = waysDown.all()
			local checked = 0
			for _, way in ways do
				local floor = if way.Plan.Turn then way.Floors[1] else nil
				if not floor then
					continue
				end
				checked += 1
				local box = floor.Box
				local x, z = (box[1] + box[3]) / 2, (box[2] + box[4]) / 2
				stand(ann, x, floor.Y + ROOT, z)
				arena:frames(90)
				-- On the wall beside the lamp, a little higher than somebody's head.
				local wall = Vector3.new(box[1], floor.Y + 9, z)
				local sum = 0
				for _, item in folder:GetDescendants() do
					if item:IsA("PointLight") and item.Parent:HasTag("SubwayLamp") then
						local away = (item.Parent.Position - wall).Magnitude
						sum += item.Brightness * math.max(0, 1 - away / item.Range) ^ 2
					end
				end
				T.truthy(sum > 0.12, `dark: {sum}`)
				T.truthy(sum < 0.9, `burnt out: {sum}`)
			end
			local turned = 0
			for _, entrance in Place.Subway.Entrances do
				turned += if entrance.Turn then 1 else 0
			end
			T.eq(checked, turned)
			T.truthy(checked > 0, "no staircase turns a corner")
		end)

		T.it("the loose boards give way, and the other sock is behind them", function()
			local boards = assert(breaks.named("LooseBoards"), "there are no loose boards")
			before(40)
			stand(ann, PLAN.LostProperty.X, FLOOR, HALL[4] + 3, Vector3.zAxis)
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

	T.eq(table.concat(arena:errors(), "\n"), "")
end

--[[
	Walls that break: what breaks them, what must not break, how it grows back, and that a hole is a doorway for everybody at
	any ping. docs/v3/MAP.md, section 5.
]]

local roblox = require("@lune/roblox")

local Arena = require("./Arena")
local Art = require("../../src/shared/Config/Art")
local Cast = require("../../tools/viewer/lib/Cast")
local Place = require("../../src/shared/Config/Place")

local Vector3, CFrame = roblox.Vector3, roblox.CFrame
local RETURN = 5
local BIG_SKILL = "TableSlam" -- of Magnus: 14 damage, a wide cone
local SOUTH = Vector3.zAxis
local PLASTER = { X = -164, Z = 113 } -- the north wall of the Cold Room, two studs thick

return function(T: any)
	local arena = Arena.new({
		map = true,
		players = { { name = "Ann", ping = 0.2 }, { name = "Ben", ping = 0.06, fps = 20 } },
		clientFps = 60,
		set = {
			`Place.Walls.ReturnSeconds={RETURN}`,
			`Place.Walls.QuietSeconds={RETURN}`,
			`Place.Breakables.ReturnSeconds={RETURN}`,
		},
	})
	arena:frames(40)
	local stage, server = arena.stage, arena.server
	local cast = Cast.find(stage)
	local ann, ben = stage:player("Ann"), stage:player("Ben")
	local place, walls, breaks = arena:get("World.Place"), arena:get("World.Walls"), arena:get("World.Breaks")
	local push = arena:get("Body.Push")
	local space = server:service("Workspace")

	local function census(): { [any]: string }
		local all = {}
		for _, part in space.Place:GetDescendants() do
			if part:IsA("BasePart") and part.Anchored and not part:FindFirstAncestor("Clockwork") then
				all[part] =
					`{part:GetFullName()} {part.Size} {part.CFrame} {part.Color} {part.Transparency} {part.CanCollide}`
			end
		end
		return all
	end
	local before = census()
	local function parts(): number
		local count = 0
		for _, item in space.Place:GetDescendants() do
			count += if item:IsA("BasePart") then 1 else 0
		end
		return count
	end
	local atFirst = parts()

	local messages: { any } = {}
	local net = arena:get("Shared.Net")
	local tell = net.tell
	net.tell = function(channel, players, message)
		if channel == "World" then
			table.insert(messages, message)
		end
		return tell(channel, players, message)
	end
	local function heard(kind: string): number
		local count = 0
		for _, message in messages do
			count += if message.Kind == kind then 1 else 0
		end
		return count
	end

	local heal: () -> ()
	local function wallAt(x: number, y: number, z: number): any
		heal() -- of whatever the test before has left
		local found = arena:run(function()
			return walls.inBox(CFrame.new(x, y, z), Vector3.one * 0.4)
		end)
		return assert(found[1], `no wall at {x}, {y}, {z}`).Wall
	end
	local function gone(wall: any): number
		local count = 0
		for _ in wall.Gone do
			count += 1
		end
		return count
	end
	local function blow(at: any, power: number, radius: number?)
		arena:run(function()
			place.breakAt(at, radius or 3, power, nil)
		end)
		arena:frames(2)
	end
	heal = function()
		arena:run(function()
			for _, wall in walls.all() do
				if not walls.isWhole(wall) or next(wall.Hurt) then
					walls.heal(wall)
				end
			end
		end)
		arena:frames(20)
	end
	local function stand(player: any, x: number, z: number, look: any): any
		local fighter = cast:become(player, "Gotham", CFrame.lookAt(Vector3.new(x, 0, z), Vector3.new(x, 0, z) + look))
		arena:frames(30)
		player:aim(Vector3.new(x, 3, z) + look * 60)
		arena:run(function()
			arena.fighters.endProtection(fighter)
		end)
		return fighter
	end
	local function throw(fighter: any, direction: any, distance: number, height: number)
		arena:run(function()
			push.launch(fighter, direction, { Distance = distance, Height = height }, 40)
		end)
	end
	local function away(fighter: any)
		arena:run(function()
			arena.fighters.place(fighter, CFrame.new(0, 3, 30))
		end)
	end
	local function onScreen(player: any, id: number): any
		return player.client:service("Workspace"):FindFirstChild(`Holes{id}`, true)
	end

	T.describe("a wall", function()
		T.it("cracks under a weak blow, and the second one goes through", function()
			local wall = wallAt(PLASTER.X, 4, PLASTER.Z)
			local at = Vector3.new(PLASTER.X, 4, PLASTER.Z - 1)
			blow(at, 1)
			T.eq(gone(wall), 0)
			T.truthy(wall.Part:GetAttribute("Cracks"), "no cracks")
			blow(at, 1)
			T.truthy(gone(wall) > 0, "it holds")
			T.falsy(wall.Part.Parent, "the whole wall is still there")
			arena:frames(12)
			local seen = onScreen(ben, wall.Id)
			T.truthy(seen, "Ben sees no hole")
			T.eq(seen:GetAttribute("Gone"), wall.Holes:GetAttribute("Gone"))
			heal()
			T.truthy(wall.Part.Parent, "it isn't whole again")
			T.falsy(onScreen(ben, wall.Id), "Ben still sees the hole")
		end)
		T.it("loses more to an awakened blow and most to a domain", function()
			local wall, taken = wallAt(PLASTER.X, 4, PLASTER.Z), {}
			for power = 1, 3 do
				blow(Vector3.new(PLASTER.X, 5, PLASTER.Z - 1), power)
				if power == 1 then
					blow(Vector3.new(PLASTER.X, 5, PLASTER.Z - 1), power)
				end
				taken[power] = gone(wall)
				heal()
			end
			print(`  panels gone of {#wall.Cut.Panels}: {table.concat(taken, ", ")}`)
			T.truthy(taken[1] < taken[2] and taken[2] < taken[3], table.concat(taken, ", "))
		end)
		T.it("takes a real skill for what it is: a big one goes through, a punch does nothing", function()
			local wall = wallAt(PLASTER.X, 4, PLASTER.Z)
			local fighter = arena:fighter("Magnus", PLASTER.X, PLASTER.Z - 5, Vector3.new(PLASTER.X, 0, PLASTER.Z))
			arena:cast(fighter, "M1_1")
			arena:finish(fighter)
			T.falsy(next(wall.Hurt) or next(wall.Gone), "a punch leaves its mark")
			arena:frames(30)
			T.truthy(arena:cast(fighter, BIG_SKILL))
			arena:finish(fighter)
			T.truthy(gone(wall) > 0, "it holds")
			away(fighter)
		end)
		T.it("holds a weak throw and cracks", function()
			local wall = wallAt(PLASTER.X, 4, PLASTER.Z)
			local dummy = arena:fighter("Dummy", PLASTER.X, PLASTER.Z - 6)
			throw(dummy, SOUTH, 10, 2)
			arena:frames(60)
			T.eq(gone(wall), 0)
			T.truthy(next(wall.Hurt), "no cracks")
			T.truthy(dummy.Root.Position.Z < PLASTER.Z - 1.5, `at {dummy.Root.Position}`)
			away(dummy)
			heal()
		end)
		T.it("doesn't stop a hard throw", function()
			local wall = wallAt(PLASTER.X, 4, PLASTER.Z)
			local dummy = arena:fighter("Dummy", PLASTER.X, PLASTER.Z - 9)
			throw(dummy, SOUTH, 26, 4)
			arena:frames(90)
			T.truthy(gone(wall) > 0, "no hole")
			T.truthy(dummy.Root.Position.Z > PLASTER.Z + 6, `at {dummy.Root.Position}`)
			away(dummy)
			heal()
		end)
		T.it("doesn't catch a player at 200 ms either, and the hole is a doorway for walking and dashing", function()
			local wall = wallAt(PLASTER.X, 4, PLASTER.Z)
			local fighter = stand(ann, PLASTER.X, PLASTER.Z - 9, SOUTH)
			throw(fighter, SOUTH, 26, 4)
			local own, stuck, last = ann:root(), 0, -math.huge
			for _ = 1, 80 do
				arena:frames(1)
				local z = own.Position.Z
				if z > PLASTER.Z - 4 and z < PLASTER.Z + 4 and z - last < 0.02 then
					stuck += 1
				end
				last = z
			end
			T.eq(stuck, 0, "frames in which it stood still in the wall")
			T.truthy(own.Position.Z > PLASTER.Z + 8, `own screen: {own.Position}`)
			T.near((own.Position - fighter.Root.Position).Magnitude, 0, 1.5, "the server has them elsewhere")
			T.truthy(gone(wall) > 0, "no hole")
			arena:frames(90)
			-- Back on foot, and in again with a dash.
			ann:aim(own.Position - SOUTH * 60)
			ann:script("0.1 W:1.4")
			arena:frames(100)
			T.truthy(own.Position.Z < PLASTER.Z - 3, `walking: {own.Position}`)
			blow(Vector3.new(own.Position.X, 3, PLASTER.Z - 1), 2)
			fighter = stand(ann, PLASTER.X, PLASTER.Z - 6, SOUTH)
			ann:script("0 Q+W")
			arena:frames(50)
			T.truthy(
				own.Position.Z > PLASTER.Z + 4 or ann:root().Position.Z > PLASTER.Z + 4,
				`dashing: {ann:root().Position}`
			)
			away(fighter)
			heal()
		end)
	end)

	T.it("grows back panel by panel, but never where somebody stands", function()
		local wall = wallAt(PLASTER.X, 4, PLASTER.Z)
		blow(Vector3.new(PLASTER.X, 5, PLASTER.Z - 1), 3)
		local most = gone(wall)
		local fighter = stand(ann, PLASTER.X, PLASTER.Z, SOUTH)
		T.near(fighter.Root.Position.Z, PLASTER.Z, 0.5, "there is no room in the hole")
		local steps, left = 0, most
		for _ = 1, 60 * (RETURN + 14) do
			arena:frames(1)
			local now = gone(wall)
			if now ~= left then
				T.truthy(left - now <= 2, `{left - now} panels at once`)
				steps += 1
				left = now
			end
		end
		T.truthy(steps > 1, "nothing grew")
		T.truthy(left > 0, "it closed around somebody")
		local at = ann:root().Position
		T.near(at.Z, PLASTER.Z, 0.5)
		ann:script("0 W:0.8")
		arena:frames(60)
		T.truthy(ann:root().Position.Z > PLASTER.Z + 4, `they are caught at {ann:root().Position}`)
		arena:frames(60 * 6)
		T.truthy(walls.isWhole(wall), `{gone(wall)} panels never came back`)
		T.eq(wall.Part.Parent, wall.Home)
	end)

	T.describe("what must stand", function()
		T.it("the leaderboards, the tower, the ground, the rim and the ways up", function()
			local kept = {}
			local tags = server:service("CollectionService")
			for _, tag in { "Board", "Screen", "Dial", "Interest", "Weight" } do
				for _, item in tags:GetTagged(tag) do
					kept[item] = item.Parent
				end
			end
			for _, name in { "Ground", "Rim", "Board" } do
				for _, item in space.Place[name]:GetDescendants() do
					if item:IsA("BasePart") and item.CanCollide and not breaks.of(item) then
						kept[item] = item.Parent
					end
				end
			end
			local hall, tower = Place.Districts.TournamentHall.At, Place.Districts.ClockTower.At
			for _, at in { { hall[1] - 38, hall[2] }, { hall[1] + 38, hall[2] }, { tower[1], tower[2] }, { 0, 0 } } do
				for _, high in { 4, 12, 22 } do
					blow(Vector3.new(at[1], high, at[2]), 3, 20)
				end
			end
			blow(Vector3.new(Place.Express.X - 5, 3, 60), 3, 12)
			for item, home in kept do
				T.eq(item.Parent, home, `{item:GetFullName()} is gone`)
			end
			heal()
		end)
		T.it("whatever a client says", function()
			local wall = wallAt(PLASTER.X, 4, PLASTER.Z)
			local lie = { Kind = "Break", Blows = { { Walls = { wall.Id, "!" }, From = Vector3.zero, Power = 3 } } }
			ann:fire("World", lie)
			for _, item in ann.client:service("Workspace"):GetDescendants() do
				if item:IsA("BasePart") and item:GetAttribute("Wall") == wall.Id then
					item:Destroy()
					break
				end
			end
			arena:frames(30)
			T.truthy(walls.isWhole(wall))
			T.truthy(ben.client:service("Workspace"):FindFirstChild("Place"), "Ben has no map")
		end)
	end)

	T.it("a front that has lost its columns comes down once, and only comes back after them", function()
		table.clear(messages)
		local load, columns = {}, {}
		for _, wall in walls.all() do
			if wall.Section == "HallFront" then
				table.insert(if wall.Role == "Load" then load else columns, wall)
			end
		end
		for _, x in { -188, -164, -140, -116 } do
			blow(Vector3.new(x, 6, -116), 2, 3)
		end
		arena:frames(20)
		T.truthy(walls.isWhole(load[1]), "it doesn't wait")
		arena:frames(60)
		for _, wall in load do
			T.truthy(gone(wall) > #wall.Cut.Panels * 0.9, `{wall.Id} still hangs there`)
		end
		T.eq(heard("Creak"), 1)
		local together = false
		for _ = 1, 60 * 60 do
			arena:frames(1)
			local standing = 0
			for _, wall in columns do
				standing += if walls.holds(wall) then 1 else 0
			end
			for _, wall in load do
				if gone(wall) < #wall.Cut.Panels and standing < Place.Sections.HallFront.Least then
					together = true
				end
			end
			if
				walls.isWhole(load[1])
				and walls.isWhole(load[2])
				and walls.isWhole(load[3])
				and walls.isWhole(load[4])
			then
				break
			end
		end
		T.falsy(together, "the roof was back before what carries it")
		T.truthy(walls.isWhole(load[1]), "it never came back")
		T.eq(heard("Creak"), 1, "it fell again")
		heal()
	end)

	T.describe("no lag", function()
		T.it("many breaks in one step are one message", function()
			table.clear(messages)
			arena:run(function()
				for x = -188, -116, 8 do
					place.breakAt(Vector3.new(x, 5, -171), 4, 3, nil)
				end
			end)
			arena:frames(1)
			T.eq(heard("Break"), 1)
			heal()
		end)
		T.it("a war leaves a bounded number of parts and pieces", function()
			local most, flying, scars = 0, { High = 0, Low = 0 }, { High = 0, Low = 0 }
			local settings = stage:module(ben, "Modes.Settings")
			for _, level in { "High", "Low" } do
				ben.client.scheduler:spawn(settings.set, "Effects", level)
				stand(ben, -136, -92, -SOUTH)
				arena:frames(6)
				local rubble, marks = stage:module(ben, "World.Rubble"), stage:module(ben, "World.Scars")
				for round = 0, 2 do
					for x = -188, -116, 9 do
						arena:run(function()
							place.breakAt(Vector3.new(x, 4 + round * 5, -171), 5, 3, nil)
							place.breakAt(Vector3.new(x, 4 + round * 5, -116), 5, 3, nil)
							place.breakAt(Vector3.new(x + 304, 4 + round * 5, -174), 5, 3, nil)
						end)
						arena:frames(2)
						if x % 36 == 28 then
							most = math.max(most, parts() - atFirst)
						end
						flying[level] = math.max(flying[level], rubble.count())
						scars[level] = math.max(scars[level], marks.count())
					end
				end
				arena:frames(30)
				heal()
			end
			print(
				`  most parts beyond the town's own: {most}; pieces in the air or lying: High {flying.High}, Low {flying.Low}`
			)
			print(`  cracks and torn edges: High {scars.High}, Low {scars.Low}`)
			T.truthy(most <= Place.Walls.MostExtraParts, `{most} more parts`)
			for level, count in flying do
				T.truthy(count <= Art.Limits[level].Rubble and count > 0, `{level}: {count} pieces`)
				T.truthy(scars[level] <= Art.Limits[level].Scars, `{level}: {scars[level]} marks`)
			end
		end)
	end)

	T.it("whoever comes later sees the same holes", function()
		local wall = wallAt(PLASTER.X, 4, PLASTER.Z)
		blow(Vector3.new(PLASTER.X, 5, PLASTER.Z - 1), 2)
		local cid = stage.world:join({ name = "Cid", ping = 0.05 })
		arena:frames(60)
		local copy = cid:service("Workspace"):FindFirstChild(`Holes{wall.Id}`, true)
		T.truthy(copy, "no hole for them")
		T.eq(copy:GetAttribute("Gone"), wall.Holes:GetAttribute("Gone"))
		stage.world:leave(cid)
		heal()
	end)

	T.it("in the end every part is where it was, and the same one", function()
		for _ = 1, 60 do
			arena:frames(60)
			if parts() == atFirst then
				break
			end
		end
		local after, wrong = census(), {}
		for part, was in before do
			if after[part] ~= was and not string.find(was, "Express") then
				table.insert(wrong, `{was} is now {after[part]}`)
			end
		end
		for part, is in after do
			if not before[part] then
				table.insert(wrong, `new: {is}`)
			end
		end
		T.eq(table.concat(wrong, "\n"), "")
		T.eq(walls.extra(), 0)
	end)
	T.eq(table.concat(arena:errors(), "\n"), "")
end

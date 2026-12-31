--[[
	The map as somebody on foot meets it: every place that promises a way up has one, and from everywhere there is a way
	back to the Board (docs/v3/MAP.md, sections 1, 2 and 4).
]]

local roblox = require("@lune/roblox")

local Arena = require("./Arena")
local Place = require("../../src/shared/Config/Place")
local Walker = require("./Walker")

local Vector3, CFrame = roblox.Vector3, roblox.CFrame

-- The highest floor people are meant to reach in each district.
local TOPS = {
	{ "ClockTower", Place.Tower.Terrace },
	{ "ClockTower", Place.Tower.Roof },
	{ "StudioRow", 24 },
	{ "StudioRow", 32 },
	{ "BookStacks", 12 },
	{ "BookStacks", 24 },
	{ "Park", Place.Park.StageHeight },
}
for name, district in Place.Districts do
	if not district.Open and name ~= "ClockTower" then
		table.insert(TOPS, { name, district.Top })
	end
end

return function(T: any)
	-- What is broken stays broken.
	local arena = Arena.new({
		map = true,
		players = {},
		set = { "Place.Subway.EverySeconds=100000", "Place.Breakables.ReturnSeconds=1000" },
	})
	arena:frames(5)
	local breaks, underground = arena:get("World.Breaks"), arena:get("Core.Underground")
	arena:run(function()
		breaks.smash({ breaks.named("LooseBoards") }, Vector3.zero, 1, nil)
	end)
	arena:frames(5) -- they come off with the next step
	-- Over the ceilings of the subway there is nothing: RescueSystem has whoever slips out there back in a room at once.
	local walker = Walker.new(arena.server, function(at)
		return at.Y > -Place.Table.Depth or underground.at(at, Place.Rescue.Slack) ~= nil
	end)
	print(`  {#walker.spots} places a body fits on`)
	local board = walker:at(6, 6)
	walker:explore(board)

	T.it("every spawn point is clear and leads to the Board", function()
		local spawns = table.clone(Place.Spawns)
		table.insert(spawns, Place.FirstSpawn)
		local wrong = {}
		for i, spawn in spawns do
			for x = -4, 4, 2 do
				for z = -4, 4, 2 do
					local hit = walker:floor(spawn[1] + x, 20, spawn[2] + z) -- from under the bridges
					T.near(hit.Position.Y, 0, 0.7, `spawn {i}: the ground`)
					T.truthy(
						walker:free(spawn[1] + x, hit.Position.Y, spawn[2] + z),
						`spawn {i}: something is in the way`
					)
				end
			end
			local spot = walker:at(spawn[1], spawn[2])
			if not (spot and spot.Back and spot.Reached) then
				table.insert(wrong, `spawn {i} is cut off`)
			end
		end
		T.eq(table.concat(wrong, "\n"), "")
	end)

	T.it("every height the map promises can be reached", function()
		local wrong = {}
		for _, top in TOPS do
			local district = Place.Districts[top[1]]
			local count = 0
			for _, spot in walker.spots do
				if
					spot.Reached
					and math.abs(spot.Y - top[2]) < 0.6
					and math.abs(spot.X - district.At[1]) < district.Size[1] / 2 + 14
					and math.abs(spot.Z - district.At[2]) < district.Size[2] / 2 + 14
				then
					count += 1
				end
			end
			if count < 5 then
				table.insert(wrong, `{top[1]} at {top[2]}: {count} spots`)
			end
		end
		T.eq(table.concat(wrong, "\n"), "")
	end)

	T.it("nobody can get stuck", function()
		local wrong = {}
		for _, spot in walker.spots do
			if spot.Reached and not spot.Back and not walker:escapes(spot) then
				table.insert(wrong, `{spot.X}, {spot.Y}, {spot.Z} on {spot.Part:GetFullName()}`)
			end
		end
		T.eq(table.concat(wrong, "\n"), "")
	end)

	T.it("from the middle of every district and every street one gets everywhere", function()
		local reached, all = 0, 0
		for _, spot in walker.spots do
			if spot.Y < 1 and spot.Y > -1 then
				all += 1
				reached += if spot.Reached then 1 else 0
			end
		end
		T.truthy(reached >= all * 0.999, `{all - reached} of {all} spots on the ground can't be reached`)
	end)
	T.it("every room of the subway can be reached, every bridge and landing, and one gets up again", function()
		local list = {}
		for _, room in underground.rooms() do
			-- One gets into the drawer in another way, and the mouths of the tunnel lie outside the grid (map_subway goes there).
			if room.Kind == "Drawer" or room.Kind == "Tunnel" then
				continue
			end
			local all, reached = 0, 0
			for _, spot in walker.spots do
				local at = Vector3.new(spot.X, spot.Y + 1, spot.Z)
				-- The box around a flight of stairs holds the top of its ceiling as well: there the lowest floor counts.
				local isTop = false
				if room.Kind == "Stairs" then
					for _, other in walker:column(spot.I, spot.K) do
						isTop = isTop or (other.Y < spot.Y - 1 and other.Y > room.Low.Y - 1)
					end
				end
				if not isTop and at:Max(room.Low) == at and at:Min(room.High) == at then
					all += 1
					reached += if spot.Reached and (spot.Back or walker:escapes(spot)) then 1 else 0
				end
			end
			table.insert(list, `{room.Kind} {reached}/{all}`)
			T.truthy(reached >= math.max(3, all * 0.7), `{room.Kind} at {room.Low}: {reached} of {all} spots`)
		end
		print(`  {table.concat(list, ", ")}`)
	end)
	T.it("the platforms are one free floor from end to end, and the bridges lead over the track", function()
		local plan = Place.Subway
		local floor, hall = plan.Floor, plan.Hall
		for _, side in { -1, 1 } do
			-- Along the edge of the platform, and in the middle between the track and the columns.
			for _, z in { 12.5, 16 } do
				local free, all = 0, 0
				for x = hall[1] + 4, hall[3] - 4, 4 do
					all += 1
					local hit = walker:floor(x, floor + 5, side * z)
					free += if hit
							and math.abs(hit.Position.Y - floor) < 0.2
							and walker:free(x, floor, side * z)
						then 1
						else 0
				end
				-- The posts of the four bridges stand at the edge.
				T.truthy(free >= all * 0.85, `{z} from the track, side {side}: {free} of {all} free`)
			end
		end
		T.eq(#plan.Bridges.Over, 4)
		for _, x in plan.Bridges.Over do
			for z = -12, 12, 4 do
				local hit = walker:floor(x, floor + plan.Bridges.Height + 5, z)
				T.near(hit.Position.Y, floor + plan.Bridges.Height, 0.1, `bridge at {x}, {z}`)
			end
			local spot = walker:column(math.round(x / 3), 0)
			local reached = false
			for _, one in spot do
				reached = reached or (one.Y > floor + 10 and one.Y < floor + 20 and one.Reached and one.Back)
			end
			T.truthy(reached, `nobody gets onto the bridge at {x}`)
		end
	end)
	T.it("a flight of stairs is open over its full width", function()
		for i, way in arena:get("Core.WaysDown").all() do
			for _, flight in way.Flights do
				for step = 1, flight.Run - 1 do
					local x, z = flight.X + flight.Way[1] * step, flight.Z + flight.Way[2] * step
					local y = flight.Y - flight.Drop * step / flight.Run
					for beside = -7.5, 7.5, 2.5 do
						local px, pz = x + flight.Way[2] * beside, z + flight.Way[1] * beside
						local hit = walker:floor(px, y + 5, pz)
						T.near(hit.Position.Y, y, 1.5, `entrance {i}: {px}, {pz}`)
						T.truthy(walker:free(px, hit.Position.Y, pz), `entrance {i}: {px}, {y}, {pz}`)
					end
				end
			end
		end
	end)
	T.it("nobody can get out, not even through the tunnels or over the rim", function()
		local wrong = {}
		local edge = Place.Table.HalfSize + Place.Table.RimWidth + Place.Express.Tunnel + 10
		for turn = 0, 3 do
			local out = CFrame.Angles(0, turn * math.pi / 2, 0)
			for along = 4 - Place.Table.HalfSize, Place.Table.HalfSize - 4, 4 do
				for _, high in { 1.5, 4, 8, 13, 20, 60, 120, 155 } do
					local from = out * Vector3.new(along, high, -(Place.Table.HalfSize - 12))
					local way = out:VectorToWorldSpace(Vector3.new(0, 0, -(edge - Place.Table.HalfSize + 12)))
					if not walker.space:Raycast(from, way, walker.rays) then
						table.insert(wrong, `{from}`)
					end
				end
			end
		end
		T.eq(table.concat(wrong, "\n"), "")
	end)
	T.eq(table.concat(arena:errors(), "\n"), "")
end

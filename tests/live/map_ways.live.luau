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
	{ "TournamentHall", 8 },
	{ "TournamentHall", 22 },
	{ "StudioRow", 13 },
	{ "StudioRow", 21 },
	{ "StudioRow", 29 },
	{ "TrophyHall", 18 },
	{ "BookStacks", 26 },
	{ "ColdHall", 16 },
	{ "Park", 9 },
}

return function(T: any)
	local arena = Arena.new({ map = true, players = {} })
	arena:frames(5)
	local walker = Walker.new(arena.server)
	local board = walker:at(6, 6)
	walker:explore(board)

	T.it("every spawn point is clear and leads to the Board", function()
		local spawns = table.clone(Place.Spawns)
		table.insert(spawns, Place.FirstSpawn)
		local wrong = {}
		for i, spawn in spawns do
			for x = -4, 4, 2 do
				for z = -4, 4, 2 do
					local hit = walker:floor(spawn[1] + x, 40, spawn[2] + z)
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
			T.truthy(count >= 5, `{top[1]} at {top[2]}: {count} spots`)
		end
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
			if spot.Y < 1 then
				all += 1
				reached += if spot.Reached then 1 else 0
			end
		end
		T.truthy(reached >= all * 0.999, `{all - reached} of {all} spots on the ground can't be reached`)
	end)
	T.it("nobody can get out, not even through the tunnels or over the rim", function()
		local wrong = {}
		local edge = Place.Table.HalfSize + Place.Table.RimWidth + Place.Express.Tunnel + 10
		for turn = 0, 3 do
			local out = CFrame.Angles(0, turn * math.pi / 2, 0)
			for along = -200, 200, 4 do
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

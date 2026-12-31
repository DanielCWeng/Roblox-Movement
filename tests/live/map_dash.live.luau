--[[
	Nothing on the map catches a dash: from places all over the ground, in all directions, wherever the way is free for a
	walker, a front dash goes its full distance. docs/v3/MAP.md, section 1.
]]

local roblox = require("@lune/roblox")

local Arena = require("./Arena")
local Cast = require("../../tools/viewer/lib/Cast")
local Feel = require("../../src/shared/Config/Feel")
local Place = require("../../src/shared/Config/Place")
local Walker = require("./Walker")

local Vector3, CFrame = roblox.Vector3, roblox.CFrame

local TRIES = 70
local EDGE = Place.Table.HalfSize - 14
local WAY = Feel.Dash.Front.Distance + 2
local STAIR = 1.4 -- between two looks along the way

return function(T: any)
	local arena = Arena.new({
		map = true,
		players = { "Ann" },
		ping = 0.05,
		set = {
			"Feel.Dash.Front.Cooldown=0.1",
			"Place.Express.EverySeconds=100000",
			"Place.Subway.EverySeconds=100000",
		},
	})
	arena:frames(20)
	local ann = arena.stage:player("Ann")
	local cast = Cast.find(arena.stage)
	local walker = Walker.eye(arena.server)
	local random = arena.server.globals.Random.new(Place.Seed)

	local function floorAt(at: any): number?
		local hit = walker:floor(at.X, at.Y + 5, at.Z)
		local y = hit and hit.Position.Y
		return if y and walker:free(at.X, y, at.Z) then y else nil
	end
	-- Free for somebody on foot, a little to both sides, too?
	local function open(from: any, look: any): boolean
		local side = Vector3.new(-look.Z, 0, look.X)
		for lane = -1, 1 do
			local y = from.Y
			for step = 0, WAY, 1 do
				local floor = floorAt(Vector3.new(from.X, y, from.Z) + look * step + side * lane)
				if not floor or math.abs(floor - y) > STAIR then
					return false
				end
				y = floor
			end
		end
		return true
	end

	-- pick: somewhere above a floor.
	local function dashes(tries: number, pick: () -> any)
		local wrong, done, height = {}, 0, 0
		for _ = 1, tries * 30 do
			local at = pick()
			local angle = random:NextInteger(0, 15) / 16 * 2 * math.pi
			local look = Vector3.new(math.cos(angle), 0, math.sin(angle))
			local hit = walker:floor(at.X, at.Y, at.Z)
			local from = hit and Vector3.new(at.X, hit.Position.Y, at.Z)
			if done >= tries or not from or not open(from, look) then
				continue
			end
			done += 1
			local fighter = cast:become(ann, "Gotham", CFrame.lookAt(from, from + look))
			ann:aim(from + look * 200 + Vector3.new(0, 3, 0))
			arena:frames(18)
			local start = fighter.Root.Position
			ann:script("0 Q+W")
			arena:frames(Feel.Dash.Front.Frames + 8)
			local way = (fighter.Root.Position - start) * Vector3.new(1, 0, 1)
			height = math.max(height, math.abs(fighter.Root.Position.Y - start.Y))
			if way.Magnitude < Feel.Dash.Front.Distance - 2 then
				local ahead = Vector3.new(fighter.Root.Position.X, fighter.Root.Position.Y, fighter.Root.Position.Z)
				local names = {}
				for _, part in walker.space:GetPartBoundsInBox(CFrame.new(ahead), Vector3.new(6, 5.5, 6), walker.boxes) do
					names[part:GetFullName()] = true
				end
				local list = {}
				for name in names do
					table.insert(list, name)
				end
				table.insert(wrong, `{way.Magnitude} studs from {from} towards {look}: {table.concat(list, ", ")}`)
			end
		end
		print(`  {done} dashes, up to {height} up or down`)
		T.truthy(done >= tries * 0.7)
		T.eq(table.concat(wrong, "\n"), "")
	end

	T.it("dashes go their full way over streets, mats, joints, frames and stairs", function()
		dashes(TRIES, function()
			return Vector3.new(random:NextNumber(-EDGE, EDGE), 12, random:NextNumber(-EDGE, EDGE))
		end)
	end)
	T.it("and under the table: on the platforms, in the corridors, on the stairs and the bridges", function()
		local rooms = {}
		for _, room in arena:get("Core.Underground").rooms() do
			-- The hall as often as all the rest together.
			for _ = 1, if room.Kind == "Hall" then 12 elseif room.Kind == "Tunnel" or room.Kind == "Lost" then 0 else 1 do
				table.insert(rooms, room)
			end
		end
		dashes(TRIES // 2, function()
			local room = rooms[random:NextInteger(1, #rooms)]
			local x, z = random:NextNumber(room.Low.X, room.High.X), random:NextNumber(room.Low.Z, room.High.Z)
			-- From under the beams, so that the floor is what one finds.
			local y = if room.Kind == "Hall" then Place.Subway.Floor + 22 else room.High.Y - 1
			return Vector3.new(x, y, z)
		end)
	end)
	T.eq(table.concat(arena:errors(), "\n"), "")
end

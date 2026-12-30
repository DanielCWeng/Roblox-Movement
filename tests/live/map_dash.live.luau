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
local WAY = Feel.Dash.Front.Distance + 2
local STAIR = 1.2 -- between two looks along the way

return function(T: any)
	local arena = Arena.new({
		map = true,
		players = { "Ann" },
		ping = 0.05,
		set = { "Feel.Dash.Front.Cooldown=0.1", "Place.Express.EverySeconds=100000" },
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

	T.it("dashes go their full way over streets, mats, joints, frames and stairs", function()
		local wrong, done, height = {}, 0, 0
		for _ = 1, TRIES * 30 do
			local at = Vector3.new(random:NextNumber(-190, 190), 12, random:NextNumber(-190, 190))
			local angle = random:NextInteger(0, 15) / 16 * 2 * math.pi
			local look = Vector3.new(math.cos(angle), 0, math.sin(angle))
			local hit = walker:floor(at.X, at.Y, at.Z)
			local from = hit and Vector3.new(at.X, hit.Position.Y, at.Z)
			if done >= TRIES or not from or not open(from, look) then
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
		T.truthy(done >= TRIES * 0.7)
		T.eq(table.concat(wrong, "\n"), "")
	end)
	T.eq(table.concat(arena:errors(), "\n"), "")
end

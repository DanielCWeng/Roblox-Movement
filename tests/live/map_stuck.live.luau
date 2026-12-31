--[[
	Nobody gets stuck anywhere on the map (docs/v3/MAP.md, section 1): every way over an edge ends where there is room, and
	whoever sprints, jumps, dashes or falls at the ledges, corners and gaps of the town, the broken walls and the subway
	is on their way again within a second.
	map_ways asks whether there is a way out of every place; this asks whether the body itself gets caught.
]]

local roblox = require("@lune/roblox")

local Place = require("../../src/shared/Config/Place")
local Runner = require("./Runner")
local Walker = require("./Walker")

local Vector3, CFrame = roblox.Vector3, roblox.CFrame

local LOOKS = 6000 -- spots from which every way over something is checked
local RUNS = 160
local BROKEN = 40 -- of them where walls have been broken
local SPOT = 1 -- studs: inside this ball one isn't getting anywhere
local HANGS = 0.6 -- seconds in the air: 0.4 until the body is let go, and the hop out
-- A floor so close under the feet is no air. The stand-in's body is round and bobs at the top edge of a wall as high as its
-- head; the real one is a box and doesn't.
local LOW = 1
local PRESSED = 0.1 -- seconds on a way over something that leads into something
local CRAWL = 6 -- studs per second
local AWAY = 2.5 -- studs: that far one has to get afterwards
local GROUND = -1 -- what is lower is under the table
local LEVEL = 1.3 -- studs up or down that are still the same floor
local ACTS = { "0 W:2", "0 W:2, 0.3 Space", "0 W:2, 0.2 Space:1.6", "0 W:2, 0.3 Q", "0 W:2, 0.3 Space, 0.45 Q" }
local LEAVE = { "W", "S", "A", "D", "S+Space", "W+Space" }

return function(T: any)
	local runner = Runner.new({
		ping = 0.08,
		set = {
			"Place.Express.EverySeconds=100000",
			"Place.Subway.EverySeconds=100000",
			"Place.Walls.ReturnSeconds=100000",
			"Place.Breakables.ReturnSeconds=100000",
		},
	})
	local vault = runner.stage:module(runner.player, "Control.Vault")
	local random = runner.client.globals.Random.new(Place.Seed)
	runner:everywhere()
	local underground = runner.stage:module(runner.player, "Shared.Core.Underground")
	-- Under the table only in the rooms, not on top of them.
	local walker = Walker.new(runner.client, function(at)
		return at.Y > GROUND or underground.at(at, 0) ~= nil
	end)

	local function direction(): any
		local angle = random:NextNumber(0, 2 * math.pi)
		return Vector3.new(math.cos(angle), 0, math.sin(angle))
	end
	local function feetOn(spot: any): any
		return Vector3.new(spot.X, spot.Y, spot.Z)
	end

	-- Floors with something beside them: an edge, a wall, a gap.
	local edges = {}
	for _, spot in walker.spots do
		local level = 0
		for di = -1, 1 do
			for dk = -1, 1 do
				for _, other in walker:column(spot.I + di, spot.K + dk) do
					level += if math.abs(other.Y - spot.Y) < LEVEL then 1 else 0
				end
			end
		end
		if level > 1 and level < 9 then
			table.insert(edges, spot)
		end
	end

	-- What catches them on this run, or nil.
	local function caught(script: string): string?
		local spot, since, pressed, last, climbing = nil, 0, 0, nil, false
		local starts = {}
		runner:script(script)
		for frame = 1, 1.8 * runner.fps do
			runner:frame()
			local feet, climbs = runner:feet(), runner.motion.kind() == "Vault"
			if climbs and not climbing then
				for _, start in starts do
					if (start - feet).Magnitude < SPOT then
						return "tries the same edge again"
					end
				end
				table.insert(starts, feet)
			elseif climbs and last and (feet - last).Magnitude * runner.fps < CRAWL then
				pressed += 1 / runner.fps
				if pressed > PRESSED then
					return "is pressed into something"
				end
			end
			climbing, last = climbs, feet
			local below = walker:floor(feet.X, feet.Y + 0.5, feet.Z)
			if runner:hasFloor() or (below and feet.Y - below.Position.Y < LOW) then
				spot = nil
			elseif not spot or (feet - spot).Magnitude > SPOT then
				spot, since = feet, frame
			elseif (frame - since) / runner.fps > HANGS then
				return "hangs in the air"
			end
		end
		return nil
	end

	T.it("every way over something ends where there is room", function()
		local wrong, tight, ways = {}, {}, 0
		for _ = 1, LOOKS do
			local spot, look = edges[random:NextInteger(1, #edges)], direction()
			local path, way = vault.find(runner:bodyAt(feetOn(spot)), look, 27)
			if path then
				ways += 1
				local along, _, up = path.At(path.Frames)
				local ends = feetOn(spot) + way * along + Vector3.new(0, up, 0)
				if not walker:free(ends.X, ends.Y + 0.4, ends.Z) then
					table.insert(tight, { feetOn(spot), look, ends })
				end
			end
		end
		-- Close beside something is still room enough: only the body itself can tell.
		for _, one in tight do
			runner:start(one[1], one[2])
			local what = caught("0 W:1.2")
			if what then
				table.insert(wrong, `{what}: from {one[1]} towards {one[2]} to {one[3]}`)
			end
		end
		runner:everywhere()
		print(`  {ways} ways over something, {#tight} of them tight`)
		T.truthy(ways >= 100, "hardly any way found") -- the ground is empty, so there are few
		T.eq(table.concat(wrong, "\n"), "")
	end)

	local function leaves(): boolean
		local from = runner:feet()
		for _, key in LEAVE do
			runner:script(`0 {key}:0.4`)
			for _ = 1, 0.5 * runner.fps do
				runner:frame()
				if (runner:feet() - from).Magnitude > AWAY then
					return true
				end
			end
		end
		return false
	end

	local function runs(count: number, pick: () -> any)
		local wrong = {}
		for _ = 1, count do
			local from, look, act = pick(), direction(), ACTS[random:NextInteger(1, #ACTS)]
			runner:start(from, look)
			local what = caught(act) or (if leaves() then nil else "can't leave")
			if what then
				table.insert(wrong, `{what} at {runner:feet()}: from {from} towards {look}, "{act}"`)
			end
		end
		T.eq(table.concat(wrong, "\n"), "")
	end

	T.it("whoever runs, jumps and dashes at ledges, corners and gaps gets on", function()
		runs(RUNS, function()
			return feetOn(edges[random:NextInteger(1, #edges)])
		end)
	end)

	T.it("nor do broken walls catch anybody", function()
		local at, whole = {}, {}
		local function solid(hole: any): number
			return #walker.space:GetPartBoundsInBox(CFrame.new(hole), Vector3.one * 8, walker.boxes)
		end
		runner:everywhere()
		local smash = runner.stage:module("server", "World.Place").breakAt
		for _, district in { "TournamentHall", "StudioRow", "ColdHall" } do
			local plan = Place.Districts[district]
			for side = -1, 1, 2 do
				local hole = Vector3.new(plan.At[1] + side * (plan.Size[1] / 2 - 1), 3, plan.At[2] + 12)
				whole[hole] = solid(hole)
				runner.stage.server.scheduler:spawn(smash, hole, 5, 2, nil)
				table.insert(at, hole)
			end
		end
		runner:advance(0.5)
		local broken = 0
		for _, hole in at do
			broken += if solid(hole) ~= whole[hole] then 1 else 0
		end
		print(`  {broken} of {#at} walls broken`)
		T.truthy(broken >= #at / 2, "the walls stand")
		runs(BROKEN, function()
			local hole = at[random:NextInteger(1, #at)]
			for _ = 1, 50 do
				local x, z = hole.X + random:NextNumber(-9, 9), hole.Z + random:NextNumber(-6, 6)
				local hit = walker:floor(x, 7, z)
				if hit and walker:free(x, hit.Position.Y, z) then
					return Vector3.new(x, hit.Position.Y, z)
				end
			end
			return hole
		end)
	end)

	T.eq(runner.client.errors, 0, "script errors")
end

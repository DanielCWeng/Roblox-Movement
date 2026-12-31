--[[
	Nobody gets caught on an edge (docs/v3/FEEL.md, section 2). Stacked boxes as behind the Playing Hall: one can sprint, jump,
	dash and be thrown at them from every side without hanging in the air, being pressed into them or trying the same edge
	again and again; and whoever falls into a gap that is too narrow is let go.
]]

local roblox = require("@lune/roblox")

local Runner = require("./Runner")

local Vector3, CFrame = roblox.Vector3, roblox.CFrame

local EAST, NORTH, SOUTH = Vector3.xAxis, -Vector3.zAxis, Vector3.zAxis
local SPOT = 1 -- studs: whoever stays inside this ball isn't getting anywhere
local HANGS = 0.6 -- seconds without a floor inside it: 0.4 until the body is let go, and the hop out. The top of a jump takes 0.2
local PRESSED = 0.1 -- seconds in which a way over something leads into something
local CRAWL = 6 -- studs per second: slower than this on such a way is being held

return function(T: any)
	local runner = Runner.new({ ping = 0.08, set = { "Place.Empty=true" } })
	local release = runner.stage:module(runner.player, "Control.Release")

	local function stand(size: any, x: number, y: number, z: number): any
		return runner:block(size, CFrame.new(x, y + size.Y / 2, z))
	end

	-- MATCHES twice, NIBS on the one behind, the cigar box beyond it and the wall of the hall a stud away.
	local function tins()
		runner:clear()
		stand(Vector3.new(9, 8, 12), 0, 0, 6)
		stand(Vector3.new(9, 8, 12), 0, 0, -6)
		stand(Vector3.new(9, 7, 11.6), 0, 8, -6.2)
		stand(Vector3.new(9, 15, 12), 0, 0, -18)
		stand(Vector3.new(9, 7, 12), 0, 15, -18)
		stand(Vector3.new(2, 24, 60), 6.5, 0, 0)
	end

	-- Runs it and tells what went wrong, nil if nothing did. thrown: studs high, 24 far, before the script begins to count.
	local function trouble(from: any, look: any, script: string, seconds: number, thrown: number?): string?
		runner:start(from, look)
		if thrown then
			runner:launch(look, 24, thrown)
		end
		runner:script(script)
		local spot, since, pressed, last, climbing = nil, 0, 0, nil, false
		local starts = {}
		for frame = 1, seconds * runner.fps do
			runner:frame()
			local feet, climbs = runner:feet(), runner.motion.kind() == "Vault"
			if climbs and not climbing then
				for _, start in starts do
					if (start - feet).Magnitude < SPOT then
						return `starts over the same edge again at {feet}`
					end
				end
				table.insert(starts, feet)
			elseif climbs and last and (feet - last).Magnitude * runner.fps < CRAWL then
				pressed += 1 / runner.fps
				if pressed > PRESSED then
					return `is pressed into something at {feet}`
				end
			end
			climbing, last = climbs, feet
			if runner:hasFloor() then
				spot = nil
			elseif not spot or (feet - spot).Magnitude > SPOT then
				spot, since = feet, frame
			elseif (frame - since) / runner.fps > HANGS then
				return `hangs in the air at {feet}`
			end
		end
		return nil
	end

	local ACTS = {
		{ Name = "a sprint", Script = "0 W:2" },
		{ Name = "a jump", Script = "0 W:2, 0.35 Space" },
		{ Name = "hopping", Script = "0 W:2, 0.3 Space:1.5" },
		{ Name = "a dash", Script = "0 W:2, 0.3 Q" },
		{ Name = "a jump and a dash", Script = "0 W:2, 0.3 Space, 0.45 Q" },
	}
	for i, fps in { 60, 30, 144 } do
		T.it(`stacked boxes catch nobody, {fps} frames per second`, function()
			runner.fps = fps
			tins()
			local ways = {}
			for z = -10 + i, 6, if i == 1 then 2.5 else 5 do
				table.insert(ways, { Vector3.new(-15, 0, z), EAST })
			end
			for _, x in { -4.4, 0, 4.4 } do
				table.insert(ways, { Vector3.new(x, 8, 11), NORTH }) -- from one box at the other
				table.insert(ways, { Vector3.new(x, 0, 24), NORTH })
				table.insert(ways, { Vector3.new(x, 15, -11), SOUTH })
			end
			for _, turn in { -45, 45 } do
				local look = CFrame.Angles(0, math.rad(turn), 0) * EAST
				table.insert(ways, { Vector3.new(-5, 0, 0) - look * 13, look })
			end
			local wrong = {}
			for w, way in ways do
				for a, act in ACTS do
					if i == 1 or (w + a) % 3 == 0 then
						local what = trouble(way[1], way[2], act.Script, 2)
						if what then
							table.insert(wrong, `{act.Name} from {way[1]} towards {way[2]} {what}`)
						end
					end
				end
			end
			T.eq(table.concat(wrong, "\n"), "")
		end)
	end
	runner.fps = 60

	T.it("nor anybody who is thrown at them", function()
		tins()
		local wrong = {}
		for z = -9, 6, 5 do
			for _, height in { 5, 12 } do
				local what = trouble(Vector3.new(-24, 0, z), EAST, "0.2 W:2", 2, height)
				if what then
					table.insert(wrong, `{height} high at {z}: {what}`)
				end
			end
		end
		T.eq(table.concat(wrong, "\n"), "")
	end)

	-- How high the feet are after a sprint straight ahead.
	local function height(from: any, look: any): number
		T.eq(trouble(from, look, "0 W:1.3", 1.5), nil)
		return runner:feet().Y
	end

	T.it("whatever has room on it is still climbed", function()
		tins()
		T.near(height(Vector3.new(-16, 0, 6), EAST), 8, 0.2, "the free box")
		T.near(height(Vector3.new(-16, 0, 1.2), EAST), 8, 0.2, "close beside the stack")
		T.truthy(height(Vector3.new(0, 8, 11), NORTH) > 14.8, "from the box onto the stack and on")
		T.near(height(Vector3.new(-16, 0, -6), EAST), 0, 0.6, "and the side without any room isn't")
	end)

	T.it("so is what lies under a roof that sticks out, under a low ceiling, or behind a lower edge", function()
		-- Its front is 12 studs ahead.
		local function onto(high: number): number
			stand(Vector3.new(20, high, 40), 0, 0, -32)
			local y = height(Vector3.zero, NORTH)
			runner:clear()
			return y
		end
		runner:clear()
		stand(Vector3.new(20, 1, 42), 0, 6.5, -30.7)
		T.near(onto(7), 7.5, 0.2, "the roof is 1.7 studs before its wall")
		stand(Vector3.new(40, 2, 80), 0, 11.6, -20)
		T.near(onto(6), 6, 0.2, "5.6 studs of room under the ceiling")
		stand(Vector3.new(20, 5, 0.5), 0, 0, -11.75)
		T.near(onto(7), 7, 0.2, "half a stud of a lower edge before it")
	end)

	T.it("a low thing is hopped over if there is room behind it, else one stays on it or before it", function()
		-- Four studs high and so deep; wall: a high one right behind it.
		local function past(deep: number, wall: boolean): any
			runner:clear()
			stand(Vector3.new(20, 4, deep), 0, 0, -12 - deep / 2)
			if wall then
				stand(Vector3.new(20, 14, 2), 0, 0, -13 - deep)
			end
			T.eq(trouble(Vector3.zero, NORTH, "0 W:1.3", 1.5), nil)
			return runner:feet()
		end
		T.truthy(past(2, false).Z < -28, "over it without losing any speed")
		T.near(past(4, true).Y, 4, 0.2, "on it")
		T.truthy(past(0.8, true).Z > -12, "before it: no room")
	end)

	T.it("a way that turns out to be blocked is given up, and not tried again at once", function()
		runner:clear()
		stand(Vector3.new(20, 8, 12), 0, 0, -18)
		runner:start(Vector3.zero, NORTH)
		runner:script("0 W:3")
		local lid = nil
		local starts, climbing = 0, false
		for frame = 1, 120 do
			runner:frame()
			local climbs = runner.motion.kind() == "Vault"
			if climbs and not climbing then
				starts += 1
				lid = lid or stand(Vector3.new(20, 8, 12), 0, 8, -18)
			end
			climbing = climbs
		end
		T.eq(starts, 1, "ways over it")
		T.near(runner:feet().Y, 0, 0.6)
	end)

	T.it("whoever falls into a gap narrower than a body is let go within a second", function()
		-- Across z the stand-in for the Humanoid feels for a floor less far out than the body is wide, so there it really hangs.
		local rules = runner.stage:module(runner.player, "Shared.Config").Feel.Release
		local seconds = rules.Seconds
		local function falls(wide: number, off: number): (number, number)
			runner:clear()
			stand(Vector3.new(10, 8, 10), 0, 0, 5 + wide / 2)
			stand(Vector3.new(10, 8, 10), 0, 0, -5 - wide / 2)
			runner:start(Vector3.new(0, 10, off), NORTH)
			local before, spot, since, longest = release.Count, nil, 0, 0
			for frame = 1, 90 do
				runner:frame()
				local feet = runner:feet()
				if runner:hasFloor() then
					spot = nil
				elseif not spot or (feet - spot).Magnitude > SPOT then
					spot, since = feet, frame
				else
					longest = math.max(longest, (frame - since) / runner.fps)
				end
			end
			return longest, release.Count - before
		end
		local caught = 0
		for _, wide in { 1, 1.2, 1.4, 1.6, 1.85 } do
			for _, off in { 0, 0.2 } do
				rules.Seconds = math.huge
				caught += if falls(wide, off) > 1 then 1 else 0
				rules.Seconds = seconds
				local longest, times = falls(wide, off)
				local where = `{wide} wide, {off} off, let go {times} times, at {runner:feet()}`
				T.truthy(longest <= HANGS and runner:hasFloor(), `{longest} s in the air: {where}`)
			end
		end
		T.truthy(caught > 0, "without the rule nobody hangs either: this tests nothing")
	end)

	T.it("a jump, a hop on the spot and standing at an edge are left alone", function()
		tins()
		local before = release.Count
		for _, script in { "0 Space:2", "0 W:0.2", "0 S:0.3, 0.6 Space:1" } do
			T.eq(trouble(Vector3.new(0, 8, 2), SOUTH, script, 2), nil)
		end
		T.eq(release.Count, before)
	end)

	T.it("Roblox's own climbing is off: it hangs bodies on stacked boxes", function()
		T.falsy(runner.humanoid:GetStateEnabled(roblox.Enum.HumanoidStateType.Climbing))
	end)

	T.eq(runner.client.errors, 0, "script errors")
end

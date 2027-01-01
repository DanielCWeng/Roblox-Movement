--[[
	Snags: what catches a body on its way? For map_snags, the walker that runs, dashes, jumps, falls and is thrown along
	every wall of the town (docs/v3/MAP.md, section 11). The body is a box, as in Roblox, and moves with the game's own Control.

	A run ends in a snag if
	- it stands still although the way goes on beside something that sticks out less than a fighter is wide ("caught by"),
	- it comes down on a ledge too narrow to be meant for feet, with something taller beside it ("lands on"),
	- it hangs in the air ("hangs"), or can't get away from where it ended ("stuck").
	A flat wall, a corner of two walls and the corner of a house are none, nor is the top of a wall: one falls off it.
]]

local roblox = require("@lune/roblox")

local Walker = require("./Walker")

local Vector3, CFrame = roblox.Vector3, roblox.CFrame
local UP = Vector3.yAxis

local SECONDS = 1.5 -- of one run
local WINDOW = 0.25 -- seconds over which speed is measured
local SLOW = 1 -- studs in that time; a sprint makes more than six
local HANGS = 0.6 -- seconds without a floor and without getting on: 0.4 until the body is let go, and the hop out
local AWAY = 2.5 -- studs: that far one has to get afterwards, within a second
local LEAVE = { "S", "A", "D", "W", "S+Space" }
local STEP = 1.4 -- what is lower is walked over
local LEDGE = 5.5 -- studs: a narrower top of something is no place to stand on
local FIGHTER = 2.25 -- studs: what sticks out less than this catches instead of stopping
local HEIGHTS = { 1.6, 3, 4.6 } -- of a body, over its feet
local LANES = { -0.95, 0, 0.95 }
local AHEAD = 3.5
local REACH = 12 -- studs from a part from where one looks at it
local AGAINST = 1.15 -- studs from the wall to the middle of the body

-- What they do there. Turn: degrees from straight at the wall. Launch: studs far and high.
local ACTS = {
	{ Name = "runs", Keys = "0 W:1.5", Turn = { 25, 75 } },
	{ Name = "runs at it", Keys = "0 W:1.5", Turn = { 0, 25 } },
	{ Name = "dashes", Keys = "0 W:1.5, 0.2 Q", Turn = { 30, 80 } },
	{ Name = "jumps", Keys = "0 W:1.5, 0.1 Space, 0.4 Space", Turn = { 0, 70 } },
	{ Name = "falls", Keys = "0 W:0.1", Turn = { 0, 80 } },
	{ Name = "is thrown", Keys = "0.3 W:1.2", Turn = { 0, 70 }, Launch = { 24, 10 } },
}

local Snags = {}
Snags.__index = Snags

export type Snag = { Kind: string, At: any, Part: string, Act: string, From: any, Look: any }

-- runner: see Runner, with the option `box`.
function Snags.new(runner: any, seed: number): any
	return setmetatable({
		runner = runner,
		eye = Walker.eye(runner.client),
		random = runner.client.globals.Random.new(seed),
	}, Snags)
end

local function flat(v: any): any
	return Vector3.new(v.X, 0, v.Z)
end

local function turned(v: any, degrees: number): any
	return CFrame.Angles(0, math.rad(degrees), 0):VectorToWorldSpace(v)
end

function Snags:cast(from: any, way: any): any
	return self.eye.space:Raycast(from, way, self.eye.rays)
end

-- Does a body with its feet here get that way? If not, what it runs into.
function Snags:clear(feet: any, way: any, studs: number): (boolean, any)
	local side = Vector3.new(-way.Z, 0, way.X)
	for _, height in HEIGHTS do
		for _, lane in LANES do
			local hit = self:cast(feet + UP * height + side * lane, way * studs)
			if hit and hit.Normal.Y < 0.64 then
				return false, hit
			end
		end
	end
	return true, nil
end

-- How far aside one has to go for the way ahead to be free; nil if farther than a fighter is wide.
function Snags:aside(feet: any, way: any, side: any): number?
	for studs = 0.25, FIGHTER, 0.25 do
		if not self:clear(feet, side, studs + 0.5) then
			return nil
		elseif self:clear(feet + side * studs, way, AHEAD) then
			return studs
		end
	end
	return nil
end

-- Standing still and pushing that way: is it because of something narrow, or something that hardly sticks out of a wall?
function Snags:catches(feet: any, wish: any): any
	local ways = { wish }
	for i = 0, 11 do
		local hit = self:cast(feet + UP * HEIGHTS[i % 3 + 1], turned(Vector3.xAxis, i * 30) * 2)
		if hit and math.abs(hit.Normal.Y) < 0.5 then
			local normal = flat(hit.Normal).Unit
			local along = wish - normal * wish:Dot(normal)
			if wish:Dot(normal) < -0.1 and along.Magnitude > 0.25 then
				table.insert(ways, along.Unit)
			end
		end
	end
	for _, way in ways do
		local free, hit = self:clear(feet, way, AHEAD - 2)
		if not free then
			local right = Vector3.new(-way.Z, 0, way.X)
			local a, b = self:aside(feet, way, right), self:aside(feet, way, -right)
			if a and b then
				return hit.Instance -- a post
			elseif (a and not self:clear(feet, -right, 1.6)) or (b and not self:clear(feet, right, 1.6)) then
				return hit.Instance -- along a wall, and something sticks out of it
			end
		end
	end
	return nil
end

-- How wide the floor is around this point of it, where it is narrowest. Stairs and slopes go on.
function Snags:across(point: any): number
	local narrow = math.huge
	for axis = 0, 3 do
		local way, wide = turned(Vector3.xAxis, axis * 45), 0
		for side = -1, 1, 2 do
			local at = point
			for _ = 0.5, LEDGE, 0.5 do
				local hit = self:cast(at + way * side * 0.5 + UP * STEP, -UP * STEP * 2)
				if not hit then
					break
				end
				at = hit.Position
				wide += 0.5
			end
		end
		narrow = math.min(narrow, wide)
		if narrow < 1 then
			break
		end
	end
	return narrow
end

-- The floor these feet stand on, and how wide it is. Whoever stands at its edge or its corner is asked about the middle of it.
function Snags:breadth(feet: any): (number, any)
	local best, on = 0, nil
	for _, studs in { 0, 0.6, 1.5, 2.5 } do
		for i = 1, if studs == 0 then 1 else 8 do
			local hit = self:cast(feet + turned(Vector3.xAxis, i * 45) * studs + UP, -UP * 1.5)
			if hit then
				on = on or hit.Instance
				best = math.max(best, self:across(hit.Position))
				if best >= LEDGE then
					return best, on
				end
			end
		end
	end
	return best, on
end

-- Does anything rise beside the floor these feet stand on?
function Snags:walled(feet: any): boolean
	for i = 1, 8 do
		if self:cast(feet + UP * 2, turned(Vector3.xAxis, i * 45) * LEDGE) then
			return true
		end
	end
	return false
end

-- A body against a wall, somewhere on this part: where its feet are, and the way to the wall. nil if there is no room.
function Snags:against(part: any): (any, any)
	local random, half = self.random, part.Size / 2
	local aim = part.CFrame
		* Vector3.new(
			random:NextNumber(-half.X, half.X),
			random:NextNumber(-half.Y, half.Y),
			random:NextNumber(-half.Z, half.Z)
		)
	local out = turned(Vector3.xAxis, random:NextNumber(0, 360))
	local from = aim + out * (half.Magnitude + REACH)
	for _ = 1, 4 do
		local hit = self:cast(from, aim - from)
		if not hit or math.abs(hit.Normal.Y) > 0.6 then
			return nil, nil
		elseif hit.Instance == part or (hit.Position - aim).Magnitude < 4 then
			local normal = flat(hit.Normal).Unit
			local feet = hit.Position + normal * AGAINST - UP * random:NextNumber(0, 5)
			local floor = self:cast(feet + UP * 5, -UP * 5)
			if floor then
				feet = Vector3.new(feet.X, floor.Position.Y, feet.Z)
			end
			if self.eye:free(feet.X, feet.Y, feet.Z) and self:cast(feet + UP, -UP * 200) then
				return feet, -normal
			end
			return nil, nil
		end
		from = hit.Position + (aim - from).Unit * 2.5 -- past whatever stands before it
	end
	return nil, nil
end

-- One run. What went wrong, or nil.
function Snags:run(feet: any, wall: any, act: any): Snag?
	local runner, random = self.runner, self.random
	local turn = random:NextNumber(act.Turn[1], act.Turn[2]) * (if random:NextNumber() < 0.5 then -1 else 1)
	local look = turned(wall, turn)
	runner:start(feet, look)
	if act.Launch then
		runner:launch(look, act.Launch[1], act.Launch[2])
	end
	runner:script(act.Keys)
	local function snag(kind: string, part: any): Snag
		local name = if part then `{part.Name} {part.Size}` else "?"
		return { Kind = kind, At = runner:feet(), Part = name, Act = act.Name, From = feet, Look = look }
	end
	local trail, window = {}, math.round(WINDOW * runner.fps)
	local spot, since, stood = nil, 0, false
	for frame = 1, SECONDS * runner.fps do
		runner:frame()
		local at, stands = runner:feet(), runner:hasFloor()
		trail[frame] = at
		if stands and not stood and frame > 2 then
			local wide, on = self:breadth(at)
			if wide < LEDGE and self:walled(at) then
				return snag(`lands on`, on)
			end
		end
		stood = stands
		if stands or runner.motion.isCarried() then
			spot = nil
		elseif not spot or (at - spot).Magnitude > SLOW then
			spot, since = at, frame
		elseif (frame - since) / runner.fps > HANGS then
			return snag("hangs", nil)
		end
		local before = trail[frame - window]
		local pushes = act.Name ~= "falls" and (not act.Launch or frame > 0.9 * runner.fps)
		if pushes and before and frame % 4 == 0 and (at - before).Magnitude < SLOW then
			local part = self:catches(at, look)
			if part then
				return snag("caught by", part)
			end
		end
	end
	local last, before = runner:feet(), trail[#trail - window]
	if (last - before).Magnitude < SLOW and not self:leaves() then
		return snag("stuck", nil)
	end
	return nil
end

function Snags:leaves(): boolean
	local runner = self.runner
	local from = runner:feet()
	for _, key in LEAVE do
		runner:script(`0 {key}:0.35`)
		for _ = 1, 0.35 * runner.fps do
			runner:frame()
			if (runner:feet() - from).Magnitude > AWAY then
				return true
			end
		end
	end
	return false
end

-- So many runs at the solid parts of this list. Returns how many there were and what caught whom.
function Snags:walk(parts: { any }, runs: number): (number, { Snag })
	local done, snags = 0, {}
	for try = 1, runs * 12 do
		if done >= runs or #parts == 0 then
			break
		end
		self.runner:everywhere()
		local feet, wall = self:against(parts[self.random:NextInteger(1, #parts)])
		if feet then
			done += 1
			local snag = self:run(feet, wall, ACTS[done % #ACTS + 1])
			if snag then
				table.insert(snags, snag)
			end
		end
	end
	return done, snags
end

return Snags

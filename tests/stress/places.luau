--[[
	Is the town good to fight in? Two sparring partners fight at each of twenty places, all at once, with punches, dashes,
	jumps and skills, as people would; after a K.O. they start again at the same place. Prints what the place did to them. Judges nothing.
	  lune run tests/stress/places [seconds] [folder of another checkout] [places a line: x,z x,z ...]
	stuck: wants to walk, may walk, and doesn't get on. apart: so far from each other that it isn't a fight any more. hidden:
	something of the map stands between their heads. strings: how many that landed a first punch landed the third as well.
]]

local process = require("@lune/process")
local roblox = require("@lune/roblox")

local Stage = require("../../tools/viewer/lib/Stage")

local Vector3, CFrame = roblox.Vector3, roblox.CFrame

local SECONDS = tonumber(process.args[1]) or 60
local PROJECT = process.args[2] or "."
local APART = 35
local STUCK_SECONDS, STUCK_STUDS = 0.5, 1
local STEP = 1 / 30
local AGAIN_SECONDS = 2
local LOOK_EVERY = 3 -- steps from one look between their heads to the next

-- Everywhere one might meet somebody: the Board, streets, corners, the ground in front of every district.
local PLACES: { { any } } = {
	{ "Board, middle", 0, 0 },
	{ "Board, corner", 50, -50 },
	{ "Board, south edge", 0, 62 },
	{ "north-west street", -68, -100 },
	{ "before the Tower", -30, -70 },
	{ "beside the Tower", 40, -110 },
	{ "before the Hall", -118, -76 },
	{ "in the Hall", -118, -108 },
	{ "before Studio Row", 140, -86 },
	{ "between the houses", 122, -116 },
	{ "before the Rotunda", 104, -14 },
	{ "in the Rotunda", 146, 2 },
	{ "before Opening Theory", -96, 0 },
	{ "behind Opening Theory", -188, 0 },
	{ "in the Cold Room", -138, 134 },
	{ "before the Cold Room", -92, 126 },
	{ "Park, north", -10, 98 },
	{ "Park, west", -50, 150 },
	{ "before the Bays", 78, 70 },
	{ "south-east corner", 170, 186 },
}
if process.args[3] then
	PLACES = {}
	for _, text in string.split(process.args[3], " ") do
		local x, z = string.match(text, "^(%-?%d+),(%-?%d+)$")
		table.insert(PLACES, { text, tonumber(x), tonumber(z) })
	end
end
local WHO = { "Gotham", "Hikaru", "Magnus", "Fischer", "Niemann" }

local stage = Stage.new({
	players = {},
	serverFps = 30,
	project = PROJECT,
	set = { "Place.Subway.EverySeconds=100000" },
})
stage:advance(1)
local server = stage.server
local function get(name: string): any
	return assert(stage:module("server", name), name)
end
local function run(fn: () -> ())
	server.scheduler:spawn(fn)
end
local fighters, sparring, partners = get("Fight.Fighters"), get("Sparring.Sparring"), get("Sparring.Partner")
local events, state, freeSpot = get("Server.Events"), get("Core.FighterState"), get("World.Place")
local config = get("Shared.Config")
local rays = server.globals.RaycastParams.new()
rays.RespectCanCollide = true
rays.FilterDescendantsInstances = { server:service("Workspace").Place }
rays.FilterType = server.globals.Enum.RaycastFilterType.Include

run(function()
	for _, fighter in table.clone(fighters.all()) do
		sparring.removePartner(fighter)
	end
end)

local spots: { any } = {}
for index, place in PLACES do
	spots[index] = {
		Name = place[1],
		Middle = Vector3.new(place[2], 0, place[3]),
		Sides = {},
		Steps = 0,
		Apart = 0,
		Hidden = 0,
		Looks = 0,
		Stuck = 0,
		Wants = 0,
		Hits = 0,
		Strings = 0,
		Thirds = 0,
		Knockouts = 0,
		WallHits = 0,
		High = 0,
		Far = 0,
		AgainAt = nil,
	}
end

local function spotOf(fighter: any): (any, any)
	for _, spot in spots do
		for _, side in spot.Sides do
			if side.Fighter == fighter then
				return spot, side
			end
		end
	end
	return nil, nil
end

local function begin(index: number)
	local spot = spots[index]
	run(function()
		for _, side in spot.Sides do
			fighters.remove(side.Fighter)
		end
		spot.Sides = {}
		for i = 1, 2 do
			local from = spot.Middle + Vector3.new(if i == 1 then 5 else -5, 0, 0)
			local at = freeSpot.freeSpot(CFrame.lookAt(from, spot.Middle))
			local fighter =
				fighters.spawn({ Character = WHO[(index + i * 2) % #WHO + 1], At = at, Name = `{index}.{i}` })
			spot.Sides[i] = {
				Fighter = fighter,
				Partner = partners.new(fighter, "Hard", at),
				Was = fighter.Root.Position,
				Since = stage:now(),
				Landed = 0,
			}
		end
		spot.Sides[1].Partner.Manner.Rival = spot.Sides[2].Fighter
		spot.Sides[2].Partner.Manner.Rival = spot.Sides[1].Fighter
	end)
end

events.HitLanded:Connect(function(blow)
	local spot = spotOf(blow.Attacker)
	if not spot or blow.Outcome ~= "Hit" then
		return
	end
	spot.Hits += 1
	if string.find(blow.MoveId, "^M1_1") then
		spot.Strings += 1
	elseif string.find(blow.MoveId, "^M1_3") then
		spot.Thirds += 1
	end
end)
events.KnockedOut:Connect(function(victim)
	local spot = spotOf(victim)
	if spot then
		spot.Knockouts += 1
		spot.AgainAt = stage:now() + AGAIN_SECONDS
	end
end)
get("Body.WallHits").Hit:Connect(function(hit)
	local spot = spotOf(hit.Fighter or hit.Victim)
	if spot then
		spot.WallHits += 1
	end
end)

local stuckAt: { [string]: number } = {}
local function look(spot: any, step: number)
	local a, b = spot.Sides[1], spot.Sides[2]
	if not a or not b or a.Fighter.State.dead or b.Fighter.State.dead then
		return
	end
	if a.Fighter.Arena ~= "Town" or b.Fighter.Arena ~= "Town" then
		return
	end
	spot.Steps += 1
	local from, to = a.Fighter.Root.Position, b.Fighter.Root.Position
	local flat = (from - to) * Vector3.new(1, 0, 1)
	spot.Apart += if flat.Magnitude > APART then 1 else 0
	spot.Far = math.max(spot.Far, flat.Magnitude)
	spot.High += if math.abs(from.Y - to.Y) > 7 then 1 else 0
	if step % LOOK_EVERY == 0 then
		spot.Looks += 1
		local up = Vector3.new(0, 1.5, 0)
		spot.Hidden += if server:service("Workspace"):Raycast(from + up, to - from, rays) then 1 else 0
	end
	local now = stage:now()
	for _, side in spot.Sides do
		local fighter = side.Fighter
		local at = fighter.Root.Position
		local wants = fighter.Aim.Move.Magnitude > 0.5
			and not fighter.Cast
			and (state.canAct(fighter.State, fighters.time(fighter)))
		if not wants or (at - side.Was).Magnitude > STUCK_STUDS then
			side.Was, side.Since = at, now
		elseif now - side.Since > STUCK_SECONDS then
			spot.Stuck += 1
			local name = string.format("%.0f,%.0f", at.X, at.Z)
			stuckAt[name] = (stuckAt[name] or 0) + 1
		end
		spot.Wants += if wants then 1 else 0
	end
end

run(function()
	server:service("RunService").Heartbeat:Connect(function(dt)
		for _, spot in spots do
			for _, side in spot.Sides do
				partners.step(side.Partner, dt)
			end
		end
	end)
end)

for index in spots do
	begin(index)
end
local began = os.clock()
for step = 1, math.floor(SECONDS / STEP) do
	stage:advance(STEP)
	for index, spot in spots do
		look(spot, step)
		if spot.AgainAt and stage:now() >= spot.AgainAt then
			spot.AgainAt = nil
			begin(index)
		end
	end
	if step % 300 == 0 then
		print(string.format("... %d s of the fight, %.0f s of computing", step * STEP, os.clock() - began))
	end
end

local sum = { Steps = 0, Apart = 0, Hidden = 0, Looks = 0, Stuck = 0, Wants = 0, Hits = 0, Strings = 0, Thirds = 0 }
sum.Knockouts, sum.WallHits, sum.High = 0, 0, 0
local function line(name: string, s: any)
	local minutes = math.max(1, s.Steps) * STEP / 60
	print(
		string.format(
			"%-24s stuck %4.1f %%  apart %4.1f %%  hidden %4.1f %%  one higher %4.1f %%  hits %4.0f a minute  strings %3.0f %% of %3d  walls %4.1f a minute  K.O. %d%s",
			name,
			100 * s.Stuck / math.max(1, s.Wants),
			100 * s.Apart / math.max(1, s.Steps),
			100 * s.Hidden / math.max(1, s.Looks),
			100 * s.High / math.max(1, s.Steps),
			s.Hits / minutes,
			100 * s.Thirds / math.max(1, s.Strings),
			s.Strings,
			s.WallHits / minutes,
			s.Knockouts,
			if s.Far then string.format("  farthest %.0f", s.Far) else ""
		)
	)
end
print("")
for _, spot in spots do
	line(spot.Name, spot)
	for key in sum do
		sum[key] += spot[key]
	end
end
line("all together", sum)
local worst = {}
for name, count in stuckAt do
	table.insert(worst, { Name = name, Count = count })
end
table.sort(worst, function(x, y)
	return x.Count > y.Count
end)
for i = 1, math.min(10, #worst) do
	print(string.format("  stuck %.1f s at %s", worst[i].Count * STEP, worst[i].Name))
end
local seen = {}
for _, entry in server.logs do
	if (entry.level == "error" or entry.level == "warn") and not seen[entry.text] then
		seen[entry.text] = true
		print("script: " .. entry.text)
	end
end
print(string.format("%.0f s of computing; %s", os.clock() - began, config.Game.Spawn.FirstCharacter))

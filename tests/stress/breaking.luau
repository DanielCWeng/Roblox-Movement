--[[
	What breaking costs when everybody does it at once (docs/v3/MAP.md, section 5): twenty fighters use nothing but skills,
	awakened skills and domains for two minutes, ten in the Playing Hall and ten in Studio Row.
	Prints numbers, judges nothing. From the repo root:
	  lune run tests/stress/breaking [seconds] [folder of another checkout, to compare] [watched]
	"watched" adds a client that draws it all, which takes ten times as long.
	Times are processor time of this machine and include the viewer's own work as the engine; its rays take about a
	thousand times as long as real ones, so they are counted apart. Bytes are estimated: what the arguments take up in the
	engine's format, and PART for each part that is new to a client.
]]

local fs = require("@lune/fs")
local process = require("@lune/process")
local roblox = require("@lune/roblox")

local Parts = require("../../tools/viewer/lib/Parts")
local Stage = require("../../tools/viewer/lib/Stage")

local Vector3, CFrame = roblox.Vector3, roblox.CFrame

local SECONDS = tonumber(process.args[1]) or 120
local PROJECT = process.args[2] or "."
local WATCHED = process.args[3] == "watched"
local FPS = 30 -- of the server: half as many steps, each with twice as much to do
local CLIENT_FPS = 6
local PART = 110 -- bytes, estimated
local EVERY = 0.9 -- seconds between two skills of the same fighter
local WANDER = 26 -- studs from their spot before they are put back
local CHARACTERS = { "Gotham", "Magnus", "Hikaru", "Witty", "Fischer", "Niemann", "Polgar", "Pigeon" }
local PLACES = {
	{ X = { -150, -86 }, Z = { -140, -84 } }, -- the Hall and its front
	{ X = { 94, 190 }, Z = { -138, -96 } }, -- the Row and the street before it
}

local random = require("../../tools/viewer/lib/Types").Random.new(7)

-- Processor time of this process in seconds: other people's work on the machine doesn't count.
local function cpu(): number
	return tonumber(string.match(fs.readFile("/proc/self/schedstat"), "^%d+")) / 1e9
end

local function sizeOf(value: any): number
	local kind = typeof(value)
	if kind == "table" then
		local sum = 2
		for key, item in value do
			sum += sizeOf(item) + if type(key) == "string" then #key + 2 else 0
		end
		return sum
	elseif kind == "string" then
		return #value + 2
	elseif kind == "number" then
		return 9
	elseif kind == "Vector3" then
		return 13
	elseif kind == "CFrame" then
		return 20
	end
	return 2
end

local function share(all: { number }, part: number): number
	local list = table.clone(all)
	table.sort(list)
	return list[math.max(1, math.ceil(#list * part))] or 0
end

local stage = Stage.new({
	players = if WATCHED then { "Ann" } else {},
	ping = 0.08,
	clientFps = CLIENT_FPS,
	serverFps = FPS,
	project = PROJECT,
})
stage:advance(1)
local server, world = stage.server, stage.world
local function get(name: string): any
	return stage:module("server", name)
end
local function run(fn: () -> ())
	server.scheduler:spawn(fn)
end
local fighters, moves, awakenings = get("Fight.Fighters"), get("Fight.Moves"), get("Fight.Awakenings")
local cooldowns, net, place = get("Core.Cooldowns"), get("Shared.Net"), get("World.Place")
local space = server:service("Workspace")

local function count(): number
	local sum = 0
	for _, part in space.Place:GetDescendants() do
		sum += if part:IsA("BasePart") then 1 else 0
	end
	return sum
end
local function census(): { [any]: string }
	local all = {}
	for _, part in space.Place:GetDescendants() do
		if part:IsA("BasePart") then
			all[part] =
				`{part:GetFullName()} {part.Size} {part.CFrame} {part.Color} {part.Transparency} {part.CanCollide}`
		end
	end
	return all
end
local atFirst, before = count(), census()

-- What the game itself does about breaking, apart from everything else in a step.
local breaking, depth, rays, rayTime = 0, 0, 0, 0
local cast = Parts.cast
Parts.cast = function(...)
	if depth == 0 then
		return cast(...)
	end
	local began = os.clock()
	local results = table.pack(cast(...))
	rays += 1
	rayTime += os.clock() - began
	return table.unpack(results, 1, results.n)
end
for name, functions in
	{
		["World.Place"] = { "breakAt", "breakIn" },
		["World.Blows"] = { "breakAt", "breakIn" },
		["World.Breaks"] = { "smash", "strike", "flush", "step", "near" },
		["World.Collapse"] = { "step" },
		["World.Craters"] = { "step", "add" },
		["World.Bites"] = { "body", "forceOf" },
	}
do
	local module = get(name)
	for _, key in if module then functions else {} do
		local own = module[key]
		module[key] = function(...)
			local began = os.clock()
			depth += 1
			local results = table.pack(own(...))
			depth -= 1
			if depth == 0 then
				breaking += os.clock() - began
			end
			return table.unpack(results, 1, results.n)
		end
	end
end

local sent = { messages = 0, bytes = 0, blows = 0, parts = 0, all = 0 }
local tell = net.tell
net.tell = function(channel, players, message)
	sent.all += 1
	if channel == "World" then
		sent.messages += 1
		sent.bytes += sizeOf(message)
	end
	return tell(channel, players, message)
end
local replicate = world.replicateParent
world.replicateParent = function(self, item, parent, was)
	if item:FindFirstAncestor("Place") and was == nil then
		sent.parts += if item:IsA("BasePart") then 1 else 0
		for _, part in item:GetDescendants() do
			sent.parts += if part:IsA("BasePart") then 1 else 0
		end
	end
	return replicate(self, item, parent, was)
end

local steps, own = {}, {}
local beginFrame, endFrame = server.beginFrame, server.endFrame
local began, beganWall = 0, 0
server.beginFrame = function(self, dt)
	began, beganWall, breaking, rayTime = cpu(), os.clock(), 0, 0
	return beginFrame(self, dt)
end
server.endFrame = function(self, dt)
	local result = endFrame(self, dt)
	local used, wall = cpu() - began, os.clock() - beganWall
	table.insert(steps, used * 1000)
	-- The processor's clock can't be read in the middle of the game's code, so its share of the whole step is taken.
	table.insert(own, math.max(0, breaking - rayTime) * math.min(1, used / wall) * 1000)
	return result
end

local people: { any } = {}
local function spot(index: number): any
	local area = PLACES[(index - 1) % #PLACES + 1]
	return Vector3.new(random:NextNumber(area.X[1], area.X[2]), 0, random:NextNumber(area.Z[1], area.Z[2]))
end
local function enter(index: number)
	local at = spot(index)
	run(function()
		local fighter = fighters.spawn({
			Character = CHARACTERS[(index - 1) % #CHARACTERS + 1],
			Name = `Fighter {index}`,
			At = CFrame.new(at) * CFrame.Angles(0, random:NextNumber(0, 6.28), 0),
		})
		people[index] = { Fighter = fighter, Home = at, NextAt = index / 20 * EVERY }
	end)
end
for index = 1, 20 do
	enter(index)
end
local rubble = nil
if WATCHED then
	local ann = stage:player("Ann")
	rubble = stage:module(ann, "World.Rubble")
	run(function()
		fighters.place(fighters.ofPlayer(ann.client.serverPlayer), CFrame.new(-118, 3, -70))
	end)
end
local most = { parts = 0, pieces = 0, cast = 0, domains = 0 }

local function act(one: any, now: number)
	local fighter = one.Fighter
	fighter.State.hp = fighter.State.maxHp
	if fighter.Arena ~= "Town" then
		return
	end
	if (fighter.Root.Position - one.Home).Magnitude > WANDER then
		fighters.place(fighter, CFrame.new(one.Home + Vector3.new(0, 3, 0)))
	end
	fighter.Cooldowns = cooldowns.new()
	if random:NextNumber() < 0.02 and awakenings.isAwake(fighter) then
		fighter.Eval.domainsOpened, fighter.Eval.domainRetryAt = 0, 0
		most.domains += if awakenings.press(fighter) then 1 else 0
		return
	elseif random:NextNumber() < 0.06 and not awakenings.isAwake(fighter) then
		awakenings.give(fighter)
	end
	local nearest, gap = nil, 40
	for _, other in people do
		local away = (other.Fighter.Root.Position - fighter.Root.Position).Magnitude
		if other ~= one and other.Fighter.Arena == "Town" and away < gap then
			nearest, gap = other.Fighter, away
		end
	end
	local look = Vector3.new(random:NextNumber(-1, 1), 0, random:NextNumber(-1, 1))
	if nearest then
		look = (nearest.Root.Position - fighter.Root.Position) * Vector3.new(1, 0, 1)
	end
	look = if look.Magnitude > 0.1 then look.Unit else Vector3.zAxis
	fighter.Aim = {
		Look = look,
		Point = fighter.Root.Position + look * 40,
		Move = Vector3.zero,
		Locked = false,
		Target = nearest,
	}
	most.cast += if moves.start(fighter, fighter.Slots[random:NextInteger(1, #fighter.Slots)], fighter.Aim)
		then 1
		else 0
end

local function report(seconds: number)
	local sum, sumOwn = 0, 0
	for i, ms in steps do
		sum += ms
		sumOwn += own[i]
	end
	print(`{PROJECT}: {#people} fighters, {seconds} s, {most.cast} skills, {most.domains} domains`)
	print(
		string.format(
			"server step: %.2f ms on average, half under %.2f, 95%% under %.2f, 99%% under %.2f, longest %.2f",
			sum / #steps,
			share(steps, 0.5),
			share(steps, 0.95),
			share(steps, 0.99),
			share(steps, 1)
		)
	)
	print(
		string.format(
			"  of it the game's own code for breaking: %.3f ms on average, 95%% under %.3f, 99%% under %.3f, longest %.2f; and %.1f rays/s",
			sumOwn / #own,
			share(own, 0.95),
			share(own, 0.99),
			share(own, 1),
			rays / seconds
		)
	)
	print(
		string.format(
			"World channel: %.2f messages/s, %.0f bytes/s; new parts for every client: %.1f/s, about %.0f bytes/s; all channels %.0f messages/s",
			sent.messages / seconds,
			sent.bytes / seconds,
			sent.parts / seconds,
			sent.parts * PART / seconds,
			sent.all / seconds
		)
	)
	print(`most parts beyond the town's own: {most.parts}; most pieces on the client: {most.pieces}`)
end

for step = 1, SECONDS * FPS do
	local now = step / FPS
	for index, one in people do
		if fighters.get(one.Fighter.Id) ~= one.Fighter or not one.Fighter.Root.Parent then
			enter(index)
		elseif now >= one.NextAt then
			one.NextAt = now + EVERY
			run(function()
				act(one, now)
			end)
		end
	end
	stage:advance(1 / FPS)
	if step % 15 == 0 then
		most.parts = math.max(most.parts, count() - atFirst)
		most.pieces = math.max(most.pieces, if rubble and rubble.count then rubble.count() else 0)
	end
	if step % (FPS * 20) == 0 or step == SECONDS * FPS then
		report(now)
	end
end

for _, one in people do
	run(function()
		fighters.remove(one.Fighter)
	end)
end
local waited = 0
while waited < 120 and count() ~= atFirst do
	stage:advance(1)
	waited += 1
end
stage:advance(1)
local after = census()
local wrong = 0
for part, was in before do
	if after[part] ~= was and not string.find(was, "Express") and not string.find(was, "Clockwork") then
		wrong += 1
		if wrong < 6 then
			print("  not as before: " .. was .. " / " .. tostring(after[part]))
		end
	end
end
for part in after do
	wrong += if before[part] then 0 else 1
end
print(`all back after {waited} s, {wrong} parts not as before; {server.errors} script errors on the server`)
stage:report()

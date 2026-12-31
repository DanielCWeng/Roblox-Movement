--[[
	Smoke: plays the game with random key presses and collects every script error. Needs no renderer, so it is the
	quickest way to find out that a change broke something at run time.

	A referee on the server keeps it interesting: brings the players together, fills a bar, and now and then gives
	somebody another character, so that domains, clashes and changes in the middle of a move happen by themselves.
]]

local roblox = require("@lune/roblox")

local Stage = require("./Stage")
local Types = require("./Types")
local World = require("./World")

local Smoke = {}

local KEYS = {
	"MouseButton1",
	"MouseButton1",
	"MouseButton1",
	"F",
	"Q",
	"One",
	"Two",
	"Three",
	"Four",
	"R",
	"G",
	"G",
	"E",
	"Space",
	"LeftShift",
}
local PAGES = { "M", "C", "B", "Tab" } -- they stop the fight, so whoever opens one closes it again
local OPENS, READS = 0.03, 0.8 -- how likely with each press; for how many seconds
local DIRECTIONS = { "W", "A", "S", "D" }

local REFEREE_EVERY = 1.2 -- seconds
local APART = 24 -- studs: farther than this and they are put in front of each other
local CHANGES, FILLS = 0.06, 0.35 -- how likely each time

local function referee(world: any, random: any, characters: { string }, seen: { [string]: number }): () -> ()
	local function find(name: string): any
		return assert(Stage.module({ server = world.server }, "server", name), `the server has no module {name}`)
	end
	local fighters, scenes, full = find("Fight.Fighters"), find("Fight.Scenes"), find("Shared.Config").Fight.Eval.Max
	local awakenings = find("Fight.Awakenings")
	local CFrame = roblox.CFrame
	find("Events").KnockedOut:Connect(function()
		seen.Knockouts += 1
	end)
	return function()
		local all = {}
		for _, fighter in fighters.all() do
			if fighter.Player and scenes.isLocked(fighter) then
				seen.Scenes += 1
			elseif fighter.Player and fighter.Arena ~= "Town" then
				seen.Domains += 1
			end
			if fighter.Player and fighter.Arena == "Town" and not scenes.isLocked(fighter) then
				table.insert(all, fighter)
			end
		end
		for i, fighter in all do
			if random:NextNumber() < CHANGES then
				fighter = fighters.spawn({
					Player = fighter.Player,
					Character = characters[random:NextInteger(1, #characters)],
					At = fighters.feet(fighter),
				})
			end
			if random:NextNumber() < FILLS then
				fighter.Eval.value = full
				fighter.Score = fighter.Character.Passive.Params.PointsToAwaken or fighter.Score
				fighter.Model:SetAttribute("Eval", full)
				awakenings.tell(fighter) -- their own screen refuses G until it has heard of it
			end
			local first = all[1]
			if i > 1 and (first.Root.Position - fighter.Root.Position).Magnitude > APART then
				local turn = CFrame.Angles(0, random:NextNumber(0, 6.28), 0)
				fighters.place(
					fighter,
					CFrame.new(first.Root.Position.X, 0, first.Root.Position.Z) * turn * CFrame.new(0, 0, 6)
				)
			end
		end
	end
end

--[[
	options: project, seconds, seed, ping, jitter, loss, players (how many), studio (developer tools on), characters (ids the
	referee hands out). Returns the errors as text, the world, and what the
	referee has seen: knockouts, and how often it found somebody in a scene or in a domain.
]]
function Smoke.run(options: any): { string }
	local random = Types.Random.new(options.seed or 1)
	local world = World.new({
		ping = options.ping or 0.08,
		jitter = options.jitter,
		loss = options.loss,
		studio = options.studio == true,
		echo = options.echo,
	})
	world:loadProject(options.project or ".")
	world:start()
	local clients = {}
	for i = 1, options.players or 2 do
		clients[i] = world:join({ name = "Player" .. i })
	end
	world:advance(1)
	local seen = { Knockouts = 0, Scenes = 0, Domains = 0 }
	local whistle, nextWhistle = referee(world, random, options.characters or { "Gotham" }, seen), 0
	local held, pages = {}, {}
	local finish = world.time + (options.seconds or 20)
	while world.time < finish do
		if world.time >= nextWhistle then
			nextWhistle = world.time + REFEREE_EVERY
			world.server.scheduler:spawn(whistle)
		end
		for i, c in clients do
			local list = held[i] or {}
			held[i] = list
			-- Let go of what is due, then press something new.
			for key, untilTime in list do
				if world.time >= untilTime then
					c:input(key, false)
					list[key] = nil
				end
			end
			local function press(key: string, seconds: number)
				if not list[key] then
					list[key] = world.time + seconds
					c:input(key, true)
				end
			end
			local page = pages[i]
			if page and world.time >= page.Until then
				press(page.Key, 0.05)
				pages[i] = nil
			elseif not page and random:NextNumber() < OPENS then
				local key = PAGES[random:NextInteger(1, #PAGES)]
				pages[i] = { Key = key, Until = world.time + READS }
				press(key, 0.05)
			end
			press(DIRECTIONS[random:NextInteger(1, 4)], random:NextNumber(0.1, 0.6))
			press(KEYS[random:NextInteger(1, #KEYS)], random:NextNumber(0.05, 0.5))
			-- Mostly face the nearest opponent, so that hits land.
			local own = c.player and c.player.Character and c.player.Character:FindFirstChild("HumanoidRootPart")
			local best, bestDistance = nil, math.huge
			for _, model in c:service("Workspace").Fighters:GetChildren() do
				local root = model:FindFirstChild("HumanoidRootPart")
				if root and own and root ~= own and (root.Position - own.Position).Magnitude < bestDistance then
					best, bestDistance = root, (root.Position - own.Position).Magnitude
				end
			end
			if best and random:NextNumber() < 0.8 then
				local d = best.Position - own.Position
				c.core.yaw = math.atan2(-d.X, -d.Z)
			end
		end
		world:advance(random:NextNumber(0.05, 0.2))
	end
	local errors = {}
	for _, m in { world.server, table.unpack(clients) } do
		for _, entry in m.logs do
			if entry.level == "error" then
				table.insert(errors, string.format("[%s %.2fs] %s", m.name, entry.t, entry.text))
			end
		end
	end
	return errors, world, seen
end

return Smoke

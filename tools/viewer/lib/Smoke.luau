--[[
	Smoke: plays the game with random key presses and collects every script error. Needs no renderer, so it is the
	quickest way to find out that a change broke something at run time.

	A referee on the server keeps it interesting: brings the players together, fills a bar, leaves somebody with little
	health, tells whoever could awaken or open their domain to press G, and now and then gives somebody another character, so that
	K.O.s, domains, clashes and changes in the middle of a move happen by themselves. With `bay`, the first player lives
	in a practice bay with the full bar switched on.
]]

local roblox = require("@lune/roblox")

local Stage = require("./Stage")
local Types = require("./Types")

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
local CHANGES, FILLS, WEAKENS, CALLS = 0.06, 0.35, 0.5, 0.6 -- how likely each time
local LITTLE = 9 -- health

-- Returns what happens at each whistle. `press` is called with a player's name and a key they should press.
local function referee(
	world: any,
	random: any,
	characters: { string },
	seen: { [string]: number },
	bay: boolean,
	press: (name: string, key: string) -> ()
): () -> ()
	local function find(name: string): any
		return assert(Stage.module({ server = world.server }, "server", name), `the server has no module {name}`)
	end
	local fighters, scenes, full = find("Fight.Fighters"), find("Fight.Scenes"), find("Shared.Config").Fight.Eval.Max
	local awakenings, domains, bays = find("Fight.Awakenings"), find("Fight.Domains"), find("Modes.Bays")
	local home = find("Shared.Config").Place.Training.Bays[1].At
	local CFrame = roblox.CFrame
	local function say(text: string)
		print(string.format("  %5.1f s  %s", world.time, text))
	end
	find("Events").KnockedOut:Connect(function(victim)
		seen.Knockouts += 1
		say(`{victim.Character.Id} is knocked out`)
	end)
	local known: { [any]: boolean } = {} -- domains that have been counted
	local returning: { [any]: boolean? } = {} -- owners of one that was opened in the bay

	local function look(fighter: any)
		local domain = domains.of(fighter)
		if domain and domain.Owner == fighter and not known[domain] then
			known[domain] = true
			seen.Domains += 1
			local where = ""
			if fighter.Training.FullMeter then
				seen.BayDomains += 1
				returning[fighter] = true
				where = ", in the bay"
			end
			say(`{fighter.Character.Id} opens a domain on {#domain.Inside}{where}`)
		elseif not domain and returning[fighter] and fighter.Arena == "Town" then
			returning[fighter] = nil
			if bays.of(fighter) == 1 and awakenings.isAwake(fighter) then
				seen.BayReturns += 1
			end
		end
	end

	local function toBay(fighter: any)
		if bays.of(fighter) ~= 1 then
			fighters.place(fighter, CFrame.new(home[1], 0, home[2] + 8))
		else
			fighter.Training.FullMeter = true
		end
	end

	local isFirst = true
	return function()
		local all = {}
		for _, fighter in fighters.all() do
			if not fighter.Player then
				continue
			end
			look(fighter)
			if scenes.isLocked(fighter) then
				seen.Scenes += 1
			elseif fighter.Arena == "Town" and not fighter.State.dead then
				if bay and fighter.Player.Name == "Player1" then
					toBay(fighter)
				else
					table.insert(all, fighter)
				end
				if fighter.Eval.value >= full or awakenings.isAwake(fighter) then
					if random:NextNumber() < CALLS then
						press(fighter.Player.Name, "G")
					end
				end
			end
		end
		for i, fighter in all do
			if isFirst or random:NextNumber() < CHANGES then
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
			if random:NextNumber() < WEAKENS and fighter.State.hp > LITTLE then
				fighter.State.hp = LITTLE
				fighter.Model:SetAttribute("Health", LITTLE)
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
		isFirst = false
	end
end

--[[
	options: project, seconds, seed, ping, jitter, loss, players (how many), fps, studio (developer tools on), characters (ids
	the referee hands out), bay (the first player practises), empty (no town: a good deal faster). Returns the errors as text,
	the world, and what the referee has seen: knockouts, domains, how many of those were opened in the bay and ended there with
	the awakening still on, and how often it found somebody in a scene.
]]
function Smoke.run(options: any): { string }
	local random = Types.Random.new(options.seed or 1)
	local world = Stage.new({
		project = options.project,
		players = {},
		ping = options.ping or 0.08,
		jitter = options.jitter,
		loss = options.loss,
		clientFps = options.fps,
		studio = options.studio == true,
		echo = options.echo,
		title = not options.empty,
		set = if options.empty then { "Place.Empty=true" } else nil,
	}).world
	local clients = {}
	for i = 1, options.players or 2 do
		clients[i] = world:join({ name = "Player" .. i })
	end
	world:advance(1)
	local seen = { Knockouts = 0, Scenes = 0, Domains = 0, BayDomains = 0, BayReturns = 0 }
	local called: { [string]: string } = {} -- what the referee wants them to press next, by name
	local nextWhistle = 0
	local whistle = referee(
		world,
		random,
		options.characters or { "Gotham" },
		seen,
		options.bay == true,
		function(name, key)
			called[name] = key
		end
	)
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
			press(called["Player" .. i] or KEYS[random:NextInteger(1, #KEYS)], random:NextNumber(0.05, 0.5))
			called["Player" .. i] = nil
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

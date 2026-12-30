--[[
	Smoke: plays the game with random key presses and collects every script error. Needs no renderer, so it is the
	quickest way to find out that a change broke something at run time.
]]

local Types = require("./Types")
local World = require("./World")

local Smoke = {}

local KEYS = {
	"MouseButton1",
	"MouseButton1",
	"MouseButton1",
	"MouseButton2",
	"F",
	"Q",
	"One",
	"Two",
	"Three",
	"Four",
	"Five",
	"R",
	"G",
	"E",
	"T",
	"Z",
	"X",
	"C",
	"V",
	"Space",
	"LeftShift",
	"LeftControl",
	"M",
	"P",
	"Tab",
}
local DIRECTIONS = { "W", "A", "S", "D" }

--[[
	options: project, seconds, seed, ping, jitter, loss, players (how many), studio (developer tools on), remotes: a list of
	{ name, ... } that players fire now and then. Returns the errors as text.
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
	local held = {}
	local finish = world.time + (options.seconds or 20)
	while world.time < finish do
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
			press(DIRECTIONS[random:NextInteger(1, 4)], random:NextNumber(0.1, 0.6))
			press(KEYS[random:NextInteger(1, #KEYS)], random:NextNumber(0.05, 0.5))
			-- Mostly face the nearest opponent, so that hits land.
			local own = c.player and c.player.Character and c.player.Character:FindFirstChild("HumanoidRootPart")
			local best, bestDistance = nil, math.huge
			for _, model in c:service("Workspace"):GetChildren() do
				local root = model:FindFirstChild("HumanoidRootPart")
				if root and own and root ~= own and (root.Position - own.Position).Magnitude < bestDistance then
					best, bestDistance = root, (root.Position - own.Position).Magnitude
				end
			end
			if best and random:NextNumber() < 0.8 then
				local d = best.Position - own.Position
				c.core.yaw = math.atan2(-d.X, -d.Z)
			end
			if options.remotes and random:NextNumber() < 0.05 then
				local call = options.remotes[random:NextInteger(1, #options.remotes)]
				local remote = c:service("ReplicatedStorage"):FindFirstChild(call[1], true)
				if remote then
					remote:FireServer(table.unpack(call, 2))
				end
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
	return errors, world
end

return Smoke

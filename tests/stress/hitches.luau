--[[
	What a client makes and loads in a single frame. Studio's profiler says how long a frame takes on a real machine; this says
	where to look: how many instances and modules came into being in one step, and what somebody was doing then.

		lune run tests/stress/hitches [character,character]      default: everybody
	MAKERS=1 in front of it also says which modules made them.
]]

local process = require("@lune/process")
local roblox = require("@lune/roblox")

local Cast = require("../../tools/viewer/lib/Cast")
local Roster = require("../Roster")
local Stage = require("../../tools/viewer/lib/Stage")

local CFrame = roblox.CFrame
local SHOWN = 3 -- the worst frames of each part
local SHOWN_FROM = 20 -- instances by one maker

local function count(all: any): number
	local n = 0
	for _ in all do
		n += 1
	end
	return n
end

local wanted = if process.args[1] then string.split(process.args[1], ",") else Roster.Ids

for _, id in wanted do
	local stage = Stage.new({ ping = 0.05, set = { "Place.Empty=true" } })
	local cast, player = Cast.find(stage), stage:player()
	local client = player.client
	stage:advance(tonumber(process.env.READY) or 2)
	local frames = {}
	local made, loaded = client.nextId, count(client.modules)
	local names: { [string]: number } = {}
	if process.env.MAKERS then
		client.onMade = function()
			local who = {}
			for level = 3, 14 do
				local from = debug.info(level, "s")
				local file = from and string.match(from, '%.Client%.(.+)"%]$')
				if file and file ~= who[#who] and #who < 4 then
					table.insert(who, file)
				end
			end
			local key = table.concat(who, " < ")
			names[key] = (names[key] or 0) + 1
		end
	end
	stage.tracer = function(machine)
		if machine == client then
			local now = count(client.modules)
			table.insert(
				frames,
				{ made = client.nextId - made, loaded = now - loaded, names = names, at = stage:now() }
			)
			made, loaded, names = client.nextId, now, {}
		end
	end
	local function part(name: string, seconds: number)
		frames = {}
		local from = stage:now()
		stage:advance(seconds)
		table.sort(frames, function(a, b)
			return a.made + 40 * a.loaded > b.made + 40 * b.loaded
		end)
		local words = {}
		for i = 1, SHOWN do
			local one = frames[i]
			words[i] = string.format("%4d made %2d loaded at %.2f", one.made, one.loaded, one.at - from)
		end
		print(string.format("%-8s %-10s %s", id, name, table.concat(words, " | ")))
		for who, times in frames[1].names do
			if times >= SHOWN_FROM then
				print(string.format("           %4d %s", times, who))
			end
		end
	end
	local own = cast:become(player, id, CFrame.new(0, 0, 0))
	part("appears", 0.6)
	local other = cast:opponent(cast:feet(own), 6, "Dummy")
	stage:advance(0.6)
	for _, press in { "M1", "1", "2", "3", "4" } do
		player:script(`0 {press}`)
		part(press, 1.6)
	end
	cast:fillMeter(own)
	stage:advance(0.2)
	player:script("0 G")
	part("awakens", 5)
	other.State.hp = 100
	player:script("0 G")
	part("domain", 9)
end

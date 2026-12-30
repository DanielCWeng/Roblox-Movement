--[[
	A minute of two people hammering everything (docs/v3/FEEL.md, section 12): nobody may be put back for something the game
	itself did, and nobody may end up stuck, limp or somewhere else than the server thinks. The same presses every time.
]]

local roblox = require("@lune/roblox")

local Duel = require("./Duel")

local SECONDS = 60
local BUTTONS =
	{ "M1", "M1", "M1:0.9", "Q", "Q+A", "Q+D", "Q+S", "F:0.3", "F:0.8", "Space", "One", "Two", "Three", "Four" }
local WAYS = { "W", "W", "W", "A", "D", "S", "W+A", "W+D" }

-- Small and the same on every machine, unlike math.random.
local function dice(seed: number): (number) -> number
	return function(sides)
		seed = (seed * 1103515245 + 12345) % 2147483648
		return math.floor(seed / 65536) % sides + 1
	end
end

local function hammer(side: any, foe: any, seed: number)
	local roll = dice(seed)
	local lines, t = {}, 0.1
	while t < SECONDS - 3 do
		t += 0.08 + roll(5) * 0.08
		if roll(3) == 1 then
			table.insert(lines, `{t} {WAYS[roll(#WAYS)]}:{roll(8) * 0.15}`)
		end
		table.insert(lines, `{t + 0.02} {BUTTONS[roll(#BUTTONS)]}`)
		if roll(12) == 1 then
			table.insert(lines, `{t} lock:{if roll(2) == 1 then "on" else "off"}`)
		end
	end
	side:script(table.concat(lines, ","))
	side.player:follow(foe.player:character())
end

-- Two people who only run and hit leave the square in half a minute.
local function widen(duel: any)
	for _, machine in { duel.stage.server, duel.a.player.client, duel.b.player.client } do
		local floor = machine.globals.Instance.new("Part")
		floor.Name = "WideFloor"
		floor.Anchored = true
		floor.Size = roblox.Vector3.new(2000, 4, 2000)
		floor.CFrame = roblox.CFrame.new(0, -2, 0)
		floor.Parent = machine:service("Workspace")
	end
end

return function(T: any)
	local function fight(options: any, seed: number): any
		local duel = Duel.new(options)
		widen(duel)
		for _, side in { duel.a, duel.b } do
			side.fighter.State.hp, side.fighter.State.maxHp = 1e5, 1e5 -- nobody falls, so that it goes on
		end
		hammer(duel.a, duel.b, seed)
		hammer(duel.b, duel.a, seed + 1)
		duel:run(SECONDS)
		return duel
	end

	local function check(duel: any, most: number)
		T.eq(duel:problems(), "")
		for _, side in { duel.a, duel.b } do
			local count, worst, last = 0, 0, ""
			for _, entry in side.messages do
				if entry.m.Kind == "Correct" then
					local off = (entry.m.At.Position - side:at("own", entry.t).at).Magnitude
					count += 1
					if off > worst then
						worst, last = off, `{side.name} at {entry.t}`
					end
				end
			end
			T.truthy(worst <= most, `put back by {worst} studs, {count} times ({last})`)
			-- Three quiet seconds at the end: everything has settled.
			local own, server, seen = side.own[#side.own], side.server[#side.server], side.seen[#side.seen]
			T.truthy((own.at - server.at).Magnitude < 0.5, `{side.name} own {own.at}, server {server.at}`)
			T.truthy((seen.at - server.at).Magnitude < 0.5, `{side.name} seen {seen.at}, server {server.at}`)
			T.eq(own.cast, nil, "still in a move")
			T.eq(own.kind, nil, "still carried")
		end
	end

	T.describe("a minute of fighting", function()
		T.it("at 80 ms, nobody is put back by more than 2 studs", function()
			check(fight({ ping = 0.08, distance = 8 }, 11), 2)
		end)
		T.it("at 200 ms with jitter and 5 % loss, the server suspects nobody", function()
			check(fight({ ping = 0.2, jitter = 0.04, loss = 0.05, distance = 8 }, 23), 0)
		end)
	end)
end

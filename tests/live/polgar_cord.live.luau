--[[
	Polgar's cord on two machines: at 0, 80 and 200 ms her own screen answers at once, the server never pulls her back, the
	speed goes with her when she lets go, jumps or dashes, and the other one sees her where she is.
]]

local roblox = require("@lune/roblox")

local Duel = require("./Duel")
local Polgar = require("../../src/shared/Characters/Polgar")

local Vector3, CFrame = roblox.Vector3, roblox.CFrame

local ROPE = Polgar.Moves.Hook.Params.Rope
local STARTUP = Polgar.Moves.Hook.Startup / 60
local BRIDGE = Vector3.new(0, 31, -34) -- high over the street: room to fly under it
local PRESS = 0.2

-- A free floor, a bridge ahead of her, the other one and the king of the Board out of the way.
local function town(ping: number): any
	local duel = Duel.new({ ping = ping, characters = { "Polgar", "Gotham" }, distance = -20 })
	for _, machine in { duel.stage.server, duel.a.player.client, duel.b.player.client } do
		local part = machine.globals.Instance.new("Part")
		part.Anchored = true
		part.Size = Vector3.new(40, 6, 6)
		part.CFrame = CFrame.new(BRIDGE)
		part.Parent = machine:service("Workspace")
	end
	local fighters = duel.stage:module("server", "Fight.Fighters")
	for _, fighter in table.clone(fighters.all()) do
		if not fighter.Player then
			duel.cast:onServer(fighters.remove, fighter)
		end
	end
	duel.a.player:aim(BRIDGE)
	duel:run(0.5)
	duel:watch()
	return duel
end

local function speed(side: any, t: number): number
	local a, b = side:at("own", t - 0.05), side:at("own", t)
	return (b.at - a.at).Magnitude / math.max(b.t - a.t, 1e-3)
end

local function corrections(side: any): number
	local count = 0
	for _, entry in side.messages do
		if entry.m.Kind == "Correct" then
			count += 1
		end
	end
	return count
end

return function(T: any)
	T.describe("the cord", function()
		for _, ping in { 0, 0.08, 0.2 } do
			local ms = `{ping * 1000} ms`

			T.it(`{ms}: held, she swings, and nobody corrects her`, function()
				local duel = town(ping)
				local a = duel.a
				a:script(`{PRESS} 3:1`)
				duel:run(2.6)
				local starts = a:first("own", function(one)
					return one.cast == "HookSwing"
				end)
				T.truthy(starts, "no swing: " .. Duel.text(a))
				T.near(starts - PRESS, STARTUP, 0.06, "from the press to the swing")
				local fastest = 0
				for t = starts + 0.1, starts + 0.8, 0.05 do
					fastest = math.max(fastest, speed(a, t))
				end
				T.truthy(fastest > 40, `only {fastest} studs a second`)
				T.truthy(fastest <= ROPE.TopSpeed + 3, `{fastest} studs a second`)
				T.truthy(a:covered("own", starts, starts + 1.4) > 30, "it takes her nowhere")
				T.eq(corrections(a), 0, "corrections")
				T.eq(duel:problems(), "")
				-- The server, half a round trip later, has her in the same place.
				for t = starts + 0.2, starts + 1.6, 0.1 do
					local away = (a:at("server", t + ping / 2).at - a:at("own", t).at).Magnitude
					T.truthy(away < 6, `{away} studs apart at {t}`)
				end
			end)

			T.it(`{ms}: let go she keeps her speed, and a jump adds height`, function()
				local tops = {}
				for i, keys in { `{PRESS} 3:0.7`, `{PRESS} 3:1.2, {PRESS + 0.7} Space` } do
					local duel = town(ping)
					local a = duel.a
					a:script(keys)
					duel:run(2.4)
					local ends = a:first("own", function(one)
						return one.t > PRESS + 0.5 and one.cast ~= "HookSwing"
					end)
					T.truthy(ends, "she never lets go")
					T.near(ends - PRESS - 0.7, 0, 0.12 + ping, "lets go when she wants to")
					T.truthy(speed(a, ends + 0.12) > speed(a, ends - 0.02) * 0.75, "the speed is gone")
					local top = -math.huge
					for t = ends, ends + 0.8, 0.02 do
						top = math.max(top, a:at("own", t).at.Y)
					end
					tops[i] = top
					T.eq(corrections(a), 0, "corrections")
				end
				T.truthy(tops[2] > tops[1] + 1.5, `jumped {tops[2]}, let go {tops[1]}`)
			end)

			T.it(`{ms}: the jump off the cord is the first one, and the second is still there`, function()
				local duel = town(ping)
				duel.a:script(`{PRESS} 3:1.2, {PRESS + 0.7} Space, {PRESS + 1} Space, {PRESS + 1.2} Space`)
				duel:run(2.2)
				local heard = {}
				for _, entry in duel.b.messages do
					if entry.m.Kind == "AirJump" and entry.m.Fighter == duel.a.fighter.Id then
						table.insert(heard, entry.t)
					end
				end
				T.eq(#heard, 1, "second jumps heard")
				T.truthy(heard[1] >= PRESS + 1, `already at {heard[1]}`)
				T.eq(corrections(duel.a), 0, "corrections")
				T.eq(duel:problems(), "")
			end)
		end

		T.it("a dash out of a swing is faster than one from standing", function()
			local duel = town(0.08)
			local a = duel.a
			a:script(`{PRESS} 3:1.2, {PRESS + 0.75} Q+W`)
			duel:run(2)
			local from = a:first("own", function(one)
				return one.kind == "DashFront"
			end)
			T.truthy(from, "no dash out of the swing")
			local far = a:covered("own", from, from + 0.3)
			T.truthy(far > 17, `only {far} studs in 0.3 s`)
			-- From standing the dash ends at 27 studs a second.
			local after = speed(a, from + 0.36)
			T.truthy(after > 35, `{after} studs a second after it`)
			T.eq(corrections(a), 0, "corrections")
		end)
	end)
end
